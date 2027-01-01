extends "res://world/quay_kit.gd"
## One block between four street centrelines. Both levels use the same massing.
const HALF := Vector2(72,54)
const EXTENT := 612
const WEST := Vector3(-540,60,-108)
const EAST := Vector3(540,108,-108)
const BRASS := "d79850"
const STONE := "e1d8bf"
const AQUA := "21787e"
const IRON := "323b42"
const CLAY := "994a36"
var near := false
var origin := Vector3.ZERO
var west := false
var seed_id := 0
var drums := {}
var packing_us := 0

# Row-major 3x4 transform and RGBA, the Godot 4 MultiMesh 3D color layout.
# This is pure CPU work. Only the main thread creates rendering resources.
func prepare_buffers() -> void:
	var began := Time.get_ticks_usec()
	# All primitive sources fit a centred metre cube, including the cylinder
	# and foliage sphere. Transform all three axes for rotated roof pieces.
	var unit := AABB(Vector3.ONE*-.5,Vector3.ONE)
	for style in groups:
		if style not in ["matte","round","glass","lit","quay","roof","asphalt","wall","crown"]:
			continue # PortKit bays use per-instance bounds for range culling.
		var items: Array = groups[style]
		var raw := PackedFloat32Array()
		raw.resize(items.size()*16)
		var linear: bool = style in ["matte","round","glass"]
		var n := 0
		var bounds := AABB()
		for item in items:
			var tr: Transform3D = item[0]
			var box := tr*unit
			bounds = box if n==0 else bounds.merge(box)
			var m := tr.basis
			var tint: Color = item[1]
			if linear:
				tint = tint.srgb_to_linear()
			raw[n] = m.x.x
			raw[n+1] = m.y.x
			raw[n+2] = m.z.x
			raw[n+3] = tr.origin.x
			raw[n+4] = m.x.y
			raw[n+5] = m.y.y
			raw[n+6] = m.z.y
			raw[n+7] = tr.origin.y
			raw[n+8] = m.x.z
			raw[n+9] = m.y.z
			raw[n+10] = m.z.z
			raw[n+11] = tr.origin.z
			raw[n+12] = tint.r
			raw[n+13] = tint.g
			raw[n+14] = tint.b
			raw[n+15] = tint.a
			n += 16
		buffers[style] = raw
		buffer_bounds[style] = bounds.grow(.45 if style=="crown" else .02)
	packing_us = Time.get_ticks_usec()-began

static func center(key: Vector2i) -> Vector3:
	return Vector3(signi(key.x)*(108+144*absi(key.x)),0,key.y*108)

static func address(p: Vector3) -> Vector2i:
	var col := 0.0 if absf(p.x)<180 else signf(p.x)*(1+floorf((absf(p.x)-180)/144.))
	return Vector2i(int(col),floori((p.z+54)/108.))

func build(key: Vector2i, detailed: bool) -> void:
	near = detailed
	origin = center(key)
	west = key.x<0
	seed_id = posmod(key.x*41+key.y*23,113)
	solid(origin-Vector3.UP*2,Vector3(144,4,108),"ffffff","asphalt")
	solid(origin+Vector3.UP*.075,Vector3(128,.15,95),DECK,"quay")
	streets()
	if near:
		frontage()
		street_furniture()
	if key.y==-1 and absi(key.x)==3:
		if west:
			timeworks()
		else:
			meridian()
	elif west:
		yards()
	else:
		gardens()
	if absi(key.x)==3:
		coast(key.y)
	if key.y==-1 and absi(key.x)==1:
		overpass()
	if near:
		prepare_buffers()

