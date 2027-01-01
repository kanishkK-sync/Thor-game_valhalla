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
var buffers := {}
var buffer_bounds := {}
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

# PortKit origins are local to a 3.6 m bay. +X is the exterior normal.
func module(key: String, p: Vector3, yaw: float, scale: Vector3 = Vector3.ONE) -> void:
	if not groups.has(key):
		groups[key] = []
	groups[key].append([Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(scale),p),Color.WHITE])

func base(id: int) -> void:
	var z := id*SPAN
	solid(Vector3(0,-2,z),Vector3(WIDTH,4,SPAN),"ffffff","asphalt")
	for side: int in [-1,1]:
		for row in 4:
			var center := Vector3(side*(26+row*44),0,z)
			solid(center+Vector3.UP*.075,Vector3(36,.15,95),DECK,"quay")
			for block in 2:
				building(id,side,row,block,false)
		# Keep shelter support resident, independent of the streamed mesh.
		var stop := Vector3(side*10.11,.15,z+10.7)
		for member in [[Vector3(0,2.83,0),Vector3(1.91,.202,4.84)],
				[Vector3(side*.75,1.6,0),Vector3(.124,1.81,4.36)],
				[Vector3(side*.282,.31,0),Vector3(.56,.62,3.51)],
				[Vector3(side*.39,1.42,-2.26),Vector3(.81,2.79,.173)],
				[Vector3(side*.39,1.42,2.26),Vector3(.81,2.79,.173)]]:
			solids.append(AABB(stop+member[0]-member[1]*.5,member[1]))
		# Side streets carry a broken median, stop lines and painted pedestrian refuge.
		for j in range(1,4):
			var lane := side*(4+j*44)
			for tick in 13:
				part(Vector3(lane,.009,z+tick*7-42),Vector3(.082,.012,3.5),PALE)
			for end in [-1,1]:
				part(Vector3(lane,.01,z+end*44),Vector3(7.7,.016,.28),PALE)
		for dash in 18:
			part(Vector3(side*(13+dash*9),.008,z+52.7),Vector3(4,.012,.114),PALE)
		for end in [-1,1]:
			part(Vector3(side*3.64,.009,z+end*42),Vector3(6.62,.014,.31),PALE)
			for k in 10:
				part(Vector3(side*9.9,.01,z+end*(48.5+k*1.17)),Vector3(2.29,.013,.46),PALE)
			module("Beacon",Vector3(side*8.74,.15,z+end*46.3),-side*PI*.5)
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
		module("Shelter",Vector3(side*10.11,.15,z+10.7),PI if side>0 else 0.)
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
		for drain in range(6):
			var grate := Vector3(side*7.56,.015,z-42+drain*16)
			part(grate,Vector3(.45,.023,1.18),"222625")
			for rib in 9:
				part(grate+Vector3(0,.015,rib*.123-.49),Vector3(.405,.012,.033),DECK)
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
	for i in 36:
		var a := seed_id+2.4*i
		var r := (1.73-.037*i)*(.84+.12*posmod(seed_id,4))
		var leaf := ["354925","263d22","786528","4d6331","243d25","3a5527"][posmod(seed_id*3+i/12,6)] as String
		var form := posmod(seed_id,3)
		var spread := .71 if form==0 else (1.15 if form==2 else .94)
		var lift := .138 if form==0 else (.072 if form==2 else .105)
		part(p+Vector3(sin(a)*r*spread,3.64+lift*i,r*cos(a)*spread),Vector3(1.56,1.53,1.49),leaf,"crown",a)
		if i<6:
			part(p+Vector3(sin(a)*.62,3.45,r*cos(a)*.32),Vector3(.12,2.08,.12),"533132","matte",sin(a)*.73)

