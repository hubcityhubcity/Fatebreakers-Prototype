extends Node3D

# Hips at origin. All local poses face down the course (-Z).
var limbs = []
var torso = Node3D.new()
var scarf = Node3D.new()
var clasp
var tint: Color
const INK = Color("17182f")
const PLATE = Color("353751")

# Independently animated clasp and earned ribbons.
func part(parent, pos, size, color):
	var node := MeshInstance3D.new()
	node.mesh = BoxMesh.new()
	node.position = pos
	node.scale = size
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	node.material_override = material
	parent.add_child(node)
	return node

func pivot(parent, offset):
	var joint = Node3D.new()
	parent.add_child(joint)
	joint.position = offset
	return joint

# Each joint gets one static colored surface. Dimensions are full widths.
var points := PackedVector3Array()
var shades := PackedColorArray()
var indices := PackedInt32Array()
var fabric := StandardMaterial3D.new()

func shape(center: Vector3, size: Vector3, dye: Color, taper := 1., angle := 0., sides := 8):
	var start := points.size()
	var basis := Basis(Vector3.BACK,angle)
	for ring in 2:
		var radius := .5 * (taper if ring == 0 else 1.)
		for i in sides:
			var a := TAU*i/sides
			var offset := Vector3(radius*sin(a),ring-.5,radius*cos(a))
			points.append(center + basis*(offset*size))
			shades.append(dye.darkened(.10*(1.-cos(a*2.))+.12*(1-ring)))
	for i in sides:
		var j := start+i
		var k := start+(i+1)%sides
		indices.append_array([j,j+sides,k,k,j+sides,k+sides])
		if i>0 and i<sides-1:
			indices.append_array([start,j,k,start+sides,k+sides,j+sides])

var expression_mesh: MeshInstance3D
var expression_offsets := {}
var focus := 0.

var cinematic_face := false
var brace_offsets := {}
var release_offsets := {}
var brace_weight := 0.
var release_weight := 0.

# Sample the same clock as break_pose, including backwards replay seeks.
func set_focus(value: float, reveal := 0.):
	var next := clampf(value,0.,1.)
	if cinematic_face and (reveal>0. or brace_weight+release_weight>0.):
		var t := 1.-reveal/2.5
		var brace := smoothstep(.20,.38,t)*(1.-smoothstep(.405,.49,t))
		var opening := smoothstep(.50,.55,t)*(1.-smoothstep(.63,.84,t))
		if brace!=brace_weight:
			brace_weight = brace
			expression_mesh.set_blend_shape_value(1,brace)
		if opening!=release_weight:
			release_weight = opening
			expression_mesh.set_blend_shape_value(2,opening)
		next *= 1.-brace-opening
	if next!=focus:
		focus = next
		expression_mesh.set_blend_shape_value(0,focus)

func finish_joint(parent):
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_COLOR] = shades
	var surface := ArrayMesh.new()
	var instance := MeshInstance3D.new()
	if parent==torso:
		expression_mesh = instance
		surface.add_blend_shape("Resolve")
		surface.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
		var poses := [expression_offsets]
		if cinematic_face:
			surface.add_blend_shape("Brace")
			surface.add_blend_shape("Release")
			poses.append_array([brace_offsets,release_offsets])
		var targets := []
		for offsets in poses:
			var resolved := points.duplicate()
			for i in offsets:
				resolved[i] += offsets[i]
			offsets.clear()
			var target := []
			target.resize(Mesh.ARRAY_MAX)
			target[Mesh.ARRAY_VERTEX] = resolved
			targets.append(target)
		surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,targets)
	else:
		surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	instance.mesh = surface
	instance.material_override = fabric
	parent.add_child(instance)
	points = PackedVector3Array()
	shades = PackedColorArray()
	indices = PackedInt32Array()

# Cosmetic geometry shares the jacket surface, including during awakening.
# Each cross section has a center, horizontal radii and baked shade.
func contour(rows: Array, dye: Color, sides: int):
	var start := points.size()
	for row in rows:
		for i in sides:
			var a := TAU*i/sides
			points.append(row[0]+Vector3(row[1]*sin(a),0,row[2]*cos(a)))
			shades.append(dye.darkened(row[3]+.18*absf(sin(a))))
	for k in rows.size()-1:
		for i in sides:
			var j := start+k*sides+i
			var next := start+k*sides+(i+1)%sides
			indices.append_array([j,j+sides,next,next,j+sides,next+sides])
	var top := start+(rows.size()-1)*sides
	for i in range(1,sides-1):
		indices.append_array([start,start+i,start+i+1,top,top+i+1,top+i])

func curl(p: Vector3, r: float, dye: Color):
	# Break up the outline without randomizing replays or adding geometry.
	var phase := 37.*p.x+53.*p.z+21.*p.y
	var angle := sin(phase)
	var drift := Vector3(angle,0,cos(phase))*r*.29
	var height := r*(.86+.17*cos(phase))
	var first := points.size()
	contour([[p-Vector3.UP*height*.88,r*.48,r*.48,.22],[p,r,r,.08],
		[p+drift+Vector3.UP*height,r*.47,r*.51,0.]],dye,5)
	var turn := Basis(Vector3.UP,angle)
	for i in range(first,first+15):
		points[i] = p+turn*(points[i]-p)
		if i>=first+10:
			shades[i] = shades[i].lightened(.055+.037*angle)