func streets() -> void:
	for side in [-1,1]:
		# Each cell paints only its own half of the carriageway.
		if not near:
			for i in 8:
				part(origin+Vector3(-56+i*16,.012,side*53.78),Vector3(7,.016,.16),PALE)
			for i in 6:
				part(origin+Vector3(side*71.78,.012,-40+i*16),Vector3(.16,.016,7),PALE)
			continue
		for i in 16:
			part(origin+Vector3(-60+i*8,.009,side*53.78),Vector3(4,.01,.09),PALE)
		for i in 11:
			part(origin+Vector3(side*71.78,.009,-40+i*8),Vector3(.09,.01,4),PALE)
		for j in [-1,1]:
			# Raised amber warning strips and stop bars at each crossing.
			part(origin+Vector3(j*59,.169,side*46.86),Vector3(3.3,.029,.62),BRASS)
			part(origin+Vector3(j*56.4,.013,side*50.73),Vector3(.37,.018,5.86),PALE)
			for stripe in 6:
				part(origin+Vector3(j*59,.014,side*(48.3+stripe*.99)),Vector3(3,.016,.43),PALE)
				part(origin+Vector3(j*(64.9+stripe*1.22),.014,side*41),Vector3(.56,.016,2.8),PALE)
			module("Beacon",origin+Vector3(j*63,.15,side*46),PI if j==1 else 0.)
		for x in range(-50,51,25):
			var post := origin+Vector3(x,.15,side*46.6)
			part(post+Vector3.UP*3.4,Vector3(.16,6.8,.16),IRON)
			part(post+Vector3(0,6.78,side*1.1),Vector3(.24,.18,2.4),IRON)
			part(post+Vector3(0,6.65,side*2),Vector3(.45,.11,1.28),WARM,"lit")
			part(post+Vector3(.49,4.4,0),Vector3(.9,2.24,.08),CLAY if west else AQUA)
		for i in 22:
			part(origin+Vector3(-60.9+i*5.8,.157,side*47.32),Vector3(5.74,.03,.31),PALE)
		for i in 16:
			part(origin+Vector3(side*63.83,.157,-44.25+i*5.9),Vector3(.3,.03,5.84),PALE)

func frontage() -> void:
	for side in [-1,1]:
		if not west:
			for x in [-52,-26,0,26,52]:
				var pot := origin+Vector3(x,.15,side*39.8)
				planter(pot,seed_id+x+side)
				solids.append(AABB(pot-Vector3(.85,0,1.7),Vector3(1.7,.58,3.4)))
				solids.append(AABB(pot-Vector3(.12,0,.12),Vector3(.24,4.8,.24)))
				for j in 4:
					part(pot+Vector3(1.22+j*.17,.48,0),Vector3(.14,.12,2.95),COPPER)
				for z in [-1,1]:
					part(pot+Vector3(1.48,.22,z),Vector3(.55,.44,.19),IRON)
			# Louvred podium arcades face the north-south avenue.
			if absf(origin.x)!=540 or origin.z!=-108:
				for j in range(14):
					var at := origin+Vector3(side*(55. if seed_id%3 else 53.),0,(j-6.5)*5.)
					module("Portico",at,PI if side<0 else 0.,Vector3(1,1,5./3.6))
					part(at+Vector3(side*.7,4.18,0),Vector3(2,.34,4.995),STONE)
					part(at+Vector3(side*1.18,2,2.35),Vector3(.25,4,.27),AQUA)
		else:
			# Cast-iron tie rails and striped freight bollards along the works.
			for x in range(-52,55,13):
				var at := origin+Vector3(x,.15,side*45.81)
				for dx in [-1,1]:
					part(at+Vector3(dx,.47,0),Vector3(.19,.94,.19),IRON)
					part(at+Vector3(dx,.76,0),Vector3(.21,.14,.21),BRASS)
				part(at+Vector3(0,.68,0),Vector3(2,.12,.12),IRON)
			for z in range(-33,35,22):
				var at := origin+Vector3(side*57,.15,z)
				part(at+Vector3.UP*.43,Vector3(.69,.86,.71),IRON)
				part(at+Vector3.UP*.88,Vector3(.74,.09,.77),BRASS)

func block(p: Vector3, size: Vector3, tint: String, cap: String = STONE) -> void:
	solid(p+Vector3.UP*size.y*.5,size,tint,"wall")
	if near:
		part(p+Vector3.UP*(size.y-.075),Vector3(size.x+.5,.15,size.z+.5),DECK,"roof")
		part(p+Vector3.UP*(size.y-.42),Vector3(size.x+.88,.42,size.z+.88),cap)
		for j in [-1,1]:
			for k in [-1,1]:
				part(p+Vector3(j*size.x*.5,size.y*.5,k*size.z*.5),Vector3(.68,size.y,.68),cap)

