"""Build from an isolated asset subset, verify the embedded pack and profile a test export."""
import argparse
import csv
import ctypes
from ctypes import wintypes
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import statistics
import struct
import subprocess
import tempfile
import time

from validate_phase2 import DEFAULT, ROOT, git

DLL = 'libterrain.windows.release.x86_64.dll'
SKIP = ('art/', 'docs/', 'assets/models/', 'assets/textures/imported/', 'assets/character/HeroMotion.',
        'tools/', 'build/')
BAD = re.compile(r'ERROR:|FAIL:|SCRIPT ERROR|crashed|Failed to load|instances leaked')


def inspect_pack(path):
    # Godot 4.4 embedded PCK v2. Read the table only, without loading any asset data.
    with path.open('rb') as f:
        f.seek(-12, 2)
        size, magic = struct.unpack('<Q4s', f.read(12))
        if magic != b'GDPC':
            raise ValueError('Embedded PCK footer missing')
        f.seek(-size-12, 2)
        if f.read(8) != b'GDPC\x02\0\0\0':
            raise ValueError('Unexpected Godot pack version')
        f.seek(12+4+8+64, 1)
        count, = struct.unpack('<I', f.read(4))
        names = []
        for _ in range(count):
            n, = struct.unpack('<I', f.read(4))
            names.append(f.read(n).rstrip(b'\0').decode())
            f.seek(8+8+16+4, 1)
    blocked = [n for n in names if any(s in n.lower() for s in
               ('assets/models/', 'textures/imported/', 'heromotion.glb', 'hero.gltf', 'suit.gltf',
                'custom_mjolnir', 'custom_stormbreaker', 'sakaaran_shield', 'alien_trooper.', 'alien_mech.',
                'alien_drone.', 'car.glb', 'tests/', '.blend'))]
    if blocked or not all(any(asset in n for n in names) for asset in ('Kestrel.glb','Archive.glb','PortKit.glb','Promenade.glb','Promenade.poses','weave_n.png','alloy_r.png',
            'puresky_2k.hdr','asphalt_02_diff','brick_wall_001_diffuse','concrete_wall_004_diff')):
        raise ValueError(f'Pack asset check failed: {blocked}')
    return names


class Memory(ctypes.Structure):
    _fields_ = [('size', wintypes.DWORD), ('faults', wintypes.DWORD)] + [
        (k, ctypes.c_size_t) for k in ('peak', 'working', 'pp', 'p', 'np', 'n', 'page', 'page_peak')]


def power_source():
    status = (ctypes.c_ubyte * 12)()  # SYSTEM_POWER_STATUS, first byte is ACLineStatus.
    if not ctypes.windll.kernel32.GetSystemPowerStatus(ctypes.byref(status)):
        return 'unknown'
    return {0: 'battery', 1: 'AC'}.get(status[0], 'unknown')


def sample(process):
    handle = wintypes.HANDLE(int(process._handle))
    mem = Memory()
    mem.size = ctypes.sizeof(mem)
    stamps = [ctypes.c_uint64() for _ in range(4)]
    if not ctypes.windll.kernel32.GetProcessTimes(handle, *(ctypes.byref(v) for v in stamps)):
        raise ctypes.WinError()
    if not ctypes.windll.psapi.GetProcessMemoryInfo(handle, ctypes.byref(mem), mem.size):
        raise ctypes.WinError()
    return (stamps[2].value+stamps[3].value)*1e-7, mem.working, mem.peak