func crown(style: int, w: float, hair: Color):
	var fade := style==2
	var peak := .993 if fade else 1.028
	contour([[Vector3(0,.88,.022),w,.159,.24],[Vector3(0,.927,.007),w+.007,.195,.08],
		[Vector3(0,peak-.016,.006),w*.84,.16,.03],[Vector3(0,peak,0),w*.54,.106,0.]],hair.lightened(.07 if fade else .025),12)
	shape(Vector3(0,.845,.121),Vector3(w*1.72,.164,.166),hair.lightened(.055),.72)
	match style:
		0: # Short coils over tapered temples.
			for i in 13:
				var a := TAU*i/13.
				curl(Vector3(.16*sin(a),1.003+.028*sin(4.*i),.162*cos(a)),.071,hair.lightened(.038*(i%3)))
			for i in 6:
				curl(Vector3(.084*sin(i*1.047),1.06+.017*cos(i*2.),.084*cos(i*1.047)),.076,hair.lightened(.04))
		1: # Rounded afro with a scalloped edge.
			contour([[Vector3(0,.919,.032),.24,.21,.16],[Vector3(0,1.04,.035),.298,.267,.05],
				[Vector3(0,1.161,.035),.208,.188,0.],[Vector3(0,1.213,.035),.094,.082,0.]],hair.lightened(.04),12)
			for i in 15:
				var a := TAU*i/15.
				curl(Vector3(.256*sin(a),1.063+.054*cos(i*4.),.235*cos(a)+.035),.089,hair.lightened(.027*(i%4)))
		2: # Low fade with a short curved part.
			for i in 5:
				shape(Vector3(.103,.971+.011*sin(.65*i),-.121+.029*i),Vector3(.014,.014,.038),Color("996d57"),1.,0.,4)
		3: # Bent locs, longer at the nape.
			for i in 14:
				var a := TAU*i/14.
				var v := Vector3(sin(a),0,cos(a))
				var across := Vector3(v.z,0,-v.x)
				var y := .676+.066*cos(i*3.)+.277*smoothstep(.16,.88,-v.z)
				var tip := v*.241+across*(.043*sin(i*5.))+Vector3(0,y,.012)
				var root := v*.198+Vector3(0,.976,.006)
				var bend := tip.lerp(root,.52)+v*.022-across*(.019*cos(i*3.))
				contour([[tip,.014,.017,.18],[bend,.032,.033,.08],
					[root,.05,.052,0.],[v*.106+Vector3(0,1.052+.018*sin(3.*i),0),.055,.059,.06]],
					hair.lightened(.043*(i%4)),4)
		4: # Raised braided rows follow the scalp into a gathered tail.
			for row in range(-3,4):
				for j in 9:
					var a := .08+j*.35
					var x := row*.052*(1.-.43*maxf(0.,-cos(a)))
					var p := Vector3(x+.006*(1 if j%2 else -1),.944+.098*sin(a)-.003*row*row,-.186*cos(a)*(1.-.034*row*row)+.012)
					shape(p,Vector3(.053,.056,.084),hair.lightened(.037 if j%2 else .079),.78,.25 if j%2 else -.25,4)
			for j in 6:
				curl(Vector3(.014*sin(j*3.),.95-.044*j,.203+.014*j),.064-.004*j,hair.lightened(.046))
		5: # Paired high puffs.
			for side in [-1,1]:
				var p := Vector3(side*.157,1.064,.045)
				curl(p,.135,hair.lightened(.04))
				for j in 8:
					curl(p+Vector3(.096*sin(j*.785),.059*cos(j*3.+side*.62),.09*cos(j*.785)),.071,hair.lightened(.038*(j%3)))

		6: # Straight jaw-length bob, open at the eyes.
			for i in range(-5,6):
				var a := i*.42
				var v := Vector3(sin(a),0,cos(a))
				contour([[v*.194+Vector3(0,.655+.009*absi(i)+.012*cos(i*3.),0),.043,.034,.1],
					[v*.194+Vector3(0,.9,0),.068,.06,.08],
					[v*.115+Vector3(0,1.023,0),.069,.082,0.]],hair.lightened(.023*((i+6)%4)),6)
		7: # Side sweep with tapered layers.
			for i in 8:
				var z := -.17+i*.044
				contour([[Vector3(.202,.853+.012*i+.021*sin(i*2.),z),.019,.025,.1],
					[Vector3(.122,1.005,z),.097,.046,.04],
					[Vector3(-.055,1.041+.055*sin(i*.48),z+.018),.09,.041,0.]],hair.lightened(.027*(i%4)),6)
		8: # Loose waves framing the cheekbones.
			for i in range(-4,5):
				var a := i*.53
				var v := Vector3(sin(a),0,cos(a))
				var bend := Vector3(v.z,0,-v.x)*.034
				contour([[v*.232+Vector3(0,.691+.016*cos(i),0),.035,.032,.09],
					[v*.205+bend+Vector3(0,.773,0),.074,.068,.06],
					[v*.209-bend+Vector3(0,.893,0),.079,.076,.04],
					[v*.135+Vector3(0,1.026,0),.081,.074,0.]],hair.lightened(.025*((i+4)%4)),7)
		9: # Curly fringe with a high crown.
			for i in 12:
				var a := TAU*i/12.
				var p := Vector3(.174*sin(a),.984+.021*sin(5.*i),.167*cos(a))
				curl(p,.083,hair.lightened(.031*(i%4)))
				curl(p*.76+Vector3(.012,.337,.014),.079,hair.lightened(.033*(i%3)))
			curl(Vector3(0,1.09,0),.109,hair.lightened(.045))
		10: # High tied ponytail swept behind the collar.
			shape(Vector3(0,1.015,.158),Vector3(.149,.134,.14),PLATE)
			for i in range(-2,3):
				contour([[Vector3(i*.037+.045,.69+.021*i+.02*cos(3.*i),.411+.024*sin(i)),.019,.023,.1],
					[Vector3(i*.049,.928,.303),.046,.054,.05],
					[Vector3(i*.032,1.056,.24),.05,.084,0.],
					[Vector3(i*.016,1.077,.172),.034,.057,0.]],hair.lightened(.028*(i+2)),6)
		11: # Twists gathered into a top knot.
			for i in 10:
				var a := TAU*i/10.
				var v := Vector3(sin(a),0,cos(a))
				contour([[v*.186+Vector3(0,.941,0),.034,.033,.12],
					[v*.133+Vector3(0,1.014,.008),.053,.047,.05],
					[Vector3(0,1.087,.04),.037,.032,0.]],hair.lightened(.036*(i%3)),5)
				curl(v*.078+Vector3(0,1.141,.047),.069,hair.lightened(.032*(i%4)))
			curl(Vector3(0,1.155,.047),.089,hair.lightened(.028))

static func hair_index(value: int) -> int:
	return (value/6)%6+6*((value/11664)%2)

# Low six entries retain the original palette and profile codes.
const TONES = ["995438","62382c","b57148","784230","cf895d","522f29",
	"321f21","44282a","885745","aa6348","bf8267","c69a75",
	"d8a57e","dfa896","e6b68f","efc3ac","f2d2bb","f7dfd4"]

const BASE_LOOKS = 69984
const DIGITS = [1,3,9,27,81]
const TEXTURE_STEP = BASE_LOOKS*243
const TEXTURES = ["Original","Straight","Wavy","Curly","Coily"]
const LOOK_COUNT = TEXTURE_STEP*5

static func adjustment(details: int, index: int) -> float:
	return [0.,1.,-1.][(details/DIGITS[index])%3]

static func tone_index(value: int) -> int:
	return (value/36)%6+6*((value/23328)%3)

static func with_tone(value: int, tone: int) -> int:
	return (value/BASE_LOOKS)*BASE_LOOKS+value%23328-36*((value/36)%6)+36*(tone%6)+23328*(tone/6)

# Bake the strand pattern at creation. Keep the original hairline and tied sections.
func texture_hair(first: int, kind: int, cut: int, w: float, hair: Color):
	if kind==0: return
	var span: float = [0.,.0,.016,.013,.008][kind]
	var freq: float = [0.,0.,32.,59.,99.][kind]
	var volume: float = [0.,.89,1.,1.07,1.13][kind]
	for i in range(first,points.size()):
		var p := points[i]
		var weight := smoothstep(.89,1.035,p.y)
		var phase := (p.y-.9)*freq+4.*p.z
		p.y = .89+(p.y-.89)*lerpf(1.,volume,weight)
		p.x += span*weight*sin(phase)
		p.z += span*weight*cos(phase)
		var ridge := .5+.5*cos(121.*p.x+phase*.55)
		shades[i] = shades[i].lightened(.09*ridge*weight)
		points[i] = p
	# Frontal strands follow the scalp. Shorter at the fade and braided roots.
	var length := .075 if cut in [2,4,11] else .132
	for i in range(-5,6):
		var a := i*.244
		var root := Vector3(w*sin(a),.921+.009*cos(3.*i),-.185*cos(a))
		var rows := []
		for j in 7:
			var t := j/6.
			var phase := t*freq*length+i*.75
			var r := .025*(.58+.42*sin(t*PI))
			var center := root+Vector3(0,length*t,.0)
			center.x *= 1.-.42*t*t
			center.z *= 1.-.44*t*t
			center += Vector3(sin(phase),0,cos(phase))*span
			rows.append([center,r,r,.15*(1.-t)])
		contour(rows,hair.lightened(.035+.022*((i+5)%3)),4)

