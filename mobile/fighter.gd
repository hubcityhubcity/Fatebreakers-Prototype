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

func finish_joint(parent):
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_COLOR] = shades
	var surface := ArrayMesh.new()
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var instance := MeshInstance3D.new()
	instance.mesh = surface
	instance.material_override = fabric
	parent.add_child(instance)
	points = PackedVector3Array()
	shades = PackedColorArray()
	indices = PackedInt32Array()

# Appearance only. No profile, progression or timing inputs.
func portrait(style: int, skin: Color):
	var hair := Color("201723")
	var width := [.374,.39,.35,.38,.36,.4][style] as float
	shape(Vector3(0,.66,0),Vector3(.20,.19,.2),skin)
	shape(Vector3(0,.815,-.02),Vector3(width,.32,.35),skin,.76,0.,12)
	shape(Vector3(0,.79,-.185),Vector3(.079,.066,.06),skin.lightened(.10),1.35)
	shape(Vector3(0,.727,-.181),Vector3(.108,.022,.021),Color("642e37"))
	for s in [-1,1]:
		shape(Vector3(s*width*.445,.812,0),Vector3(.065,.10,.072),skin)
		shape(Vector3(s*.078,.838,-.179),Vector3(.096,.038,.027),Color("fff0da"),.91,s*.09)
		shape(Vector3(s*.071,.84,-.193),Vector3(.039,.04,.016),hair)
		shape(Vector3(s*.08,.875,-.179),Vector3(.119,.024,.036),hair,1.,s*.19)
	# Faded temples, high crown and staggered clumps of coils.
	shape(Vector3(0,.94,.012),Vector3(width+.024,.113,.39),hair.lightened(.09),.92)
	shape(Vector3(0,.852,.126),Vector3(width*.84,.161,.178),hair.lightened(.073),.73)
	shape(Vector3(0,.778,.125),Vector3(width*.64,.06,.152),skin.darkened(.32),.84)
	var height := .11+.038*(style%3)
	shape(Vector3(0,.98+height*.32,0),Vector3(width+.04,height,.415),hair,1.03)
	for i in 12:
		var a := TAU*i/12.
		var p := Vector3(.18*sin(a),.98+height*.42+.022*sin(i*4.),.18*cos(a))
		shape(p,Vector3(.115,height,.116),hair.lightened(.035*(i%3)),.74,-.26*sin(a),5)
		shape(p+Vector3.UP*height*.63,Vector3(.06,height*.33,.067),hair.lightened(.06),1.86,0.,5)
	shape(Vector3(0,1.+height*.8,0),Vector3(.255,.087,.26),hair,1.29)

