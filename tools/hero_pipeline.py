"""Build the editable Blender qualification rig and bake original in-place actions."""
from math import acos, atan2, cos, degrees, sin, pi, radians, sqrt
from pathlib import Path
import sys

import bpy
from mathutils import Vector, Quaternion, Matrix

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art/hero"
if (SOURCE/"Hero.blend").exists() and "--rebuild" not in sys.argv:
    raise RuntimeError("Use export_hero.py for existing work. --rebuild replaces the entire source rig.")
assert bpy.app.version[:2] == (4, 5), "Use the pinned Blender 4.5 LTS exporter"
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = 'METRIC'
scene.render.fps = 30
scene.render.fps_base = 1
rig = bpy.data.objects.new("Hero", bpy.data.armatures.new("HeroRig"))
scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
bones = rig.data.edit_bones


def bone(name, head, tail, parent=None, deform=True):
    b = bones.new(name)
    b.head, b.tail = head, tail
    b.use_deform = deform
    if parent:
        b.parent = bones[parent]
    b.align_roll(Vector((0, 1, 0)) if abs(b.vector.normalized().y) < 0.95 else Vector((0, 0, 1)))


bone("Root", (0,0,0), (0,0,.14))
bone("Pelvis", (0,0,.97), (0,0,1.09), "Root")
bone("Spine", (0,0,1.09), (0,0,1.29), "Pelvis")
bone("Chest", (0,0,1.29), (0,0,1.54), "Spine")
bone("Neck", (0,0,1.54), (0,0,1.65), "Chest")
bone("Head", (0,0,1.65), (0,0,1.9), "Neck")
bone("CapeSocket", (0,-.12,1.51), (0,-.12,1.56), "Chest")
sides = [(".L", -1), (".R", 1)]
for suffix, sign in sides:
    x = sign * .105
    bone("Shoulder"+suffix, (0,0,1.5), (2*x,0,1.5), "Chest")
    bone("UpperArm"+suffix, (2*x,0,1.5), (4*x,0,1.26), "Shoulder"+suffix)
    bone("Forearm"+suffix, (4*x,0,1.26), (5.8*x,.025,1.04), "UpperArm"+suffix)
    bone("Hand"+suffix, (5.8*x,.025,1.04), (6.7*x,.025,.94), "Forearm"+suffix)
    bone("WeaponSocket"+suffix, (6.25*x,.025,.99), (6.25*x,.025,1.04), "Hand"+suffix)
    bone("Thigh"+suffix, (x,0,.97), (x,.045,.53), "Pelvis")
    bone("Shin"+suffix, (x,.045,.53), (x,0,.09), "Thigh"+suffix)
    bone("Foot"+suffix, (x,0,.09), (x,.15,.065), "Shin"+suffix)
    bone("Toe"+suffix, (x,.15,.065), (x,.24,.06), "Foot"+suffix)
    for label, y, z in [('FootIK',0,.09), ('KneePole',.6,.53), ('HandIK',.025,1.04), ('ElbowPole',-.6,1.26)]:
        pos = x if label in ('FootIK','KneePole') else 5.8*x
        bone("CTRL_"+label+suffix, (pos,y,z), (pos,y,z+.13), "Root", False)
bpy.ops.object.mode_set(mode='OBJECT')
for suffix, sign in sides:
    for end, target, pole in [('Shin','FootIK','KneePole'),('Forearm','HandIK','ElbowPole')]:
        ik = rig.pose.bones[end+suffix].constraints.new('IK')
        ik.target = ik.pole_target = rig
        ik.subtarget = 'CTRL_'+target+suffix
        ik.pole_subtarget = 'CTRL_'+pole+suffix
        ik.chain_count = 2
        ik.influence = 0.0  # FK bake. An animator may blend to the controls when editing.

# One skinned, segmented fitting mannequin. Joint pivots remain visible for review.
def finish(name, color, metal):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color,1)
    mat.metallic, mat.roughness = metal,.38
    return mat


indigo = finish("Ink",(.025,.055,.105),.18)
pearl = finish("Ceramic",(.53,.66,.71),.35)
copper = finish("Cuff",(.82,.29,.07),.55)
glass = finish("Visor",(.01,.35,.4),.65)
parts = []