func portrait(style: int, skin: Color, haircut: int, details: int):
	var hair := Color("211927")
	var w: float = [.187,.195,.175,.19,.18,.20][style]
	var jaw: float = [.77,.69,.87,.74,.63,.81][style]
	var nose: float = [.089,.096,.075,.091,.082,.104][style]
	var gap: float = [.078,.083,.071,.075,.08,.085][style]
	var lips: float = [.115,.122,.106,.128,.108,.119][style]
	jaw += .094*adjustment(details,0)
	var cheek := w+.015*adjustment(details,1)
	nose *= 1.+.18*adjustment(details,2)
	var fullness := 1.+.24*adjustment(details,3)
	gap += .008*adjustment(details,4)
	shape(Vector3(0,.66,0),Vector3(.20,.19,.2),skin)
	# Sculpt the chin, jaw, cheek and temples instead of a single angular face shell.
	# Retain the scalp and facial feature controls so existing hair and profiles fit.
	contour([[Vector3(0,.658,-.048),w*.45,.102,.23],
		[Vector3(0,.72,-.032),w*jaw*(.94 if female else 1.),.145,.09],
		[Vector3(0,.759,-.024),lerpf(w*jaw,cheek,.58),.166,.035],
		[Vector3(0,.804,-.016),cheek,.176,0.],
		[Vector3(0,.853,-.006),lerpf(cheek,w,.56),.182,.02],
		[Vector3(0,.92,0),w*.98,.19,.02],
		[Vector3(0,.97,0),w*.76,.15,.06]],skin,12)
	# A connected tapered bridge and tip, with subtle shaded alae. No skin-tone-dependent shape.
	contour([[Vector3(0,.756,-.18),nose*.36,.027,.13],
		[Vector3(0,.774,-.201),nose*.48,.038,.035],
		[Vector3(0,.796,-.194),nose*.30,.034,.015],
		[Vector3(0,.836,-.174),nose*.23,.024,.06]],skin.lightened(.06),8)
	for side in [-1,1]:
		shape(Vector3(side*nose*.25,.758,-.216),Vector3(nose*.25,.009,.012),skin.darkened(.36),.75,side*.12,4)
	var lip_tint := skin.lerp(Color("401e31"),.51)
	var mouth := points.size()
	shape(Vector3(0,.728,-.181),Vector3(lips,.017*fullness,.022),lip_tint,.87,0.,8)
	var lower := points.size()
	shape(Vector3(0,.717,-.18),Vector3(lips*.82,.014*fullness,.021),skin.lerp(Color("dc877b"),.34),.79,0.,8)
	for i in range(mouth,points.size()):
		var edge := pow(absf(points[i].x)*2./lips,2.)
		points[i].y += .004*edge
		expression_offsets[i] = Vector3(0,(-.008 if i>=lower else .002)-.009*edge,-.002)
		if cinematic_face:
			brace_offsets[i] = Vector3(0,(.002 if i>=lower else -.002)-.006*edge,0)
			release_offsets[i] = Vector3(-.12*points[i].x,(-.015 if i>=lower else .005)-.006*edge,-.004)
	for side in [-1,1]:
		# Rounded ear and contrasting inner fold.
		contour([[Vector3(side*cheek*.966,.765,.003),.017,.024,.18],
			[Vector3(side*cheek*1.01,.805,.003),.030,.035,.05],
			[Vector3(side*cheek*.977,.853,.004),.020,.024,.09]],skin,6)
		shape(Vector3(side*cheek*1.075,.815,-.018),Vector3(.016,.039,.017),skin.darkened(.18),.68,side*.12,4)
		# Tapered eye silhouette and thin dark lash line. Iris inset rather than protruding.
		var eye := points.size()
		var eye_center := Vector3(side*gap,.838,-.174)
		shape(eye_center,Vector3(.102,.040,.043),hair.lerp(skin,.19),.77,side*.09,6)
		shape(eye_center+Vector3(0,0,-.017),Vector3(.084,.028,.021),Color("fff0da"),.72,side*.09,8)
		var iris := points.size()
		shape(Vector3(side*gap,.84,-.202),Vector3(.033,.032,.014),hair,1.,0.,6)
		shape(Vector3(side*gap-.006,.846,-.211),Vector3(.009,.008,.003),Color.WHITE,1.,0.,4)
		for i in range(eye,points.size()):
			var delta := points[i]-eye_center
			expression_offsets[i] = Vector3(0,-.24*delta.y+.105*side*delta.x,0)
			if cinematic_face:
				# Keep each catchlight attached to its iris through the squint.
				brace_offsets[i] = Vector3(0,-.76*delta.y+.08*side*delta.x-.003,0)
				release_offsets[i] = Vector3(.006 if i>=iris else 0.,.12*delta.y+(.004 if i>=iris else 0.),0)
		var brow := points.size()
		shape(Vector3(side*gap,.883,-.176),Vector3(.109,.016 if female else .020,.034),hair,.72,side*(.035+.036*(style%3)),6)
		for i in range(brow,points.size()):
			expression_offsets[i] = Vector3(0,-.013+.20*(points[i].x*side-gap),-.003)
			if cinematic_face:
				brace_offsets[i] = Vector3(0,-.016+.19*(points[i].x*side-gap),-.003)
				release_offsets[i] = Vector3(0,.006+.12*(points[i].x*side-gap),-.002)
	var first := points.size()
	crown(haircut,w,hair)
	texture_hair(first,details/243,haircut,w,hair)

var run_style := 0
var physique := 0
var female := false
var stature := 0
var rise := 0.

# Follow the octagonal shell instead of bridging the ribs with a flat bar.
func harness(side: int):
	var start := points.size()
	for row in [[.065,.222,.164,0.],[.099,.218,.155,0.],[.2,.207,.148,0.],
			[.29,.233,.168,0.],[.34,.248,.177,0.],[.46,.268,.180,.008],[.55,.28,.168,0.]]:
		for edge in [-1,0,1]:
			var x: float = (row[0]-.327)*.64+.04*edge
			var u: float = absf(x)/row[1]
			var depth: float = row[2]*minf(1.-.414*u,2.414*(1.-u))
			points.append(Vector3(x,row[0],row[3]+side*(depth+.023)))
			shades.append(INK if edge==0 else PLATE)
		var k := points.size()-3
		if k>start:
			for j in [k,k+1]:
				indices.append_array([j-3,j-2,j,j,j-2,j+1])

