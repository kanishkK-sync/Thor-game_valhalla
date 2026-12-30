"""Run on an isolated project copy so fixtures, imports and preferences stay local."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
DEFAULT = ROOT.parent / 'Godot-4.4.1/Godot_v4.4.1-stable_win64_console.exe'


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT).decode().strip()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--godot', default=os.environ.get('VALHALLA_GODOT_EXE', DEFAULT))
    parser.add_argument('--release', action='store_true')
    parser.add_argument('--soak', action='store_true')
    args = parser.parse_args()
    godot = Path(args.godot).resolve()
    output = ROOT / 'build/validation'
    output.mkdir(parents=True, exist_ok=True)
    run = Path(tempfile.mkdtemp(prefix='run-', dir=output))
    print(run, flush=True)
    report = {'commit': git('rev-parse', 'HEAD'), 'status': git('status', '--porcelain'),
              'engine': subprocess.check_output([godot, '--version']).decode().strip(), 'runs': []}
    if not report['engine'].startswith('4.4.1.'):
        raise RuntimeError(report['engine'])
    if args.soak:
        print("Soak mode repeats the exploration route for ten minutes.", flush=True)
    with tempfile.TemporaryDirectory(prefix='vh-') as temp:
        root = Path(temp) / 'game'
        env = dict(os.environ, APPDATA=temp + '/user', LOCALAPPDATA=temp + '/local')
        digest = hashlib.sha256()
        for name in sorted(git('ls-files', '-co', '--exclude-standard', '-z').split('\0')):
            if not name or not (ROOT / name).is_file():
                continue
            target = root / name
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / name, target)
            digest.update(name.encode() + b'\0' + hashlib.sha256(target.read_bytes()).digest())
        report['source_sha256'] = digest.hexdigest()
        base = [godot, '--path', root, '--rendering-method', 'forward_plus',
                '--rendering-driver', 'vulkan', '--resolution', '1920x1080', '--max-fps', '60']

        def check(name, command, expected=0, marker='', timeout=180):
            log = run / (name + '.log')
            with log.open('wb') as stream:
                try:
                    cwd = Path(command[0]).parent if name in ('standalone', 'packaged_route') else root
                    code = subprocess.run(command, cwd=cwd, env=env, timeout=timeout,
                                          stdout=stream, stderr=subprocess.STDOUT).returncode
                except subprocess.TimeoutExpired:
                    code = 'timeout'
            if name in ('standalone', 'packaged_route') and (run / (name + '-engine.log')).exists():
                log = run / (name + '-engine.log')
            lines = log.read_text(encoding='utf8', errors='replace').splitlines()
            errors = [s for s in lines if re.search(r'ERROR:|FAIL:|SCRIPT ERROR|crashed', s)]
            passed = sum(s.startswith('PASS:') for s in lines)
            ok = code == 0 and not errors and passed >= expected and marker in '\n'.join(lines)
            metrics = [s for s in lines if s.startswith(('PROFILE ', 'RESET_', 'RENDERER_', 'ROUTE_', 'Vulkan '))]
            report['runs'].append(dict(name=name, ok=ok, exit=code, passed=passed, errors=errors, metrics=metrics))
            (run / 'report.json').write_text(json.dumps(report, indent=2), encoding='utf8')
            print(name, ok, passed, errors[:2], flush=True)
            if name in ('exploration_smoke', 'soak', 'packaged_route'):
                traces = list(Path(temp).rglob('route.csv'))
                if len(traces) != 1:
                    raise RuntimeError(f'Expected one route trace for {name}, found {len(traces)}')
                shutil.move(traces[0], run / (name + '.csv'))
            if name in ('gold_master_smoke', 'session_switch'):
                for shot in (root / 'tmp').glob('*.png'):
                    if shot.name in ('gold-title.png', 'exploration.png'):
                        shutil.copy2(shot, run / shot.name)
            if not ok:
                raise SystemExit(f'Inspect {log}')

        check('import', base + ['--import'])
        check('warm_import', base + ['--import'])
        for uid in (root / 'tests').glob('*.gd.uid'):
            if not (ROOT / 'tests' / uid.name).exists():
                shutil.copy2(uid, run / uid.name)
        check('title', base + ['--quit-after', '120'], marker='Forward+')
        markers = {'wet_street_smoke': 'decal = true', 'rig_smoke': 'RIG_FAILURES=0',
                   'exploration_smoke': 'ROUTE_FAILURES=0', 'session_switch': 'SWITCH_FAILURES=0'}
        for scene, count in [('imported_models_smoke', 25), ('equipment_smoke', 15),
                             ('prototype_smoke', 24), ('phase4_showcase_smoke', 24),
                             ('gold_master_smoke', 40), ('wet_street_smoke', 0),
                             ('rig_smoke', 53), ('session_switch', 5), ('exploration_smoke', 41)]:
            command = base + ['res://tests/' + scene + '.tscn']
            if scene in ('gold_master_smoke', 'session_switch'):
                command += ['--', '--capture']
            check(scene, command, count, markers.get(scene, ''))
        check('kestrel_rig', base + ['res://tests/rig_smoke.tscn', '--', '--kestrel'], 65, 'RIG_FAILURES=0')
        if args.release:
            exe = run / 'Valhalla.exe'
            check('export', [godot, '--headless', '--path', root, '--export-release', 'Windows Desktop', exe])
            if not (run / 'libterrain.windows.release.x86_64.dll').exists():
                raise RuntimeError('Missing Terrain3D release library')
            check('standalone', [exe, '--quit-after', '180', '--log-file', run / 'standalone-engine.log'],
                  marker='Forward+')
            # A second, disposable release includes the route instead of the ordinary title.
            # The playable release above keeps the checked-in export exclusions.
            config = root / 'project.godot'
            preset = root / 'export_presets.cfg'
            settings = config.read_bytes()
            filters = preset.read_bytes()
            package = root / 'build/route.exe'
            try:
                config.write_bytes(settings.replace(b'res://core/breakwater.tscn', b'res://tests/exploration_smoke.tscn'))
                # Only this temporary, internal regression fixture uses the legacy imports.
                preset.write_bytes(filters.replace(b'tests/*,', b'').replace(
                    b'assets/models/*,assets/textures/imported/*,', b''))
                check('export_route', [godot, '--headless', '--path', root, '--export-release', 'Windows Desktop', package])
                # Isolate package startup from the editor's user settings and shader cache.
                env['APPDATA'] = str(Path(temp) / 'release-profile')
                env['LOCALAPPDATA'] = str(Path(temp) / 'release-local')
                command = [package, '--resolution', '1920x1080', '--log-file', run / 'packaged_route-engine.log']
                if args.soak:
                    command += ['--', '--soak']
                check('packaged_route', command, 41, 'SOAK_COMPLETE' if args.soak else 'ROUTE_FAILURES=0',
                      800 if args.soak else 180)
            finally:
                config.write_bytes(settings)
                preset.write_bytes(filters)
        check('asset_fixture', base + ['res://tests/asset_fixture.tscn'], marker='FIXTURE_EXPORT=0')
        check('reimport', base + ['--import'])
        check('asset_check', base + ['res://tests/asset_check.tscn'], 7)
        if args.soak and not args.release:
            check('soak', base + ['res://tests/exploration_smoke.tscn', '--', '--soak'], 1, 'SOAK_COMPLETE', 800)


if __name__ == '__main__':
    main()
