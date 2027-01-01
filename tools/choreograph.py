"""Layer original upper-body and joint choreography over the 27 Kestrel actions.
The base contact tracks, root path and equipment hierarchies stay unchanged.
Use the Operation 06 source as input once, after tailoring the new suit.
"""
from pathlib import Path
from math import pi, sin, cos
import json
import bpy
from mathutils import Quaternion

project=Path(__file__).resolve().parents[1]
path=project/'art/hero/Kestrel.blend'
bpy.ops.wm.open_mainfile(filepath=str(path))
rig=bpy.data.objects['Hero']
assert bpy.app.version[:3]==(4,5,11) and sum(b.use_deform for b in rig.data.bones)==25
assert not rig.get('cinematic_pass'), 'Refusing to double the additive pass'
manifest=json.loads((path.parent/'kestrel.json').read_text())
scene=bpy.context.scene
X,Y,Z=(1,0,0),(0,1,0),(0,0,1)
def twist(x=0,y=0,z=0):
    return Quaternion(X,x) @ Quaternion(Y,y) @ Quaternion(Z,z)

def poses(label,t):
    a=2*pi*t
    impulse=sin(t*pi)**2
    lead=sin(pi*min(1,t*1.53))**2
    rebound=sin(pi*max(0,(t-.34)/.66))**2
    sign=1 if 'Left' in label else -1
    gaze=sin(a-.4)
    cycle=label.endswith('Loop')
    breath=.023*(1-cos(a))
    travel=sin(a)
    chest,bank,yaw,head,elbow,wrist,reach,load=0.,0.,0.,0.,0.,0.,0.,0.
    if 'Idle' in label:
        chest=-breath*.7
        yaw=.046*travel
        head=.134*sin(a+.23)+.043*sin(2*a-.32)
        elbow=.052*cos(a-.5)
        wrist=.081*travel
        bank=.026*sin(a)
    elif any(k in label for k in ['Walk','Sprint','Run','Strafe','Backpedal','Pivot']):
        energy=1.36 if 'Sprint' in label else (.61 if 'Walk' in label else .96)
        load=energy
        chest=-.04*energy+.021*cos(2*a-.5)
        bank=.038*energy*cos(a)
        yaw=.124*energy*sin(a+.26)
        head=-yaw*.67
        reach=.13*energy*sin(a-.14)
        elbow=.091*energy
        wrist=.104*sin(a-.55)
        if 'Strafe' in label:
            bank+=sign*.093
            head+=sign*.225
            reach*=.57
        if 'Pivot' in label:
            head=sign*(.202+.084*cos(a))
            yaw=sign*.091
            load=.32
        if 'Backpedal' in label:
            chest=.073
            head+=.126
    elif cycle:
        # Trim the inside arm as the outside shoulder rises during banking.
        bank=.045*gaze
        jaw=.042*sin(2*a)
        if 'Turn' in label:
            bank+=sign*.184
            yaw=sign*.087
            head=sign*.29
            reach=sign*.18
        elif 'Hover' in label or 'Fall' in label:
            reach=.113*gaze
            head=.122*travel
            elbow=.088*cos(a)
        elif 'Dive' in label:
            chest=-.122+jaw
            elbow=-.088
            wrist=-.1
        else:
            chest=.054+.031*cos(a)
            reach=.058*sin(a+.23)
        load=.43
        wrist+=.057*sin(a-.45)
    else:
        # Anticipation and compression peak before the wrists settle.
        compress=any(k in label for k in ['Land','Recover','Stop','Brake'])
        launch=any(k in label for k in ['Jump','Push','Flight_Start'])
        power=1.28 if 'Heavy' in label else (.71 if 'Light' in label else 1.)
        if compress:
            chest=power*(-.222*lead+.065*rebound)
            reach=.17*lead-.101*rebound
            bank=.064*impulse
            elbow=.22*impulse
        elif launch:
            chest=-.112*lead+.118*rebound
            reach=.24*impulse
            elbow=.185*lead
            bank=-.053*impulse
        else:
            yaw=.27*impulse
            head=-.24*lead
            reach=.18*rebound
            bank=.13*impulse
        load=.8*impulse
        wrist=.19*rebound
    result={'Chest':twist(chest,bank,yaw),'Spine':twist(chest*.47,bank*.38,-yaw*.27),
            'Neck':twist(-chest*.55,-bank*.58,head*.34),
            'Head':twist(-chest*.28+.013*(gaze if cycle else impulse),-bank*.24,head*.66)}
    for s,side in [(-1,'.L'),(1,'.R')]:
        result['Shoulder'+side]=twist(s*.32*reach,-s*(.039*load+breath*.35 if cycle else .049*load),s*.038*load)
        result['UpperArm'+side]=twist(s*reach,s*.041*load,-s*.032*load)
        result['Forearm'+side]=twist(elbow+.041*s*reach,0,-s*.038*load)
        result['Hand'+side]=twist(wrist*.5,s*wrist,s*load*.065)
        if any(k in label for k in ['Walk','Run','Sprint','Backpedal','Strafe']):
            result['Toe'+side]=twist(.149*max(0,s*travel)**4)
        if 'Flight' in label or 'Dive' in label or 'Hover' in label:
            result['Shin'+side]=twist(-.071*(1+s*.6*sin(a))*(1 if cycle else impulse))
            result['Foot'+side]=twist(-.082*(1 if cycle else impulse))
    return result

for label,end in manifest['actions'].items():
    action=bpy.data.actions[label]
    rig.animation_data.action=action
    tracks=[]
    for i in range(end+1):
        scene.frame_set(i)
        sample={}
        for name,offset in poses(label,i/end).items():
            bone=rig.pose.bones[name]
            rest=bone.bone.matrix_local.to_quaternion()
            sample[name]=bone.rotation_quaternion.copy() @ rest.inverted() @ offset @ rest
        tracks.append(sample)
    for i,tracks_i in enumerate(tracks):
        for key,q in tracks_i.items():
            b=rig.pose.bones[key]
            b.rotation_mode='QUATERNION'
            if i and tracks[i-1][key].dot(q)<0:
                q.negate()
            b.rotation_quaternion=q
            b.keyframe_insert('rotation_quaternion',frame=i,group=key)
    print('K3_LAYER',label,len(tracks))
rig['cinematic_pass']=1
rig.animation_data.action=bpy.data.actions['Hero_Idle_Loop']
scene.frame_set(0)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(path),compress=True)