func build(color, style := 0, appearance := -1):
	cinematic_face = style==0
	tint = Color(color)
	build_water(style)
	var face := style if appearance<0 else appearance%6
	var haircut := style if appearance<0 else hair_index(appearance)
	var tone := style if appearance<0 else tone_index(appearance)
	run_style = (maxi(appearance,0)/216)%3
	physique = (maxi(appearance,0)/648)%3
	female = appearance%11664>=5832
	stature = (maxi(appearance,0)/1944)%3
	rise = [0.,-.065,.065][stature]
	var build_delta: float = [0.,-1.,1.][physique]
	var skin := Color(TONES[tone])
	var canvas := Color("efe3c8")
	fabric.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fabric.vertex_color_use_as_albedo = true
	fabric.vertex_color_is_srgb = true
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	add_child(torso)
	portrait(face,skin,haircut,maxi(appearance,0)/BASE_LOOKS)
	var coat_start := points.size()
	# Fitted urban-fantasy jacket: pelvis, tapered waist, ribcage and rounded shoulders.
	# Keep the .55 shoulder width and baseline rig dimensions unchanged.
	contour([[Vector3(0,-.105,0),.186,.133,.18],[Vector3.ZERO,.215,.155,.06],
		[Vector3(0,.105,0),.209,.147,.12]],INK,8)
	contour([[Vector3(0,.023,0),.196,.126,.24],
		[Vector3(0,.085,0),.218,.151,.13],
		[Vector3(0,.20,0),.207,.148,.07],
		[Vector3(0,.34,0),.248,.177,.02],
		[Vector3(0,.46,.008),.268,.180,0.],
		[Vector3(0,.55,0),.280,.168,.07],
		[Vector3(0,.58,.009),.185,.139,.12]],tint,8)
	contour([[Vector3(0,.035,0),.201,.143,.23],
		[Vector3(0,.065,0),.222,.164,.08],
		[Vector3(0,.099,0),.218,.155,.22]],tint.darkened(.34),8)
	# Narrow raised zipper follows the jacket's front profile; no extra surface.
	for seam in [[.143,.22,-.159],[.374,.24,-.175]]:
		shape(Vector3(0,seam[0],seam[2]),Vector3(.019,seam[1],.018),canvas,.92,0.,6)
	# Cross-body webbing and a folded hood over the back of the jacket.
	for side in [-1,1]:
		harness(side)
		shape(Vector3(side*.09,.49,-.185),Vector3(.014,.18,.018),canvas,1.,side*.1)
	shape(Vector3(-.118,.211,.167),Vector3(.23,.154,.12),PLATE,.85,-.14)
	shape(Vector3(-.118,.242,.227),Vector3(.191,.051,.018),canvas,1.,-.14)
	shape(Vector3(0,.52,.154),Vector3(.47,.205,.255),tint.darkened(.3),.44)
	shape(Vector3(0,.59,.052),Vector3(.50,.113,.414),tint.lightened(.17),.94)
	# Shape the clothing around the same skeleton. Keep head and joint anchors intact.
	if physique or female:
		for i in range(coat_start,points.size()):
			var v := points[i]
			var chest := smoothstep(.05,.5,v.y)
			if female:
				# Tailor the hem, waist and shoulder line around unchanged anchors.
				v.x *= 1.09-.23*smoothstep(.0,.17,v.y)+.08*smoothstep(.18,.48,v.y)
			v.x *= 1.+build_delta*(.13-.04*chest)
			v.z *= 1.+build_delta*.14
			points[i] = v
	# Lengthen the jacket between belt and collar, translating the head intact.
	if stature:
		for i in points.size():
			var v := points[i]
			v.y += rise*(1. if i<coat_start else clampf(v.y/.51,0.,1.))
			points[i] = v
	finish_joint(torso)
	clasp = part(torso,Vector3(.013,.341,-.207),Vector3(.079,.079,.022),canvas)
	clasp.position.y += rise*.341/.51
	clasp.position.z *= 1.+build_delta*.14
	clasp.rotation.z = PI/4
	# A folded collar follows the jacket. Only earned trial pennants hang free.
	torso.add_child(scarf)
	scarf.position = Vector3(0,.58+rise,.23)
	scarf.scale = Vector3(1.+build_delta*.08,1.,1.+build_delta*.14)
	scarf.position.z *= scarf.scale.z
	contour([[Vector3(0,-.12,.03),.097,.034,.26],
		[Vector3(0,-.064,.022),.172,.052,.11],
		[Vector3(0,0,-.016),.21,.061,.03],
		[Vector3(0,.028,-.034),.182,.042,.16]],tint.lightened(.17),8)
	finish_joint(scarf)
	for side in [-1,1]:
		var hip = pivot(self,Vector3(side*.12,0,0))
		var knee = pivot(hip,Vector3(0,-.43,0))
		var shoulder = pivot(torso,Vector3(side*.325,.51+rise,0))
		var elbow = pivot(shoulder,Vector3(0,-.325,0))
		# Tapered cargo trousers with an anatomically rounded thigh and knee overlap.
		contour([[Vector3(0,-.445,0),.081,.091,.19],
			[Vector3(0,-.34,0),.092,.105,.11],
			[Vector3(0,-.195,0),.1145,.125,.03],
			[Vector3(0,-.055,0),.110,.117,.01],
			[Vector3(0,.025,0),.098,.101,.10]],PLATE,10)
		shape(Vector3(side*.097,-.236,0),Vector3(.074,.166,.178),INK,1.,0.,6)
		shape(Vector3(side*.109,-.18,0),Vector3(.068,.035,.17),PLATE,1.,0.,6)
		finish_joint(hip)
		contour([[Vector3(0,-.43,0),.060,.065,.20],
			[Vector3(0,-.31,0),.071,.076,.14],
			[Vector3(0,-.18,0),.0875,.093,.04],
			[Vector3(0,-.07,0),.083,.089,.03],
			[Vector3(0,.03,0),.076,.083,.12]],INK,10)
		shape(Vector3(0,-.347,0),Vector3(.17,.13,.18),tint,1.,0.,6)
		finish_joint(knee)
		var ankle = pivot(knee,Vector3(0,-.43,0))
		# Low toe box, rising instep, padded high-top collar and contrasting sole.
		contour([[Vector3(0,-.032,-.06),.099,.174,.16],
			[Vector3(0,.018,-.06),.096,.17,.04],
			[Vector3(0,.067,-.012),.085,.114,.0],
			[Vector3(0,.121,.012),.083,.087,.14]],PLATE,8)
		shape(Vector3(0,.102,.011),Vector3(.183,.036,.19),tint.lightened(.16),.96,0.,6)
		for lace in 2:
			shape(Vector3(0,.047+.017*lace,-.162+.037*lace),Vector3(.11,.012,.026),canvas,1.,side*.06,4)
		shape(Vector3(0,-.049,-.06),Vector3(.201,.042,.354),canvas)
		finish_joint(ankle)
		contour([[Vector3(0,-.287,0),.087,.09,.18],
			[Vector3(0,-.205,0),.095,.101,.08],
			[Vector3(0,-.105,0),.104,.112,.02],
			[Vector3(0,.016,0),.098,.109,.07],
			[Vector3(0,.068,0),.071,.078,.04]],tint,10)
		shape(Vector3(0,-.254,0),Vector3(.201,.052,.216),canvas)
		shape(Vector3(0,-.308,0),Vector3(.177,.072,.181),skin,1.,0.,6)
		finish_joint(shoulder)
		contour([[Vector3(0,-.312,0),.052,.059,.19],
			[Vector3(0,-.236,0),.062,.064,.10],
			[Vector3(0,-.119,0),.0775,.080,.03],
			[Vector3(0,-.018,0),.073,.074,.06],
			[Vector3(0,.024,0),.064,.066,.14]],skin,10)
		shape(Vector3(0,-.245,0),Vector3(.143,.103,.145),INK,1.,0.,6)
		shape(Vector3(0,-.297,0),Vector3(.148,.024,.15),tint,1.,0.,6)
		# Curled knuckles and an opposed thumb mirror across the body.
		contour([[Vector3(0,-.422,-.009),.041,.035,.23],
			[Vector3(0,-.387,-.008),.060,.076,.09],
			[Vector3(0,-.339,0),.064,.071,.02],
			[Vector3(0,-.292,0),.052,.056,.13]],skin,6)
		shape(Vector3(-side*.051,-.355,-.038),Vector3(.062,.081,.065),skin,.76,-side*.32,5)
		finish_joint(elbow)
		if physique or female:
			for joint in [hip,knee,shoulder,elbow]:
				var mesh = joint.get_child(0 if joint==knee else joint.get_child_count()-1)
				mesh.scale = Vector3(1.+build_delta*(.05 if joint==hip else .14),1.,1.+build_delta*.15)
				if female:
					var fit := 1.05 if joint==hip else .96 if joint==knee else .92
					mesh.scale *= Vector3(fit,1.,fit)
		limbs.append([hip,knee,shoulder,elbow,ankle])

# Fixed pool per lane. Water space stays level when the swimmer rolls.
var foam := MultiMeshInstance3D.new()
var lane_phase := 0.
var foam_centers := PackedVector3Array()