func build(color, style := 0):
	tint = Color(color)
	build_water(style)
	var skin := Color(["995438","62382c","b57148","784230","cf895d","522f29"][style])
	var canvas := Color("efe3c8")
	fabric.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fabric.vertex_color_use_as_albedo = true
	fabric.vertex_color_is_srgb = true
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	add_child(torso)
	portrait(style,skin)
	shape(Vector3.ZERO,Vector3(.43,.21,.31),INK,.94)
	shape(Vector3(0,.28,0),Vector3(.56,.54,.36),tint,.7)
	shape(Vector3(0,.065,0),Vector3(.44,.06,.32),tint.darkened(.42))
	shape(Vector3(0,.325,-.163),Vector3(.025,.45,.038),canvas)
	# Cross-body webbing and a folded hood over the back of the jacket.
	for side in [-1,1]:
		shape(Vector3(0,.327,side*.17),Vector3(.082,.61,.046),INK,1.,-.68)
		shape(Vector3(side*.09,.49,-.185),Vector3(.014,.18,.018),canvas,1.,side*.1)
	shape(Vector3(-.118,.211,.186),Vector3(.23,.154,.12),PLATE,1.,-.14)
	shape(Vector3(-.118,.242,.244),Vector3(.191,.051,.018),canvas,1.,-.14)
	shape(Vector3(0,.52,.154),Vector3(.47,.205,.255),tint.darkened(.3),.44)
	shape(Vector3(0,.59,.052),Vector3(.50,.113,.414),tint.lightened(.17),.94)
	finish_joint(torso)
	clasp = part(torso,Vector3(.013,.341,-.207),Vector3(.079,.079,.022),canvas)
	clasp.rotation.z = PI/4
	add_child(scarf)
	shape(Vector3(0,0,.34),Vector3(.135,.045,.68),tint.lightened(.3))
	shape(Vector3(0,0,.573),Vector3(.103,.048,.054),canvas)
	finish_joint(scarf)
	for side in [-1,1]:
		var hip = pivot(self,Vector3(side*.12,0,0))
		var knee = pivot(hip,Vector3(0,-.43,0))
		var shoulder = pivot(torso,Vector3(side*.325,.51,0))
		var elbow = pivot(shoulder,Vector3(0,-.325,0))
		shape(Vector3(0,-.21,0),Vector3(.229,.47,.25),PLATE,.78)
		shape(Vector3(side*.097,-.236,0),Vector3(.074,.166,.178),INK)
		shape(Vector3(side*.109,-.18,0),Vector3(.068,.035,.17),PLATE)
		finish_joint(hip)
		shape(Vector3(0,-.2,0),Vector3(.175,.46,.186),INK,.72)
		shape(Vector3(0,-.347,0),Vector3(.17,.13,.18),tint)
		finish_joint(knee)
		var ankle = pivot(knee,Vector3(0,-.43,0))
		shape(Vector3(0,.017,-.06),Vector3(.192,.112,.34),PLATE,1.06)
		shape(Vector3(0,-.049,-.06),Vector3(.201,.042,.354),canvas)
		finish_joint(ankle)
		shape(Vector3(0,-.109,0),Vector3(.208,.357,.224),tint,.84)
		shape(Vector3(0,-.254,0),Vector3(.201,.052,.216),canvas)
		shape(Vector3(0,-.308,0),Vector3(.177,.072,.181),skin)
		finish_joint(shoulder)
		shape(Vector3(0,-.144,0),Vector3(.155,.336,.16),skin,.72)
		shape(Vector3(0,-.245,0),Vector3(.143,.103,.145),INK)
		shape(Vector3(0,-.297,0),Vector3(.148,.024,.15),tint)
		shape(Vector3(0,-.35,0),Vector3(.14,.15,.145),skin,.94)
		finish_joint(elbow)
		limbs.append([hip,knee,shoulder,elbow,ankle])

# Fixed pool per lane. Water space stays level when the swimmer rolls.
var foam := MultiMeshInstance3D.new()
var lane_phase := 0.
var foam_centers := PackedVector3Array()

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
		for j in 10:
			var slot := i*10+j
			var t := fposmod(d*.26+j/7.+lane_phase+i*.07,1.)
			var pos := Vector3(side*(.27+t*.69+.05*sin(17.*t)),.037,-.21+3.9*t)
			var size := Vector3(.15,.062,.66)*sin(PI*t)*strength
			var color := Color("c5ffff").lerp(Color("2683a7"),t)
			if j>=7:
				var arc := (j-7)*.5
				pos = Vector3(hand.x+side*arc*.18,.045+contact*sin(arc*PI)*.18,hand.z+arc*.32)
				size = Vector3(.11,.135,.21)*contact*strength
				color = Color("efffff")
			# Keep scale nonsingular even when the droplet is submerged.
			if size.y<.002:
				pos.y = -.2
				size = Vector3.ONE*.001
			foam_centers[slot] = pos
			foam.multimesh.set_instance_transform(slot,Transform3D(Basis(Vector3.UP,side*.19)*Basis.from_scale(size),pos))
			foam.multimesh.set_instance_color(slot,color)

# Track-local coordinates: travel along -Z, height along the slope normal.
const RUNG := .88
const SLOPE := .7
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

