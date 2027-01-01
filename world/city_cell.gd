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
	if near:
		streets()
	if near:
		frontage()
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

func streets() -> void:
	for side in [-1,1]:
		# Each cell paints only its own half of the carriageway.
		for i in 16:
			part(origin+Vector3(-60+i*8,.009,side*53.78),Vector3(4,.01,.09),PALE)
		for i in 11:
			part(origin+Vector3(side*71.78,.009,-40+i*8),Vector3(.09,.01,4),PALE)
		for j in [-1,1]:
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
		module(kind,p+Vector3(((i+.5)/count-.5)*width,0,0),-facing*PI*.5,Vector3(1,1,width/count/3.6))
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
	shops(depot-Vector3(0,0,flip*16),39,-flip,"Bourse","D O C K    S U P P L Y")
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
			for k in 3:
				part(depot+Vector3(-13+13*k,h+.3,3),Vector3(12,.59,16),METAL)
				for slat in 10:
					part(depot+Vector3(-13+13*k,h+.64,slat*1.5-3.75),Vector3(11,.13,.93),"456378","glass")
		for j in range(-3,4):
			part(origin+Vector3(16*j,.167,0),Vector3(10,.012,.11),BRASS)
		for k in [-1,1]:
			planter(origin+Vector3(k*56,.15,0),seed_id+k)

func timeworks() -> void:
	# The brass clock faces point along the flight corridor.
	block(origin,Vector3(46,19,46),CLAY,BRASS)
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
		block(tower+Vector3(x*6,0,4),Vector3(9,3.6,11),"518486",METAL)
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