func shops(p: Vector3, width: float, facing: int, kind: String, label: String) -> void:
	if not near:
		return
	var count := maxi(1,roundi(width/4.))
	for i in count:
		var bay := kind
		var rhythm := posmod(i+seed_id,8)
		if west and rhythm in [0,1,2]:
			bay = "DryDock"
		elif not west and rhythm in [1,2,3]:
			bay = "Market"
		if rhythm in [5,6]:
			bay = "Atelier" if west else "Lantern"
		if absi(i*2+1-count)<3:
			bay = "Cinema"
		module(bay,p+Vector3(((i+.5)/count-.5)*width,0,0),-facing*PI*.5,Vector3(1,1,width/count/3.6))
	if not west and width>40.:
		for i in range(-5,6):
			module("Oriole",p+Vector3(i*4.,4.57,0),-facing*PI*.5,Vector3(1,1.63,1.111))
	elif west:
		for j in range(1,int(width/6.)):
			var rib := p+Vector3(j*6.-width*.5,6.85,facing*.18)
			part(rib,Vector3(.44,4.8,.43),IRON)
			part(rib+Vector3(0,2.4,0),Vector3(6.07,.31,.58),BRASS)
	part(p+Vector3(0,4.23,facing*.45),Vector3(width+.4,.79,1.32),IRON if west else AQUA)
	signs.append([p+Vector3(0,4.23,facing*1.15),PI if facing<0 else 0.,label])

func drum(p: Vector3, height: float, diameter: float, color: String) -> void:
	part(p+Vector3.UP*height*.5,Vector3(diameter,height,diameter),color,"round")
	if near:
		drums[solids.size()] = true
		solids.append(AABB(p-Vector3(diameter/2,0,diameter/2),Vector3(diameter,height,diameter)))
		for fraction in [.08,.32,.66,.94]:
			part(p+Vector3.UP*height*fraction,Vector3(diameter+.24,.34,diameter+.24),IRON,"round")
		part(p+Vector3.UP*(height-.17),Vector3(diameter+.38,.33,diameter+.38),PALE,"round")

func shipyard_roof(base: Vector3, flip: int) -> void:
	# The west wing switches between a sawtooth power house, a radio loft
	# and twin water tanks. The landing strip through the centre stays open.
	var at := base+Vector3(11,0,5*flip)
	match seed_id%3:
		0:
			for j in [-1,1]:
				var tower := at+Vector3(j*3.45,0,0)
				var height := 8.5 if j<0 else 12.5
				drum(tower,height,5.7,"834839")
				drum(tower+Vector3.UP*height,.7,6.1,IRON)
				for h in range(2,int(height),3):
					part(tower+Vector3.UP*h,Vector3(5.99,.19,5.99),PALE,"round")
		1:
			block(at,Vector3(10,6.7,11),"603e30",BRASS)
			var foot := at+Vector3.UP*6.7
			for side in [-1,1]:
				var height := 13. if side<0 else 21.
				solid(foot+Vector3(side*2,height*.5,0),Vector3(.44,height,.44),IRON)
				for j in range(3,int(height),3):
					part(foot+Vector3(side*2,j,0),Vector3(3.,.17,.26),BRASS)
				part(foot+Vector3(side*2,height,0),Vector3(.47,.47,.47),"ff6b42","lit")
		_:
			solid(at+Vector3.UP*1.22,Vector3(14,2.44,12),IRON)
			for j in range(-1,2):
				var roof := at+Vector3(j*4,2.44,0)
				solid(roof+Vector3.UP*.83,Vector3(3.84,1.66,11.4),"527783","glass")
				part(roof+Vector3.UP*1.8,Vector3(4.2,.19,11.78),PALE,"matte",.19)

func pavilion(base: Vector3, side: int) -> void:
	# Set the greenhouses back from the east-side descent and rooftop marker.
	var at := base+Vector3(side*9,0,2)
	var top := 5.4+3.6*posmod(seed_id+side,4)
	match posmod(seed_id+side,4):
		0:
			for i in range(3):
				var step := at+Vector3(0,i*4.2,0)
				block(step,Vector3(8-i*1.6,4.2,16-i*3),"265b61",BRASS)
				part(step+Vector3.UP*4.12,Vector3(9-i*1.6,.26,17-i*3),STONE)
		1:
			solid(at+Vector3.UP*(top*.5),Vector3(7,top,14),"376778","glass")
			for i in range(-3,4):
				var rise := top+2.8+.68*i
				solid(at+Vector3(side*3.44,rise*.5,i*2),Vector3(.59,rise,.29),STONE)
			for h in range(1,int(top),3):
				part(at+Vector3.UP*h,Vector3(7.35,.24,14.36),BRASS)
		_:
			solid(at+Vector3.UP*.6,Vector3(7.4,1.2,12.9),IRON)
			if near:
				for j in range(-1,2):
					module("Solar",at+Vector3(0,1.2,j*3.91),0.)
			else:
				part(at+Vector3.UP*2.,Vector3(6.4,.24,11.8),"255475","glass")
			solids.append(AABB(at+Vector3(-3.2,1.2,-5.87),Vector3(6.4,1.62,11.74)))