func climb_limb(joints: Array, distance: float, side: int, weight: float):
	var palm := grip(distance,side,.50)
	var sole := grip(distance,side,.50-RUNG)
	var arm := solve_joint(palm.x+.51*sin(LEAN),HIP_HEIGHT+.51*cos(LEAN)-TOP-.065-palm.y,.325,.35,1.)
	var leg := solve_joint(sole.x,HIP_HEIGHT-TOP-.07-sole.y,.43,.43,-1.)
	joints[0].rotation.x = lerpf(joints[0].rotation.x,leg.x,weight)
	joints[1].rotation.x = lerpf(joints[1].rotation.x,leg.y,weight)
	joints[2].rotation.x = lerpf(joints[2].rotation.x,arm.x-LEAN,weight)
	joints[2].rotation.z *= 1.-weight
	joints[3].rotation.x = lerpf(joints[3].rotation.x,arm.y,weight)
	joints[4].rotation.x = -(leg.x+leg.y)*weight

func pose(d: float, reveal: float):
	var moving = smoothstep(0.,1.,d)*(1.-smoothstep(397.,400.,d))
	var climb = smoothstep(98.,102.,d)*(1.-smoothstep(198.,202.,d))
	var support := smoothstep(100.,102.,d)*(1.-smoothstep(198.,200.,d))
	var distance := (d-100.)*sqrt(1.+SLOPE*SLOPE)
	var prone = smoothstep(198.,202.,d)*moving
	var flying = smoothstep(298.,302.,d)*(1.-smoothstep(391.,400.,d))
	var swimming = prone*(1.-smoothstep(298.,302.,d))
	var burst = sin(PI*clampf(reveal/2.5,0.,1.))
	var surface := position
	# Hold entry/exit angles steady during the crossfade to avoid wrap flips.
	var crawl := (clampf(d,202.,298.)-202.)*TAU/6.+lane_phase
	var wet: float = swimming*(1.-burst)
	var phase = d*1.85
	var swing = sin(phase)*moving
	var glide = flying*(1.-burst)
	# Derive pose from course distance so pauses and reverse seeks reproduce it.
	var launch := 1.-smoothstep(301.,310.,d)
	var settle := smoothstep(387.,397.,d)
	var arc := (d-300.)*.285+lane_phase
	var cruise: float = glide*(1.-launch)*(1.-settle)
	var bank: float = -.37*sin(arc)*cruise
	var pitch := -PI*.5+atan(.35)+.28*launch+.22*settle+.037*cos(arc*2.)
	var tilt: float = -1.54*wet+pitch*glide
	position.x += .34*sin(arc)*cruise
	rotation.y = -.097*cos(arc)*cruise
	rotation.x = tilt
	torso.rotation.x = (-.19-.28*climb)*moving*(1.-prone)
	torso.rotation.y = .16*swing*(1.-prone)+.32*cos(crawl)*wet+bank
	position.y += .93 + (.085*absf(swing))*(1.-prone) - (.865+.032*sin(2.*crawl))*wet + flying*(.69+.14*sin(arc*2.)+.24*launch) + .2*burst
	if support>0.:
		var slope := atan(SLOPE)
		rotation.x = lerpf(tilt,slope,support)
		torso.rotation.x = lerpf(torso.rotation.x,LEAN,support)
		torso.rotation.y *= 1.-support
		position = position.lerp(surface-Vector3.UP*.11+Vector3.UP.rotated(Vector3.RIGHT,slope)*HIP_HEIGHT,support)
	scarf.position = torso.transform * Vector3(0,.61,.21)
	scarf.rotation = Vector3(-tilt+.24+.19*sin(phase)*moving,.18*swing,0)
	clasp.material_override.albedo_color = tint.lightened(.5).lerp(Color("ffdb67"),burst)
	for i in 2:
		var side = i*2-1
		var stride = swing*side
		var joints = limbs[i]
		var bend = maxf(0.,cos(phase)*side)*moving
		joints[0].rotation.x = lerpf(.78*stride+.31*bend+.32*climb,.21*stride,prone)
		joints[1].rotation.x = lerpf(-1.22*bend-.35*climb,-.19*bend,prone)
		var arm = -.67*stride + climb*(1.65-.45*stride)
		var stroke := PI*(1-i)-crawl
		var recovery := maxf(0.,-sin(stroke))
		var pull := maxf(0.,sin(stroke))
		var kick := 3.*crawl+i*PI
		joints[0].rotation.x = lerpf(joints[0].rotation.x,.236*sin(kick),wet)
		joints[1].rotation.x = lerpf(joints[1].rotation.x,-.38*maxf(0.,cos(kick)),wet)
		arm = lerpf(arm,wrapf(stroke,-PI,PI),wet)
		# Fold out of the last stroke, extend into the turn and tuck on landing.
		var lead: float = side*bank
		var reach: float = 2.97-.37*settle+.12*lead
		var airborne: float = smoothstep(298.,302.,d)
		var exit_angle: float = wrapf(PI*(1-i)-crawl,-PI,PI)
		var extension := exit_angle+wrapf(reach-exit_angle,-PI,PI)
		if d>=298. and d<302.:
			arm = lerpf(exit_angle,extension,airborne)*(1.-burst)
		elif d>=302.:
			arm = lerpf(0.,reach,glide)
		joints[2].rotation.x = arm
		joints[2].rotation.z = side*(.12+(.12+.49*recovery)*wet+(.32+.23*launch+.48*settle+lead*.38)*glide+1.24*burst)
		joints[3].rotation.x = moving*(1.32-.5*climb)*(1.-prone)+wet*(.79*pull+1.23*recovery)
		joints[4].rotation.x = 0.
		if flying>0.:
			var tuck: float = settle*4.*glide*(1.-glide)
			joints[0].rotation.x = lerpf(joints[0].rotation.x,.045+side*.055+.12*lead,glide)+.52*tuck
			joints[1].rotation.x = lerpf(joints[1].rotation.x,-.11-.08*side,glide)-.95*tuck
			joints[3].rotation.x += glide*(.16+.32*settle-.16*lead)
			joints[4].rotation.x = -.52*glide
		if support>0.: climb_limb(joints,distance,i,support)
	water_pose(d,surface)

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
	mantle.position = Vector3(0,.46,.22)
	mantle.hide()

