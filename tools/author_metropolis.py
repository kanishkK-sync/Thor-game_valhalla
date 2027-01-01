"""Bake view-relative stepping and grounded transitions onto the existing Kestrel rig.
Run from the repository root with the production 4.5 LTS executable, in background.
"""
import json
from math import acos, atan2, cos, pi, sin
from pathlib import Path

import bpy
from mathutils import Quaternion, Vector

base = Path(__file__).resolve().parents[1] / "art" / "hero"
assert bpy.app.version[:2] == (4, 5)
bpy.ops.wm.open_mainfile(filepath=str(base / "Kestrel.blend"))
rig = bpy.data.objects["Hero"]
bones = [b for b in rig.pose.bones if b.bone.use_deform]
assert len(bones) == 25
manifest = json.loads((base / "kestrel.json").read_text())
scene = bpy.context.scene
assert scene.render.fps == 30
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
down = Vector((0, 0, -1))
knee = atan2(.045, .44)
length = Vector((0, .045, .44)).length
clips = {
    "Strafe_Left_Loop": 16, "Strafe_Right_Loop": 16, "Backpedal_Loop": 18,
    "Pivot_Left_Loop": 21, "Pivot_Right_Loop": 21, "Reverse_Once": 8,
    "Push_Once": 6, "Stop_Once": 9, "Land_Roll_Once": 11,
}
rig.animation_data.action = None
for label, end in clips.items():
    name = "Hero_" + label
    if name in bpy.data.actions:
        bpy.data.actions.remove(bpy.data.actions[name], do_unlink=True)
    action = bpy.data.actions.new(name)
    rig.animation_data.action = action
    action.use_fake_user = True
    manifest["actions"][name] = end
    side = -1 if "Left" in label else 1
    lateral = label.startswith("Strafe")
    retreat = label.startswith("Backpedal")
    pivot = label.startswith("Pivot")
    cycle = label.endswith("_Loop")
    previous = {}
    for frame in range(end + 1):
        t = frame / end
        a = t * 2 * pi
        pulse = sin(pi * t) ** 2
        # Weight travels over the receiving leg. A braced reversal loads the
        # outside hip, a moving touchdown then steps through on the other foot.
        if cycle:
            sway = -.041 * cos(a)
            drop = (.053 if pivot else .105) + .023 * cos(2*a)
            lean = -.04 if pivot else (.08 if retreat else -.09)
            twist = .16 * sin(a) + (side*.11 if lateral else 0)
            if pivot:
                twist = -side*.29 * sin(a)**2
        else:
            plant = label in ("Stop_Once", "Reverse_Once")
            sway = (.068 if plant else -.042) * pulse
            drop = .058 + (.13 if label=="Land_Roll_Once" else .074) * pulse
            lean = (.19 if plant else -.28) * pulse
            twist = (.36 if label=="Reverse_Once" else -.15) * pulse
        waist = Quaternion(Z, twist) @ Quaternion(Y, sway*.88)
        rot = {"Pelvis": waist,
               "Spine": Quaternion(X, lean) @ Quaternion(Z, -twist*.86),
               "Chest": Quaternion(Z, -twist*.61) @ Quaternion(Y, -sway*1.7),
               "Neck": Quaternion(X, -lean*.55)}
        for s, suffix in [(-1, ".L"), (1, ".R")]:
            phase = (t+(0 if s<0 else .5)+.5) % 1 - .5
            x, y, z, pitch, yaw = s*.105, 0., .09, 0., 0.
            if lateral or retreat:
                stance = .126 if lateral else .18
                stride = 7 * end/30
                offset = -phase*stride
                if abs(phase)>stance/2:
                    u = (phase-stance/2) % 1 / (1-stance)
                    offset = -stride*stance*.5*cos(pi*u)-.15*sin(2*pi*u)
                    z += (.223 if lateral else .257)*sin(pi*u)**.92
                    pitch = (-.31 if lateral else .34)*sin(pi*u)**2
                if lateral:
                    # Pass the inside shoe behind its partner rather than
                    # intersecting the planted boot during the crossover.
                    x += side*offset
                    y = s*side*(.12+.34*(z-.09))
                    yaw = -side*.24
                else:
                    y = -offset
                    x += s*.028
            elif pivot:
                step = max(0, -cos(phase*2*pi))
                z += .107*step
                y = -s*side*.104*sin(a)
                yaw = -side*.41*step
            else:
                y = s*(.24 if plant else -.222)*pulse
                x += s*.051*pulse
                z += (.105 if s<0 else .021)*sin(pi*t)**4
                if label=="Land_Roll_Once":
                    y = s*.246*sin(a)
                    z += .11*max(0, -s*sin(a))
            link = Vector((x-sway,y,z-.97+drop))-waist @ Vector((s*.105,0,0))
            bend = acos(min(.99999,link.length/(2*length)))
            direction = down.rotation_difference(link.normalized())
            upper = direction @ Quaternion(X,bend-knee)
            lower = direction @ Quaternion(X,knee-bend)
            rot["Thigh"+suffix] = waist.inverted() @ upper
            rot["Shin"+suffix] = upper.inverted() @ lower
            rot["Foot"+suffix] = lower.inverted() @ Quaternion(Z,yaw) @ Quaternion(X,pitch)
            swing = (s*sin(a)*(.24 if pivot else .53)) if cycle else s*.58*pulse
            rot["Shoulder"+suffix] = Quaternion(Z,.14*swing) @ Quaternion(Y,-s*.082)
            rot["UpperArm"+suffix] = Quaternion(X,swing-.28) @ Quaternion(Y,s*(.65 if lateral else .47))
            rot["Forearm"+suffix] = Quaternion(X,.78+.19*cos(a)) @ Quaternion(Y,s*.17)
        for b in bones:
            rest = b.bone.matrix_local.to_quaternion()
            q = rest.inverted() @ rot.get(b.name, Quaternion()) @ rest
            if b.name in previous and previous[b.name].dot(q)<0:
                q.negate()
            previous[b.name] = q.copy()
            b.rotation_mode = 'QUATERNION'
            b.rotation_quaternion = q
            b.location = rest.inverted() @ Vector((sway,0,-drop)) if b.name=="Pelvis" else Vector()
            b.keyframe_insert("rotation_quaternion",frame=frame,group=b.name)
            b.keyframe_insert("location",frame=frame,group=b.name)
    print("BAKED", name, tuple(action.frame_range))
rig.animation_data.action = bpy.data.actions["Hero_Idle_Loop"]
scene.frame_set(0)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(base / "Kestrel.blend"))
(base / "kestrel.json").write_text(json.dumps(manifest,indent=2)+"\n",newline="\n")
