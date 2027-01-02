extends Control

const PALETTE = ["9989ff","ffb35f","44e1ee","f48aff"]
var distances = []
var colors = []
var stages = []
var wind_start = 0

func show_field(values, wind):
	distances = values
	wind_start = wind
	queue_redraw()

# Use the same crest on the map and in the world. Its tip points down
# toward the player's lane, with a dark keyline against bright sky or water.
const INK := Color("100e26")
const CREST := [Vector2(-15,-18),Vector2(0,-14),Vector2(15,-18),Vector2(0,0)]
var tip := Vector2.ZERO
var strength := 0.

func locate(camera: Camera3D, torso: Node3D, d: float, view: Vector2):
	strength = 0.
	if d<=20. or d>=395.: return
	var chest := torso.to_global(Vector3.UP*.37)
	if camera.is_position_behind(chest): return
	var p := camera.unproject_position(chest)
	var scale_px := p.distance_to(camera.unproject_position(chest+camera.global_basis.y))
	# A projected meter accounts for long hair, pitch and banking.
	tip = p+Vector2.UP*(scale_px+6.)
	if not Rect2(28,200,view.x-56,view.y-370).has_point(tip): return
	var wide := 1.-smoothstep(.065,.096,scale_px/view.y)
	strength = wide*smoothstep(20.,27.,d)*(1.-smoothstep(386.,395.,d))

func crest(at: Vector2, factor: float, opacity: float):
	draw_set_transform(at,0.,Vector2.ONE*factor)
	draw_colored_polygon(CREST,Color(INK,opacity))
	draw_colored_polygon([Vector2(-11,-15),Vector2(0,-12),Vector2(11,-15),Vector2(0,-3)],Color(Color.WHITE,opacity))
	draw_colored_polygon([Vector2(-8,-13),Vector2(0,-11),Vector2(8,-13),Vector2(0,-6)],Color(Color(colors[0]),opacity))
	draw_set_transform(Vector2.ZERO)

func _draw():
	if distances.size()!=6: return
	if strength>.001: crest(tip-global_position,1.,strength)
	var font := ThemeDB.fallback_font
	var active := clampi(int(distances[0]/100.),0,3)
	var accent := Color(PALETTE[active])
	draw_colored_polygon([Vector2(0,0),Vector2(456,0),Vector2(456,118),Vector2(440,134),Vector2(0,134)],Color("100e26ed"))
	draw_rect(Rect2(0,0,4,134),accent)
	for stage in 4:
		var x := 20+104*stage
		var tint := Color(PALETTE[stage])
		if active==stage:
			draw_rect(Rect2(x+1,5,102,27),Color(tint,.19))
		draw_string(font,Vector2(x,25),stages[stage],HORIZONTAL_ALIGNMENT_CENTER,104,17,tint if active==stage else Color("b5b3d2"))
		draw_rect(Rect2(x+1,32,102,3 if stage==active else 1),tint)
		if stage>0: draw_line(Vector2(x,42),Vector2(x,125),Color("544b78"),1)
	if wind_start>0:
		draw_rect(Rect2(20+wind_start*1.04,41,62.4,84),Color("54ffaf55" if wind_start==240 else "ff813c40"))
	draw_rect(Rect2(10,39,436,19),Color("ff315d26"))
	for i in range(5,-1,-1):
		var y := 49+i*14
		var center := Vector2(20+clampf(distances[i],0.,400.)*1.04,y)
		var tint := Color(colors[i])
		draw_line(Vector2(20,y),Vector2(436,y),Color("534e70"),1)
		if i==0:
			draw_line(Vector2(20,y),center,tint,3)
			crest(center+Vector2.DOWN*8.,.83,1.)
		else:
			draw_circle(center,4,tint)