func yards() -> void:
	# Offset machine halls with loading doors, clerestories and end grain piers.
	var flip := -1 if seed_id%2 else 1
	var hall := origin+Vector3(0,0,flip*22)
	var height := 10.8+3.6*(seed_id%4)
	var clay: String = ["a45842","8e493b","b5704c","825343"][seed_id%4]
	block(hall,Vector3(106,height,29),clay,IRON)
	shops(hall+Vector3(0,0,flip*14.5),103,flip,"Roastery","W O R K S     /     %02d"%seed_id)
	for i in 10:
		var bay := hall+Vector3(-45+i*10,height,0)
		solid(bay+Vector3(1,1.15,0),Vector3(6,2.3,25),"435e66","glass")
		if near:
			# Shallow folded caps across the clerestory banks.
			part(bay+Vector3(0,1.62,0),Vector3(9.3,.24,26),DECK,"matte",-.18)
			for d in [-1,1]:
				part(bay+Vector3(4.8,-height*.5,d*14.64),Vector3(.64,height,.7),PALE)
				for k in 5:
					part(bay+Vector3(4.13,.25+k*.45,d*6.2),Vector3(.19,.12,12),METAL)
	var back := origin-Vector3(0,0,flip*21)
	var depot := back-Vector3(31,0,0)
	var h := 14.4+3.6*(seed_id%5)
	block(depot,Vector3(41,h,32),"a79170",IRON)
	if seed_id%4==0:
		# Turbine house with an eccentric lift shaft and exhaust collars.
		var shaft := depot+Vector3(-13,h,3)
		var lift := 15.+seed_id%16
		block(shaft,Vector3(10,lift,14),"6e4436",IRON)
		for z in [-1,1]:
			drum(shaft+Vector3(0,lift,z*3.4),6.6,4.4,IRON)
			for x in [-1,1]:
				part(shaft+Vector3(x*4.89,lift*.5,z*6.84),Vector3(.74,lift,.83),BRASS)
		for y in range(2,int(lift),4):
			part(shaft+Vector3.UP*y,Vector3(10.7,.47,14.65),PALE)
	shipyard_roof(depot+Vector3.UP*h,flip)
	air_handlers(depot+Vector3(12,h,-11))
	shops(depot-Vector3(0,0,flip*16),39,-flip,"Bourse","D O C K    S U P P L Y")
	if seed_id%4!=0:
		waterworks(depot+Vector3(-11,h,3*flip))
	if seed_id%3==0:
		block(back+Vector3(24,0,0),Vector3(51,18,31),CLAY,BRASS)
		for k in 2:
			drum(back+Vector3(12+k*19,18,0),24+seed_id%23,5,CLAY)
	else:
		for i in 3:
			drum(back+Vector3(6+i*17,0,0),13+seed_id%11+i*3,14,"92775f" if i==1 else "687b80")
		if near:
			for j in range(6):
				part(back+Vector3(1+j*9,2,flip*11),Vector3(8,4,3),COPPER if j%2 else AQUA)
				solids.append(AABB(back+Vector3(-3+j*9,0,flip*11-1.5),Vector3(8,4,3)))
	if near:
		for s in [-1,1]:
			var access := hall+Vector3(53.18*s,0,0)
			for k in range(-2,3):
				part(access+Vector3(0,height*.5,k*6),Vector3(.64,height,.66),IRON)
			if s<0:
				continue
			for k in range(1,3):
				part(depot+Vector3(-13+13*k,h+.3,3),Vector3(12,.59,16),METAL)
				for slat in 10:
					part(depot+Vector3(-13+13*k,h+.64,slat*1.5-3.75),Vector3(11,.13,.93),"456378","glass")
		for j in range(-3,4):
			part(origin+Vector3(16*j,.167,0),Vector3(10,.012,.11),BRASS)
		for k in [-1,1]:
			planter(origin+Vector3(k*56,.15,0),seed_id+k)

func air_handlers(at: Vector3) -> void:
	for k in [-1,1]:
		var vent := at+Vector3(1.54*k,0,0)
		if near:
			module("Condenser",vent,0.)
			solids.append(AABB(vent-Vector3(1.16,0,2.3),Vector3(2.32,1.095,4.6)))
		else:
			part(vent+Vector3.UP*.54,Vector3(2.32,1.08,4.6),DECK)
	for k in [-1,1]:
		part(at+Vector3(0,.12,k*2.41),Vector3(6.2,.24,.26),IRON)

