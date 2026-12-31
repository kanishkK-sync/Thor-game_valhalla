"""One-time pose and skin correction on Operation 01's editable Kestrel.blend."""
from math import sin, cos, pi, acos, atan2
import bpy
from mathutils import Vector, Quaternion

r = bpy.data.objects["Hero"]
mesh = bpy.data.objects["Kestrel"]
assert not r.get("quay_revision")
pose = r.pose.bones
scene = bpy.context.scene
X, Y, Z = (1,0,0), (0,1,0), (0,0,1)
def offset(name, q, replace=False):
    p = pose[name]
    rest = p.bone.matrix_local.to_quaternion()
    rot = rest.inverted() @ q @ rest
    p.rotation_quaternion = rot if replace else rot @ p.rotation_quaternion
    p.keyframe_insert("rotation_quaternion", frame=i, group=name)

# Horizontal speed, playback scale, stance fraction, recovery clearance.
cycles = {"Walk_Fwd_Loop":(1.6,1,.48,.105), "Run_Fwd_Loop":(7,1.25,.19,.34),
          "Sprint_Loop":(11,1.32,.16,.42)}
for label in [*cycles, "Flight_Start_Once","Land_Light_Once","Land_Heavy_Once","Flight_Loop"]:
    action = bpy.data.actions["Hero_"+label]
    r.animation_data.action = action
    frames = int(action.frame_range[1])
    samples = []
    for i in range(frames+1):
        scene.frame_set(i)
        samples.append({b.name:b.matrix_basis.copy() for b in pose})
    for i, sample in enumerate(samples):
        for name, mat in sample.items():
            pose[name].matrix_basis = mat
        phase = i/frames
        a = phase*2*pi
        if label not in cycles:
            # Shoulder elevation precedes the forward reach. Preserve socket offsets.
            lift = .65 if label=="Flight_Loop" else sin(pi*phase)**2
            for s, suffix in [(-1,".L"), (1,".R")]:
                offset("Shoulder"+suffix,Quaternion(Y,-s*.14*lift))
                offset("UpperArm"+suffix,Quaternion(Y,s*.09*lift))
            if label.startswith("Land"):
                offset("Spine",Quaternion(X,-.16*lift))
            continue
        speed, rate, stance, clearance = cycles[label]
        walk = speed<2
        stride = speed*frames/30/rate
        reach = stride*stance/2
        sway = (.023 if walk else .012)*cos(a)
        # Two links of equal length, knee pole facing +Y. Keep ankle horizontal on support.
        drop = .036+.079*sin(a)**2 if walk else .096+.018*cos(2*a)
        tilt = Quaternion(Z,-.102*sin(a)) @ Quaternion(Y,.036*cos(a))
        offset("Pelvis",tilt,True)
        pelvis = pose["Pelvis"]
        pelvis.location = pelvis.bone.matrix_local.to_quaternion().inverted() @ Vector((-sway,0,-drop))
        pelvis.keyframe_insert("location",frame=i,group="Pelvis")
        offset("Spine",Quaternion(Z,.14*sin(a)) @ Quaternion(X,-.04 if walk else -.1),True)
        offset("Chest",Quaternion(Z,.095*sin(a)),True)
        for s, suffix in [(-1,".L"), (1,".R")]:
            t = ((phase+(0 if s<0 else .5)+.5)%1)-.5
            u = ((t-stance/2)%1)/(1-stance)
            y, z, pitch = -t*stride, .09, 0
            if abs(t)>stance/2:
                y = -reach*cos(pi*u)-(.055 if walk else .18)*sin(2*pi*u)
                z += clearance*sin(pi*u)**1.4*(1+.28*cos(pi*u))
                pitch = -(.28 if walk else .92)*sin(pi*u)**2
            hip = tilt @ Vector((s*.105,0,0))
            delta = Vector((s*.105+sway,y,z-.97+drop))-hip
            l = (.44**2+.045**2)**.5
            bend = acos(min(.9999,delta.length/(2*l)))
            knee = atan2(.045,.44)
            rot = Vector((0,0,-1)).rotation_difference(delta.normalized())
            upper = rot @ Quaternion(X,bend-knee)
            lower = rot @ Quaternion(X,knee-bend)
            offset("Thigh"+suffix,tilt.inverted() @ upper,True)
            offset("Shin"+suffix,upper.inverted() @ lower,True)
            offset("Foot"+suffix,lower.inverted() @ Quaternion(X,pitch),True)
            offset("Toe"+suffix,Quaternion(),True)
            swing = -s*sin(a)*(.35 if walk else .85)
            offset("Shoulder"+suffix,Quaternion(Z,s*.18*swing) @ Quaternion(Y,-s*.05),True)
            offset("UpperArm"+suffix,Quaternion(X,swing-.32) @ Quaternion(Y,s*.49),True)
            offset("Forearm"+suffix,Quaternion(X,.38 if walk else 1.19) @ Quaternion(Y,s*.18),True)

# Feather the pressure layer through the hips and hinge the hard deltoid shells
# partly on the clavicle, leaving the rigid chest equipment attached to Chest.
materials = {v:p.material_index for p in mesh.data.polygons for v in p.vertices}
for v in mesh.data.vertices:
    mat = materials[v.index]
    group = mesh.vertex_groups[max(v.groups,key=lambda g:g.weight).group]
    if group.name.startswith("UpperArm") and mat==3:
        blend = max(.04,min(.48,(v.co.z-1.39)*2.9))
    elif group.name.startswith("Thigh") and mat==0 and v.co.z>.84:
        blend = min(.68,(v.co.z-.84)*4.3)
    else:
        continue
    parent = r.data.bones[group.name].parent.name
    group.add([v.index],1-blend,"REPLACE")
    mesh.vertex_groups[parent].add([v.index],blend,"REPLACE")
r.animation_data.action = bpy.data.actions["Hero_Idle_Loop"]
scene.frame_set(0)
r["quay_revision"] = 2
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath, compress=True)
