extends Node3D

# Sample from the same remaining time for live events and replay scrubbing.
var shards = MultiMesh.new()
var caption = Label.new()
var bars = []
var gold = Color("ffcd6a")
var violet = Color("af86ff")

func build(hud):
	shards.transform_format = MultiMesh.TRANSFORM_3D
	shards.use_colors = true
	shards.mesh = BoxMesh.new()
	shards.instance_count = 48
	var sparks = MultiMeshInstance3D.new()
	sparks.multimesh = shards
	var material = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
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

func sample(t, center, camera, preview):
	position = center
	var charge = smoothstep(0.,.46,t)
	var release = smoothstep(.48,.92,t)
	var angle = lerpf(-.93,.08,charge) + release*.82
	var radius = 3.9 - 2.25*charge + release*3.55
	var focus = center + Vector3.UP*(.28+.46*charge-.61*release)
	camera.position = focus + Vector3(sin(angle)*radius,.75-.82*charge+1.24*release,-cos(angle)*radius)
	camera.look_at(focus)
	camera.fov = 64.-19.*charge+29.*release
	caption.text = ("PREVIEW    /    " if preview else "") + ("DEFY FATE" if t<.48 else "LIMIT BREAKER")
	caption.modulate = violet.lerp(gold,smoothstep(.42,.54,t))
	for i in shards.instance_count:
		var a = i*2.39996 + charge*1.8 + release*.6
		var height = (i%11)/10.0 - .5
		var r = (2.4-1.72*charge)+release*(2.4+i%5)
		var pos = Vector3(sin(a)*r,height*(2.1+release*4.),cos(a)*r)
		var axis = Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,-.5+release*1.8)
		var size = Vector3(.018,.09+.025*(i%6)+release*.45,.018)
		shards.set_instance_transform(i,Transform3D(axis*Basis.from_scale(size),pos))
		shards.set_instance_color(i,gold if i%3==0 or t>.48 else violet)