func timeworks() -> void:
	# The brass clock faces point along the flight corridor.
	block(origin,Vector3(46,19,46),CLAY,BRASS)
	for s in [-1,1]:
		# Counterforts on the north and south elevations.
		for j in [-1,1]:
			var buttress := origin+Vector3(j*12.6,19,s*15.)
			solid(buttress+Vector3.UP*16,Vector3(2.4,32,2),IRON)
			for k in range(3):
				part(buttress+Vector3(0,31-k*2,s*.24),Vector3(2.8,.65,2.23),BRASS)
		for level in [21.,35.,51.]:
			part(origin+Vector3(0,level,s*15.26),Vector3(29,.56,.74),BRASS)
		for k in range(-4,5):
			part(origin+Vector3(2.45*k,28,s*15.28),Vector3(.54,13.7,.73),IRON)
	block(origin+Vector3.UP*19,Vector3(30,34,30),"9c583b",PALE)
	block(origin+Vector3.UP*53,Vector3(24,7,24),"447670",BRASS)
	for s in [-1,1]:
		var shed := origin+Vector3(s*40,0,0)
		block(shed,Vector3(28,14.4,62),"87503c",PALE)
		for z in [-1,1]:
			shops(shed+Vector3(0,0,z*31),27,z,"Roastery","C A S T I N G    H A L L")
		drum(origin+Vector3(s*30,0,-36),44,5.6,CLAY)
		for z in [-1,1]:
			solid(origin+Vector3(s*11,56.5,z*11),Vector3(2.3,10,2.3),BRASS)
			part(origin+Vector3(s*11,61.65,z*11),Vector3(2.04,.31,2.04),WARM,"lit")
			if near:
				for j in 5:
					part(shed+Vector3(s*14.18,7.21,z*(3+j*6)),Vector3(.78,14.4,1.06),PALE)
				for k in 6:
					part(shed+Vector3(0,14.68,z*(2.6+k*5)),Vector3(21,.56,3.9),METAL)
					part(shed+Vector3(0,15.01,z*(2.6+k*5)),Vector3(19,.19,3.34),"406679","glass")
		if near:
			for j in range(-5,6):
				var rib := origin+Vector3(s*15.49,28.4,j*2.34)
				part(rib,Vector3(.78,17.5,.36),BRASS if j%2 else IRON)
				part(rib+Vector3(s*.41,0,0),Vector3(.08,15.5,.12),WARM,"lit")
			for j in range(-4,5):
				part(origin+Vector3(s*12.36,56.6,j*2.56),Vector3(.87,6.72,.68),BRASS)
			for level in [19,20,52,53,59]:
				part(origin+Vector3(s*(15.6 if level<55 else 12.29),level,0),Vector3(.96,.55,31 if level<55 else 25),BRASS)
		for j in range(4):
			part(origin+Vector3(s*14.87,35.7,-13+j*8.66),Vector3(1.45,33.8,1.14),PALE)
		var dial := origin+Vector3(s*15.65,43,0)
		for layer in range(3):
			var r := 14.6-layer*.83
			part(dial+Vector3(s*layer*.18,0,0),Vector3(r,.37,r),[IRON,BRASS,"203438"][layer],"round",PI/2)
		for i in 12:
			var a := i*TAU/12.
			var at := dial+Vector3(s*.63,5.3*cos(a),5.3*sin(a))
			bar(at,Vector3(.18,1.28,.34),a,PALE)
		for a in [-.87,1.14]:
			bar(dial+Vector3(s*.75,2.3*cos(a),2.3*sin(a)),Vector3(.21,5.4,.27),a,WARM)
		if near:
			for k in range(-2,3):
				part(origin+Vector3(s*10,.01+60,k*4),Vector3(.25,.02,2.8),BRASS)
	shops(origin+Vector3(0,0,23),45,1,"Bourse","W E S T     /     T I M E W O R K S")

func bar(p: Vector3, size: Vector3, angle: float, color: String) -> void:
	if not groups.has("matte"):
		groups.matte = []
	groups.matte.append([Transform3D(Basis(Vector3.RIGHT,angle)*Basis.from_scale(size),p),Color(color)])

