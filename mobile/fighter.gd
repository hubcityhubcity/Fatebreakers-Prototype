extends Node3D

# Hips at origin. All local poses face down the course (-Z).
var limbs = []
var torso = Node3D.new()
var scarf = Node3D.new()
var visor
var tint: Color
const INK = Color("17182f")
const PLATE = Color("353751")

func part(parent, pos, size, color, roundness = 0.0):
	var m = MeshInstance3D.new()
	if roundness > 0:
		var mesh = CylinderMesh.new()
		mesh.radial_segments = 8
		mesh.rings = 0
		mesh.top_radius = .5
		mesh.bottom_radius = roundness * .5
		mesh.height = 1
		m.mesh = mesh
	else:
		m.mesh = BoxMesh.new()
	var material = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	m.material_override = material
	parent.add_child(m)
	m.position = pos
	m.scale = size
	return m

func pivot(parent, offset):
	var joint = Node3D.new()
	parent.add_child(joint)
	joint.position = offset
	return joint

func build(color):
	tint = Color(color)
	add_child(torso)
	part(torso,Vector3(0,.29,0),Vector3(.57,.58,.36),tint,.62)
	part(torso,Vector3.ZERO,Vector3(.43,.21,.31),INK,.94)
	part(torso,Vector3(0,.42,.175),Vector3(.17,.17,.035),Color.WHITE).rotation.z = PI/4
	part(torso,Vector3(0,.815,0),Vector3(.42,.42,.4),INK,.82)
	visor = part(torso,Vector3(0,.83,-.17),Vector3(.35,.115,.085),tint.lightened(.5))
	part(torso,Vector3(0,.99,0),Vector3(.44,.15,.42),PLATE,1.04)
	part(torso,Vector3(0,.615,0),Vector3(.46,.13,.4),tint.lightened(.32),.95)
	add_child(scarf)
	part(scarf, Vector3(0,0,.34),Vector3(.135,.045,.68),tint.lightened(.3))
	for side in [-1,1]:
		var hip = pivot(self,Vector3(side*.12,0,0))
		var knee = pivot(hip,Vector3(0,-.43,0))
		var shoulder = pivot(torso,Vector3(side*.325,.51,0))
		var elbow = pivot(shoulder,Vector3(0,-.325,0))
		part(hip,Vector3(0,-.21,0),Vector3(.215,.47,.23),PLATE,.78)
		part(knee,Vector3(0,-.2,0),Vector3(.165,.46,.17),INK,.72)
		part(knee,Vector3(0,-.43,-.06),Vector3(.17,.14,.32),tint)
		part(shoulder,Vector3(0,-.14,0),Vector3(.19,.39,.19),tint,.72)
		part(elbow,Vector3(0,-.16,0),Vector3(.155,.36,.16),INK,.85)
		part(elbow,Vector3(0,-.35,0),Vector3(.14,.15,.145),tint.lightened(.12),.94)
		limbs.append([hip,knee,shoulder,elbow])

func pose(d: float, reveal: float):
	var moving = smoothstep(0.,1.,d)*(1.-smoothstep(397.,400.,d))
	var climb = smoothstep(98.,102.,d)*(1.-smoothstep(198.,202.,d))
	var prone = smoothstep(198.,202.,d)*moving
	var flying = smoothstep(298.,302.,d)*moving
	var swimming = prone-flying
	var burst = sin(PI*clampf(reveal/2.5,0.,1.))
	var phase = d*1.85
	var swing = sin(phase)*moving
	var glide = flying*(1.-burst)
	var tilt = -1.54*swimming*(1.-burst)-1.17*glide
	rotation.x = tilt
	torso.rotation.x = (-.19-.28*climb)*moving*(1.-prone)
	torso.rotation.y = .16*swing*(1.-flying)
	position.y += .93 + (.085*absf(swing))*(1.-prone) - .48*swimming + flying*(.42+.12*sin(d*.35)) + .2*burst
	scarf.position = torso.transform * Vector3(0,.61,.21)
	scarf.rotation = Vector3(-tilt+.24+.19*sin(phase)*moving,.18*swing,0)
	visor.material_override.albedo_color = tint.lightened(.5).lerp(Color("ffdb67"),burst)
	for i in 2:
		var side = i*2-1
		var stride = swing*side
		var joints = limbs[i]
		var bend = maxf(0.,cos(phase)*side)*moving
		joints[0].rotation.x = lerpf(.78*stride+.31*bend+.32*climb,.21*stride,prone)
		joints[1].rotation.x = lerpf(-1.22*bend-.35*climb,-.19*bend,prone)
		var arm = -.67*stride + climb*(1.65-.45*stride)
		var stroke = phase*.55 + i*PI
		arm = lerp_angle(arm,stroke,swimming*(1.-burst))
		joints[2].rotation.x = lerp_angle(arm,2.87,glide)
		joints[2].rotation.z = side*(.12+.26*swimming+.28*glide+1.24*burst)
		joints[3].rotation.x = moving*(1.32-.5*climb)*(1.-prone)+swimming*.55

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
	visor.material_override.albedo_color = gold if powered else Color("ebd7ff")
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
