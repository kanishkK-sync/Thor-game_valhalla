extends RefCounted
## Pure, deterministic geometry descriptions. Workers never touch Nodes or Resources.
const WIDTH := 360.0
const SPAN := 108.0
const FIRST := -4
const LAST := 2
const WALLS := ["9f6852","466073","d1b990","31505d","aca498","81443c","547080"]
const METAL := "273943"
const COPPER := "bb6739"
const PALE := "d1c7a8"
const DECK := "626d72"
const WARM := "ffbd6a"
var groups := {}
var solids: Array[AABB] = []
var signs := []

func part(p: Vector3, size: Vector3, color: String, style := "matte", tilt := 0.0) -> void:
	if not groups.has(style):
		groups[style] = []
	var basis := Basis(Vector3.FORWARD,tilt) * Basis.from_scale(size)
	groups[style].append([Transform3D(basis,p),Color(color)])

func solid(p: Vector3, size: Vector3, color: String, style := "matte") -> void:
	part(p,size,color,style)
	solids.append(AABB(p-size*.5,size))

func base(id: int) -> void:
	var z := id*SPAN
	solid(Vector3(0,-2,z),Vector3(WIDTH,4,SPAN),"ffffff","asphalt")
	for side: int in [-1,1]:
		for row in 4:
			var center := Vector3(side*(26+row*44),0,z)
			solid(center+Vector3.UP*.075,Vector3(36,.15,95),DECK,"quay" if id==0 and side==-1 and row==0 else "matte")
			for block in 2:
				building(id,side,row,block,false)
		# Long lines and zebra crossings are a permanent navigation cue.
		for x in [0.16,6.96]:
				part(Vector3(side*x,.006,z),Vector3(.105,.006,92),"e3ab56" if x<1 else PALE)
		for stripe in 8:
			for end: int in [-1,1]:
				part(Vector3(side*(stripe+.5)*.9,.019,z+end*45),Vector3(.52,.024,3.1),PALE)
		for k in 12:
			part(Vector3(side*3.55,.006,z-39+k*7),Vector3(.12,.006,3),PALE)

func detail(id: int) -> void:
	var z := id*SPAN
	for side: int in [-1,1]:
		for row in 4:
			for block in 2:
				building(id,side,row,block,true)
		for i in 5:
			if id==0 and side==-1 and i in [1,2]:
				continue
			var p := Vector3(side*8.5,0,z-41+i*20)
			part(p+Vector3.UP*3.55,Vector3(.135,7,.135),METAL)
			part(p+Vector3.UP*.6,Vector3(.32,1.2,.32),METAL)
			part(p+Vector3(-side*1.1,7,0),Vector3(2.4,.15,.18),METAL)
			part(p+Vector3(-side*2,6.89,0),Vector3(1.25,.11,.39),WARM,"lit")
			for j in 4:
				part(p+Vector3(.15*side,.56,3+j*1.9),Vector3(.17,.9,.17),METAL)
				part(p+Vector3(.15*side,.91,3+j*1.9),Vector3(.18,.085,.18),PALE)
			if i%2==0:
				planter(p+Vector3(side*1.4,.15,2.4),id+i+side)
			else:
				for k in 4:
					part(p+Vector3(side*(.85+k*.17),.61,3),Vector3(.15,.09,3),COPPER)
				for dz in [2,4]:
					part(p+Vector3(side*1.1,.36,dz),Vector3(.59,.5,.23),METAL)
		for i in 47:
			if id==0 and side==-1 and i in range(10,15):
				continue
			part(Vector3(side*8.08,.165,z-46+i*2),Vector3(.29,.045,1.94),PALE)
		for k in 3:
			if id==0 and side==-1 and k<2:
				continue
			var p := Vector3(side*9.3,0,z-31+31*k)
			part(p+Vector3.UP*2.4,Vector3(.1,4.8,.1),METAL)
			part(p+Vector3(0,3.5,.59),Vector3(.085,2.3,1.1),COPPER if id%2 else "2d6c76")