func gardens() -> void:
	var variant := seed_id%3
	for x in [-1,1]:
		var p := origin+Vector3(x*33,0,0)
		var w := 44.0 if variant==0 else 48.0
		block(p,Vector3(w,10.8,73),"37616d")
		for s in [-1,1]:
			shops(p+Vector3(0,0,s*36.5),w-1,s,"Portico" if x==1 else "Bourse",
				["A T R I U M","N O R I    G A R D E N","P A V I L I O N"][posmod(seed_id+x+s,3)])
		var tower := p+Vector3(0,10.8,x*(11 if variant==1 else 5))
		var floors := 6+posmod(seed_id+x*5,13)
		var tint: String = ["255469","34676a","315068","657e86"][posmod(seed_id+x,4)]
		if variant==0:
			# Stacked villas step back from the park on alternate sides.
			for k in 3:
				block(tower,Vector3(38-5*k,10.8,49-8*k),tint)
				tower += Vector3(1.6*x,10.8,-2*x)
		else:
			var h := floors*3.6
			var deep := 32 if variant==1 else 48
			block(tower,Vector3(32,h,deep),tint)
			for i in range(1,floors,2 if variant==1 else 4):
				part(tower+Vector3.UP*i*3.6,Vector3(34,.52,deep+1.8),STONE)
			for s in [-1,1]:
				for i in range(5):
					part(tower+Vector3(7*i-14,h*.5,s*(deep*.5+.42)),Vector3(.59,h,1.2),STONE if variant==2 else AQUA)
			tower.y+=h
		# Small round winter gardens on alternating south corners.
		if variant!=1 and x==1:
			var bay := p+Vector3(14,10.8,-26)
			var lift := 14.4+3.6*(seed_id%6)
			drum(bay,lift,13.6,"345964")
			for level in range(0,int(lift/3.6)+1):
				part(bay+Vector3.UP*level*3.6,Vector3(14.86,.47,14.86),STONE,"round")
			if near:
				for k in 12:
					var a := TAU*k/12.
					part(bay+Vector3(6.82*sin(a),lift*.5,6.82*cos(a)),Vector3(.22,lift,.22),BRASS)
		if x>0 or seed_id%4==1:
			pavilion(tower,x)
		if x<0 and seed_id%4!=1:
			observatory(tower,tint,variant)
		else:
			terrace(tower,x)
			block(tower+Vector3(x*6,0,4),Vector3(9,3.6,11),"518486",METAL)
		if variant==1:
			air_handlers(p+Vector3(0,10.8,-x*27))
		if near:
			for k in [-1,1]:
				for j in 4:
					part(p+Vector3(k*13,11.5,-30+j*20),Vector3(4,2.3,4),"416633","crown")
			for z in [-33,-16,0,16,33]:
				planter(origin+Vector3(x*6,.15,z),seed_id+z)
	if variant==2:
		solid(origin+Vector3(0,23,0),Vector3(39,4,7),AQUA,"glass")
		for level in [21.2,24.8]:
			part(origin+Vector3.UP*level,Vector3(39,.42,7.5),STONE)

func meridian() -> void:
	block(origin,Vector3(99,14.4,69),"316978")
	shops(origin+Vector3(0,0,34.5),95,1,"Portico","M E R I D I A N     /     O R B I T A L")
	for s in [-1,1]:
		var p := origin+Vector3(s*29,14.4,0)
		for level in range(3):
			block(p,Vector3(30-level*5,36,54-level*11),"245066" if s<0 else "336771")
			for k in range(1,5):
				part(p+Vector3.UP*k*7.2,Vector3(31-level*5,.41,55-level*11),STONE)
			p+=Vector3(0,36,0)
		for i in range(5):
			var h := 11.+i*4.1
			solid(p+Vector3(-8+4*i,h*.5,0),Vector3(1.2,h,17),STONE)
			part(p+Vector3(-8+4*i,h,0),Vector3(1.23,.24,17.04),WARM,"lit")
			for edge in [-1,1]:
				part(p+Vector3(-8+4*i,h*.5,edge*8.53),Vector3(1.25,h,.34),BRASS)
				if i==4:
					part(p+Vector3(-8+4*i,h*.5,edge*7.34),Vector3(1.37,h,1.12),AQUA)
		for edge in [-1,1]:
			for level in range(3):
				var at := origin+Vector3(s*29,32.4+36*level,edge*(27.35-level*5.5))
				for j in [-1,1]:
					part(at+Vector3(j*(13.8-2.5*level),0,0),Vector3(.94,36,.91),AQUA)
					part(at+Vector3(j*(13.8-2.5*level),0,edge*.48),Vector3(.28,35.8,.11),BRASS)
				if near:
					for j in range(-2,3):
						part(at+Vector3(0,j*7.2-.56,0),Vector3(29-level*5,.31,1.29),IRON)
		for z in [-1,1]:
			for k in range(5):
				part(p+Vector3(s*(11+k*.56),-53,z*9),Vector3(.61,106,.84),AQUA)
	for level in [40.,108.]:
		solid(origin+Vector3.UP*(level-3),Vector3(55,6,19),"33697e","glass")
		for i in range(2):
			part(origin+Vector3.UP*(level-.32-i*5.3),Vector3(55,.5,19.8),STONE)
		for j in range(-6,7):
			part(origin+Vector3(j*3,level-3,0),Vector3(.23,5.8,19.25),STONE)
	# Circular navigation marks on top of the high-level gallery.
	if near:
		for i in 36:
			var a := TAU*i/36.
			module("matte",EAST+Vector3(6*sin(a),.012,6*cos(a)),a,Vector3(.89,.02,.24))
			groups.matte.back()[1] = Color(PALE)

