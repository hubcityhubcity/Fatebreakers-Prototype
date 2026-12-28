extends Node3D

const STAGES = ["RUN","CLIMB","SWIM","FLY"]
const COLORS = ["ff315d","4af4ee","ffaa55","cd8aff","72adff","f4f5ff"]
const SPEED = [6.0,6.32,6.21,6.1,5.92,5.8]
var dist = [0.,0.,0.,0.,0.,0.]
var fighters = []
var results = []
var camera = Camera3D.new()
var title = Label.new()
var action = Button.new()
var running = false
var used = false
var boost = 0.
var surge = false
var reveal = 0.
var awakened = false
var test = "--test" in OS.get_cmdline_user_args()

func box(parent, size, pos, color):
	var obj = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	obj.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	obj.material_override = mat
	parent.add_child(obj)
	obj.position = pos
	return obj

func point(d):
	return Vector3(0,clampf(d-100,0,100)*0.7+maxf(0,d-300)*0.35,-d)

func _ready():
	awakened = not test and FileAccess.file_exists("user://limit.save")
	add_child(camera)
	for s in 4:
		var a = point(s*100)
		var b = point(s*100+100)
		var track = box(self,Vector3(16,.2,a.distance_to(b)),(a+b)/2-Vector3.UP*.11,["29224d","483370","105477","382868"][s])
		track.rotation.x = atan2(b.y-a.y,100)
		for lane in 7:
			box(track,Vector3(.045,.02,a.distance_to(b)),Vector3((lane-3)*2.5,.11,0),"8270c5")
	for i in 41:
		for side in [-1,1]:
			box(self,Vector3(.2,4,.3),point(i*10)+Vector3(side*8,2,0),"ad74ff" if i%10 else "ffda87")
		if i%10==0:
			box(self,Vector3(16,.2,.25),point(i*10)+Vector3.UP*4,"ffda87")
	for i in 6:
		var f = Node3D.new()
		add_child(f)
		fighters.append(f)
		box(f,Vector3(.7,.86,.45),Vector3.UP*1.13,COLORS[i])
		box(f,Vector3(.53,.54,.53),Vector3.UP*1.85,"ead6c9")
		box(f,Vector3(.58,.27,.6),Vector3.UP*2.06,"18132c")
		for side in [-1,1]:
			box(f,Vector3(.25,.8,.28),Vector3(side*.19,.41,0),"100d27")
			box(f,Vector3(.19,.75,.24),Vector3(side*.46,1.17,0),COLORS[i])
	var hud = CanvasLayer.new()
	add_child(hud)
	hud.add_child(title)
	title.position = Vector2(48,38)
	title.add_theme_font_size_override("font_size",32)
	title.text = "FATEBREAKERS    /    ASCENSION TRIAL   01\nYou are red"
	hud.add_child(action)
	action.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action.offset_left = -440
	action.offset_right = -56
	action.offset_top = -150
	action.offset_bottom = -50
	action.add_theme_font_size_override("font_size",26)
	action.pressed.connect(press)
	action.text = "START TRIAL"
	render_race()
	if test:
		press()
		for i in 6000:
			step(.016)
		assert(results.size()==6 and surge and awakened and not used)
		press()
		press()
		for i in 6000:
			step(.016)
		assert(results.size()==6 and not surge and used)
		awakened = false
		press()
		press()
		for i in 6000:
			step(.016)
		assert(results[0]==0 and not awakened)
		print("PASS: finish, first surge, retry without surge")
		get_tree().quit()

func press():
	if running:
		if not used and reveal<=0:
			used = true
			boost = 5.
			action.disabled = true
		return
	dist.fill(0.)
	results.clear()
	running = true
	used = false
	boost = 0.
	surge = false
	action.text = "CRIMSON OVERDRIVE"

func step(dt):
	if not running: return
	if reveal>0:
		reveal -= dt
		if reveal<=0: action.disabled = used
		return
	for i in 6:
		if dist[i]>=400: continue
		var speed = SPEED[i]
		if i==0:
			if boost>0: speed *= 1.85
			if surge: speed *= 1.45
		dist[i] = minf(400,dist[i]+speed*dt)
		if dist[i]>=400: results.append(i)
	boost = maxf(0,boost-dt)
	var place = 1
	for d in dist:
		if d>dist[0]: place += 1
	if not awakened and dist[0]>=300 and place>1:
		awakened = true
		surge = true
		reveal = 2.5
		action.disabled = true
		title.text = "YOU HAVE DEFIED FATE\nLIMIT BREAKER"
		if not test:
			var save = FileAccess.open("user://limit.save",FileAccess.WRITE)
			if save: save.store_8(1)
		return
	title.text = "%s   /   %d m   /   #%d    %s" % [STAGES[mini(3,int(dist[0]/100))],dist[0],results.find(0)+1 if results.has(0) else place,"SURGE" if surge else ""]
	if used: action.text = "%.1f s" % boost if boost>0 else "OVERDRIVE SPENT"
	if results.size()==6:
		running = false
		action.disabled = false
		action.text = "RACE AGAIN"
		title.text = "FINISH    /    YOU PLACED #%d" % (results.find(0)+1)

func render_race():
	for i in 6:
		var f = fighters[i]
		f.position = point(dist[i])+Vector3.RIGHT*([2,0,1,3,4,5][i]-2.5)*2.5
		f.rotation.x = -1.15 if dist[i]>=200 else -.16
		for j in 4:
			f.get_child(3+j).rotation.x = sin(dist[i]*2)*.8*(1 if j in [0,3] else -1)
	var p = point(dist[0])
	camera.position = p+Vector3(0,8,13)
	camera.look_at(p+Vector3(0,3,-6))
	if reveal>0:
		var target = fighters[0].position+Vector3.UP
		camera.position = target+Vector3(3*sin(reveal*2),1,3*cos(reveal*2))
		camera.look_at(target)

func _physics_process(dt):
	step(dt)
	render_race()