def shell(name, center, radii, material, rotation=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10)
    part = bpy.context.object
    part.data.transform(Matrix.Translation(Vector(center)) @
                        (rotation or Quaternion()).to_matrix().to_4x4() @
                        Matrix.Diagonal((*radii,1)))
    part.vertex_groups.new(name=name).add(list(range(len(part.data.vertices))),1,'REPLACE')
    part.data.materials.append(material)
    for poly in part.data.polygons:
        poly.use_smooth = True
    parts.append(part)


shell("Pelvis",(0,0,1.0),(.19,.135,.135),indigo)
shell("Spine",(0,0,1.19),(.155,.115,.21),indigo)
shell("Chest",(0,0,1.405),(.225,.145,.207),pearl)
shell("Chest",(0,.135,1.43),(.047,.022,.08),copper)
shell("Neck",(0,0,1.6),(.075,.075,.115),indigo)
shell("Head",(0,0,1.765),(.112,.124,.135),pearl)
shell("Head",(0,.094,1.777),(.102,.055,.052),glass)
for suffix, sign in sides:
    for label, width, mat in [('UpperArm',.075,indigo),('Forearm',.069,pearl),
                              ('Hand',.055,copper),('Thigh',.096,indigo),('Shin',.076,pearl)]:
        b = rig.data.bones[label+suffix]
        shell(b.name,(b.head_local+b.tail_local)/2,(width,width,b.length*.59),mat,
              Vector((0,0,1)).rotation_difference(b.tail_local-b.head_local))
    shell('UpperArm'+suffix,(sign*.216,0,1.49),(.095,.108,.093),copper)
    shell('Foot'+suffix,(sign*.105,.051,.07),(.077,.14,.07),indigo)
    shell('Toe'+suffix,(sign*.105,.178,.052),(.074,.075,.052),copper)
bpy.ops.object.select_all(action='DESELECT')
for obj in parts:
    obj.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.join()
mesh = bpy.context.object
mesh.name = "FittingShell"
mesh.parent = rig
mesh.modifiers.new("Deform",'ARMATURE').object = rig
rig.show_in_front = True
rig.data.display_type = 'STICK'
rig.animation_data_create()
pose = rig.pose.bones
forward = Vector((0,1,0))
up = Vector((0,0,1))
right = Vector((1,0,0))


def turn(name, rotation, frame):
    b = pose[name]
    rest = b.bone.matrix_local.to_quaternion()
    b.rotation_quaternion = rest.inverted() @ rotation @ rest
    b.keyframe_insert(data_path="rotation_quaternion", frame=frame, group=name)


def pitch(degrees):
    return Quaternion(right,radians(degrees))


def curve(t, *values):
    index = min(len(values)-2,int(t*(len(values)-1)))
    u = t*(len(values)-1)-index
    return values[index] + (values[index+1]-values[index]) * u*u*(3-2*u)