func coast(row: int) -> void:
	var side := -1 if west else 1
	for i in range(-3,4):
		var edge := origin+Vector3(side*71.85,0,i*14)
		if near:
			part(edge+Vector3.UP*.54,Vector3(.26,1.08,.26),IRON)
			if i!=3:
				part(edge+Vector3(0,.87,7),Vector3(.15,.14,14),PALE)
	if west and row in [-3,0,2]:
		# Quayside loading gantry. Leave the sea wall road clear.
		var base := origin+Vector3(-57,0,4)
		for z in [-4,4]:
			solid(base+Vector3(0,15,z),Vector3(2.4,30,2),COPPER)
			for level in [4,12,20,28]:
				part(base+Vector3(0,level,z),Vector3(2.46,.58,2.1),PALE)
		solid(base+Vector3(-11,31,0),Vector3(42,2,10),COPPER)
		solid(base+Vector3(6,34,0),Vector3(7,4,7),IRON)
		for z in [-4,4]:
			for j in 14:
				part(base+Vector3(-30.5+j*3,33.5,z),Vector3(.37,4.24,.33),BRASS,"matte",PI*.25 if j%2 else -PI*.25)
			part(base+Vector3(-11,35,z),Vector3(42,.5,.53),COPPER)
			part(base+Vector3(-25,22,z),Vector3(.15,16,.15),IRON)
		solid(base+Vector3(-25,14,0),Vector3(4.3,2.4,11),AQUA)

func overpass() -> void:
	# A navigable portal over the east-west boulevard. 18 or 30 m clear.
	var h := 18. if west else 30.
	var p := origin+Vector3(0,0,54)
	var color := COPPER if west else AQUA
	for z in [-10,10]:
		for x in [-4,4]:
			solid(p+Vector3(x,h/2,z),Vector3(1.35,h,1.45),color)
	solid(p+Vector3(0,h+1,0),Vector3(10,2,23),color)
	for z in [-10,10]:
		for y in range(1,int(h),3):
			part(p+Vector3(0,y,z),Vector3(8.7,.23,.46),IRON)
			for x in [-2,2]:
				part(p+Vector3(x,y+1.5,z),Vector3(.41,4.9,.4),color,"matte",signi(x)*.91)
		for x in [-4,4]:
			for y in range(2,7,2):
				part(p+Vector3(x,y,z),Vector3(1.49,.59,1.54),WARM)
	for x in [-4.8,4.8]:
		part(p+Vector3(x,h+.96,0),Vector3(.46,1.57,18.6),IRON)
		for z in [-7,7]:
			part(p+Vector3(x*.92,h-.18,z),Vector3(1.1,.25,2.5),WARM,"lit")
		for k in 8:
			bar(p+Vector3(x,h+2.9,-8.75+2.5*k),Vector3(.33,3.31,.28),.89 if k%2 else -.89,PALE)
		solids.append(AABB(p+Vector3(x-.19,h+2,-11.3),Vector3(.38,2.14,22.6)))
		part(p+Vector3(x,h+4,0),Vector3(.38,.28,22.6),color)
		if near:
			signs.append([p+Vector3(x*1.06,h+1,0),signf(x)*PI*.5,"T I M E W O R K S" if west else "M E R I D I A N"])