func trial_ribbon(index: int, dye: Color) -> MeshInstance3D:
	# Stitched top, curved fold, split hem. One surface per earned color.
	var cloth := MeshInstance3D.new()
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	var faces := PackedInt32Array()
	for row in 6:
		var t := row/5.
		for col in 3:
			var edge := col-1
			var notch := .044 if row==5 and edge==0 else 0.
			vertices.append(Vector3(edge*(.033+.006*t),-.24*t+notch,.065*sin(2.4*t)+.012*edge*edge*t))
			colors.append(dye.lightened(.48) if row==1 else dye.darkened(.14*edge*edge+.09*t))
			if col and row:
				var k := row*3+col
				faces.append_array([k-4,k-3,k,k-4,k,k-1])
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_COLOR] = colors
	data[Mesh.ARRAY_INDEX] = faces
	var mesh := ArrayMesh.new()
	var curled := vertices.duplicate()
	for i in curled.size():
		var fraction := float(i/3)/5.
		curled[i].x += .024*fraction*fraction
		curled[i].z += .054*fraction*sin(5.*fraction)
	var target := []
	target.resize(Mesh.ARRAY_MAX)
	target[Mesh.ARRAY_VERTEX] = curled
	mesh.add_blend_shape("Ripple")
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data,[target])
	cloth.mesh = mesh
	cloth.material_override = fabric
	cloth.position = Vector3((index-1.5)*.083,-.05,.056 if index in [1,2] else .032)
	scarf.add_child(cloth)
	return cloth

func stream_ribbons(d: float, wind: float):
	for i in range(1,scarf.get_child_count()):
		var tab := scarf.get_child(i)
		var flutter := sin(d*2.1+i*.86)
		tab.set_blend_shape_value(0,wind*(.5+.5*flutter))
		tab.rotation = Vector3(-.13-wind*(.57+.19*flutter),.08*flutter,(i-2.5)*.095+.045*wind*flutter)

func build_water(style: int):
	lane_phase = style*.48
	var drop := SphereMesh.new()
	drop.radial_segments = 6
	drop.rings = 2
	drop.height = 1.
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	drop.material = paint
	var pool := MultiMesh.new()
	pool.transform_format = MultiMesh.TRANSFORM_3D
	pool.use_colors = true
	pool.mesh = drop
	pool.instance_count = 20
	for i in [7,8,9,17,18,19]: pool.set_instance_color(i,Color("efffff"))
	foam_centers.resize(pool.instance_count)
	foam.multimesh = pool
	add_child(foam)
	foam.top_level = true
	foam.hide()

func water_pose(d: float, surface: Vector3):
	foam.visible = d>201. and d<299.
	if not foam.visible: return
	foam.position = surface
	var strength := smoothstep(201.,204.,d)*(1.-smoothstep(296.,299.,d))
	for i in 2:
		var side := i*2-1
		var hand: Vector3 = limbs[i][3].to_global(Vector3(0,-.35,0))-surface
		var contact := 1.-smoothstep(.03,.23,absf(hand.y))
		var yaw := Basis(Vector3.UP,side*.19)
		var pool := foam.multimesh
		# Emit seven wake samples and three hand droplets per side. Droplets
		# never use the wake envelope, color gradient or traveling pulse.
		for j in 7:
			var slot := i*10+j
			var t := fposmod(d/3.9+j/7.+lane_phase+i*.07,1.)
			var wave := .5+.5*cos((d-202.-3.9*t)*TAU/6.+lane_phase+i*PI)
			var pulse := wave*wave
			var pos := Vector3(side*(.27+t*.56+.14*pulse+.035*sin(17.*t)),.037,-.21+3.9*t)
			var size := Vector3(.13+.09*pulse,.054+.052*pulse,.56+.19*pulse)*sin(PI*t)*strength
			if size.y<.002:
				pos.y = -.2
				size = Vector3.ONE*.001
			foam_centers[slot] = pos
			pool.set_instance_transform(slot,Transform3D(yaw*Basis.from_scale(size),pos))
			pool.set_instance_color(slot,Color("c5ffff").lerp(Color("2683a7"),t))
		var spray := Vector3(.11,.135,.21)*contact*strength
		var hidden := spray.y<.002
		var basis := yaw*Basis.from_scale(Vector3.ONE*.001 if hidden else spray)
		for j in 3:
			var slot := i*10+7+j
			var y := .045+contact*.18 if j==1 else .045
			var pos := Vector3(hand.x+side*j*.09,-.2 if hidden else y,hand.z+j*.16)
			foam_centers[slot] = pos
			pool.set_instance_transform(slot,Transform3D(basis,pos))

# Track-local coordinates: travel along -Z, height along the slope normal.
const RUNG := .88
# Distance remains a race coordinate. Faster climbing advances the same
# sequence of fixed hand and foot placements at a higher cadence.
const WALL_RISE := 52.5
const WALL_DEPTH := 6.
const SLOPE := WALL_RISE/WALL_DEPTH
const WALL_RATE := sqrt(WALL_RISE*WALL_RISE+WALL_DEPTH*WALL_DEPTH)/100.
const TOP := .20
const HIP_HEIGHT := .68
const LEAN := -1.45
const PLANT := .36

# Opposite palm and sole anchor on adjacent rungs. The hold stays fixed
# through the support phase, then the limb lifts and reaches past it.
func grip(distance: float, parity: int, ahead: float) -> Vector2:
	var offset := (parity+.5)*RUNG
	var stride := RUNG*2.
	var phase := fposmod(distance+ahead-offset+PLANT,stride)
	var reach := smoothstep(2.*PLANT,stride,phase)
	return Vector2(ahead+PLANT-phase+stride*reach,.145*sin(PI*reach))

# Two-link solution in the sagittal plane, with opposite elbow/knee bends.
func solve_joint(forward: float, down: float, upper: float, lower: float, sign_bend: float) -> Vector2:
	var cosine := (forward*forward+down*down-upper*upper-lower*lower)/(2.*upper*lower)
	var bend := sign_bend*acos(clampf(cosine,-1.,1.))
	var start := atan2(forward,down)-atan2(lower*sin(bend),upper+lower*cos(bend))
	return Vector2(start,bend)

func climb_limb(joints: Array, distance: float, side: int, weight: float, lean: float, hip: float):
	var palm := grip(distance,side,.50)
	var sole := grip(distance,side,.50-RUNG)
	var arm := solve_joint(palm.x+(.51+rise)*sin(lean),hip+(.51+rise)*cos(lean)-TOP-.065-palm.y,.325,.35,1.)
	var leg := solve_joint(sole.x,hip-TOP-.07-sole.y,.43,.43,-1.)
	joints[0].rotation.x = lerpf(joints[0].rotation.x,leg.x,weight)
	joints[1].rotation.x = lerpf(joints[1].rotation.x,leg.y,weight)
	joints[2].rotation.x = lerpf(joints[2].rotation.x,arm.x-lean,weight)
	joints[2].rotation.z *= 1.-weight
	joints[3].rotation.x = lerpf(joints[3].rotation.x,arm.y,weight)
	joints[4].rotation.x = -(leg.x+leg.y)*weight

