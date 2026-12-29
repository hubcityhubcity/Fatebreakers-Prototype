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

func _draw():
	if distances.size()!=6: return
	var font = ThemeDB.fallback_font
	draw_rect(Rect2(0,0,456,134),Color("100e26ee"))
	for stage in 4:
		var x = 20+104*stage
		var tint = Color(PALETTE[stage])
		var active = mini(3,int(distances[0]/100))==stage
		draw_string(font,Vector2(x,25),stages[stage],HORIZONTAL_ALIGNMENT_CENTER,104,18,tint if active else Color("b5b3d2"))
		draw_rect(Rect2(x+1,34,102,active_thickness(active)),tint)
	if wind_start > 0:
		draw_rect(Rect2(20+wind_start*1.04,41,62.4,85),Color("54ffaf55" if wind_start==240 else "ff813c40"))
	for i in range(5,-1,-1):
		var y = 49+i*14
		draw_line(Vector2(20,y),Vector2(436,y),Color("534e70"),1)
		var center = Vector2(20+distances[i]*1.04,y)
		if i==0: draw_circle(center,8,Color.WHITE)
		draw_circle(center,6 if i==0 else 4,Color(colors[i]))

func active_thickness(active):
	return 5 if active else 1