def animate(action,t,frame):
    phase = t*2*pi
    wave = sin(phase)
    stride = action.startswith(("Walk","Run"))
    run = action.startswith("Run")
    lift = crouch = roll = lean = reach = trail = 0
    elbow = 22
    spread = 12
    twist = 2*sin(phase)
    if stride:
        crouch = (.082 if run else .043) + (.036 if run else .017)*cos(phase*2-.8)
        lean = 13 if run else 6
        twist = (12 if run else 8)*cos(phase)
        elbow = 78 if run else 32
    elif action.startswith("Jump"):
        crouch = curve(t,.03,.22,.07,0,0)
        lean = curve(t,7,29,4,-8,2)
        reach = curve(t,0,-45,13,100,62)
        trail = curve(t,0,0,0,52,80)
    elif action.startswith("Fall"):
        spread, trail, lean = 59+5*wave,42+6*wave,12
        reach = 12
    elif action.startswith('Recover'):
        crouch = curve(t,.27,.19,.07,.02,0)
        lean = curve(t,34,23,9,-3,0)
        reach = curve(t,-19,-4,17,6,0)
        spread += 20*(1-t)
    elif action.startswith('Land'):
        amount = .32 if "Heavy" in action else .16
        crouch = curve(t,.015,amount,amount*.76,.055,.02)
        lean = 110*crouch
        reach = curve(t,25,-38,-27,10,0)
        spread = 12+crouch*70
    elif action.startswith("Flight") or action.startswith("Dive"):
        enter = curve(t,0,.1,.55,.93,1) if "Start" in action else 1
        dive = action.startswith("Dive")
        lean = (148 if dive else 74)*enter + 1.8*wave
        roll = (29 if "Turn" in action else 4)*enter
        spread = 12+enter*(9 if dive else 19)
        reach = enter*(155 if dive else -24)
        trail = 16*enter
        elbow = 10
    else:
        lift = .008*wave
        spread += 1.6*wave
    pelvic_tilt = lean if action.startswith(('Flight','Dive')) else lean*.32
    pelvis = pose["Pelvis"]
    sway = .012*wave if stride else 0
    pelvis.location = pelvis.bone.matrix_local.to_quaternion().inverted() @ Vector((sway,-crouch*.18,lift-crouch-.018))
    pelvis.keyframe_insert(data_path="location",frame=frame,group="Pelvis")
    base = Quaternion(forward,radians(roll)) @ pitch(-pelvic_tilt)
    turn("Pelvis",base,frame)
    turn("Spine",pitch((pelvic_tilt-lean)*.62),frame)
    turn("Chest",Quaternion(up,radians(twist)) @ pitch((pelvic_tilt-lean)*.38+1.5*wave),frame)
    turn("Neck",pitch(min(lean*.47,35)),frame)
    turn("Head",Quaternion(up,radians(-twist*.55)),frame)
    for suffix, sign in sides:
        cycle = (t + (.5 if sign < 0 else 0)) % 1
        swing = cos(cycle*2*pi)
        arm = reach
        if stride:
            arm = -(42 if run else 27)*swing - elbow*.38
        elif action.startswith("Flight"):
            arm += (142 if sign>0 else -7)*(enter if "Start" in action else 1)
        turn("Shoulder"+suffix,Quaternion(up,radians(sign*arm*.09)),frame)
        turn("UpperArm"+suffix,pitch(arm) @ Quaternion(forward,radians(sign*(41-spread))),frame)
        turn("Forearm"+suffix,pitch(elbow),frame)
        turn("Hand"+suffix,pitch(-elbow*.12),frame)
        # Two-link sagittal solve. During stance the ankle travels backward at constant speed.
        stance = .37 if run else .6
        offset = height = 0
        if stride:
            step = .59 if run else .49
            if cycle < stance:
                offset = step*(.5-cycle/stance)
            else:
                swing_t = (cycle-stance)/(1-stance)
                offset = step*(-.5*cos(pi*swing_t)) - (.19 if run else .075)*sin(pi*swing_t)
                height = (.31 if run else .14)*sin(pi*swing_t)**2
        if trail:
            height += trail*(.003 if sign>0 else .0017)
            offset += trail*(.0025 if sign>0 else -.004)
        offset += crouch*.18
        vertical = .862+lift-crouch-height
        length = sqrt(.44**2+.045**2)
        bend = degrees(acos(min(1,sqrt(vertical**2+offset**2)/(2*length))))
        angle = degrees(atan2(offset,vertical))
        rest = degrees(atan2(.045,.44))
        thigh = angle + bend - rest
        shin = -2*(bend-rest)
        correction = 0 if action.startswith(("Flight","Dive")) else pelvic_tilt
        turn("Thigh"+suffix,pitch(thigh+correction),frame)
        turn("Shin"+suffix,pitch(shin),frame)
        turn("Foot"+suffix,pitch(-thigh-shin-height*95),frame)
        turn("Toe"+suffix,pitch(height*35),frame)


clips = {"Idle_Loop":72,"Walk_Fwd_Loop":32,"Run_Fwd_Loop":22,"Jump_Start_Once":18,
         "Fall_Loop":30,"Land_Light_Once":15,"Land_Heavy_Once":25,"Flight_Start_Once":21,
         "Flight_Loop":42,"Flight_Turn_Left_Loop":30,"Dive_Loop":24,"Recover_Once":23}
for key,duration in clips.items():
    action = bpy.data.actions.new("Hero_"+key)
    action.use_fake_user = True
    rig.animation_data.action = action
    for i in range(duration+1):
        animate(key,i/duration,i)
rig.animation_data.action = bpy.data.actions["Hero_Idle_Loop"]
scene.frame_start,scene.frame_end = 0,72
scene.frame_set(0)
bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active = rig
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE/"Hero.blend"))