# Visual exertion follows the recorded course and boost clock. No accumulated
# animation state, so jumping backward in a replay restores the same pose.
# Sample the landing from elapsed race ticks. Equal shin and thigh lengths
# let the hips drop while the ankle stays directly above the planted sole.
func finish_pose(seconds: float, ground: float):
	var landing := smoothstep(0.,.23,seconds)*(1.-smoothstep(.23,.68,seconds))
	var lean := smoothstep(0.,.58,seconds)
	var tired := 1.-smoothstep(.85,5.8,seconds)
	var breath := sin(2.45*seconds+2.2*(1.-exp(-seconds*1.7))+lane_phase)
	var flex := landing*.38+lean*(.06+tired*(.16+.024*breath))
	var fold := landing*.2+lean*(.045+.49*tired+(.016+.055*tired)*breath)
	set_focus(tired*(.64+.17*breath)+.16*landing)
	stream_ribbons(400.+seconds,1.-lean)
	position.y = ground+.07+.86*cos(flex)
	torso.rotation.x = -fold
	for side in 2:
		var joints = limbs[side]
		joints[0].rotation.x = flex
		joints[1].rotation.x = -2.*flex
		joints[4].rotation.x = flex
		# Counter the chest pitch to let the arms hang, then relax the elbows.
		joints[2].rotation.x = fold-.24*landing-.09*lean
		joints[2].rotation.z = (2*side-1)*(.12+.24*landing+.055*lean)
		joints[3].rotation.x = .48*landing+lean*(.19+.13*tired+.035*breath)

# Use the same distance clock as the race and clips. Angles below are
# measured in world space so a planted wrist survives the torso pivot.
func wall_transition(d: float, surface: Vector3):
	var entering := d<150.
	var weight := smoothstep(97.,99.25,d)*(1.-smoothstep(100.65,102.,d)) if entering else smoothstep(197.,198.35,d)*(1.-smoothstep(201.,202.,d))
	var slope := atan(SLOPE)
	var normal := Vector3.UP.rotated(Vector3.RIGHT,slope)
	var along := Vector3.FORWARD.rotated(Vector3.RIGHT,slope)
	var base := surface
	base.z += minf(d-100.,0.) if entering else maxf(d-200.,0.)
	base -= along*WALL_RATE*(maxf(d-100.,0.) if entering else minf(d-200.,0.))
	var catch := smoothstep(98.5,100.8,d)
	var press := smoothstep(198.35,199.75,d)
	var vault := smoothstep(199.55,201.25,d)
	var dive := smoothstep(200.,202.,d)
	var chest := -.23
	var hip := base+Vector3(0,.75+.31*catch,.79-.085*catch)
	if entering:
		hip.z += 1.5*(1.-smoothstep(97.,99.25,d))
	else:
		hip = base+Vector3(0,-.81+.84*press+.46*vault-.43*dive,.65-.08*press-1.99*vault)
		chest = -.19-.41*press-1.02*vault
	var old_axis := rotation.x
	var old_chest: float = old_axis+torso.rotation.x
	var axis := lerpf(old_axis,0. if entering else -1.54*vault,weight)
	position = position.lerp(hip,weight)
	rotation.x = axis
	torso.rotation.x = lerpf(old_chest,chest,weight)-axis
	torso.rotation.y *= 1.-weight
	for side in 2:
		var joints: Array = limbs[side]
		var hand := base+Vector3(0,.10,.09)
		var foot := base+Vector3(0,-1.36,.51)
		if entering:
			hand = base-Vector3.UP*.11+along*1.5*RUNG+normal*(TOP+.065)
			if side==0: hand += Vector3(0,.36*catch,.19*(1.-catch))
			if side==0:
				foot = base-Vector3.UP*.11+along*.5*RUNG+normal*(TOP+.07)
			else:
				foot = base+Vector3(0,.07+.58*catch,1.02-.47*catch)
		else:
			foot.y += (.87 if side==0 else .62)*press
			foot.z += (.38 if side==0 else .65)*press
		var shoulder := hip+Vector3.UP.rotated(Vector3.RIGHT,chest)*(.51+rise)
		# Stop solving against the lip once the palms release. Otherwise the
		# shoulder passes through the target and flips the elbow.
		if not entering and d>199.55:
			var end := smoothstep(198.35,199.75,199.55)
			shoulder = base+Vector3(0,-.81+.84*end,.65-.08*end)
			shoulder += Vector3.UP.rotated(Vector3.RIGHT,-.19-.41*end)*(.51+rise)
		var arm := solve_joint(shoulder.z-hand.z,shoulder.y-hand.y,.325,.35,1.)
		var leg := solve_joint(hip.z-foot.z,hip.y-foot.y,.43,.43,-1.)
		var release := smoothstep(199.55,200.88+.22*side,d)
		arm = arm.lerp(Vector2(1.52,.12),release)
		leg = leg.lerp(Vector2(-1.37,-.28),vault)
		joints[0].rotation.x = lerpf(old_axis+joints[0].rotation.x,leg.x,weight)-axis
		joints[1].rotation.x = lerpf(joints[1].rotation.x,leg.y,weight)
		joints[2].rotation.x = lerp_angle(old_chest+joints[2].rotation.x,arm.x,weight)-axis-torso.rotation.x
		joints[2].rotation.z *= 1.-weight
		joints[3].rotation.x = lerpf(joints[3].rotation.x,arm.y,weight)
		joints[4].rotation.x = lerpf(joints[4].rotation.x,(slope if entering and side==0 else 0.)-leg.x-leg.y,weight)

# A shared corridor in world space. Keep both decks and race clocks fixed.
static func air_offset(d: float) -> Vector3:
	if d<=305. or d>=390.: return Vector3.ZERO
	var span := smoothstep(305.,315.,d)*(1.-smoothstep(378.,390.,d))
	var lift := 10.*smoothstep(305.,322.,d)-14.*smoothstep(322.,340.,d)
	lift += 17.*smoothstep(340.,362.,d)-15.*smoothstep(362.,380.,d)+2.*smoothstep(380.,390.,d)
	# Ease back on the climb and accelerate down each drop.
	return Vector3(1.5*span*sin((d-310.)*.155),lift,1.25*span*cos((d-322.)*.16))

# Distance, not elapsed frames, sets each footfall on the opening street.
const RUN_RATE := 1.85
const RUN_CYCLE := TAU/RUN_RATE
const STANCE := .32

func street_leg(joints: Array, side: int, d: float, height: float, weight: float):
	var travel := fposmod(d+STANCE-side*RUN_CYCLE*.5,RUN_CYCLE)
	var swing := clampf((travel-2.*STANCE)/(RUN_CYCLE-2.*STANCE),0.,1.)
	# Track one world point through stance. Match the ground speed on both
	# ends of recovery, folding the heel early and lifting the knee late.
	var forward := STANCE-travel+RUN_CYCLE*smoothstep(0.,1.,swing)
	var arc := sin(PI*swing)
	var turn := sin(TAU*swing)
	var lift := arc*(.36+.045*turn)+.112*turn*turn
	var pitch := arc*(-.58-.75*turn)
	var launch := smoothstep(0.,1.,d)
	pitch *= launch
	var angles := solve_joint(forward*launch,height-.07-lift*launch,.43,.43,-1.)
	if weight==1.:
		joints[0].rotation.x = angles.x
		joints[1].rotation.x = angles.y
		joints[4].rotation.x = pitch-angles.x-angles.y
		return
	joints[0].rotation.x = lerpf(joints[0].rotation.x,angles.x,weight)
	joints[1].rotation.x = lerpf(joints[1].rotation.x,angles.y,weight)
	joints[4].rotation.x = weight*(pitch-angles.x-angles.y)