func planter(p: Vector3, seed_id: int) -> void:
	part(p+Vector3.UP*.29,Vector3(1.7,.58,3.4),DECK)
	part(p+Vector3.UP*.6,Vector3(1.54,.08,3.23),"453725")
	part(p+Vector3.UP*2.4,Vector3(.24,4.8,.24),"503730")
	for i in 26:
		var a := seed_id+2.4*i
		var r := 1.85-.052*i
		var leaf := ["91492b","b86a29","d58d33","8f742a"][abs(seed_id+i)%4] as String
		part(p+Vector3(sin(a)*r,3.7+.127*i,r*cos(a)),Vector3(1.94,1.65,1.91),leaf,"crown",a)
		if i<6:
			part(p+Vector3(sin(a)*.62,3.45,r*cos(a)*.32),Vector3(.12,2.08,.12),"533132","matte",sin(a)*.73)

func building(id: int, side: int, row: int, block: int, close: bool) -> void:
	var code := posmod(id*47+side*17+row*13+block*29,113)
	var x := side*(26+row*44)
	var z := id*SPAN + (23 if block else -23)
	var marker := row==0 and block==0 and side==-1
	if marker and id==0:
		return # Original Archive.glb owns both passes at this site.
	var tower := row>0 and (code%4==0 or (id==-2 and row==1 and block==1))
	var beacon := id==-2 and row==1 and block==1
	var height := 3.6*(5+code%8+row*2)
	if marker:
		height = 28.8
	if tower:
		height += 50.4+3.6*(code%13)
	if beacon:
		height = 126
	var width := 26.0 if row==0 else 21.0+code%10
	var depth := 33.0+code%7
	var face := x-side*width*.5
	var c := Vector3(x,height,z)
	var color: String = WALLS[code%WALLS.size()]
	if beacon:
		color = "21455c"
	var accent := COPPER if code%2 else PALE
	if not close:
		var shell := Vector3(width,height,depth)
		solids.append(AABB(Vector3(x,0,z)-Vector3(width,0,depth)*.5,shell))
		# The deck top, collision and impact plane share the same elevation.
		part(Vector3(x,height*.5-.055,z),shell-Vector3.UP*.11,color,"wall")
		part(c-Vector3.UP*.11,Vector3(width+.55,.22,depth+.55),METAL,"roof")
		part(Vector3(x,4,z),Vector3(width+.53,.38,depth+.53),accent)
		if tower:
			# The paired North Bank radio masts frame the approach from the quay.
			if beacon:
				for i in range(-2,3):
					var reach := height+9-absi(i)*3
					for face_z in [-1,1]:
						part(Vector3(x+i*4.1,reach*.5,z+face_z*(depth*.5+.32)),Vector3(.9,reach,1.03),COPPER)
						part(Vector3(x+i*4.1,reach-16,z+face_z*(depth*.5+.86)),Vector3(.24,31,.13),WARM,"lit")
				for level in [39.6,79.2,118.8]:
					part(Vector3(x,level,z),Vector3(width+1,.63,depth+1.4),WARM,"lit")
			elif code%3==0:
				for level in range(1,int(height/10.8)):
					part(Vector3(x,level*10.8,z),Vector3(width+1.2,.9,depth+1.2),METAL)
			else:
				for dx in [-1,1]:
					for dz in [-1,1]:
						part(Vector3(x+dx*width*.48,height*.5,z+dz*depth*.48),Vector3(1.7,height+2,2.4),accent)
			for step in 3:
				var h := 10.8 if step<2 else 7.2
				var size := Vector3(width-(step+1)*4,h,depth-(step+1)*6)
				solid(c+Vector3.UP*h*.5,size,color,"wall")
				c.y += h
				part(c-Vector3.UP*size.y*.02, size*Vector3(1.05,.04,1.05),WARM if beacon else accent,"lit" if beacon else "matte")
			part(c+Vector3.UP*8,Vector3(.46,16,.46),METAL)
			part(c+Vector3.UP*16,Vector3(.5,.74,.5),"ff4325","lit")
		elif marker:
			# Keep the middle clear. The four corner bars identify a landing pad.
			for i in [-1,1]:
				for j in [-1,1]:
					part(c+Vector3(i*5,.009,j*6),Vector3(2.2,.012,.21),WARM,"lit")
					part(c+Vector3(i*6,.009,j*5),Vector3(.21,.012,2.2),WARM,"lit")
		for d in [-1,1]:
			part(Vector3(face,height*.5,z+d*(depth*.5-.6)),Vector3(.65,height+1.2,1.1),accent)
		if not tower:
			solid(c+Vector3(side*7,1.69,-10),Vector3(5.8,3.38,7),DECK)
			part(c+Vector3(side*7,3.265,-10),Vector3(6.1,.23,7.4),METAL)
			for i in 3:
				var vent := c+Vector3(side*7,.9,4+i*3.6)
				solid(vent,Vector3(3.4,1.8,2.8),"97a6a7")
				part(vent+Vector3.UP*.84,Vector3(2.2,.15,2.2),METAL,"round")
			if code%3==1:
				var tank := c+Vector3(-side*7,4,-10)
				solid(tank,Vector3(4,4.5,4),"875845","round")
				for j in [-1,1]:
					part(tank+Vector3(j,-2.9,0),Vector3(.4,2.2,.4),METAL)
		return
	if not tower:
		var entry := c+Vector3(side*7,0,-6.48)
		part(entry+Vector3.UP*1.24,Vector3(1.52,2.48,.07),METAL)
		part(entry+Vector3(0,1.18,.047),Vector3(1.29,2.36,.04),"475765")
		part(entry+Vector3(.46,1.12,.09),Vector3(.23,.05,.1),PALE)
		part(entry+Vector3(0,2.72,.14),Vector3(1.41,.12,.34),WARM,"lit")
		for j in 9:
			part(entry+Vector3(-1.72,1.42+.12*j,.036),Vector3(1.12,.076,.12),METAL)
		for j in 2:
			part(entry+Vector3(1.9+j*.32,1.59,.08),Vector3(.13,3.18,.16),COPPER)
		for j in 5:
			part(c+Vector3(side*9.7,.12,-1.9+j*3.25),Vector3(.27,.24,3.15),METAL)
		for j in [-1,1]:
			part(c+Vector3(j*(width*.5-.16),.065,0),Vector3(.17,.13,depth),DECK)
			part(c+Vector3(0,.065,j*(depth*.5-.16)),Vector3(width,.13,.17),DECK)
		for i in 3:
			var vent := c+Vector3(side*7,.9,4+i*3.6)
			for j in 4:
				part(vent+Vector3(-side*1.72,-.5+.28*j,0),Vector3(.11,.16,2.3),METAL)
		if code%3==1:
			var tank := c+Vector3(-side*7,4,-10)
			for y in [-2,-1,1,2]:
				part(tank+Vector3.UP*y,Vector3(4.13,.14,4.13),METAL,"round")
	if row>1:
		return
	# Vertical fins, cornices and recessed retail bays on the boulevard.
	for bay in 9:
		var p := Vector3(face,0,z+(bay-4)*3.6)
		if code%3==1 or tower:
			part(p+Vector3(0,height*.5+2,0),Vector3(.48,height-4,.24),accent)
		part(p+Vector3(-side*.085,1.92,0),Vector3(.23,3.55,3.45),"213a43","glass")
		part(p+Vector3(-side*.23,1.97,1.72),Vector3(.48,3.8,.28),METAL)
		part(p+Vector3(-side*.26,2.92,0),Vector3(.1,.105,3.38),accent)
		part(p+Vector3(-side*.26,1.45,0),Vector3(.1,2.8,.106),METAL)
		part(p+Vector3(-side*.27,2.65,0),Vector3(.06,.13,3.2),WARM,"lit")
		if bay%3==1:
			part(p+Vector3(-side*1.05,3.27,0),Vector3(2.3,.18,8.6),accent,"matte",side*-.13)
			part(p+Vector3(-side*2.14,3.11,0),Vector3(.13,.28,8.6),METAL)
	if code%3==2:
		for k in range(2,int(height/3.6),2):
			part(Vector3(face,3.6*k,z),Vector3(1.42,.25,depth+.16),PALE)
			part(Vector3(face-side*.68,3.6*k+.58,z),Vector3(.13,.9,depth),"365463","glass")
	if row==0:
		part(Vector3(face-side*.46,4.91,z),Vector3(.45,1.52,11),METAL)
		signs.append([Vector3(face-side*.71,4.91,z),-side*PI*.5,["N O R D","QUAY   09","ARC   HOTEL","TIDELINE","THE   LOFT","ORIEL","ATLAS   BANK"][code%7]])