func pose_mantle(d,remaining,unlocked,powered):
	var opening = smoothstep(.48,.82,1.-remaining/2.5) if remaining>0 else 1.
	mantle.visible = unlocked and opening>0.
	if not mantle.visible: return
	var flight = smoothstep(298.,302.,d)*(1.-smoothstep(396.,400.,d))
	var spread = maxf(flight,.65 if powered else 0.)
	var flare = sin(opening*PI)
	var pulse = sin(d*.47)*.08*spread
	var violet = Color("a36bff")
	var gold = Color("ffce55")
	clasp.material_override.albedo_color = gold if powered else Color("ebd7ff")
	for i in 8:
		var side = -1 if i<4 else 1
		var row = i%4
		var angle = .30 + .19*row + .75*spread + pulse
		var axis = Basis(Vector3.RIGHT,.34+.09*row)*Basis(Vector3.BACK,-side*angle)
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
	var hips := .82-.24*tension
	position.y = lerpf(position.y,hips,weight)
	torso.rotation.x = lerpf(torso.rotation.x,-.48-.44*tension,weight)
	torso.rotation.y = lerpf(torso.rotation.y,.17,weight)
	scarf.position = torso.transform*Vector3(0,.61,.21)
	scarf.rotation.x = lerpf(scarf.rotation.x,.34+.08*sin(seconds*5.),weight)
	for i in 2:
		var side := i*2-1
		var joints: Array = limbs[i]
		var leg := solve_joint(side*.26,hips-.07,.43,.43,-1.)
		joints[0].rotation.x = lerpf(joints[0].rotation.x,leg.x,weight)
		joints[1].rotation.x = lerpf(joints[1].rotation.x,leg.y,weight)
		joints[4].rotation.x = lerpf(joints[4].rotation.x,-leg.x-leg.y,weight)
		joints[2].rotation.x = lerpf(joints[2].rotation.x,.16-side*(.65+.18*tension),weight)
		joints[3].rotation.x = lerpf(joints[3].rotation.x,1.32+.32*tension,weight)