# Base pass owns Jolt boxes and the streamed pass adds grille slats.
# Lift the plant onto terrace penthouses. Clear the rear ridge on foundries.
func plant_position(c: Vector3, side: int, kind: int, marker: bool, i: int) -> Vector3:
	if not marker:
		if kind==1:
			return c+Vector3(1.34,5.38,1.6+3.6*i)
		if kind==0:
			return c+Vector3(side*6.45,.9,-1.7+3.6*i)
	return c+Vector3(side*7,.9,4+3.6*i)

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
	var type := posmod(id+block+side+row,3)
	if not close:
		if not tower and not marker and code%3==1:
			# Sheltered bus bench and solar equipment have resident proxies.
			var station := Vector3(face-side*2.4,.15,z+6)
			module("Canopy",station,PI if side>0 else 0.)
			solids.append(AABB(station+Vector3(-side*.397-.052,.23,-1.55),Vector3(.104,2.475,3.1)))
			solids.append(AABB(station+Vector3(-side*.866-.441,0,-1.32),Vector3(.882,.66,2.64)))
			solids.append(AABB(station+Vector3(-side*.942-.862,2.67,-1.8),Vector3(1.724,.12,3.6)))
		if row>0 and not marker and not tower and type!=1:
			for i in 2:
				var rack := c+Vector3(-side*4,0,8+i*4)
				module("Solar",rack,0.)
				solids.append(AABB(rack+Vector3(-3.2,0,-1.95),Vector3(6.4,1.62,3.9)))
		if not marker and row>0 and code%5 in [0,1]:
			var levels := int(height/3.6)
			for i in range(2,levels,3):
				part(Vector3(x,3.6*i,z),Vector3(width+.81,.41,depth+.79),accent)
			for j in [-1,1]:
				part(c+Vector3(j*(width*.5-.27),-height*.5,-depth*.5),Vector3(.88,height,1.12),METAL)
		var shell := Vector3(width,height,depth)
		solids.append(AABB(Vector3(x,0,z)-Vector3(width,0,depth)*.5,shell))
		# The deck top, collision and impact plane share the same elevation.
		part(Vector3(x,height*.5-.055,z),shell-Vector3.UP*.11,color,"wall")
		part(c-Vector3.UP*.11,Vector3(width+.55,.22,depth+.55),METAL,"roof")
		part(Vector3(x,4,z),Vector3(width+.53,.38,depth+.53),accent)
		# Stepped copper pilasters on the exchange towers. Each return
		# narrows towards the crown and leaves the marked approach open.
		if tower and not beacon:
			# Articulated corner lantern on the seaward end of the roof.
			var corner := c+Vector3(side*(width*.5-1.1),0,depth*.5-2.8)
			var spire_height := 9.+(code%5)*3.6
			solid(corner+Vector3.UP*spire_height*.5,Vector3(2.2,spire_height,4.6),METAL)
			for dz in [-1,1]:
				part(corner+Vector3(0,spire_height*.5,dz*2.16),Vector3(2.46,spire_height,.33),COPPER)
			for k in 4:
				part(corner+Vector3.UP*(spire_height-.65-k*.81),Vector3(2.46,.21,4.83),PALE)
			for s in [-1,1]:
				for tier in 3:
					var rise := height-10.8*tier
					var at := Vector3(x+s*(width*.5-.32),rise*.5,z+(tier-1)*6.2)
					solid(at,Vector3(1.78,rise,4.8),METAL)
					for rib in [-1,1]:
						part(at+Vector3(s*.87,.0,rib*2.14),Vector3(.39,rise,.42),COPPER)
					part(at+Vector3(s*.78,rise*.5-.64,0),Vector3(.42,1.27,4.76),PALE)
		if not tower:
			# Roofline variation. Leave marked air approaches clear.
			if not marker:
				if type==1:
					# A planted terrace, with the perimeter below the parapet sight line.
					for j in range(3):
						var bed := c+Vector3(-6,.36,-2.3+j*6.2)
						solid(bed,Vector3(3.2,.72,5.7),"c5ae84")
						part(bed+Vector3.UP*.37,Vector3(2.94,.06,5.48),"31411c")
						for k in 7:
							part(bed+Vector3(sin(k*2.)*.83,.7,k*.69-2.),Vector3(1.52,1.34,1.59),"365022" if k%3 else "825324","crown",k*.67)
				elif type==0:
					for stack in (1+code%3):
						var rise := 4.2+stack*1.2
						var flue := c+Vector3(-3+stack*3,rise*.5,-6)
						solid(flue,Vector3(1.86,rise,1.86),"843e29","round")
						part(flue+Vector3.UP*rise*.47,Vector3(2.01,.31,2.01),PALE,"round")
						part(flue+Vector3.UP*rise*.51,Vector3(1.76,.14,1.76),METAL,"round")
				match type:
					0:
						for j in [-1,1]:
							solid(c+Vector3(j*(width*.5-.75),1.37,0),Vector3(1.22,2.74,depth*.67),color)
						solid(c+Vector3(0,1.03,depth*.3),Vector3(width*.74,2.06,5.2),METAL)
					1:
						solid(c+Vector3(4.1,2.24,5.2),Vector3(10.8,4.48,13.6),"566872","wall")
						part(c+Vector3(4.1,4.39,5.2),Vector3(11.3,.18,14.1),PALE)
					2:
						for j in range(5):
							solid(c+Vector3(-side*2.8,.24,j*2.4),Vector3(width*.39,.48,1.9),"2c485c","glass")
						for rail in 6:
							part(c+Vector3(-side*2.8+width*.39*(rail/5.-.5),.495,4.8),Vector3(.087,.041,11.51),PALE)
			for k in [-1,1]:
				part(c+Vector3(k*(width*.5-.21),.24,0),Vector3(.26,.47,depth),METAL)
			if type==0:
				part(c-Vector3.UP*.76,Vector3(width+1.17,.24,depth+1.17),PALE)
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
			for step in (3 if beacon else 1+type):
				var h := 10.8 if step<2 else 7.2
				var size := Vector3(width-(step+1)*4,h,depth-(step+1)*6)
				solid(c+Vector3.UP*h*.5,size,color,"wall")
				c.y += h
				part(c-Vector3.UP*size.y*.02, size*Vector3(1.05,.04,1.05),WARM if beacon else accent,"lit" if beacon else "matte")
			if type==0 and not beacon:
				for fin in range(7):
					var tip := float(8+fin*2)
					part(c+Vector3(-8+fin*2.5,tip/2.,0),Vector3(.45,tip,depth*.38),accent)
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
			for i in (3 if marker else 1+code%3):
				var vent := plant_position(c,side,type,marker,i)
				solid(vent,Vector3(3.4,1.8,2.8),"97a6a7")
				part(vent+Vector3.UP*.84,Vector3(2.2,.15,2.2),METAL,"round")
			if (code/3)%3==1:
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
		for i in (3 if marker else 1+code%3):
			var vent := plant_position(c,side,type,marker,i)
			for j in 4:
				part(vent+Vector3(-side*1.72,-.5+.28*j,0),Vector3(.11,.16,2.3),METAL)
		if (code/3)%3==1:
			var tank := c+Vector3(-side*7,4,-10)
			for y in [-2,-1,1,2]:
				part(tank+Vector3.UP*y,Vector3(4.13,.14,4.13),METAL,"round")
	if row>1:
		return
	if row==0:
		# Projecting bronze shop fascias, transoms and striped valances.
		for bay in [-1,1]:
			var p := Vector3(face-side*.83,3.26,z+bay*10.8)
			var cloth: String = ["934432","206064","345065"][type]
			part(p,Vector3(1.72,.14,10.68),cloth)
			for i in 12:
				part(p+Vector3(-side*.83,-.14,(i-5.5)*.88),Vector3(.103,.32,.87),PALE if i%2 else cloth)
			for j in [-1,1]:
				part(p+Vector3(-side*.2,.44,j*4.96),Vector3(.08,1.36,.079),COPPER,"matte",side*.86)
	var yaw := PI if side>0 else 0.
	var bay_width := depth/10.
	var key: String = ["Foundry","Terrace","Louvre"][type]
	if code%4==1:
		key = "Oriole"
	var shop: String = ["Bourse","Roastery","Portico"][type]
	for bay in 10:
		var p := Vector3(face,.0,z+(bay-4.5)*bay_width)
		var opening := shop
		if posmod(bay+code,7) in [0,1]:
			opening = "Atelier" if type==0 else "Lantern"
		if bay in [4,5]:
			opening = "Cinema" if type!=2 else "Market"
		elif bay in [0,9] and type==0:
			opening = "DryDock"
		module(opening,p,yaw,Vector3(1,1,bay_width/3.6))
		if row==0:
			for floor_id in range(1,mini(12,int(height/3.6))):
				if type==1 and (bay%4==0 or floor_id%3==0):
					continue
				if type==0 and bay%5==4:
					continue
				module(key,p+Vector3(0,3.6*floor_id+.41,0),yaw,Vector3(1,.888,bay_width/3.6))
		if type!=1 or bay%4==0:
			part(p+Vector3(-side*.18,height*.5+2.1,bay_width*.5),Vector3(.54,height-4.2,.23),PALE if type==0 else METAL)
	# Cross-street faces share the kit, with deep spandrels on upper levels.
	if row==0:
		for j in range(7):
			module(shop,Vector3(x+(j-3)*width/7,0,z+depth*.5),-PI*.5,Vector3(1,1,width/25.2))
		for k in range(2,int(height/3.6),2 if type==1 else 3):
			part(Vector3(x,3.6*k,z),Vector3(width+.69,.29,depth+.7),METAL if type==2 else PALE)
		var brands := ["NORTH   EXCHANGE","MERCER   &   CO.","ARC   HOTEL","TIDELINE","PORT   COFFEE","ORIEL","ATLAS   BANK","CIVIC   HALL","THE   LOFT"]
		var label: String = brands[posmod(code,9)]
		part(Vector3(face-side*.68,3.86,z),Vector3(.18,.78,10.42),METAL)
		signs.append([Vector3(face-side*.79,3.86,z),-side*PI*.5,label])