func pose(d: float, reveal: float, recovery_weight := 0., mastery := 0.):
	var moving = smoothstep(0.,1.,d)*(1.-smoothstep(397.,400.,d))
	var climb = smoothstep(98.,102.,d)*(1.-smoothstep(198.,202.,d))
	var support := smoothstep(100.,102.,d)*(1.-smoothstep(198.,200.,d))
	var distance := (d-100.)*WALL_RATE
	var prone = smoothstep(198.,202.,d)*moving
	var flying = smoothstep(298.,302.,d)*(1.-smoothstep(391.,400.,d))
	var swimming = prone*(1.-smoothstep(298.,302.,d))
	var burst = sin(PI*clampf(reveal/2.5,0.,1.))
	if reveal>0.: burst *= smoothstep(0.,.22,reveal)
	var surface := position
	# Hold entry/exit angles steady during the crossfade to avoid wrap flips.
	var crawl := (clampf(d,202.,298.)-202.)*TAU/6.+lane_phase
	var wet: float = swimming*(1.-burst)
	var phase = d*RUN_RATE
	var swing = sin(phase)*moving
	var glide = flying*(1.-burst)
	# Derive pose from course distance so pauses and reverse seeks reproduce it.
	var launch := 1.-smoothstep(301.,310.,d)
	var settle := smoothstep(387.,397.,d)
	var arc := (d-300.)*.285+lane_phase
	var cruise: float = glide*(1.-launch)*(1.-settle)
	var path := Vector3(0,.35,-1)
	if d>304. and d<391.:
		path += air_offset(d+.5)-air_offset(d-.5)
	var bank: float = (-.39*sin(arc)-.23*sin((d-310.)*.155))*cruise
	var dive := smoothstep(.05,.75,-path.y)*cruise
	var novice := (1.-mastery)*cruise
	var surge := mastery*smoothstep(.4,1.2,path.y)*cruise
	var pitch := -PI*.5+atan2(path.y,-path.z)+.38*launch+.34*settle+.06*novice*cos(arc*2.)
	var tilt: float = -1.54*wet+pitch*glide
	var effort: float = (1.-recovery_weight)*(1.-burst)
	var winded := 0.
	var drag := 0.
	var kick_power := 1.
	if d<98.:
		winded = smoothstep(28.,83.,d)*(1.-smoothstep(88.,98.,d))*effort
	elif d>220. and d<298.:
		kick_power -= .42*smoothstep(220.,276.,d)*(1.-smoothstep(285.,298.,d))*effort
	elif d>313.:
		drag = smoothstep(313.,365.,d)*(1.-smoothstep(379.,395.,d))*effort
	set_focus(.35*moving+.44*winded+.32*support+.28*wet+.39*drag+.65*burst,reveal)
	position.x += .34*sin(arc)*cruise
	rotation.y = -atan2(path.x+.097*cos(arc),-path.z)*cruise
	rotation.x = tilt
	torso.rotation.x = (-.19-.28*climb)*moving*(1.-prone)
	torso.rotation.y = .16*swing*(1.-prone)+.32*cos(crawl)*wet+bank
	# Modify only the upper body. Blend out before contact with the wall.
	var form: float = (1. if run_style==1 else -1. if run_style==2 else 0.)*moving*(1.-smoothstep(91.,98.,d))*(1.-burst)
	# Shoulders round with each breath. Ease off before the handoff to climbing.
	var breath := sin(d*.86+lane_phase) if winded>0. or drag>0. else 0.
	torso.rotation.x -= .14*form+winded*(.18+.045*breath)+drag*(.09+.03*breath)
	torso.rotation.y += .08*form*swing
	position.y += .93 + (.085*absf(swing))*(1.-prone) - (.865+.032*sin(2.*crawl))*wet + flying*(.69+.14*novice*sin(arc*2.)+.24*launch+.32*surge) + .2*burst
	var street: float = (1.-smoothstep(95.,97.,d))*(1.-burst)
	var height: float = lerpf(.93,.78+.162*swing*swing,moving*moving)
	if street>0.:
		position.y = lerpf(position.y,surface.y+height,street)
		# Small pre-jump rise keeps the toe clear as the wall catch takes over.
		if d>95.:
			position.y += .016*smoothstep(95.,95.4,d)*(1.-smoothstep(96.9,97.,d))
	var lean := LEAN
	var hip := HIP_HEIGHT
	if support>0.:
		# Draw the chest toward the wall as each supporting elbow folds.
		var pull := .5+.5*sin(TAU*distance/RUNG)
		lean -= .135*pull
		hip -= .055*pull
		var slope := atan(SLOPE)
		rotation.x = lerpf(tilt,slope,support)
		torso.rotation.x = lerpf(torso.rotation.x,lean,support)
		torso.rotation.y *= 1.-support
		position = position.lerp(surface-Vector3.UP*.11+Vector3.UP.rotated(Vector3.RIGHT,slope)*hip,support)
	clasp.material_override.albedo_color = tint.lightened(.5).lerp(Color("ffdb67"),burst)
	for i in 2:
		var side = i*2-1
		var stride = swing*side
		var joints = limbs[i]
		# A full street stride needs no swimming, wall or flight joint transforms.
		if street==1.:
			street_leg(joints,i,d,height,street)
			joints[2].rotation.x = -(.67+.17*form-.21*winded)*stride
			joints[2].rotation.z = side*.12
			joints[3].rotation.x = moving*(1.32+.26*form-.39*winded)
			var boot = joints[4].get_child(0)
			if boot.transform!=Transform3D.IDENTITY: boot.transform = Transform3D.IDENTITY
			continue
		var bend = maxf(0.,cos(phase)*side)*moving
		joints[0].rotation.x = lerpf(.78*stride+.31*bend+.32*climb,.21*stride,prone)
		joints[1].rotation.x = lerpf(-1.22*bend-.35*climb,-.19*bend,prone)
		var arm = -(.67+.17*form-.21*winded)*stride + climb*(1.65-.45*stride)
		var stroke := PI*(1-i)-crawl
		# Lengthen the catch and drive past the hip. Ease to the existing
		# entry and takeoff poses before either transition.
		var swim_cycle := smoothstep(202.,205.,d)*(1.-smoothstep(295.,298.,d))
		stroke += .23*sin(stroke)*swim_cycle
		var recovery := maxf(0.,-sin(stroke))
		var pull := maxf(0.,sin(stroke))
		var kick := 3.*crawl+i*PI
		joints[0].rotation.x = lerpf(joints[0].rotation.x,.236*kick_power*sin(kick),wet)
		joints[1].rotation.x = lerpf(joints[1].rotation.x,-.38*kick_power*maxf(0.,cos(kick)),wet)
		arm = lerpf(arm,wrapf(stroke,-PI,PI),wet)
		# Fold out of the last stroke, extend into the turn and tuck on landing.
		var lead: float = side*bank
		# Lead with one hand on climbs. Sweep both arms back on dives.
		var sweep: float = maxf(dive,.86*cruise if i==1 else .16*cruise)
		var reach: float = lerpf(2.97-.37*settle+.12*lead,-.18,sweep)
		reach += .23*novice*sin(arc*1.8+i*PI)
		var airborne: float = smoothstep(298.,302.,d)
		var exit_angle: float = wrapf(PI*(1-i)-crawl,-PI,PI)
		var extension := exit_angle+wrapf(reach-exit_angle,-PI,PI)
		if d>=298. and d<302.:
			arm = lerpf(exit_angle,extension,airborne)*(1.-burst)
		elif d>=302.:
			arm = lerpf(0.,reach,glide)
		joints[2].rotation.x = arm
		joints[2].rotation.z = side*(.12+(.12+.49*recovery)*wet+(.13+.23*launch+.48*settle+lead*.25+.23*novice+.19*sin(PI*sweep))*glide+1.24*burst)
		joints[3].rotation.x = moving*(1.32+.26*form-.5*climb-.39*winded)*(1.-prone)+wet*((.79+.27*swim_cycle)*pull+(1.23+swim_cycle*(.71-1.26*cos(stroke)))*recovery)
		joints[4].rotation.x = 0.
		if flying>0.:
			# Tired flyers bend at the elbow and trail their knees below the slipstream.
			joints[2].rotation.x -= drag*.32
			joints[3].rotation.x += novice*(.22+.18*sin(arc+i*PI))
			joints[3].rotation.x += drag*(.46+.06*breath)
			var tuck: float = settle*4.*glide*(1.-glide)
			joints[0].rotation.x = lerpf(joints[0].rotation.x,.045+side*.055+.12*lead,glide)+.52*tuck+.25*novice*(1.+side*sin(arc))
			joints[1].rotation.x = lerpf(joints[1].rotation.x,-.11-.08*side,glide)-.95*tuck-.27*drag-.42*novice*(1.+side*sin(arc))
			joints[3].rotation.x += glide*(.16+.32*settle-.16*lead)
			joints[4].rotation.x = -.52*glide
		# Align the shoe with the arrival deck about the planted sole.
		# Leave the ankle itself in rig space for the wall and finish solvers.
		var shoe = joints[4].get_child(0)
		if d>390.:
			var sole := Vector3.DOWN*.07
			var pitch_up := Basis(Vector3.RIGHT,atan(.35)*smoothstep(390.,398.,d))
			shoe.transform = Transform3D(pitch_up,sole-pitch_up*sole)
		elif shoe.transform!=Transform3D.IDENTITY:
			shoe.transform = Transform3D.IDENTITY
		if street>0.: street_leg(joints,i,d,height,street)
		if support>0.: climb_limb(joints,distance,i,support,lean,hip)
	if (d>97. and d<102.) or (d>197. and d<202.): wall_transition(d,surface)
	if reveal>0.: break_pose(1.-reveal/2.5)
	stream_ribbons(d,moving*(1.-.65*support-.58*wet)*(.78+.22*recovery_weight))
	water_pose(d,surface)

