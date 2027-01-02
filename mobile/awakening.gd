extends Node3D

# Sample from the same remaining time for live events and replay scrubbing.
var shards := MultiMesh.new()
var sparks := MultiMeshInstance3D.new()
var checking := false
var traces := PackedVector3Array()

# A single tapered stroke with a luminous spine and a soft falloff.
func stroke_mesh() -> ArrayMesh:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3.ZERO,Vector3.UP,Vector3(-1,.36,0),Vector3(-.16,.36,0),
		Vector3(0,.36,0),Vector3(.16,.36,0),Vector3(1,.36,0)])
	var edge := Color(1,1,1,0)
	var mid := Color(1,1,1,.58)
	data[Mesh.ARRAY_COLOR] = PackedColorArray([mid,mid,edge,mid,Color.WHITE,mid,edge])
	data[Mesh.ARRAY_INDEX] = PackedInt32Array([0,2,3,0,3,4,0,4,5,0,5,6,1,3,2,1,4,3,1,5,4,1,6,5])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh
var caption = Label.new()
var bars = []
var gold := Color("ffcd6a")
var violet := Color("af86ff")

# Feather the background only. The opaque player still wins the depth test.
var shade := MeshInstance3D.new()
var veil := StandardMaterial3D.new()

func build_shade():
	var points := PackedVector3Array([Vector3.ZERO])
	var colors := PackedColorArray([Color.WHITE])
	var indices := PackedInt32Array()
	for i in 32:
		var a := TAU*i/32.
		points.append(Vector3(1.65*cos(a),sin(a),0.))
		colors.append(Color(1,1,1,0))
		indices.append_array([0,1+i,1+(i+1)%32])
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = points
	data[Mesh.ARRAY_COLOR] = colors
	data[Mesh.ARRAY_INDEX] = indices
	var disc := ArrayMesh.new()
	disc.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	veil.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	veil.vertex_color_use_as_albedo = true
	veil.cull_mode = BaseMaterial3D.CULL_DISABLED
	veil.render_priority = -1
	shade.mesh = disc
	shade.material_override = veil
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)

func release_at(t: float) -> float:
	# A fast initial pullback makes room for the arms before the orbit resumes.
	return .48*smoothstep(.455,.594,t)+.52*smoothstep(.56,.95,t)

func build(hud):
	build_shade()
	shards.transform_format = MultiMesh.TRANSFORM_3D
	shards.use_colors = true
	shards.mesh = stroke_mesh()
	shards.instance_count = 72
	sparks.multimesh = shards
	var material = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sparks.custom_aabb = AABB(Vector3(-9,-9,-2),Vector3(18,18,4))
	sparks.material_override = material
	add_child(sparks)
	for bottom in [false,true]:
		var strip = ColorRect.new()
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		strip.color = Color("090519ee")
		hud.add_child(strip)
		strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE if bottom else Control.PRESET_TOP_WIDE)
		strip.offset_top = -48 if bottom else 0
		strip.offset_bottom = 0 if bottom else 48
		bars.append(strip)
	hud.add_child(caption)
	caption.set_anchors_preset(Control.PRESET_TOP_WIDE)
	caption.offset_top = 52
	caption.offset_bottom = 132
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",42)
	caption.add_theme_constant_override("outline_size",10)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_active(false)

func set_active(active):
	visible = active
	caption.visible = active
	for bar in bars: bar.visible = active