# Tie a riveted feed tank into the depot end bay. The open staging,
# catwalk and vessel share the same footprint at both distances.
func waterworks(base: Vector3) -> void:
	var rise := 7.+(seed_id%5)*2.
	for x in [-1,1]:
		for z in [-1,1]:
			solid(base+Vector3(x*3.4,rise*.5,z*3.4),Vector3(.56,rise,.56),IRON)
			if near:
				for j in 2:
					var angle := atan2(6.8,rise*.5)
					part(base+Vector3(0,rise*(.25+.5*j),z*3.4),Vector3(.26,Vector2(6.8,rise*.5).length(),.28),BRASS,"matte",x*angle)
					bar(base+Vector3(x*3.4,rise*(.25+.5*j),0),Vector3(.28,Vector2(6.8,rise*.5).length(),.26),angle*z,IRON)
	base.y += rise
	solid(base+Vector3.UP*.3,Vector3(11,.6,11),IRON)
	drum(base+Vector3.UP*.6,8.,9.6,"984e36" if seed_id%2 else "367675")
	drum(base+Vector3.UP*8.6,.82,7.6,IRON)
	drum(base+Vector3.UP*9.42,.62,4.9,IRON)
	if near:
		for j in 18:
			var a := TAU*j/18.
			part(base+Vector3(4.8*sin(a),4.6,4.8*cos(a)),Vector3(.12,7.8,.12),BRASS)
		for h in [1.6,7.7]:
			part(base+Vector3.UP*h,Vector3(9.86,.44,9.86),PALE,"round")

func observatory(base: Vector3, tint: String, variant: int) -> void:
	var height := 14.4+7.2*(seed_id%6)
	var p := base+Vector3(1,0,-2)
	block(p,Vector3(16,height,21),tint,AQUA)
	for s in [-1,1]:
		for z in [-1,1]:
			var rib := p+Vector3(s*7.6,0,z*9.5)
			solid(rib+Vector3.UP*(height+4.)*.5,Vector3(1.55,height+4.,1.9),STONE)
			part(rib+Vector3.UP*(height+4.04),Vector3(1.59,.12,1.94),WARM,"lit")
		if near:
			for step in range(1,int(height/7.2)):
				part(p+Vector3(0,step*7.2,s*10.6),Vector3(15,.26,.78),BRASS)
	p.y += height
	solid(p+Vector3.UP*1.7,Vector3(12,3.4,15),IRON)
	drum(p+Vector3.UP*3.4,2.4,9.,AQUA)
	if variant!=0:
		drum(p+Vector3.UP*5.8,11.,1.05,STONE)
		part(p+Vector3.UP*16.91,Vector3(.73,.25,.73),"ec5239","lit")

func terrace(base: Vector3, side: int) -> void:
	var at := base+Vector3(-side*9,0,-4)
	solid(at+Vector3.UP*.48,Vector3(4,.96,12),STONE)
	if near:
		for j in range(5):
			part(at+Vector3(.5*sin(j*8.),1.31,-4.8+j*2.4),Vector3(3.37,2.62,3.4),"455f2d","crown")
	for j in [-1,1]:
		solid(at+Vector3(0,2.1,j*5.8),Vector3(.48,4.2,.44),AQUA)
	solid(at+Vector3.UP*4.2,Vector3(5.6,.28,12.5),AQUA)
	for j in 6:
		part(at+Vector3(0,4.4,-5.+j*2.),Vector3(5,.13,1.74),"264e69","glass")

func street_furniture() -> void:
	# Keep the pedestrian bypass between 41.65 and 44.35 m clear.
	for side in [-1,1]:
		var finish := BRASS if west else AQUA
		for j in [-1,1]:
			var p := origin+Vector3(j*32,.15,side*39.27)
			for k in [-1,1]:
				solid(p+Vector3(3.6*k,1.58,0),Vector3(.21,3.16,.28),IRON)
			solid(p+Vector3.UP*3.21,Vector3(8.23,.22,2.9),finish)
			solid(p+Vector3(0,1.48,-side*.82),Vector3(7.31,2.65,.13),"34576b","glass")
			for k in range(-3,4):
				part(p+Vector3(k,1.47,-side*.73),Vector3(.083,2.77,.09),PALE)
				part(p+Vector3(k,3.36,0),Vector3(.87,.1,2.63),IRON)
			solid(p+Vector3(0,.31,.1*side),Vector3(5.23,.62,.62),IRON)
			for k in 4:
				part(p+Vector3(0,.63,side*(k*.16-.14)),Vector3(5.3,.05,.133),COPPER)
			part(p+Vector3(0,2.94,side*1.39),Vector3(8.21,.53,.15),IRON)
			signs.append([p+Vector3(0,2.94,side*1.49),0. if side>0 else PI,"W  /  FOUNDRY" if west else "E  /  GARDENS"])
			for k in range(4):
				var bin_at := origin+Vector3(j*(8+k*2),.15,side*46.)
				solid(bin_at+Vector3.UP*.38,Vector3(.22,.76,.22),finish)
				part(bin_at+Vector3.UP*.72,Vector3(.23,.09,.23),PALE)