# Brace against the incoming force, then lead the release with the chest.
# Sample over the underlying pose so forward playback and scrubbing match.
func break_pose(t: float):
	var weight := smoothstep(.04,.31,t)*(1.-smoothstep(.70,.98,t))
	if weight<=0.: return
	var open := smoothstep(.455,.565,t)
	var recoil := smoothstep(.465,.55,t)*(1.-smoothstep(.55,.71,t))
	var tuck := 1.-open
	position.y += weight*(-.14*tuck+.16*recoil)
	rotation.x = lerpf(rotation.x,0.,weight)
	torso.rotation.x = lerpf(torso.rotation.x,-.43*tuck+.22*recoil,weight)
	torso.rotation.y = lerpf(torso.rotation.y,.23*tuck-.13*recoil,weight)
	for i in 2:
		var j = limbs[i]
		var side := 2*i-1
		# Fold the elbows with fists beside the collar. The second arm
		# trails the first by two ticks on the way out.
		var spread := smoothstep(.46+.014*side,.60+.014*side,t)
		j[2].rotation.x = lerpf(j[2].rotation.x,lerpf(.94,-.27,spread),weight)
		j[2].rotation.z = lerpf(j[2].rotation.z,side*lerpf(-.23,1.03+.37*recoil,spread),weight)
		j[3].rotation.x = lerpf(j[3].rotation.x,lerpf(1.97,.29,spread),weight)
		j[0].rotation.x = lerpf(j[0].rotation.x,(.83-.31*side)*tuck+.1*side*open,weight)
		j[1].rotation.x = lerpf(j[1].rotation.x,(-1.36+.26*side)*tuck-.18*open,weight)
		j[4].rotation.x = lerpf(j[4].rotation.x,-.31*open,weight)

# One instanced mesh for both fans of tapered Limit Breaker crystals.
var mantle
var plumes
var tips = PackedVector3Array()

func build_mantle():
	var crystal = CylinderMesh.new()
	crystal.radial_segments = 5
	crystal.rings = 0
	crystal.top_radius = 0.
	crystal.bottom_radius = .5
	crystal.height = 1.
	var surface = StandardMaterial3D.new()
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.vertex_color_use_as_albedo = true
	crystal.material = surface
	plumes = MultiMesh.new()
	plumes.transform_format = MultiMesh.TRANSFORM_3D
	plumes.use_colors = true
	plumes.mesh = crystal
	plumes.instance_count = 8
	tips.resize(8)
	mantle = MultiMeshInstance3D.new()
	mantle.multimesh = plumes
	torso.add_child(mantle)
	mantle.position = Vector3(0,.46+rise*.46/.51,.22)
	mantle.hide()

func pose_mantle(d,remaining,unlocked,powered):
	var opening = smoothstep(.47,.63,1.-remaining/2.5) if remaining>0 else 1.
	mantle.visible = unlocked and opening>0.
	if not mantle.visible: return
	var flight = smoothstep(298.,302.,d)*(1.-smoothstep(396.,400.,d))
	var spread = maxf(flight,.65 if powered else 0.)
	var flare = sin(opening*PI)
	var pulse = sin(d*.47)*.08*spread
	# Sweep the fan back along the spine as the athlete pitches into flight.
	# The joint space Y axis points along travel in the prone pose.
	var sweep := smoothstep(.64,.96,1.-remaining/2.5)*smoothstep(300.,307.,d)*(1.-smoothstep(384.,397.,d))
	var violet = Color("a36bff")
	var gold = Color("ffce55")
	clasp.material_override.albedo_color = gold if powered else Color("ebd7ff")
	for i in 8:
		var side = -1 if i<4 else 1
		var row = i%4
		var angle = .30 + .19*row + .75*spread + pulse
		angle = lerpf(angle,2.00+.21*row+.08*sin(d*.55-row*.6),sweep)
		var pitch := lerpf(.34+.09*row,-.55+.09*row,sweep)
		var axis = Basis(Vector3.RIGHT,pitch)*Basis(Vector3.BACK,-side*angle)
		var length = opening*(.68-.08*row+.46*spread+.35*flare)
		var base = Vector3(.18*side,-.055*row,.045*row)
		var center = base + axis.y*length*.5
		tips[i] = base + axis.y*length
		var size = Vector3(.115*opening,length,.09*opening)
		plumes.set_instance_transform(i,Transform3D(axis*Basis.from_scale(size),center))
		var tint = violet.lerp(Color("f4dfff"),row*.24)
		if row==0 or powered: tint = gold.lerp(Color("fff6cb"),row*.22)
		plumes.set_instance_color(i,tint)

# Layer the set position over a freshly sampled running pose. The foot
# targets stay fixed through breathing and weight shifts before the gun.
func set_position_pose(seconds: float, release: float, power: int):
	var weight := smoothstep(0.,1.,seconds)*(1.-smoothstep(0.,.38,release))
	if weight<=0.: return
	var tension := .48+.14*power+.07*sin(seconds*4.+lane_phase)+.13*smoothstep(9.,10.,seconds)
	set_focus(weight*tension)
	stream_ribbons(seconds,.08*tension)
	var hips := .82-.24*tension
	position.y = lerpf(position.y,hips,weight)
	torso.rotation.x = lerpf(torso.rotation.x,-.48-.44*tension,weight)
	torso.rotation.y = lerpf(torso.rotation.y,.17,weight)
	for i in 2:
		var side := i*2-1
		var joints: Array = limbs[i]
		var leg := solve_joint(side*.26,hips-.07,.43,.43,-1.)
		joints[0].rotation.x = lerpf(joints[0].rotation.x,leg.x,weight)
		joints[1].rotation.x = lerpf(joints[1].rotation.x,leg.y,weight)
		joints[4].rotation.x = lerpf(joints[4].rotation.x,-leg.x-leg.y,weight)
		joints[2].rotation.x = lerpf(joints[2].rotation.x,.16-side*(.65+.18*tension),weight)
		joints[3].rotation.x = lerpf(joints[3].rotation.x,1.32+.32*tension,weight)