func sample(t: float, center: Vector3, camera: Camera3D, preview: bool):
	position = center
	var charge = smoothstep(0.,.46,t)
	var release = release_at(t)
	var hit := smoothstep(.46,.54,t)*(1.-smoothstep(.54,.68,t))
	var angle = lerpf(.72,.08,charge) + smoothstep(.48,.92,t)*.82
	var radius = 3.9 - 2.25*charge + release*1.05
	var focus = center + Vector3.UP*(.28+.28*charge-.43*release)
	# The director has already sampled this exact field. Orbit about the
	# fighter and ease toward the field aim without crossing the pack.
	# Pull inside the lane before turning toward the face. On the way
	# out, finish the turn before widening past the adjacent racer.
	var entry := 1.-smoothstep(.008,.348,t)
	var exit := smoothstep(.635,.985,t)
	var handoff := maxf(entry,exit)
	var offset := Vector3(sin(angle)*radius,.75-.82*charge+1.24*release,-cos(angle)*radius)
	if handoff>0.:
		var distance := maxf(.1,(camera.position-focus).dot(camera.basis.z))
		var aim := camera.position-camera.basis.z*distance
		focus = focus.lerp(aim,smoothstep(.3,1.,handoff))
		var progress := clampf(maxf((.348-t)/.34,(t-.635)/.35),0.,1.)
		var turn := smoothstep(.14,.46,progress)
		var widen := smoothstep(.40,1.,progress)
		var near := lerpf(offset.length(),1.98,smoothstep(0.,.22,progress))
		offset = offset.normalized().slerp(camera.basis.z,turn)*lerpf(near,distance,widen)
	camera.position = focus+offset
	camera.look_at(focus)
	camera.fov = lerpf(64.-19.*charge+29.*release+6.*hit,camera.fov,handoff)
	for bar in bars: bar.modulate.a = 1.-handoff
	caption.self_modulate.a = 1.-handoff
	shade.visible = t>.085 and t<.71
	sparks.visible = t>.085 and t<.97
	var depth: float = radius+.86
	var extent: float = depth*tan(deg_to_rad(camera.fov*.5))*1.52
	shade.transform = Transform3D(camera.basis.scaled(Vector3.ONE*extent),focus-center-camera.basis.z*.86)
	veil.albedo_color = Color("13082e",.84*charge*(1.-smoothstep(.47,.71,t)))
	caption.text = ("PREVIEW    /    " if preview else "") + ("DEFY FATE" if t<.48 else "LIMIT BREAKER")
	caption.modulate = violet.lerp(gold,smoothstep(.42,.54,t))
	# Keep the fracture plane behind the fighter throughout the orbit.
	sparks.transform = Transform3D(camera.basis,focus-center-camera.basis.z*.52)
	fracture(t,charge,release)

func stroke(i: int, start: Vector3, end: Vector3, width: float, ink: Color):
	var along := end-start
	var across := Vector3(along.y,-along.x,0).normalized()*width
	var frame := Basis(across,along,Vector3.BACK)
	shards.set_instance_transform(i,Transform3D(frame,start))
	shards.set_instance_color(i,ink)
	if checking:
		assert(frame.is_finite() and frame.determinant()>0. and start.is_finite())
		assert(minf(start.length(),end.length())>.32 and maxf(start.length(),end.length())<9.)
		traces.append_array([start,end,across,Vector3(ink.r,ink.g,ink.b)])

# Limit Breaker draws in six violet fissures, then breaks their tips loose.
# Every endpoint depends only on clip time, even on a backwards seek.
func fracture(t: float, charge: float, release: float):
	var flash := smoothstep(.455,.515,t)*(1.-smoothstep(.515,.66,t))
	var bloom := (1.-smoothstep(.76,1.,t))
	var tint := Color("9044ff").lerp(Color("ff9c29"),smoothstep(.46,.535,t))
	var core := tint.lerp(Color("fff7da"),.72*flash)
	var radius := 1.46-.98*charge+1.47*release
	for arm in 6:
		var a := arm*TAU/6.+.24+.78*charge-.43*release
		var ray := Vector3(cos(a),sin(a),0)
		var side := Vector3(-ray.y,ray.x,0)
		var root := ray*radius
		var reach := .55+.38*charge+1.12*release+.16*cos(arm*4.)
		var joint := root+reach*(ray*.43+side*(.24+.055*sin(arm*3.+t*27.)))
		var notch := root+reach*(ray*.58+side*.038)
		var tip := root+reach*(ray+side*.28)
		var w := .005+bloom*(.045+.065*charge+.104*flash)
		var i := arm*4
		stroke(i,root,joint,w,core)
		stroke(i+1,joint,notch,w*.76,core)
		stroke(i+2,notch+ray*.35*release,tip,w*.68,tint)
		stroke(i+3,joint,joint+reach*(side*.35+ray*.095),w*.48,tint)
	for i in 48:
		var a := i*2.39996+charge*1.24+release*.23
		var ray := Vector3(cos(a),sin(a),0)
		var side := Vector3(-ray.y,ray.x,0)
		var r := radius+.073*(i%11)+release*(.4+.56*(i%7))
		var p := ray*r
		var tail := ray*(.13+.033*(i%5)+release*.85)+side*(.24-.22*charge)
		stroke(24+i,p,p+tail,.004+bloom*(.024+.014*(i%3)+.045*flash),core if i%3 else gold)

func verify_fracture():
	checking = true
	var saved := []
	for tick in 151:
		traces.clear()
		var t := tick/150.
		fracture(t,smoothstep(0.,.46,t),release_at(t))
		assert(traces.size()==4*shards.instance_count)
		saved.append(traces.duplicate())
	assert(saved[0]!=saved[72] and saved[72]!=saved[150])
	for tick in range(150,-1,-1):
		traces.clear()
		var t := tick/150.
		fracture(t,smoothstep(0.,.46,t),release_at(t))
		assert(traces==saved[tick])
	traces.clear()
	checking = false
	print("PASS: Limit Breaker fracture bounds, spine widths, colors and reverse seeks across 151 phases")