def summary(trace):
    with trace.open() as f:
        rows = list(csv.DictReader(f))
    report = {}
    for name in (['all'] if trace.name=='extended.csv' else ['street','skyline','flight','roof','all']):
        group = [r for r in rows if name=='all' or r['phase'].startswith(name)]
        if not group:
            raise ValueError('Missing route section '+name)
        def values(key):
            return [float(row[key]) for row in group]
        ms = sorted(values('frame_ms'))
        report[name] = dict(frames=len(ms), seconds=sum(ms)/1000, fps=1000/statistics.mean(ms),
            low_1pct=1000/statistics.mean(ms[-max(1,round(len(ms)*.01)):]),
            p50=statistics.median(ms), p95=ms[int(len(ms)*.95)], p99=ms[int(len(ms)*.99)],
            maximum=max(ms), over_33ms=sum(t>33.33 for t in ms),
            medians={k:statistics.median(values(k)) for k in
                     ('process_ms','physics_ms','render_cpu_ms','render_gpu_ms','draw_calls','objects')},
            peaks={k:max(values(k)) for k in ('renderer_bytes','draw_calls','objects','nodes','resources','cells')})
    return report


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--godot', default=os.environ.get('VALHALLA_GODOT_EXE', DEFAULT))
    parser.add_argument('--districts', action='store_true',
                        help='Also export and measure the cross-district landmarks and street route')
    parser.add_argument('--compare', action='store_true',
                        help='Profile capped and uncapped routes with the same test executable')
    parser.add_argument('--uncapped', action='store_true', help='Remove pacing only during the measured test route')
    parser.add_argument('--soak', action='store_true')
    parser.add_argument('--extended',action='store_true',
                        help='Follow the standard sample with three minutes of real-time repeated landings')
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--qualify', action='store_true',
                      help='Check the release, both city configurations and a real-time district soak in one isolated checkout')
    mode.add_argument('--city-pair', action='store_true', help='Pair active and dormant circuits on the same district itinerary')
    mode.add_argument('--district-soak', action='store_true', help='Ten minutes of rendered crossings with both hubs')
    args = parser.parse_args()
    experiment = args.city_pair or args.district_soak
    if (experiment or args.qualify) and (args.compare or args.soak or args.extended or args.uncapped or args.districts):
        parser.error('Run the city experiment separately from regular validation')
    if args.qualify:
        args.compare = args.districts = True
    if args.extended and args.soak:
        parser.error('Choose the combined run or the ten-minute soak')
    if args.compare and (args.uncapped or args.soak or args.extended):
        parser.error('Use --compare alone to run both short samples')
    godot = Path(args.godot).resolve()
    version = subprocess.check_output([godot, '--version']).decode().strip()
    if not version.startswith('4.4.1.'):
        raise ValueError('Use Godot 4.4.1')
    out = ROOT/'build'/('quay-'+time.strftime('%Y%m%d-%H%M%S'))
    out.mkdir(parents=True)
    print(out, flush=True)
    report = {'commit':git('rev-parse','HEAD'), 'status':git('status','--porcelain'),
              'engine':version, 'checks':{}}
    def save():
        (out/'results.json').write_text(json.dumps(report,indent=2))
    with tempfile.TemporaryDirectory(prefix='breakwater-') as temp:
        work = Path(temp)
        root = work/'game'
        env = dict(os.environ,APPDATA=str(work/'user'),LOCALAPPDATA=str(work/'local'))
        digest = hashlib.sha256()
        for name in sorted(git('ls-files','-co','--exclude-standard','-z').split('\0')):
            if not name or name.startswith(SKIP) or not (ROOT/name).is_file():
                continue
            if name.startswith('assets/') and name not in ('assets/character/Kestrel.glb','assets/character/Kestrel.glb.import'):
                continue
            target = root/name
            target.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(ROOT/name,target)
            digest.update(name.encode()+b'\0'+hashlib.sha256(target.read_bytes()).digest())
        report['source_sha256'] = digest.hexdigest()
        base = [godot,'--path',root,'--rendering-method','forward_plus','--rendering-driver','vulkan']
        def run(name, command, packaged=False, marker='', profile=False, folder=out, stats=report):
            log = folder/(name+'.log')
            device = None
            if packaged:
                sep = command.index('--') if '--' in command else len(command)
                command[sep:sep] = ['--log-file',log]
            if profile and shutil.which('nvidia-smi'):
                device = subprocess.Popen(['nvidia-smi','--query-gpu=timestamp,memory.used,utilization.gpu',
                    '--format=csv,noheader,nounits','--loop-ms=500','--filename='+str(folder/'device.csv')],
                    creationflags=subprocess.CREATE_NO_WINDOW)
            begin = time.monotonic()
            samples = []
            power = []
            try:
                with (folder/(name+'.stdout') if packaged else log).open('wb') as stream:
                    proc = subprocess.Popen(command,cwd=Path(command[0]).parent if packaged else root,
                                            env=env,stdout=stream,stderr=subprocess.STDOUT)
                    try:
                        while proc.poll() is None:
                            elapsed = time.monotonic()-begin
                            if elapsed>(820 if (args.soak or args.extended or name=='soak') and profile else 180):
                                raise TimeoutError(name)
                            if profile:
                                samples.append([elapsed,*sample(proc)])
                                source = power_source()
                                if not power or power[-1][1] != source:
                                    power.append([round(elapsed, 2), source])
                            time.sleep(.25)
                    finally:
                        if proc.poll() is None:
                            proc.kill()
                            proc.wait()
            finally:
                if device:
                    device.terminate()
                    device.wait()
            lines = log.read_text(encoding='utf8',errors='replace').splitlines()
            errors = [s for s in lines if BAD.search(s)]
            evidence = [s for s in lines if s.startswith(('Vulkan ','BREAKWATER_READY','QUAY_','EXTENDED_COMPLETE ','WARNING:'))]
            ok = proc.returncode==0 and not errors and marker in '\n'.join(lines)
            report['checks'][name] = dict(ok=ok,code=proc.returncode,errors=errors[:12],metrics=evidence,
                seconds=time.monotonic()-begin,passed=sum(s.startswith('PASS:') for s in lines))
            if samples:
                stats['power'] = power
                with (folder/'process.csv').open('w',newline='') as f:
                    writer = csv.writer(f)
                    writer.writerow(['seconds','cpu_seconds','working_bytes','peak_bytes'])
                    writer.writerows(samples)
                stats['peak_working_bytes'] = max(row[3] for row in samples)
                stats['cpu_machine_pct'] = 100*samples[-1][1]/(samples[-1][0]*os.cpu_count())
            save()
            print(name,ok,errors[:2],flush=True)
            if not ok:
                raise SystemExit('Inspect '+str(log))

        run('import',base+['--import'])
        export = [godot,'--headless','--path',root,'--export-release','Windows Desktop']
        exe = out/'Valhalla.exe'
        run('export',export+[exe])
        files = inspect_pack(exe)
        (out/'pack.txt').write_text('\n'.join(files),encoding='utf8')
        report['pack_entries'] = len(files)
        report['exe_sha256'] = hashlib.sha256(exe.read_bytes()).hexdigest()
        if not (out/DLL).is_file():
            raise ValueError('Terrain3D DLL missing')
        for attempt in ('cold','warm'):
            run(attempt,[exe,'--resolution','1920x1080','--quit-after','180'],True,'BREAKWATER_READY')
        # This temporary executable contains the test entry and no legacy model inputs.
        config = root/'project.godot'
        preset = root/'export_presets.cfg'
        config.write_bytes(config.read_bytes().replace(b'core/breakwater.tscn',b'tests/breakwater.tscn'))
        preset.write_bytes(preset.read_bytes().replace(b'tests/*,',b''))
        route = work/'QuayTest.exe'
        if not experiment:
            run('route_export',export+[route])
        def benchmark(label, folder, stats, uncapped, city=False):
            command = [route,'--resolution','1920x1080','--','--output='+str(folder)]
            stats['uncapped'] = uncapped
            if uncapped:
                command.append('--uncapped')
            if label == 'soak':
                command.append('--district-soak')
            if label == 'dormant':
                command.append('--no-agents')
            if not city:
                command += ['--soak'] if args.soak else ['--capture']
            if args.extended and not city:
                command.append('--extended')
            run(label,command,True,'QUAY_FAILURES=0',True,folder,stats)
            stats['profile'] = summary(folder/'quay.csv')
            if args.extended and not city:
                if not any(line.startswith('EXTENDED_COMPLETE ') for line in report['checks'][label]['metrics']):
                    raise RuntimeError('Missing extended run completion')
                stats['extended'] = summary(folder/'extended.csv')['all']
            if (folder/'device.csv').exists():
                # The NVIDIA process may have an unflushed final partial record on termination.
                with (folder/'device.csv').open() as stream:
                    gpu = [r for r in csv.reader(stream) if len(r)==3 and all(v.strip().isdigit() for v in r[1:])]
                if gpu:
                    stats['device'] = dict(samples=len(gpu),peak_mib=max(int(r[1]) for r in gpu),
                                            peak_utilization=max(int(r[2]) for r in gpu))
            save()

        def experiments(labels):
            nonlocal route
            config.write_bytes(config.read_bytes().replace(b'tests/breakwater.tscn',b'tests/metropolis.tscn')
                               .replace(b'tests/districts.tscn',b'tests/metropolis.tscn'))
            route = work/'MetropolisTest.exe'
            run('experiment_export',export+[route])
            for label in labels:
                folder = out/label
                folder.mkdir()
                report[label] = {}
                benchmark(label,folder,report[label],False,True)
                metrics = report['checks'][label]['metrics']
                required = 'QUAY_METROPOLIS ' if label == 'soak' else 'QUAY_COST '
                if not any(line.startswith(required) for line in metrics):
                    raise RuntimeError('Missing experiment evidence')
        if experiment:
            experiments(['active','dormant'] if args.city_pair else ['soak'])
            print('MEASURED',out,flush=True)
            return
        benchmark('route', out, report, args.uncapped)
        if args.compare:
            second = out/'uncapped'
            second.mkdir()
            report['comparison'] = {}
            benchmark('uncapped', second, report['comparison'], True)
        if args.districts:
            config.write_bytes(config.read_bytes().replace(b'tests/breakwater.tscn',b'tests/districts.tscn'))
            route = work/'DistrictTest.exe'
            run('district_export',export+[route])
            city_folder = out/'districts'
            city_folder.mkdir()
            report['districts'] = {}
            benchmark('districts', city_folder, report['districts'], args.uncapped, True)
            if not any(line.startswith('QUAY_CITY ') for line in report['checks']['districts']['metrics']):
                raise RuntimeError('Missing district traversal evidence')
        if args.qualify:
            experiments(['active','dormant','soak'])
        shutil.copy2(ROOT/'addons/terrain_3d/LICENSE.txt',out/'Terrain3D-license.txt')
        print('VERIFIED',exe,flush=True)


if __name__ == '__main__':
    main()
