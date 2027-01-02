extends Node3D

const FighterRig = preload("res://fighter.gd")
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

var replay = Button.new()
var frames = []
var cursor = -1
var cinematic = preload("res://awakening.gd").new()
var previewing = false

const SKILLS = ["Speed", "Strength", "Endurance", "Agility", "Willpower"]
const EFFECTS = ["Run", "Climb", "Swim", "Fly", "Overdrive"]
const CAP = 10
var ranks = [0,0,0,0,0]
var finishes = 0
var training = VBoxContainer.new()
var summary = Label.new()
var choices = []
var profile_path = "user://training.cfg"

# Offline debug saves only. The check digits detect typos, not cheating.
var rebuild = preload("res://rebuild.gd").new()
var edit_stats = Button.new()
var transfer = Button.new()
var overlay = ColorRect.new()
var entry = LineEdit.new()
var notice = Label.new()
var restore = Button.new()
var copy = Button.new()

# Fixed slots for calm, early wind, late wind and undertow. Zero means no ranked run.
const RECORD_KEYS = ["0","140","310","240"]

func pack_records():
	if splits.best.is_empty(): return ""
	var data = ""
	for key in RECORD_KEYS:
		if key=="240" and not splits.best.has(key): break
		if not splits.best.has(key):
			data += "0".repeat(24)
			continue
		for seconds in splits.best[key]:
			data += "%06d" % clampi(roundi(seconds*1000),1,119999)
	return data

func unpack_records(data):
	if typeof(data)!=TYPE_STRING or data.length() not in [72,96]: return {}
	var records = {}
	for slot in (4 if data.length()==96 else 3):
		var block = data.substr(slot*24,24)
		if block=="0".repeat(24): continue
		var values = []
		for i in 4:
			var field = block.substr(i*6,6)
			var ms = int(field)
			if ms<1 or ms>=120000 or field!="%06d" % ms: return {}
			values.append(ms/1000.)
		records[RECORD_KEYS[slot]] = values
	return records

func profile_code():
	var records = pack_records()
	var body = ("FB1-" if records.is_empty() else "FB3-" if records.length()==96 else "FB2-") + str(finishes) + "-"
	for rank in ranks:
		body += "%02d" % rank
	body += "-%d" % int(awakened)
	if not records.is_empty(): body += "-" + records
	return body + "-%04d" % (body.hash() % 10000)

# Keep race checkpoint identity independent of cosmetic edits.
func look_prefix(value: int) -> String:
	if value>=FighterRig.TEXTURE_STEP: return "FB12-%08d-" % value
	if value>=FighterRig.BASE_LOOKS: return "FB11-%08d-" % value
	if value>=23328: return "FB10-%05d-" % value
	if value>=11664: return "FB9-%05d-" % value
	if value>=5832: return "FB8-%05d-" % value
	if value>=1944: return "FB7-%04d-" % value
	if value>=648: return "FB6-%04d-" % value
	return "%s-%03d-" % ["FB4" if value<216 else "FB5",value]

func transfer_code():
	var body = look_prefix(appearance)+profile_code()
	return body + "-%04d" % (body.hash() % 10000)

func empty_profile():
	return finishes == 0 and not awakened and frames.is_empty() and memory_frames.is_empty()

func import_code(raw):
	if running or cursor >= 0 or not empty_profile(): return false
	var code = raw.strip_edges().to_upper()
	var incoming = appearance
	if code.begins_with("FB12-") or code.begins_with("FB11-") or code.begins_with("FB10-") or code.begins_with("FB4-") or code.begins_with("FB5-") or code.left(4) in ["FB6-","FB7-","FB8-","FB9-"]:
		if code.length()<14 or code.length()>160: return false
		var body = code.left(-5)
		if code!=body+"-%04d" % (body.hash() % 10000): return false
		incoming = int(body.get_slice("-",1))
		if incoming<0 or incoming>=FighterRig.LOOK_COUNT or not body.begins_with(look_prefix(incoming)): return false
		code = body.substr(look_prefix(incoming).length())
	var parts = code.split("-")
	var records = {}
	if parts.size()==6 and parts[0] in ["FB2","FB3"]:
		records = unpack_records(parts[4])
		if records.is_empty(): return false
	elif parts.size()!=5 or parts[0]!="FB1": return false
	if parts[1].length()>9 or parts[2].length()!=10: return false
	if not parts[1].is_valid_int() or not parts[2].is_valid_int() or parts[3] not in ["0","1"]: return false
	var count = int(parts[1])
	if count < 1 or records.size()>count or not splits.best.is_empty(): return false
	var values = []
	var spent = 0
	for i in 5:
		var value = int(parts[2].substr(i*2,2))
		if value < 0 or value > CAP: return false
		values.append(value)
		spent += value
	if spent > count: return false
	var prior = ranks
	splits.best = records
	finishes = count
	ranks = values
	awakened = parts[3]=="1"
	var old_look = appearance
	appearance = incoming
	if profile_code()!=code or not save_training():
		appearance = old_look
		splits.best = {}
		finishes = 0
		ranks = prior
		awakened = false
		return false
	apply_look(appearance)
	refresh_training()
	show_course()
	show_clips()
	render_race()
	return true

func edit_training():
	if selector.visible or running or cursor>=0 or overlay.visible or finishes<1: return
	rebuild.begin(ranks,mini(finishes,CAP*5))

func commit_training(values):
	if not rebuild.visible or running or cursor>=0 or overlay.visible: return
	if values.size()!=5 or not values.all(func(v): return typeof(v)==TYPE_INT and v>=0 and v<=CAP): return
	var prior = ranks
	ranks = values.duplicate()
	if points()<0 or not save_training():
		ranks = prior
		rebuild.status.text = "Could not save. Your previous training is unchanged."
		return
	refresh_training()
	rebuild.hide()

func open_profile():
	if selector.visible or rebuild.visible: return
	if running or cursor>=0: return
	entry.editable = empty_profile()
	entry.text = "" if entry.editable else transfer_code()
	restore.visible = entry.editable
	copy.visible = not entry.editable
	notice.text = "Paste a code before your first race." if entry.editable else "Copy progress, best times and appearance. Replays stay here."
	overlay.show()

func apply_code():
	if not import_code(entry.text):
		notice.text = "Could not restore. Check the code or available storage."
		return
	open_profile()
	notice.text = "Restored %d finishes, %d points and %d records." % [finishes,points(),splits.best.size()]

func setup_profile(hud):
	hud.add_child(transfer)
	transfer.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	transfer.offset_left = -232
	transfer.offset_right = -56
	transfer.offset_top = 150
	transfer.offset_bottom = 238
	transfer.text = "TRANSFER"
	transfer.add_theme_font_size_override("font_size",22)
	transfer.pressed.connect(open_profile)
	hud.add_child(edit_stats)
	edit_stats.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	edit_stats.offset_left = -426
	edit_stats.offset_right = -242
	edit_stats.offset_top = 150
	edit_stats.offset_bottom = 238
	edit_stats.text = "REBUILD"
	edit_stats.add_theme_font_size_override("font_size",22)
	edit_stats.pressed.connect(edit_training)
	edit_stats.disabled = finishes<1
	hud.add_child(rebuild)
	rebuild.build(SKILLS,EFFECTS,CAP)
	rebuild.submitted.connect(commit_training)
	hud.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color("120c28fa")
	var panel = VBoxContainer.new()
	overlay.add_child(panel)
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.offset_left = -490
	panel.offset_right = 490
	panel.offset_top = 36
	panel.add_theme_constant_override("separation",18)
	var heading = Label.new()
	heading.text = "FATEBREAKERS    /    OFFLINE PROFILE"
	heading.add_theme_font_size_override("font_size",30)
	panel.add_child(heading)
	panel.add_child(notice)
	notice.add_theme_font_size_override("font_size",24)
	panel.add_child(entry)
	entry.placeholder_text = "Paste a profile code (FB1–FB12)"
	entry.max_length = 160
	entry.custom_minimum_size.y = 80
	entry.add_theme_font_size_override("font_size",30)
	var row = HBoxContainer.new()
	panel.add_child(row)
	var close = Button.new()
	for button in [copy,restore,close]:
		row.add_child(button)
		button.custom_minimum_size.y = 90
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size",24)
	copy.text = "COPY CODE"
	copy.pressed.connect(func():
		if entry.editable: return
		DisplayServer.clipboard_set(entry.text)
		notice.text = "Keep a copy in your notes before changing installs.")
	restore.text = "RESTORE"
	restore.pressed.connect(apply_code)
	close.text = "BACK"
	close.pressed.connect(overlay.hide)
	overlay.hide()

func points():
	return mini(finishes, CAP * 5) - ranks.reduce(func(a,b): return a+b,0)

func read_training():
	if load_snapshot(profile_path): return true
	return load_snapshot(profile_path + ".bak")

func load_snapshot(path):
	var cfg = ConfigFile.new()
	if cfg.load(path) != OK: return false
	var count = cfg.get_value("trial","finishes",-1)
	var values = cfg.get_value("trial","ranks",[])
	if typeof(count) != TYPE_INT or count < 0: return false
	if typeof(values) != TYPE_ARRAY or values.size() != 5: return false
	var spent = 0
	for value in values:
		if typeof(value) != TYPE_INT or value < 0 or value > CAP: return false
		spent += value
	if spent > count: return false
	var flag = cfg.get_value("trial","awakened",false)
	if typeof(flag)!=TYPE_BOOL: return false
	var look = cfg.get_value("trial","appearance",appearance)
	if typeof(look)==TYPE_INT and look>=0 and look<FighterRig.LOOK_COUNT: appearance = look
	# Restore missing records from the atomic profile snapshot.
	var records = unpack_records(cfg.get_value("trial","records",""))
	splits.best.merge(records,false)
	awakened = awakened or flag
	finishes = count
	ranks = values
	return true

func save_training():
	var cfg = ConfigFile.new()
	cfg.set_value("trial","appearance",appearance)
	cfg.set_value("trial","records",pack_records())
	cfg.set_value("trial","finishes",finishes)
	cfg.set_value("trial","ranks",ranks)
	cfg.set_value("trial","awakened",awakened)
	var file = ProjectSettings.globalize_path(profile_path)
	if cfg.save(file+".tmp") != OK: return false
	if DirAccess.rename_absolute(file+".tmp",file) != OK: return false
	# Preserve a verified second copy for a damaged primary on the next launch.
	if cfg.save(file+".bak.tmp") == OK:
		DirAccess.rename_absolute(file+".bak.tmp",file+".bak")
	return true

func train(index):
	if selector.visible or overlay.visible or rebuild.visible: return
	if running or cursor >= 0 or points() <= 0 or ranks[index] >= CAP: return
	ranks[index] += 1
	if not save_training():
		ranks[index] -= 1
		summary.text = "Save failed. Point refunded."
		return
	refresh_training()

func refresh_training():
	summary.text = "TRAIN    /    %d finishes     •     %d points available     •     Tap a stat to spend 1" % [finishes,points()]
	if points() == 0:
		summary.text = "TRAIN    /    %d finishes     •     %s" % [finishes, "All stats maxed" if finishes >= 50 else "Finish a trial to earn 1 point"]
	for i in 5:
		var effect = "+%.1f s" % (ranks[i]*.2) if i == 4 else "+%d%%" % (ranks[i]*2)
		choices[i].text = "%s  %d\n%s  %s" % [SKILLS[i],ranks[i],EFFECTS[i],effect]
		choices[i].disabled = points() == 0 or ranks[i] >= CAP

func setup_training(hud):
	if test:
		profile_path = "user://automation-training.cfg"
	else:
		appearance = read_look() # Legacy two-byte file, superseded by the profile.
		read_training()
	hud.add_child(training)
	training.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	training.offset_left = 56
	training.offset_right = -56
	training.offset_top = -316
	training.offset_bottom = -170
	training.add_child(summary)
	summary.add_theme_font_size_override("font_size",24)
	summary.add_theme_constant_override("outline_size",6)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	training.add_child(row)
	for i in 5:
		var button = Button.new()
		button.custom_minimum_size.y = 98
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size",21)
		button.add_theme_color_override("font_disabled_color",Color("cec4ee"))
		button.pressed.connect(train.bind(i))
		row.add_child(button)
		choices.append(button)
	refresh_training()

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

const SKY_START = 310
const SKY_UNLOCK = 30
const SKY_SPEEDS = [6.,8.05,7.81,7.54,7.31,7.12]
const TIDE_UNLOCK = 40
const TIDE_SPEEDS = [6.,8.65,8.35,8.02,7.8,7.5]
var tide = false
var sky = false
var playback_wind = 0
var storm = false

func wind_start():
	return 240 if tide else SKY_START if sky else (140 if storm else 0)

func place_gates(start):
	gates.visible = start > 0
	for i in gates.get_child_count():
		var marker = gates.get_child(i)
		marker.material_override.albedo_color = Color("54ffaf" if start==240 else "ffb045" if marker.mesh.size.x>1 else "ff814b")
		var distance = marker.get_meta("distance")
		marker.position = point(start + distance - 140) + marker.get_meta("offset")

var course = Button.new()
var gates = Node3D.new()
var splits = preload("res://splits.gd").new()
var race_time = 0.0
var player_time = 0.0

# Use the same per-stage precision as FB2, including at a medal boundary.
const GOLD_MS = {"0":60000,"140":56000,"310":52000,"240":51000}
var mastery = Label.new()
var ribbons = []

var clock_label = Label.new()
var pace_label = Label.new()
var last_checkpoint = -1
var last_tenth = -1

# Live telemetry only. Saved highlights keep their original text protocol.
class RacePanel extends Control:
	var place := 0
	var meters := -1
	var terrain := ""
	var state := ""
	var hazard := ""
	var accent := Color.WHITE

	func refresh(rank: int, d: int, stage: String, power: String, warning: String, color: Color):
		if place==rank and meters==d and state==power and hazard==warning: return
		place = rank
		meters = d
		terrain = stage
		state = power
		hazard = warning
		accent = color
		queue_redraw()

	func _draw():
		var font := ThemeDB.fallback_font
		draw_colored_polygon([Vector2.ZERO,Vector2(620,0),Vector2(620,74),Vector2(604,90),Vector2(0,90)],Color("100e26ed"))
		draw_rect(Rect2(0,0,5,90),accent)
		draw_rect(Rect2(5,0,92,90),Color(accent,.14))
		draw_string(font,Vector2(5,45),"#%d" % place,HORIZONTAL_ALIGNMENT_CENTER,92,34,Color.WHITE)
		draw_string(font,Vector2(5,71),"OF 6",HORIZONTAL_ALIGNMENT_CENTER,92,16,accent)
		draw_string(font,Vector2(116,37),terrain,HORIZONTAL_ALIGNMENT_LEFT,110,25,accent)
		draw_string(font,Vector2(224,37),"%d / 400 m" % meters,HORIZONTAL_ALIGNMENT_LEFT,180,24)
		draw_string(font,Vector2(116,71),state,HORIZONTAL_ALIGNMENT_LEFT,484,19,Color("ffce79") if "SURGE" in state else Color("dbd7f5"))
		if hazard!="":
			draw_string(font,Vector2(394,35),hazard,HORIZONTAL_ALIGNMENT_RIGHT,204,17,Color("ffcb91"))

var dashboard := RacePanel.new()
var drive_styles := []
var drive_state := -1

func setup_dashboard(hud):
	hud.add_child(dashboard)
	dashboard.position = Vector2(48,30)
	dashboard.size = Vector2(620,90)
	dashboard.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dashboard.hide()
	for pair in [["a51440","ff7296"],["123a48","68ffe5"],["312456","bb97ff"],["211e35","675f82"]]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(pair[0])
		style.border_color = Color(pair[1])
		style.border_width_left = 6
		style.border_width_bottom = 3
		style.corner_radius_top_right = 16
		style.corner_radius_bottom_left = 16
		drive_styles.append(style)

func drive_skin(index: int):
	if drive_state==index: return
	drive_state = index
	for key in ["normal","hover","disabled"]:
		if index<0: action.remove_theme_stylebox_override(key)
		else: action.add_theme_stylebox_override(key,drive_styles[index])
	if index<0: action.remove_theme_color_override("font_disabled_color")
	else: action.add_theme_color_override("font_disabled_color",Color("c2bcd9" if index==3 else "ffffff"))

func live_status():
	var d: float = dist[0]
	var stage := mini(3,int(d/100.))
	var rank := results.find(0)+1
	if rank==0:
		rank = 1
		for rival in dist:
			if rival>d: rank+=1
	var warning := ""
	if storm and d<wind_start():
		warning = ("CURRENT" if tide else "WIND")+" IN %d m" % ceili(wind_start()-d)
	elif wind_at(d):
		warning = ("CURRENT BREAK" if tide else "WIND BREAK") if boost>0 else ("UNDERTOW  −50%" if tide else "WIND  −40%")
	var power := "First awakening  •  Trail a rival at or after 300 m"
	if awakened: power = "Limit Breaker  •  Already awakened"
	if surge: power = "LIMIT BREAKER    /    SURGE  +45%"
	if d>=400.: power = "Finished    /    Waiting for the field"
	dashboard.refresh(rank,int(d),STAGES[stage],power,warning,Color(course_map.PALETTE[stage]))
	drive_skin(3 if d>=400. else 2 if boost>0 else 3 if used else 1 if wind_at(d) else 0)
	if d>=400.:
		action.disabled = true
		action.text = "FINISHED"
	elif boost>0:
		action.text = "OVERDRIVE    %.1f s" % (ceilf(boost*10.)*.1)

func setup_pace(hud):
	setup_dashboard(hud)
	for label in [clock_label,pace_label]:
		hud.add_child(label)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_constant_override("outline_size",7)
		label.add_theme_font_size_override("font_size",26)
		label.hide()
	clock_label.position = Vector2(48,131)
	pace_label.position = Vector2(48,173)

func checkpoint_text(current, prior):
	var count = current.size()
	if count==0:
		return "First checkpoint at 100 m" if prior.is_empty() else "Best run    /    100 m in %.3f s" % (splits.elapsed_ms(prior,1)/1000.)
	var elapsed = splits.elapsed_ms(current,count)
	var prefix = "%d m    /    %.3f s" % [count*100,elapsed/1000.]
	if prior.is_empty(): return prefix
	var gap = elapsed-splits.elapsed_ms(prior,count)
	if gap==0: return prefix+"    /    Even with best"
	pace_label.modulate = Color("61e8c1" if gap<0 else "ffaf81")
	return prefix+"    /    %.3f s %s best" % [absi(gap)/1000.,"ahead of" if gap<0 else "behind"]

func update_pace():
	var active = running and reveal<=0 and not surge
	clock_label.visible = active
	pace_label.visible = active
	if not active: return
	var count = splits.times.size()
	var elapsed = player_time if count==4 else race_time
	var tenth = floori(elapsed*10)
	if last_tenth==tenth and last_checkpoint==count: return
	var key = str(wind_start())
	last_tenth = tenth
	if count==4:
		clock_label.text = "FINISHED    /    "+("GOLD" if splits.elapsed_ms(splits.times,4)<=GOLD_MS[key] else "Awaiting field")
	else:
		var remaining = GOLD_MS[key]/1000. - elapsed
		var goal = "Gold time passed" if remaining<0 else "%.1f s left for gold" % remaining
		clock_label.text = "%.1f s    /    %s" % [elapsed,goal]
	if last_checkpoint!=count:
		last_checkpoint = count
		pace_label.modulate = Color.WHITE
		pace_label.text = checkpoint_text(splits.times,splits.best.get(key,[]))

func setup_mastery(hud):
	setup_pace(hud)
	hud.add_child(mastery)
	mastery.position = Vector2(48,174)
	mastery.add_theme_constant_override("outline_size",6)
	mastery.add_theme_font_size_override("font_size",22)
	mastery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var player = fighters[0]
	for index in RECORD_KEYS.size():
		var ribbon = player.trial_ribbon(index,Color(["ffce50","bf89ff","67f6ff","54ffaf"][index]))
		ribbons.append(ribbon)

func best_ms(key):
	if not splits.best.has(key): return -1
	return splits.elapsed_ms(splits.best[key],4)

func has_gold(key):
	var ms = best_ms(key)
	return ms>=0 and ms<=GOLD_MS[key]

func refresh_mastery():
	var count = 0
	for i in RECORD_KEYS.size():
		ribbons[i].visible = has_gold(RECORD_KEYS[i])
		if ribbons[i].visible: count += 1
	var key = str(wind_start())
	var pb = best_ms(key)
	var record = "No ranked time" if pb<0 else "Best %.3f s" % (pb/1000.)
	var target = "GOLD EARNED" if has_gold(key) else "Gold at %.3f s" % (GOLD_MS[key]/1000.)
	mastery.text = "%s    /    %s    /    %d of 4 ribbons" % [record,target,count]
	mastery.text += "\n" + ("All trial ribbons earned" if count==4 else "Beat or match gold without a Surge to earn a collar ribbon.")
	mastery.modulate = Color("ffdb78" if has_gold(key) else "e0dbff")
	mastery.show()

func setup_course(hud):
	setup_mastery(hud)
	add_child(gates)
	for d in range(140,201,10):
		for side in [-1,1]:
			for n in 2:
				var bar = box(gates,Vector3(.20,.18,1.55),point(d)+Vector3(7.4*side,1.4+n*.68,0),"ff814b")
				bar.rotation.x = -.5 if n==0 else .5
		if d==140 or d==200:
			box(gates,Vector3(16,.12,.4),point(d)+Vector3.UP*.12,"ffb045")
	for marker in gates.get_children():
		var d = roundi(100.+100.*(-marker.position.z-100.)/FighterRig.WALL_DEPTH)
		marker.set_meta("distance",d)
		marker.set_meta("offset",marker.position-point(d))
	hud.add_child(course)
	course.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	course.offset_left = -426
	course.offset_right = -56
	course.offset_top = 38
	course.offset_bottom = 136
	course.add_theme_font_size_override("font_size",23)
	course.pressed.connect(open_selector)
	show_course()

func show_course():
	refresh_mastery()
	edit_stats.disabled = finishes<1
	edit_stats.show()
	transfer.show()
	course.show()
	place_gates(wind_start())
	course.text = "CHOOSE TRIAL    /    %02d" % (selected_trial()+1)

const UNLOCK_AT = [0,1,SKY_UNLOCK,TIDE_UNLOCK]
const TRIAL_NAMES = ["ASCENSION","HEADWIND","SKYBREAK","UNDERTOW"]
const CONDITIONS = ["Open course   •   No wind","Climb   •   140–200 m headwind","Flight   •   310–370 m headwind","Swim   •   240–300 m current"]
var selector = ColorRect.new()
var cards = []
var dismiss = Button.new()
var menu_title = Label.new()

func selected_trial():
	return RECORD_KEYS.find(str(wind_start()))

# Cosmetic digits are independent of player lane, save ranks and movement.
const LOOK_PATH = "user://appearance.bin"
const HAIR = ["Short coils","Rounded afro","Low fade","Locs","Braided rows","High puffs",
	"Straight bob","Side sweep","Loose waves","Curly fringe","High ponytail","Twisted knot"]
var appearance := 0
var wearing := 0
var draft := 0
var clip_looks := {}
var clip_agility := {}
var replay_agility := 0
var customize := Button.new()
var wardrobe := CanvasLayer.new()
var portrait_cam := Camera3D.new()
var look_buttons := []
var model: Node3D
var angle_index := 0
var save_look := Button.new()
var cancel_look := Button.new()

func read_look() -> int:
	var f := FileAccess.open(LOOK_PATH,FileAccess.READ)
	if not f or f.get_length()!=2: return 0
	var value := f.get_8()
	return value if value<216 and f.get_8()==255-value else 0

func apply_look(value: int):
	if wearing==value: return
	var player = FighterRig.new()
	player.build(COLORS[0],0,value)
	player.build_mantle()
	for ribbon in ribbons: ribbon.reparent(player.scarf,false)
	fighters[0].free()
	fighters[0] = player
	add_child(player)
	wearing = value

var palette := GridContainer.new()
var swatches := []
# Display by shade, independent of the saved indices.
const SHADE_ORDER = [6,7,5,1,3,8,0,9,2,10,4,11,12,13,14,15,16,17]

func setup_palette():
	wardrobe.add_child(palette)
	palette.columns = 9
	palette.set_anchors_preset(Control.PRESET_CENTER)
	palette.offset_left = -596
	palette.offset_top = 194
	palette.add_theme_constant_override("h_separation",6)
	palette.add_theme_constant_override("v_separation",6)
	for tone in SHADE_ORDER:
		var b := Button.new()
		b.custom_minimum_size = Vector2(54,54)
		b.focus_mode = Control.FOCUS_NONE
		var chip := StyleBoxFlat.new()
		chip.bg_color = Color(FighterRig.TONES[tone])
		chip.set_corner_radius_all(12)
		chip.set_border_width_all(2)
		chip.border_color = Color("383345")
		for state in ["normal","hover","pressed","hover_pressed"]:
			b.add_theme_stylebox_override(state,chip)
		b.add_theme_color_override("font_color",Color.WHITE if chip.bg_color.get_luminance()<.54 else Color.BLACK)
		b.add_theme_font_size_override("font_size",25)
		b.pressed.connect(select_tone.bind(tone))
		palette.add_child(b)
		swatches.append(b)

func select_tone(tone: int):
	if not wardrobe.visible: return
	draft = FighterRig.with_tone(draft,tone)
	cycle_look(-1)

# A separate page keeps the portrait and touch targets full size.
var hair_row := HBoxContainer.new()
var texture_button := Button.new()

func cycle_texture():
	if not wardrobe.visible or editing_face: return
	draft = (draft+FighterRig.TEXTURE_STEP)%FighterRig.LOOK_COUNT
	cycle_look(-1)

var face_toggle := Button.new()
var detail_buttons := []
var editing_face := false
const DETAILS = [
	["Jaw","Wider","Narrower"],["Cheeks","Broader","Narrower"],
	["Nose","Wider","Narrower"],["Lips","Fuller","Thinner"],
	["Eye spacing","Wider","Closer"]
]

func setup_details(panel):
	face_toggle.custom_minimum_size = Vector2(260,62)
	face_toggle.add_theme_font_size_override("font_size",24)
	face_toggle.pressed.connect(toggle_details)
	for i in 6:
		var button := Button.new()
		button.custom_minimum_size.y = 64
		button.add_theme_font_size_override("font_size",24)
		button.pressed.connect(change_detail.bind(i))
		panel.add_child(button)
		detail_buttons.append(button)

func toggle_details():
	if not wardrobe.visible: return
	editing_face = not editing_face
	angle_index = 0
	cycle_look(-1)

func change_detail(i: int):
	if not wardrobe.visible or not editing_face: return
	if i==5:
		draft = (draft/FighterRig.TEXTURE_STEP)*FighterRig.TEXTURE_STEP+draft%FighterRig.BASE_LOOKS
	else:
		var step: int = FighterRig.BASE_LOOKS*FighterRig.DIGITS[i]
		draft += step*(-2 if (draft/step)%3==2 else 1)
	cycle_look(-1)

func refresh_details():
	hair_row.visible = not editing_face
	face_toggle.text = "‹  APPEARANCE" if editing_face else "FACE DETAILS  ›"
	for i in look_buttons.size():
		look_buttons[i].visible = not editing_face or i==3
	for b in detail_buttons: b.visible = editing_face
	if not editing_face: return
	for i in DETAILS.size():
		var choice: int = (draft/FighterRig.BASE_LOOKS/FighterRig.DIGITS[i])%3
		var label: String = "Original" if choice==0 else DETAILS[i][choice]
		detail_buttons[i].text = "%s    •    %s    ›" % [DETAILS[i][0],label]
	detail_buttons[5].text = "Reset face details"

func setup_wardrobe():
	customize.text = "APPEARANCE"
	customize.add_theme_font_size_override("font_size",25)
	customize.pressed.connect(edit_look)
	add_child(wardrobe)
	wardrobe.layer = 5
	setup_palette()
	wardrobe.hide()
	add_child(portrait_cam)
	portrait_cam.fov = 34.
	portrait_cam.far = 6.
	portrait_cam.position = Vector3(-.62,500.64,-2.15)
	portrait_cam.rotation.y = PI
	var panel := VBoxContainer.new()
	wardrobe.add_child(panel)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = 0
	panel.offset_right = 530
	panel.offset_top = -316
	panel.offset_bottom = 316
	panel.add_theme_constant_override("separation",7)
	var bar := HBoxContainer.new()
	panel.add_child(bar)
	var heading := Label.new()
	heading.text = "YOUR RACER\nCosmetic only"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size",22)
	bar.add_child(heading)
	bar.add_child(face_toggle)
	for i in 8:
		var button := Button.new()
		button.custom_minimum_size.y = 54
		button.add_theme_font_size_override("font_size",24)
		button.pressed.connect(cycle_look.bind(i))
		look_buttons.append(button)
		if i==1:
			panel.add_child(hair_row)
			hair_row.add_theme_constant_override("separation",8)
			hair_row.add_child(button)
			hair_row.add_child(texture_button)
			for control in [button,texture_button]:
				control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				control.add_theme_font_size_override("font_size",21)
			texture_button.pressed.connect(cycle_texture)
		else:
			panel.add_child(button)
	panel.move_child(look_buttons[7],1)
	setup_details(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	panel.add_child(row)
	for b in [cancel_look,save_look]:
		row.add_child(b)
		b.custom_minimum_size.y = 86
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",24)
	cancel_look.text = "CANCEL"
	cancel_look.pressed.connect(close_look.bind(false))
	save_look.pressed.connect(close_look.bind(true))

func edit_look():
	if running or cursor>=0 or not selector.visible or wardrobe.visible: return
	draft = appearance
	editing_face = false
	angle_index = 0
	save_look.text = "SAVE"
	selector.get_parent().hide()
	wardrobe.show()
	get_tree().quit_on_go_back = false
	portrait_cam.make_current()
	cycle_look(-1)

var demo_distance := 0.
var show_stride := false

func preview_stride(dt: float):
	demo_distance = fposmod(demo_distance+dt*5.,FighterRig.RUN_CYCLE)
	model.position = Vector3(0,499.07,0)
	model.pose(12.+demo_distance,0.)
	model.rotation.y = [0.,1.25,PI,-1.25][angle_index]

func cycle_look(index: int):
	if not wardrobe.visible: return
	if index==3:
		angle_index = (angle_index+1)%4
	else:
		show_stride = index>=4
		portrait_cam.position = Vector3(-1.18,500.12,-4.55) if show_stride else Vector3(-.62,500.64,-2.15)
		if index==7:
			draft = (draft/11664)*11664+(draft+5832)%11664
		elif index==6:
			draft = (draft/5832)*5832+(draft+1944)%5832
		elif index==5:
			draft = (draft/1944)*1944+(draft+648)%1944
		elif index==4:
			draft = (draft/648)*648+(draft+216)%648
		elif index==1:
			# Preserve every legacy ID by storing six extra cuts above both models.
			var cut := (FighterRig.hair_index(draft)+1)%HAIR.size()
			draft = (draft/23328)*23328+draft%11664-6*((draft/6)%6)+6*(cut%6)+11664*(cut/6)
		elif index==2:
			draft = FighterRig.with_tone(draft,(FighterRig.tone_index(draft)+1)%FighterRig.TONES.size())
		elif index==0:
			draft += -5 if draft%6==5 else 1
		if is_instance_valid(model): model.free()
		model = FighterRig.new()
		model.build(COLORS[0],0,draft)
		add_child(model)
		model.position = Vector3(0,500,0)
	if not show_stride: portrait_cam.position.y = 500.64+model.rise
	model.rotation.y = [0.,.8,PI,-.8][angle_index]
	look_buttons[0].text = "Face    %d / 6     ›" % (draft%6+1)
	texture_button.text = "Texture   %s   ›" % FighterRig.TEXTURES[draft/FighterRig.TEXTURE_STEP]
	look_buttons[1].text = "Hair   %s   ›" % HAIR[FighterRig.hair_index(draft)]
	var tone := FighterRig.tone_index(draft)
	refresh_details()
	palette.visible = not show_stride and not editing_face
	for i in swatches.size():
		swatches[i].text = "✓" if SHADE_ORDER[i]==tone else ""
	look_buttons[2].text = "Skin tone    %d / 18     ›" % (tone+1)
	look_buttons[4].text = "Run style    %s     ›" % ["Balanced","Drive","Glide"][(draft/216)%3]
	look_buttons[5].text = "Build    %s     ›" % ["Classic","Lean","Broad"][(draft/648)%3]
	look_buttons[6].text = "Height    %s     ›" % ["Standard","Short","Tall"][(draft/1944)%3]
	look_buttons[7].text = "Model    %s     ›" % ("Female" if draft%11664>=5832 else "Male")
	if show_stride: preview_stride(0.)
	look_buttons[3].text = "Rotate    •    " + ["Front","Left","Back","Right"][angle_index]

func close_look(commit: bool):
	if not wardrobe.visible: return
	if commit:
		var previous = appearance
		appearance = draft
		if not save_training():
			appearance = previous
			save_look.text = "SAVE FAILED"
			return
		apply_look(appearance)
	model.free()
	camera.make_current()
	wardrobe.hide()
	selector.get_parent().show()
	get_tree().quit_on_go_back = true
	render_race()

func setup_selector(hud):
	hud.add_child(selector)
	selector.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	selector.color = Color("100c21fa")
	selector.hide()
	var panel = VBoxContainer.new()
	selector.add_child(panel)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -550
	panel.offset_right = 550
	panel.offset_top = -304
	panel.offset_bottom = 304
	panel.add_theme_constant_override("separation",16)
	panel.add_child(menu_title)
	menu_title.add_theme_font_size_override("font_size",32)
	menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",16)
	grid.add_theme_constant_override("v_separation",16)
	panel.add_child(grid)
	for i in RECORD_KEYS.size():
		var card = Button.new()
		grid.add_child(card)
		card.custom_minimum_size = Vector2(542,204)
		card.add_theme_font_size_override("font_size",24)
		card.add_theme_color_override("font_disabled_color",Color("b6b0cc"))
		card.pressed.connect(choose_trial.bind(i))
		cards.append(card)
	var row = HBoxContainer.new()
	panel.add_child(row)
	row.add_theme_constant_override("separation",16)
	for b in [dismiss,customize,practice_button,graphics_button]:
		row.add_child(b)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup_drill()
	graphics_button.text = "GRAPHICS TEST"
	graphics_button.add_theme_font_size_override("font_size",25)
	graphics_button.pressed.connect(start_graphics)
	hud.add_child(diagnostics)
	diagnostics.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	diagnostics.offset_left = 235
	diagnostics.offset_top = -148
	diagnostics.offset_bottom = -50
	diagnostics.add_theme_font_size_override("font_size",27)
	diagnostics.add_theme_constant_override("outline_size",7)
	diagnostics.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diagnostics.hide()
	dismiss.custom_minimum_size.y = 96
	dismiss.add_theme_font_size_override("font_size",25)
	dismiss.text = "BACK"
	dismiss.pressed.connect(selector.hide)

func open_selector():
	if running or cursor>=0 or overlay.visible or rebuild.visible: return
	menu_title.text = "ASCENSION TRIALS    /    %d finishes" % finishes
	for i in cards.size():
		var key = RECORD_KEYS[i]
		var card = cards[i]
		var pb = best_ms(key)
		var left = UNLOCK_AT[i]-finishes
		card.disabled = left>0
		var state = "SELECTED" if i==selected_trial() else "SELECT"
		if left>0: state = "LOCKED"
		var detail = "No ranked time" if pb<0 else "Best %.3f s" % (pb/1000.)
		if left>0:
			detail = "Finish 1 more race" if left==1 else "Finish %d more races" % left
		elif has_gold(key):
			detail += "    •    Ribbon earned"
		elif pb>=0:
			detail += "    •    %.3f s to gold" % ((pb-GOLD_MS[key])/1000.)
		card.text = "%02d    %s    /    %s\n%s\nGold %.3f s\n%s" % [i+1,TRIAL_NAMES[i],state,CONDITIONS[i],GOLD_MS[key]/1000.,detail]
		card.modulate = Color("ffdc88") if has_gold(key) else (Color("c9afff") if i==selected_trial() else Color.WHITE)
	selector.show()

func choose_trial(index):
	if not selector.visible or running or cursor>=0: return
	if index<0 or index>=cards.size() or finishes<UNLOCK_AT[index]: return
	selector.hide()
	if index==selected_trial(): return
	storm = index!=0
	sky = index==2
	tide = index==3
	splits.reset()
	show_course()
	title.text = "02    /    HEADWIND\n140–200 m   •   Overdrive cuts through wind" if storm else "01    /    ASCENSION\nYou are red"

	if tide:
		title.text = "04    /    UNDERTOW\nSwim current   •   240–300 m   •   −50%"
	elif sky:
		title.text = "03    /    SKYBREAK\nFlight headwind   •   310–370 m"
		if finishes<TIDE_UNLOCK: title.text += "\nUndertow unlocks at 40 finishes"
	elif storm and finishes < SKY_UNLOCK:
		title.text += "\nSkybreak unlocks at 30 finishes"

# Exercise the same selection path for sequential simulation tests.
func switch_course():
	open_selector()
	var next = (selected_trial()+1)%cards.size()
	choose_trial(0 if cards[next].disabled else next)

func wind_at(d):
	return storm and d>=wind_start() and d<wind_start()+60

func time_trial(trigger):
	press()
	while running:
		if not used and dist[0]>=trigger: press()
		advance(1./60)
	return [results.find(0)+1,player_time]

var course_map = preload("res://course_map.gd").new()

# One instanced draw per stage for repeating track marks.
var rung_frames = []
var ledge_bounds = []
var district_triangles = []
func stage_marks(track, stage, length):
	if stage==2:
		build_water(track)
		return
	build_cliff(track,length)
	var marks = MultiMesh.new()
	marks.transform_format = MultiMesh.TRANSFORM_3D
	marks.mesh = grip_mesh()
	var transforms = []
	for i in int(length / FighterRig.RUNG):
		var at = length*.5 - (i+.5)*FighterRig.RUNG
		for lane in 6:
			var x = (lane-2.5)*2.5
			transforms.append(Transform3D(Basis.from_scale(Vector3(1.13,.10,.31)),Vector3(x,FighterRig.TOP-.05,at)))
	if test:
		var surface = marks.mesh.surface_get_arrays(0)
		var vertices = surface[Mesh.ARRAY_VERTEX]
		var tri_count = surface[Mesh.ARRAY_INDEX].size()/3
		assert(tri_count==10 and tri_count*transforms.size()+672<12*transforms.size())
		for frame in transforms:
			var low = frame*vertices[0]
			var high = frame*vertices[2]
			assert(is_equal_approx(low.y,FighterRig.TOP) and is_equal_approx(high.y,FighterRig.TOP))
			assert(low.x<frame.origin.x-.325 and high.x>frame.origin.x+.325)
			assert(low.z>frame.origin.z and high.z<frame.origin.z)
			assert((frame*vertices[6]).y<.06)
			rung_frames.append(track.global_transform*frame)
		print("PASS: cliff clearance, grip coverage and climb triangles ",tri_count*transforms.size()+672)
	marks.instance_count = transforms.size()
	for i in transforms.size(): marks.set_instance_transform(i,transforms[i])
	var group = MultiMeshInstance3D.new()
	group.multimesh = marks
	track.add_child(group)

# Bake flat-shaded architecture once per district. No per-frame scenery work.
class District:
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	func face(a: Vector3,b: Vector3,c: Vector3,d: Vector3,dye: Color):
		var n := vertices.size()
		vertices.append_array([a,b,c,d])
		colors.append_array([dye,dye,dye,dye])
		indices.append_array([n,n+1,n+2,n,n+2,n+3])

	# Vertical prism with independently tapered footprint and crown.
	func pillar(center: Vector3, size: Vector3, dye: Color, bottom := 1., top := 1., sides := 4):
		var base := center-Vector3.UP*size.y*.5
		var roof := center+Vector3.UP*size.y*.5
		var scale_factor := .5/cos(PI/sides)
		for i in sides:
			var a := (2*i-1)*PI/sides
			var b := (2*i+1)*PI/sides
			var u := Vector3(cos(a),0,sin(a))*size*scale_factor
			var v := Vector3(cos(b),0,sin(b))*size*scale_factor
			face(base+u*bottom,base+v*bottom,roof+v*top,roof+u*top,dye.darkened(.24-.17*cos(a+.4)))
			# Cool shadow at the base, warm reflected light at the eave.
			if size.y>3.:
				for j in [-4,-3]: colors[colors.size()+j] = colors[colors.size()+j].lerp(Color("191832"),.47)
				for j in [-2,-1]: colors[colors.size()+j] = colors[colors.size()+j].lerp(Color("ec987d"),.15*maxf(0.,-cos(a)))
			var n := vertices.size()
			vertices.append_array([roof,roof+u*top,roof+v*top])
			colors.append_array([dye,dye,dye])
			indices.append_array([n,n+1,n+2])

	func paint_strip(x: float,z: float,width: float,length: float,dye: Color,y := -.003):
		var p := Vector3(x,y,z)
		var u := Vector3.RIGHT*width*.5
		var v := Vector3.FORWARD*length*.5
		face(p-u-v,p+u-v,p+u+v,p-u+v,dye)

	# One opaque, stationary dusk panorama. The near ridge moves against the
	# far peaks as the camera crosses the canal and ascends into open air.
	const BASIN := Vector3(0,0,-150)
	const SLICES := 64
	const SUN_ANGLE := -.34

	func sky_point(i: int, radius: float, y: float) -> Vector3:
		var a := TAU*(i%SLICES)/SLICES
		return BASIN+Vector3(-radius*cos(a),y,radius*sin(a))

	func dusk(verify: bool):
		var levels := [-260.,-60.,28.,84.,171.,360.]
		var shade := ["141329","242046","745987","554785","30265e","161333"]
		var sun := ["141329","462a51","e37968","ffbc80","975178","161333"]
		for i in SLICES:
			var a := sky_point(i,490.,0.)
			var b := sky_point(i+1,490.,0.)
			var ca := pow(maxf(0.,cos(TAU*i/SLICES-SUN_ANGLE)),6.)
			var cb := pow(maxf(0.,cos(TAU*(i+1)/SLICES-SUN_ANGLE)),6.)
			for band in levels.size()-1:
				var low := Vector3.UP*float(levels[band])
				var high := Vector3.UP*float(levels[band+1])
				var n := vertices.size()
				face(a+low,b+low,b+high,a+high,Color.WHITE)
				for k in 4:
					var layer := band+int(k>=2)
					colors[n+k] = Color(shade[layer]).lerp(Color(sun[layer]),cb if k in [1,2] else ca)
			for y in [-260.,360.]:
				var n := vertices.size()
				vertices.append_array([BASIN+Vector3.UP*y,a+Vector3.UP*y,b+Vector3.UP*y])
				var ink := Color(shade[0 if y<0 else 5])
				colors.append_array([ink,ink,ink])
				indices.append_array([n,n+1,n+2])
			for layer in 2:
				var radius := 378.-112.*layer
				var left := sky_point(i,radius,-225.)
				var right := sky_point(i+1,radius,-225.)
				var n := vertices.size()
				face(left,right,sky_point(i+1,radius,ridge(i+1,layer)),sky_point(i,radius,ridge(i,layer)),Color("201c3e"))
				var haze := Color("735681") if layer==0 else Color("413764")
				colors[n+2] = haze.lerp(Color("bf697a"),.42*cb*(1.-layer))
				colors[n+3] = haze.lerp(Color("bf697a"),.42*ca*(1.-layer))
			if i%4==0:
				var p := sky_point(i,226.,-50.)
				var h := 87.+18.*cos(i*1.47)
				pillar(p+Vector3.UP*h*.5,Vector3(13.,h,12.),Color("39315a"),1.3,.74)
				pillar(p+Vector3.UP*(h+4.),Vector3(9.,8.,8.),Color("685179"),1.,.12)
		var center := BASIN+Vector3(-442.*cos(SUN_ANGLE),113.,442.*sin(SUN_ANGLE))
		var tangent := Vector3(sin(SUN_ANGLE),0,cos(SUN_ANGLE))
		for i in 32:
			var n := vertices.size()
			vertices.append(center)
			colors.append(Color("fff2c5"))
			for j in [i,i+1]:
				var a := TAU*float(j)/32.
				vertices.append(center+27.*(tangent*cos(a)+Vector3.UP*sin(a)))
				colors.append(Color("ffcb89"))
			indices.append_array([n,n+1,n+2])
		if verify:
			assert(indices.size()/3<1500 and vertices.size()==colors.size())
			for v in vertices:
				assert(v.is_finite() and (absf(v.x)>90. or absf(v.z+150.)>190. or v.y < -200. or v.y>300.))
			for idx in indices: assert(idx>=0 and idx<vertices.size())
			print("PASS: distant dusk basin, two ridges, closed sky and sun ",indices.size()/3)
		return bake()

	func ridge(i: int, layer: int) -> float:
		var a := TAU*(i%SLICES)/SLICES
		return 48.-33.*layer+13.*sin(5.*a+layer)+9.*cos(13.*a)+11.*sin(21.*a+layer)

	# Backlit street lamps and broken reflections share the road surface.
	func lamps(verify: bool):
		var start := vertices.size()
		for i in 12:
			var z := -5.-i*8.
			var light := Color("ffb878") if i%3 else Color("b998ff")
			pillar(Vector3(-8.88,1.54,z),Vector3(.15,3.5,.15),Color("342947"))
			pillar(Vector3(-8.88,3.35,z),Vector3(.52,.25,.52),Color("594464"),1.3,.82)
			pillar(Vector3(-8.88,3.79,z),Vector3(.34,.64,.34),light.lightened(.32),1.,.84)
			pillar(Vector3(-8.88,4.16,z),Vector3(.58,.16,.58),Color("44355d"),1.,.25)
			if i in [3,8]: continue # Keep crosswalk stripes clear.
			for j in 6:
				var left := Vector3(-7.41,-.006,z-.15*j)
				var right := left+Vector3.RIGHT*(1.8+.86*cos(j*4.2+i))
				var width := Vector3.FORWARD*(.033+.02*sin(i+j))
				var n := vertices.size()
				face(left,right,right+width,left+width,light.darkened(.35))
				colors[n+1] = Color("312941")
				colors[n+2] = colors[n+1]
		if verify:
			for i in range(start,vertices.size()):
				assert(vertices[i].x< -8. or vertices[i].y<0.)


	func boulevard(verify: bool):
		lamps(verify)
		# The low charge camera faces back across the starting grid.
		var skyline_start := vertices.size()
		for i in 10:
			var x := -30.+6.*i
			var h := 9.+5.*sin(i*2.63)
			pillar(Vector3(x,h*.5-1.,24.),Vector3(5.7,h,5.),Color("312951"))
			for level in int(h/1.5):
				var tint := Color("e49674") if (i+level)%4==0 else Color("66529a")
				pillar(Vector3(x,level*1.5,21.46),Vector3(4.6,.21,.1),tint)
		for i in 8:
			pillar(Vector3(-28.+7.*i,1.7,15.),Vector3(.88,4.8,.95),Color("4c426c"),1.,1.35)
		pillar(Vector3(-4.,4.1,15.),Vector3(56.,.65,2.),Color("28233f"))
		pillar(Vector3(-4.,4.31,13.97),Vector3(56.,.09,.08),Color("bb82fa"))
		if verify:
			for i in range(skyline_start,vertices.size()): assert(vertices[i].z>13.)
		var start := vertices.size()
		paint_strip(0,11.,56.,22.,Color("22203a"),-.018)
		paint_strip(0,-50.,16.,100.,Color("24223c"),-.018)
		for lane in 6:
			var x := (lane-2.5)*2.5
			var edge := Color("ff4264") if lane==2 else Color("9a93bd")
			paint_strip(x,0.,2.23,2.75,Color("15172d"),-.011)
			for side in [-1,1]:
				paint_strip(x+side*1.05,0.,.076,2.44,edge)
				for end in [-1,1]:
					paint_strip(x+side*.81,end*1.18,.40,.08,edge)
			for row in 12:
				var z := -5.-row*8.
				if row in [3,8]:
					for j in 4:
						paint_strip(x+(j-1.5)*.6,z,.34,2.35,Color("71688b"))
				else:
					paint_strip(x,z,2.32,5.6,Color("292640") if (lane+row)%2 else Color("27253f"),-.011)
		for lane in 7:
			var x := (lane-3)*2.5
			for j in 24:
				paint_strip(x,1.-4.*j,.07,2.3,Color("d29561") if lane in [0,6] else Color("787299"))
		if verify:
			for i in range(start,vertices.size()):
				assert(vertices[i].is_finite() and vertices[i].y<0.)
			print("PASS: starting street below soles, viaduct beyond charge camera")

	# Rooftops sit well below the entire flight corridor. Near, regularly
	# spaced beacons pass faster in projection than the city beneath them.
	func skyline(origin: Vector3, verify: bool):
		var first := vertices.size()
		var street := origin+Vector3(0,-32.,0)
		var across := Vector3.RIGHT*36.
		var road := Vector3.FORWARD*124.
		face(street-across,street+across,street+across+road,street-across+road,Color("191635"))
		for row in 15:
			for col in 8:
				var phase := row*3.39+col*2.73
				var h := 9.+4.*sin(phase)+2.8*cos(col*.94+row*.63)
				var block := street+Vector3((col-3.5)*8.,0.,-5.-row*8.)
				var width := 5.2+.9*sin(phase*.71)
				pillar(block+Vector3.UP*h*.5,Vector3(width,h,5.8),Color("494078").darkened(.18+.12*cos(phase)))
				var roof := block+Vector3.UP*h
				var glow := Color("df996a") if (row+col)%5==0 else Color("8276c4")
				for level in 2:
					var p := roof+Vector3(width*.5+.03,-.65-level*1.1,1.9)
					var stripe := Vector3.FORWARD*(2.4+.9*sin(phase))
					face(p,p+stripe,p+stripe+Vector3.UP*.28,p+Vector3.UP*.28,glow)
				if (col+row)%3==0:
					pillar(roof+Vector3.UP*.65,Vector3(2.4,1.3,2.6),Color("66558e"))
			var avenue := street+Vector3(0,.04,-9.-row*8.)
			face(avenue-across,avenue+across,avenue+across+Vector3.FORWARD*.23,avenue-across+Vector3.FORWARD*.23,Color("765379"))
		if verify:
			for i in range(first,vertices.size()):
				assert(vertices[i].is_finite() and vertices[i].y<origin.y-14.)
			assert(vertices.size()>first+3000)

	func build(stage: int, origin: Vector3, rise: float, checks: Array, verify: bool):
		var depth := FighterRig.WALL_DEPTH if stage==1 else 100.
		var accent := Color(["f6ae72","c29aff","71e5d5","ffd783"][stage])
		# Keep silhouettes across the lanes from the tracking camera.
		for i in 20:
			var p := origin+Vector3(-13.-2.*sin(i*1.7),rise*(i+.5)/20.,-depth*(i+.5)/20.)
			var h := 3.+2.*sin(i*2.37+stage)
			match stage:
				0: # Terraced city, lit windows and rooftop transmitters.
					pillar(p+Vector3(-9,h-5.,0),Vector3(6,19.+h,4.8),Color("383166"))
					pillar(p+Vector3(0,h-6.,0),Vector3(4,12.,4.2),Color("514078"))
					pillar(p+Vector3.UP*(h+.2),Vector3(3,.4,3),Color("78639b"))
					for j in 4:
						pillar(p+Vector3(2.02,h-.75-j*.92,0),Vector3(.05,.17,2.8 if j%2 else 1.6),accent if (j+i)%3==0 else Color("9986cd"))
					if i%3==0:
						pillar(p+Vector3.UP*(h+1.7),Vector3(.10,2.7,.10),accent)
				1: # Split basalt slope with amethyst seams.
					for j in 3:
						var rock := p+Vector3(-j*3.,h+j*2.-7.,0)
						pillar(rock,Vector3(4.2,15.,5.8),Color("604881").darkened(.13*j),1.13,.82,6)
						pillar(rock+Vector3.UP*7.56,Vector3(3.44,.14,4.75),accent if j==0 else Color("8566ad"),1.,.96,6)
					if i%2==0:
						pillar(p+Vector3.UP*(h+2.),Vector3(1.3,3.1,1.6),Color("ae81ec"),1.,.04,5)
				2: # Flooded aqueduct. Broken spans frame the far shore.
					pillar(p+Vector3.UP*1.4,Vector3(1.35,6.,1.45),Color("366388"),1.32,.92)
					pillar(p+Vector3.UP*4.5,Vector3(1.75,.3,1.85),accent)
					if i%4!=3:
						var next_x := -13.-2.*sin((i+1)*1.7)
						var span := Vector3(next_x-p.x,0,-5.)
						for j in 8:
							var t := (j+.5)/8.
							var crown := p+span*t+Vector3.UP*(4.8+2.*sqrt(1.-pow(2.*t-1.,2)))
							pillar(crown,Vector3(1.25,.88,.68),Color("569da8"))
					for j in 3:
						pillar(p+Vector3(-3.-j*2.,.02,-1.+j),Vector3(2.7,.04,.085),accent)
				3: # Floating islands with gilded rims and suspended shards.
					var island := p+Vector3(-h*1.6,h*2.-7.,0)
					pillar(island,Vector3(5.,6.,4.6),Color("654e96"),.04,1.,6)
					pillar(island+Vector3.UP*3.07,Vector3(5.,.16,4.6),accent,1.,.96,6)
					pillar(island+Vector3.UP*3.3,Vector3(4.8,.34,4.4),Color("9281c8"),1.,.91,6)
					pillar(island+Vector3.UP*5.2,Vector3(1.,3.6,1.),Color("baa0ec"),1.,.03,5)
		# Camera-side ledges stay below track level.
		for side in [-1,1]:
			for i in 25:
				var edge := origin+Vector3(side*8.38,rise*i/25.,-depth*(i+.5)/25.)
				if stage==3:
					var shift := FighterRig.air_offset(302.+4.*i)
					edge += Vector3(0,shift.y-2.8,shift.z)
				if verify and side==1:
					checks.append(AABB(edge-Vector3(.38,2.375,depth*.0198),Vector3(.76,2.42,depth*.0396)))
				if stage==3:
					# Pointed, suspended gold markers. Leave open air between pairs.
					pillar(edge-Vector3.UP*.84,Vector3(.55,1.6,.85),Color("675091"),.04,1.)
					pillar(edge,Vector3(.62,.08,2.4 if i%5==0 else 1.1),accent)
					continue
				pillar(edge-Vector3.UP*1.2,Vector3(.76,2.35,depth*.0396),Color("453667"),.6,1.)
				pillar(edge,Vector3(.73,.09,depth*.0364),accent)
		if stage==2:
			pillar(origin+Vector3(-17,-.21,-50),Vector3(18,.4,100),Color("146286"))
		if verify:
			for v in vertices:
				assert(v.is_finite() and absf(v.x)>=7.99)
		if stage==0: boulevard(verify)
		if stage==3:
			skyline(origin,verify)
			# Two short decks share the scenery mesh. Leave open air
			# between 305 and 390 m and extend past the finish stripe.
			var start := vertices.size()
			for span in [Vector2(0,5),Vector2(90,106)]:
				var near_edge := origin+Vector3(0,rise*span.x/100.-.015,-span.x)
				var far_edge := origin+Vector3(0,rise*span.y/100.-.015,-span.y)
				var half := Vector3.RIGHT*8.
				face(near_edge-half,near_edge+half,far_edge+half,far_edge-half,Color("382868"))
				for end in [near_edge,far_edge]:
					face(end-half,end+half,end+half-Vector3.UP*.3,end-half-Vector3.UP*.3,accent)
				for lane in 7:
					var offset := Vector3((lane-3)*2.5,.015,0)
					var w := Vector3.RIGHT*.025
					face(near_edge+offset-w,near_edge+offset+w,far_edge+offset+w,far_edge+offset-w,Color("8270c5"))
			if verify:
				assert(vertices.size()-start==80)
				for i in range(start,vertices.size(),4):
					var mid := (vertices[i]+vertices[i+2])*.5
					assert(mid.z>=origin.z-5. or mid.z<=origin.z-90.)
					assert(absf(mid.y-origin.y+(mid.z-origin.z)*.35)<.32)
				print("PASS: open flight span, rooftop clearance and landing pads")
		for boundary in (2 if stage==3 else 1):
			var line := origin+Vector3(0,rise,-100.)*boundary
			for tile in range(1,32,2):
				pillar(line+Vector3(tile*.5-7.75,.08,0),Vector3(.5,.035,.35),Color("fff8e0"))
		return bake()

	func surface() -> ArrayMesh:
		var data := []
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX] = vertices
		data[Mesh.ARRAY_COLOR] = colors
		data[Mesh.ARRAY_INDEX] = indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.vertex_color_use_as_albedo = true
		paint.vertex_color_is_srgb = true
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		mesh.surface_set_material(0,paint)
		return mesh

	func bake():
		var node := MeshInstance3D.new()
		node.mesh = surface()
		return node

# Track-local relief stays below the lane dividers. Keep the grip tops
# aligned with the existing contact plane and bury their bases in stone.
const ROCK_ROWS = 28
const ROCK_COLS = 12
func stone_corner(col: int, row: int, length: float) -> Vector3:
	var x := -8.+16.*col/ROCK_COLS
	var z := length*(.5-float(row)/ROCK_ROWS)
	var phase := col*2.61+row*1.87
	if col>0 and col<ROCK_COLS: x += .29*sin(phase)
	if row>0 and row<ROCK_ROWS: z += .32*cos(phase*1.71)
	return Vector3(x,.084+.014*sin(phase*2.31),z)

func build_cliff(track, length: float):
	var rock := District.new()
	for row in ROCK_ROWS:
		for col in ROCK_COLS:
			var a := stone_corner(col,row,length)
			var b := stone_corner(col+1,row,length)
			var c := stone_corner(col+1,row+1,length)
			var d := stone_corner(col,row+1,length)
			var vein := sin(col*1.65+row*.59+.52*cos(row*1.42))
			var dye := Color("211c40").lerp(Color("594582"),.46+.28*vein+.19*sin(row*3.14+col*.78))
			rock.face(a,b,c,d,dye)
			rock.colors[rock.colors.size()-1] = dye.darkened(.34)
			rock.colors[rock.colors.size()-3] = dye.lerp(Color("9874bd"),.16 if vein<.88 else .52)
	var wall: MeshInstance3D = rock.bake()
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	track.add_child(wall)
	if test:
		for v in rock.vertices:
			assert(v.is_finite() and absf(v.x)<=8. and absf(v.z)<=length*.5)
			assert(v.y>.06 and v.y<.1)
		assert(rock.indices.size()/3==672)

func grip_mesh() -> ArrayMesh:
	var grip := District.new()
	var a := Vector3(-.42,.5,.39)
	var b := Vector3(.42,.5,.39)
	var c := Vector3(.42,.5,-.39)
	var d := Vector3(-.42,.5,-.39)
	var base := [Vector3(-.5,-1.,.5),Vector3(.5,-1.,.5),Vector3(.5,-1.,-.5),Vector3(-.5,-1.,-.5)]
	var rim := [a,b,c,d]
	grip.face(a,b,c,d,Color("ffce83"))
	grip.colors[0] = Color("fff0bc")
	grip.colors[1] = Color("fff0bc")
	for i in 4:
		var j := (i+1)%4
		grip.face(rim[i],rim[j],base[j],base[i],Color(["a44f39","d97a41","744058","94415a"][i]))
	return grip.surface()

# Flat, opaque facets preserve the hand contact plane. Coordinates are
# local to the swim deck, whose center is 0.11 m below the waterline.
var shoals: MeshInstance3D
var glints: MeshInstance3D

func river_corner(col: int,row: int) -> Vector3:
	var x := col-8.
	var z := 50.-row*1.25
	if col>0 and col<16: x += .31*sin(row*1.67+col*3.11)
	if row>0 and row<80: z += .33*cos(col*2.76-row*1.21)
	return Vector3(x,.106,z)

func build_water(track):
	var bed := District.new()
	var light := District.new()
	for row in 80:
		for col in 16:
			var a := river_corner(col,row)
			var b := river_corner(col+1,row)
			var c := river_corner(col+1,row+1)
			var d := river_corner(col,row+1)
			var phase := row*1.83+col*2.17
			var band := sin(col*1.42+.72*sin(row*.32))
			var tint := .46+.19*band+.13*sin(phase)+.09*cos(row*.57)
			# The broken aqueduct casts bands along the far bank.
			var shade := 1.-smoothstep(1.,9.,float(col))
			var dye := Color("103958").lerp(Color("118a9c"),tint)
			dye = dye.darkened(shade*(.14+.13*cos(row*PI*.5+col*.53)))
			bed.face(a,b,c,d,dye)
			bed.colors[bed.colors.size()-2] = dye.lerp(Color("50c5c2"),.11+.10*sin(phase))
			if row<2 or row>77 or (col+row*3)%4!=0: continue
			var mid := (a+b+c+d)*.25+Vector3.UP*.007
			mid.x = clampf(mid.x,-7.30,7.30)
			var span := Vector3(.29+.12*cos(phase),0,.09*sin(phase))
			var ripple := Vector3(.08,0,.037+.019*cos(phase))
			light.face(mid-span,mid+ripple,mid+span,mid-ripple,dye.lerp(Color("89ded2"),.48+.24*cos(phase)))
	shoals = bed.bake()
	glints = light.bake()
	for layer in [shoals,glints]:
		layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		track.add_child(layer)

func water_light(meter: float):
	# Sample distance directly so a pause or reversed seek never drifts.
	glints.position = Vector3(.12*sin(meter*.73),0,.44*sin(meter*.49))
	glints.rotation.y = .0024*sin(meter*.35)

func point(d):
	var fraction := clampf((d-100.)*.01,0.,1.)
	return Vector3(0,fraction*FighterRig.WALL_RISE+maxf(0,d-300)*.35,
		-d+fraction*(100.-FighterRig.WALL_DEPTH))+FighterRig.air_offset(d)

func _ready():
	drill.hide()
	awakened = not test and FileAccess.file_exists("user://limit.save")
	add_child(camera)
	add_child(District.new().dusk(test))
	for s in 4:
		var a = point(s*100)
		var b = point(s*100+100)
		var district = District.new()
		add_child(district.build(s,a,b.y-a.y,ledge_bounds,test))
		if test: district_triangles.append(district.indices.size()/3)
		if s in [0,3]: continue
		var track = box(self,Vector3(16,.2,a.distance_to(b)),(a+b)/2-Vector3.UP*.11,["29224d","483370","105477","382868"][s])
		if s in [1,2]: track.mesh.size.y = .12 # Recess the backing slab to avoid depth flicker.
		track.rotation.x = atan2(b.y-a.y,a.z-b.z)
		stage_marks(track,s,a.distance_to(b))
		if s==1:
			box(self,Vector3(16.,.16,.36),b+Vector3(0,-.04,.04),"ab90c7")
		for lane in 7:
			box(track,Vector3(.045,.02,a.distance_to(b)),Vector3((lane-3)*2.5,.11,0),"8270c5")
	for i in 6:
		var f = preload("res://fighter.gd").new()
		add_child(f)
		f.build(COLORS[i],i)
		fighters.append(f)
		if i==0: f.build_mantle()
	var hud = CanvasLayer.new()
	add_child(hud)
	hud.add_child(course_map)
	course_map.colors = COLORS
	course_map.stages = STAGES
	course_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	course_map.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	course_map.offset_left = -512
	course_map.offset_right = -56
	course_map.offset_top = 34
	course_map.offset_bottom = 168
	hud.add_child(splits)
	splits.setup(test,STAGES)
	setup_training(hud)
	setup_course(hud)
	hud.add_child(title)
	title.add_theme_constant_override("outline_size",7)
	title.position = Vector2(48,23)
	title.add_theme_font_size_override("font_size",32)
	title.text = "FATEBREAKERS    /    ASCENSION TRIAL   01\nYou are red"
	hud.add_child(action)
	action.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action.offset_left = -440
	action.offset_right = -56
	action.offset_top = -150
	action.offset_bottom = -50
	action.add_theme_font_size_override("font_size",26)
	setup_start(hud)
	action.pressed.connect(tap_action)
	action.text = "START TRIAL"
	hud.add_child(replay)
	replay.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	replay.offset_left = 56
	replay.offset_right = 440
	replay.offset_top = -150
	replay.offset_bottom = -50
	replay.add_theme_font_size_override("font_size",26)
	replay.pressed.connect(toggle_replay)
	replay.hide()
	add_child(cinematic)
	cinematic.build(hud)
	if test: cinematic.verify_fracture()
	setup_transport(hud)
	setup_clips(hud)
	setup_profile(hud)
	setup_selector(hud)
	setup_wardrobe()
	if not test:
		apply_look(appearance)
	setup_pause(hud)
	render_race()
	if not test: recover_pause()
	if test:
		assert(not course_map.visible)
		open_selector()
		assert(selector.visible and not cards[0].disabled and cards[1].disabled)
		choose_trial(3)
		press()
		open_profile()
		assert(selector.visible and not running and not overlay.visible)
		dismiss.pressed.emit()
		assert(not selector.visible and selected_trial()==0)
		print("PASS: first launch course lock, modal input isolation and cancel")
		# Portraits stay on the existing torso surface with no extra draw per feature.
		var identities := []
		var silhouettes := []
		var torso_budget := 0
		for racer in fighters:
			var body = racer.torso.get_child(0).mesh
			assert(body.get_surface_count()==1)
			var geometry = body.surface_get_arrays(0)
			torso_budget += geometry[Mesh.ARRAY_INDEX].size()/3
			var bounds = body.get_aabb()
			assert(bounds.end.y<1.3 and bounds.end.y>.98 and bounds.size.x<.8)
			for vertex in geometry[Mesh.ARRAY_VERTEX]: assert(vertex.is_finite())
			assert(not silhouettes.has(bounds.size))
			silhouettes.append(bounds.size)
			identities.append(body)
		# Bounded visual-fidelity increment: six default torsos, no new surfaces.
		assert(identities.size()==6 and torso_budget<=10400)
		for at in [0.,150.,250.,345.,300.,345.,0.]:
			render_race([at,at,at,at,at,at],1.25 if at==300. else 0.,3)
			for i in 6: assert(fighters[i].torso.get_child(0).mesh==identities[i])
		print("PASS: six distinct silhouettes, shared torso surfaces, transformation and seek ",torso_budget)
		check_fidelity_meshes()
		check_heights()
		check_wall_transitions()
		check_air_route()
		check_flight_sightlines()
		check_pack_framing()
		check_break_pose()
		check_handoff()
		check_entrance()
		check_swim_cloth()
		check_street_stride()
		check_effort()
		check_finish_pose()
		var runner = fighters[0]
		var sample = [30.,150.,250.,330.,398.,400.]
		render_race(sample,0.)
		var running_ankle = runner.limbs[1][4].transform
		assert(fighters[2].rotation.x < -1.5 and fighters[3].rotation.x < -1.)
		assert(fighters[1].torso.rotation.x < runner.torso.rotation.x)
		assert(fighters[5].rotation.x == 0.)
		for meter in range(401):
			render_race([meter,meter,meter,meter,meter,meter],0.)
			for racer in fighters:
				assert(camera.is_position_in_frustum(racer.global_position))
				for ledge in ledge_bounds:
					if absf(ledge.get_center().z-point(meter).z)<18.:
						assert(ledge.intersects_segment(camera.position,racer.global_position)==null)
		assert(ledge_bounds.size()==100 and district_triangles.size()==4)
		assert(district_triangles.max()<6000)
		var total := 0
		for layer in [shoals,glints]:
			var arrays = layer.mesh.surface_get_arrays(0)
			total += arrays[Mesh.ARRAY_INDEX].size()/3
			for v in arrays[Mesh.ARRAY_VERTEX]:
				assert(v.is_finite() and absf(v.x)<=8. and absf(v.z)<=50.)
				assert(v.y>.10 and v.y<.115)
				if layer==glints: assert(absf(v.x)<7.75 and absf(v.z)<49.)
		assert(total==3168 and total<360*12)
		water_light(246.)
		var reflection = glints.transform
		water_light(254.)
		assert(glints.transform!=reflection)
		water_light(246.)
		assert(glints.transform==reflection)
		print("PASS: waterline, bank clearance, glint seek and triangle count ",total)
		print("PASS: scenery lane clearance, camera rays and triangle budget ",district_triangles)
		render_race(sample,0.)
		print("PASS: six lanes inside camera frustum at all 401 course samples")
		for center in [46.,168.,268.,344.]:
			for neighbor in [2,3]:
				var last_camera
				for step_index in 121:
					var field = [center,center-8.,center-9.,center+9.,center+7.,center-6.]
					field[neighbor] = center-6.+.1*step_index
					render_race(field,0.)
					if last_camera!=null:
						assert(camera.position.distance_to(last_camera)<.85)
					last_camera = camera.position
					if step_index==0 or step_index==120: assert(camera.fov==75.)
					if step_index==60: assert(camera.fov==54.)
					for subject in [0,neighbor]:
						if subject==neighbor and absf(field[neighbor]-center)>2.5: continue
						var body = fighters[subject].position
						var uv = camera.unproject_position(body)/get_viewport().get_visible_rect().size
						assert(uv.x>.1 and uv.x<.9 and uv.y>.24 and uv.y<.76)
						for ledge in ledge_bounds:
							if absf(ledge.get_center().z-point(center).z)<18.:
								assert(ledge.intersects_segment(camera.position,body)==null)
		for gate in [140.,200.,240.,300.,310.,370.,400.]:
			render_race([gate,gate-7.,gate+.1,gate-1.,gate+6.,gate-3.],0.)
			assert(camera.fov==75.)
		print("PASS: adjacent rivals, framing, continuous crossovers and wide gate views")
		var previous = []
		var bank_min = 0.
		var bank_max = 0.
		for tick in 1051:
			var at = 295.+tick*.1
			render_race([at,at,at,at,at,at],0.)
			var current = []
			for index in 6:
				var flyer = fighters[index]
				var center = ([2,0,1,3,4,5][index]-2.5)*2.5+point(at).x
				assert(absf(flyer.position.x-center)<=.341)
				if at>=310. and at<=387.:
					assert(flyer.position.y-point(at).y>1.4)
					var tangent = (point(at+.5)-point(at-.5)).normalized()
					assert(flyer.basis.y.dot(tangent)>.97)
					assert(absf(flyer.torso.rotation.y)<=.63)
					bank_min = minf(bank_min,flyer.torso.rotation.y)
					bank_max = maxf(bank_max,flyer.torso.rotation.y)
				for limb in flyer.limbs:
					current.append(limb[3].to_global(Vector3(0,-.35,0)))
					current.append(limb[4].global_position)
			for j in previous.size():
				assert(current[j].distance_to(previous[j])<.4)
			previous = current
		assert(bank_min<-.35 and bank_max>.35)
		assert(runner.rotation.is_zero_approx() and runner.torso.rotation.is_zero_approx())
		assert(camera.position.z<point(400.).z)
		render_race([342.,343.,344.,345.,346.,347.],0.)
		var saved_view = camera.global_transform
		var saved_wrist = runner.limbs[0][3].global_transform
		render_race([300.,300.,300.,300.,300.,300.],1.25)
		render_race([342.,343.,344.,345.,346.,347.],0.)
		assert(camera.global_transform.is_equal_approx(saved_view))
		assert(runner.limbs[0][3].global_transform.is_equal_approx(saved_wrist))
		print("PASS: six-lane flight continuity, bank, touchdown and camera seek")
		var wall_vector: Vector3 = point(200.)-point(100.)
		assert(wall_vector.normalized().y>.99)
		assert(rung_frames.size()==60*6)
		for meter in [104.,124.,146.,168.,192.]:
			render_race([meter,meter,meter,meter,meter,meter],0.)
			assert(camera.position.z>point(meter).z+5.)
			for f in fighters:
				assert(f.torso.global_basis.y.dot(Vector3.UP)>.96)
				assert((-f.torso.global_basis.z).dot(Vector3.FORWARD)>.96)
		print("PASS: steep wall, exposed camera, six upright wall-facing torsos")
		# Compare world-space contact against the transforms sent to the renderer.
		for row in [5,6,27,28,55,56]:
			var hand_side = row%2
			for offset in [-.35,0.,.35]:
				var along = (row+.5)*FighterRig.RUNG-.50+offset
				var at = 100.+along/FighterRig.WALL_RATE
				render_race([at,at,at,at,at,at],0.)
				for index in 6:
					var lane = [2,0,1,3,4,5][index]
					var hand = fighters[index].limbs[hand_side][3].to_global(Vector3(0,-.35,0))
					var foot = fighters[index].limbs[1-hand_side][4].to_global(Vector3(0,-.07,0))
					var palm_target = rung_frames[row*6+lane] * Vector3(0,1.15,0)
					var foot_target = rung_frames[(row-1)*6+lane] * Vector3(0,.5,0)
					palm_target.x += (hand_side*2-1)*.325
					foot_target.x -= (hand_side*2-1)*.12
					assert(hand.distance_to(palm_target)<.001)
					assert(foot.distance_to(foot_target)<.001)
		var planted = runner.limbs[1][4].global_transform
		render_race(sample,0.)
		assert(runner.limbs[1][4].transform.is_equal_approx(running_ankle))
		var again = 100.+(56.5*FighterRig.RUNG-.15)/FighterRig.WALL_RATE
		render_race([again,again,again,again,again,again],0.)
		assert(planted.is_equal_approx(runner.limbs[1][4].global_transform))
		print("PASS: 216 hand and foot contacts across six lanes, ankle reset and seek")
		var highs = [-1.,-1.]
		var lows = [1.,1.]
		var contact = [false,false]
		var saved_hand
		var saved_foam
		for tick in 121:
			var at = 220.+tick*.05
			render_race([at,at,at,at,at,at],0.)
			for swimmer in fighters:
				assert(swimmer.foam.visible and swimmer.foam.position.y==FighterRig.WALL_RISE)
			for side in 2:
				var height = runner.limbs[side][3].to_global(Vector3(0,-.35,0)).y-FighterRig.WALL_RISE
				highs[side] = maxf(highs[side],height)
				lows[side] = minf(lows[side],height)
				var splash = runner.foam_centers[side*10+7]
				if absf(height)<.03:
					assert(splash.y>0.)
					contact[side] = true
				if absf(height)>.25: assert(splash.y<0.)
			if tick==0:
				saved_hand = runner.limbs[0][3].global_transform
				saved_foam = runner.foam_centers[1]
		for side in 2:
			assert(contact[side] and highs[side]>.3 and lows[side]<-.3)
		render_race([100.,200.,300.,301.,400.,0.],0.)
		for racer in fighters: assert(not racer.foam.visible)
		render_race([220.,220.,220.,220.,220.,220.],0.)
		assert(saved_hand.is_equal_approx(runner.limbs[0][3].global_transform))
		assert(saved_foam.is_equal_approx(runner.foam_centers[1]))
		print("PASS: bilateral swim contact, wake bounds and deterministic seek")
		render_race(sample,0.)
		var pose = runner.limbs[0][3].global_transform
		render_race([300.,300.,300.,300.,300.,300.],1.25)
		assert(absf(runner.rotation.x)<.01 and cinematic.visible)
		render_race(sample,0.)
		assert(pose.is_equal_approx(runner.limbs[0][3].global_transform))
		print("PASS: six motion samples, awakening and repeatable pose")
		press()
		while running and reveal<=0: advance(.016)
		assert(reveal>0)
		var stopped = [race_time,reveal,frames.size(),dist.duplicate(),profile_code()]
		pause_trial()
		for tick in 180: advance(.016)
		press()
		assert(not used and stopped==[race_time,reveal,frames.size(),dist,profile_code()])
		resume_trial()
		assert(action.disabled)
		print("PASS: awakening pause freezes positions, clip, profile and reveal")
		for i in 6000:
			advance(.016)
		assert(results.size()==6 and surge and awakened and not used)
		assert(points() == 1 and training.visible)
		assert(mastery.visible and ribbons.all(func(r): return not r.visible))
		assert(splits.visible and splits.best.is_empty() and is_equal_approx(splits.total(splits.times),player_time))
		assert(runner.mantle.visible and frames.front()[4]==0 and frames.back()[4]==1)
		assert(frames.any(func(frame): return frame[4]==3))
		assert(fighters[1].mantle==null)
		var original = results.duplicate()
		var seen = false
		toggle_replay()
		press()
		assert(not running and not used)
		train(1)
		assert(points() == 1 and not training.visible)
		while cursor >= 0:
			if cursor < frames.size() and frames[cursor][1] > 0: seen = true
			advance(.016)
		assert(seen and results == original and awakened and not used)
		toggle_replay()
		advance(.016)
		toggle_replay()
		assert(cursor == -1 and action.visible and results == original)
		toggle_replay()
		pause_button.pressed.emit()
		moment_button.pressed.emit()
		var held = cursor
		assert(not runner.mantle.visible)
		display_clip(moment+110)
		assert(runner.mantle.visible)
		var wing = runner.tips[0]
		display_clip(0)
		assert(not runner.mantle.visible)
		display_clip(moment+110)
		assert(wing.is_equal_approx(runner.tips[0]))
		jump_moment()
		print("PASS: Limit Breaker mantle reveal, seek, player isolation and persistence")
		assert(cinematic.visible and frozen and held>1)
		for tick in 60: advance(.016)
		assert(cursor==held)
		skip_clip(-2)
		assert(cursor==maxi(1,held-120) and not cinematic.visible)
		skip_clip(-100)
		assert(cursor==1)
		speed_button.pressed.emit()
		pause_button.pressed.emit()
		for tick in 60: advance(.016)
		assert(cursor==31)
		skip_clip(100)
		assert(cursor==frames.size() and frozen)
		toggle_replay()
		assert(not transport.visible and not playhead.visible and points()==1)
		print("PASS: replay pause, awakening jump, seek boundaries, half speed and exit")
		var before_loop = profile_code()
		toggle_replay()
		toggle_pause()
		toggle_speed()
		clean_button.pressed.emit()
		assert(clean_view.visible and not frozen and slow and cursor==1)
		assert(not mastery.visible)
		assert(not transport.visible and not replay.visible and not playhead.visible)
		var saw_reveal = false
		for tick in playing.size()*2:
			advance(.016)
			assert(not title.visible and not course_map.visible and not action.visible)
			if cinematic.caption.visible: saw_reveal = true
		assert(cursor==1 and saw_reveal)
		clean_view.pressed.emit()
		assert(frozen and transport.visible and course_map.visible and cursor==1)
		start_clean_loop()
		toggle_replay()
		assert(not clean_view.visible and not clean_button.visible and action.visible)
		assert(profile_code()==before_loop and results==original and replay.offset_right==440)
		print("PASS: clean half-speed loop, cinematic, tap return and profile isolation")
		print("PASS: full awakening replay, input isolation and early exit")
		press()
		press()
		for i in 6000:
			advance(.016)
		assert(results.size()==6 and not surge and used)
		assert(frames.all(func(frame): return frame[1] <= 0))
		assert(finishes == 2 and points() == 2)
		frames = load_clip("finish")
		memory_frames = load_clip("awakening")
		assert(not frames.is_empty() and frames.all(func(f): return f[1]<=0))
		assert(memory_frames.any(func(f): return f[1]>0))
		var restored_title = title.text
		toggle_replay()
		assert(not moment_button.visible)
		start_clean_loop()
		for tick in frames.size():
			advance(.016)
			assert(not cinematic.visible and not title.visible)
		assert(cursor==1 and not slow)
		leave_clean_loop()
		assert(frozen and title.visible and course_map.visible)
		toggle_pause()
		for tick in frames.size(): advance(.016)
		assert(cursor==-1 and title.text==restored_title and points()==2)
		print("PASS: normal speed finish loop and automatic exit after resuming")
		toggle_replay(true)
		assert(not frozen and not slow)
		assert(cursor==0 and playing.size()==memory_frames.size())
		while cursor>=0: advance(.016)
		assert(title.text==restored_title and points()==2 and not surge)
		var broken = FileAccess.open(clip_path("finish"),FileAccess.WRITE)
		broken.store_32(1)
		broken.store_32(999)
		broken.close()
		assert(load_clip("finish").is_empty() and not load_clip("awakening").is_empty())
		print("PASS: saved finish and separate awakening reload, playback, truncated data isolation")
		print("PASS: ordinary retry replaces the previous highlight")
		awakened = false
		press()
		press()
		for i in 6000:
			advance(.016)
		assert(results[0]==0 and not awakened)
		press()
		press()
		advance(.5)
		press()
		assert(is_equal_approx(boost,4.5))
		reveal = 1.0
		var frozen = dist.duplicate()
		advance(.5)
		assert(not pace_label.visible and not clock_label.visible)
		assert(dist == frozen and is_equal_approx(boost,4.5))
		print("PASS: repeated press cannot extend boost, cinematic freezes race and boost")
		train(2)
		assert(points()==3)
		while running: advance(.016)
		assert(points()==4)
		train(0)
		train(4)
		train(2)
		train(1)
		train(3)
		assert(points()==0 and ranks==[1,1,1,0,1])
		ranks.fill(0)
		finishes = 0
		assert(read_training() and finishes==4 and ranks==[1,1,1,0,1])
		press()
		step(.1)
		assert(is_equal_approx(dist[0],.612))
		press()
		assert(is_equal_approx(boost,5.2))
		var bad = ConfigFile.new()
		bad.set_value("trial","finishes",1)
		bad.set_value("trial","ranks",[2,0,0,0,0])
		assert(bad.save(profile_path)==OK)
		assert(not load_snapshot(profile_path))
		finishes = 0
		assert(read_training() and finishes==4 and points()==0)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path+".bak"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
		print("PASS: training rewards, replay lockout, spending, reload, modifiers, bad save rejection")
		print("PASS: finish, first surge, retry without surge")
		while running: advance(.016)
		ranks.fill(0)
		awakened = true
		switch_course()
		assert(storm and not wind_at(139.99) and wind_at(140) and not wind_at(200))
		var early = time_trial(0)
		var timed = time_trial(140)
		assert(splits.best.has("140") and splits.best.has("0"))
		assert(is_equal_approx(splits.total(splits.best["140"]),timed[1]))
		assert(splits.activation>=140 and splits.activation<141)
		assert(early[0]>1 and timed[0]==1 and timed[1]<early[1])
		assert(not pace_label.visible and not clock_label.visible)
		var reference = [15.,15.,16.,16.]
		assert(checkpoint_text([14.,15.5],reference).ends_with("0.500 s ahead of best"))
		assert(checkpoint_text([16.,14.5],reference).ends_with("0.500 s behind best"))
		assert(checkpoint_text([14.,16.],reference).ends_with("Even with best"))
		assert(checkpoint_text([14.],[])=="100 m    /    14.000 s")
		print("PASS: cumulative checkpoint gaps, first attempt and finish cleanup")
		print("PASS: early vs timed [place,seconds] ",early," ",timed)
		switch_course()
		assert(not storm and not gates.visible)
		finishes = 29
		switch_course()
		switch_course()
		assert(not storm and not sky)
		finishes = 30
		switch_course()
		switch_course()
		assert(sky and not wind_at(309.99) and wind_at(310) and not wind_at(370))
		for level in [6,10]:
			ranks.fill(level)
			var early_sky = time_trial(0)
			var timed_sky = time_trial(310)
			print("Skybreak rank ",level," early ",early_sky," timed ",timed_sky)
			assert(early_sky[0]>1 and timed_sky[0]==1)
			assert(early_sky[1]>52 and has_gold("310")== (level==10))
			assert(ribbons[2].visible==has_gold("310"))
		assert(mastery.visible)
		var actual = splits.best.duplicate(true)
		splits.best.clear()
		for key in RECORD_KEYS:
			var seconds = GOLD_MS[key]/4000.
			splits.best[key] = [seconds,seconds,seconds,seconds+.001]
			assert(not has_gold(key))
			splits.best[key][3] = seconds
			assert(has_gold(key))
		refresh_mastery()
		assert(ribbons.all(func(r): return r.visible))
		splits.best = unpack_records(pack_records())
		assert(RECORD_KEYS.all(func(key): return has_gold(key)))
		splits.best = actual
		refresh_mastery()
		print("PASS: timed Skybreak gold, millisecond boundaries, four ribbons and FB3")
		switch_course()
		frames = load_clip("finish")
		toggle_replay()
		advance(.016)
		assert(course_map.wind_start==310 and gates.visible)
		var pulse = playing.find_custom(func(f): return f[5].x>.12 and f[5].y>0.)
		assert(pulse>0)
		display_clip(pulse)
		assert(drive_fx.visible and drive_fx.multimesh.visible_instance_count==36)
		var drive_view = camera.fov
		var origin_fx = drive_fx.position
		display_clip(0)
		assert(not drive_fx.visible)
		display_clip(pulse)
		assert(drive_fx.visible and drive_fx.position==origin_fx and camera.fov==drive_view)
		display_clip(playing.size()-1)
		assert(not drive_fx.visible)
		print("PASS: saved Overdrive timing, reverse seek and finish cleanup")
		toggle_replay()
		assert(not gates.visible and not storm)
		var original_frames = frames
		frames = [original_frames.back().slice(0,5)]
		assert(save_clip("legacy") and load_clip("legacy")==frames)
		frames[0].append(Vector2(NAN,1.))
		assert(save_clip("legacy") and load_clip("legacy").is_empty())
		DirAccess.remove_absolute(ProjectSettings.globalize_path(clip_path("legacy")))
		frames = original_frames
		for meter_fx in [40.,100.,150.,200.,250.,300.,350.]:
			var field_fx = [meter_fx,meter_fx,meter_fx,meter_fx,meter_fx,meter_fx]
			render_race(field_fx,0.,1,Vector2(.12,4.88))
			assert(drive_fx.visible and camera.fov>80. and not launch_fx.visible)
			render_race(field_fx,0.,1,Vector2(1.,4.))
			assert(drive_fx.visible and drive_fx.multimesh.visible_instance_count==20)
			render_race(field_fx,1.,3,Vector2(1.,4.))
			assert(not drive_fx.visible and cinematic.visible)
		render_race()
		print("PASS: terrain transitions, awakening priority, legacy frames and invalid clock")
		splits.reload()
		assert(splits.best.size()==3 and not splits.visible)
		var previous_record = splits.best["0"]
		splits.best["0"] = [15.0004,15.0004,15.0004,15.0004]
		splits.times = [15.0006,15.,15.,15.]
		assert(splits.total(splits.times)<splits.total(splits.best["0"]))
		splits.finish(0,false)
		assert(has_gold("0") and best_ms("0")==60000)
		splits.best["0"] = previous_record
		splits.reset()
		print("PASS: rounded record cannot replace a faster gold time")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(splits.path))
		print("PASS: interpolated checkpoints, surge exclusion, activation and three saved records")
		print("PASS: Skybreak threshold, wind bounds, timing and saved gate replay")
		press()
		dist[0] = 399.92
		dist[1] = 399.99
		step(1./60)
		assert(results==[1,0] and player_time<1./60)
		print("PASS: same-tick photo finish")
		running = false
		finishes = 12
		ranks = [1,2,3,0,4]
		var expected_records = pack_records()
		var code = profile_code()
		assert(code.begins_with("FB2-") and code.length()<=entry.max_length)
		splits.best.clear()
		assert(unpack_records("000000"+expected_records.substr(6)).is_empty())
		assert(unpack_records("120000"+expected_records.substr(6)).is_empty())
		frames.clear()
		memory_frames.clear()
		finishes = 0
		ranks = [0,0,0,0,0]
		awakened = false
		assert(not import_code(code+"9") and empty_profile())
		assert(import_code(code) and points()==2 and awakened and not course.disabled)
		assert(not import_code(code))
		assert(pack_records()==expected_records)
		splits.best.clear()
		assert(read_training() and pack_records()==expected_records)
		print("PASS: three course records transferred, invalid splits rejected and snapshot restored")
		awakened = false
		assert(read_training() and awakened and profile_code()==code)
		assert(memory_button.visible and memory_frames.is_empty())
		toggle_replay(true)
		assert(previewing)
		var saved = profile_code()
		var ticks_seen = 0
		while cursor>=0:
			advance(1./60)
			if cursor>=0:
				assert(cinematic.visible and not action.visible and not title.visible)
				assert(camera.is_position_in_frustum(fighters[0].position+Vector3.UP*.68))
				ticks_seen += 1
		assert(ticks_seen == 150 and saved == profile_code() and memory_frames.is_empty())
		assert(not cinematic.visible and title.visible and camera.fov==75.)
		print("PASS: 150 preview frames, camera framing, UI reset and profile isolation")
		print("PASS: profile round trip, bad code, overwrite protection, awakening persistence")
		edit_training()
		rebuild.adjust(0,-1)
		press()
		assert(not running and saved==profile_code())
		rebuild.reset()
		assert(rebuild.draft==ranks)
		rebuild.hide()
		assert(saved==profile_code())
		edit_training()
		for i in 5:
			for j in 12: rebuild.adjust(i,-1)
		for i in 15: rebuild.adjust(4,1)
		for i in 5: rebuild.adjust(3,1)
		assert(rebuild.draft==[0,0,0,2,10] and rebuild.free_points()==0)
		commit_training([10,10,0,0,0])
		assert(saved==profile_code() and rebuild.visible)
		rebuild.submit()
		assert(not rebuild.visible and points()==0 and awakened and finishes==12)
		ranks.fill(0)
		assert(read_training() and ranks==[0,0,0,2,10])
		print("PASS: rebuild cancel, reset, lockout, budget, rank cap and saved redistribution")
		finishes = 39
		for i in 3: switch_course()
		assert(not storm and not tide)
		finishes = 40
		ranks.fill(8)
		for i in 3: switch_course()
		assert(tide and not wind_at(239.99) and wind_at(240) and not wind_at(300))
		for rank in [8,10]:
			ranks.fill(rank)
			finishes = rank*5
			var mistimed = time_trial(0)
			var current = time_trial(240)
			print("Undertow rank ",rank," early ",mistimed," timed ",current)
			assert(mistimed[0]>1 and current[0]==1 and current[1]<mistimed[1])
		assert(has_gold("240") and ribbons[3].visible)
		switch_course()
		assert(not storm and not tide)
		frames = load_clip("finish")
		toggle_replay()
		advance(.016)
		assert(course_map.wind_start==240 and gates.visible)
		toggle_replay()
		splits.reload()
		assert(splits.best.size()==4)
		var latest = profile_code()
		appearance = 215
		open_profile()
		var exported = entry.text
		overlay.hide()
		assert(exported==transfer_code() and exported.length()<=entry.max_length)
		appearance = 0
		assert(latest.begins_with("FB3-") and latest.length()<=entry.max_length)
		frames.clear()
		memory_frames.clear()
		finishes = 0
		awakened = false
		splits.best.clear()
		assert(not import_code(latest.left(-1)))
		assert(import_code(latest) and profile_code()==latest and ribbons[3].visible)
		assert(appearance==0)
		splits.best.clear()
		finishes = 0
		awakened = false
		var real_path = profile_path
		profile_path = "user://missing-folder/profile.cfg"
		assert(not import_code(exported) and appearance==0 and empty_profile())
		profile_path = real_path
		assert(not import_code(exported.replace("215-","214-")) and empty_profile())
		assert(import_code(exported) and wearing==215 and profile_code()==latest)
		assert(not import_code(exported) and ribbons[3].visible)
		appearance = 0
		assert(read_training() and appearance==215 and transfer_code()==exported)
		print("PASS: FB4 full records, failed write rollback, typo, overwrite and reload")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(splits.path))
		print("PASS: Undertow unlock, timed win, replay, fourth ribbon and FB3")
		for suffix in ["",".bak"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path+suffix))
		for slot in ["finish","awakening","drive"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(clip_path(slot)))
		get_tree().quit()

var drive_button := Button.new()
var drive_clip := []
var drive_pending := []
# Keep 1.5 s at 60 Hz plus the tick that will be replaced by activation.
const LEAD_TICKS = 90
const DRIVE_LIMIT = 600 + LEAD_TICKS
var lead := []
var memory_button = Button.new()
var memory_frames = []
var playing = []
var previous_title = ""

func clip_path(slot):
	return "user://" + ("test-" if test else "") + slot + ".clip"

func save_clip(slot, samples = frames):
	clip_looks[slot] = appearance
	clip_agility[slot] = ranks[3]
	var path = ProjectSettings.globalize_path(clip_path(slot))
	var file = FileAccess.open(path+".tmp", FileAccess.WRITE)
	if not file: return false
	file.store_32(11)
	file.store_32(appearance)
	file.store_32(ranks[3])
	file.store_var(samples, false)
	file.flush()
	var ok = file.get_error() == OK
	file.close()
	return ok and DirAccess.rename_absolute(path+".tmp",path) == OK

func load_clip(slot):
	var path = clip_path(slot)
	if not FileAccess.file_exists(path): return []
	var file = FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length() > 1048576 or file.get_length()<9: return []
	var version = file.get_32()
	if version not in [1,2,3,4,5,6,7,8,9,10,11]: return []
	var identity = file.get_32() if version>=2 else 0
	if identity<0 or identity>=(FighterRig.LOOK_COUNT if version>=10 else FighterRig.TEXTURE_STEP if version==9 else 69984 if version==8 else 23328 if version==7 else 11664 if version==6 else 5832 if version==5 else 1944 if version==4 else 648 if version==3 else 216): return []
	var agility := file.get_32() if version==11 else 0
	if agility>CAP: return []
	var offset = file.get_position()
	var size = file.get_32()
	if size != file.get_length()-offset-4: return []
	file.seek(offset)
	var data = file.get_var(false)
	if typeof(data) != TYPE_ARRAY or data.is_empty() or data.size() > 3000: return []
	var seen = false
	for frame in data:
		if typeof(frame) != TYPE_ARRAY or frame.size() not in [3,4,5,6,7]: return []
		if frame.size()==7:
			if slot!="drive" or typeof(frame[6])!=TYPE_VECTOR2I: return []
			var launch = frame[6]
			if launch.x<0 or launch.x>=120 or launch.y<0 or launch.y>3: return []
		if frame.size()>=6:
			var clock = frame[5]
			if typeof(clock)!=TYPE_VECTOR2 or not clock.is_finite(): return []
			if clock.x<0 or clock.y<0 or clock.x+clock.y>7.001: return []
		if frame.size()>=5 and (typeof(frame[4])!=TYPE_INT or frame[4] not in [0,1,3]): return []
		if frame.size()>=4 and (typeof(frame[3])!=TYPE_INT or frame[3] not in [0,140,310,240]): return []
		if typeof(frame[0]) != TYPE_ARRAY or frame[0].size()!=6: return []
		for d in frame[0]:
			if typeof(d)!=TYPE_FLOAT or not is_finite(d) or d<0 or d>400: return []
		if typeof(frame[1])!=TYPE_FLOAT or not is_finite(frame[1]) or absf(frame[1])>2.5: return []
		if typeof(frame[2])!=TYPE_STRING or frame[2].length()>128: return []
		if frame[1]>0: seen = true
	if slot=="awakening" and not seen: return []
	if slot=="drive":
		if data.size()>DRIVE_LIMIT or not data.all(func(f): return f.size()>=6): return []
		var onset = data.find_custom(func(f): return f[5].y>0.)
		if onset<0 or onset>LEAD_TICKS or data[onset][5].x>.001: return []
		for i in onset:
			if data[i][5]!=Vector2.ZERO: return []
	elif not data.back()[0].all(func(d): return d==400): return []
	clip_looks[slot] = identity
	clip_agility[slot] = agility
	return data

func show_clips():
	drive_button.visible = not drive_clip.is_empty()
	replay.text = "FINISH" if drive_button.visible else "WATCH FINISH"
	replay.offset_right = 234 if drive_button.visible else 440
	replay.visible = not frames.is_empty()
	memory_button.visible = awakened or not memory_frames.is_empty()
	memory_button.text = "PREVIEW AWAKENING" if memory_frames.is_empty() else "LIMIT BREAKER"

func setup_clips(hud):
	hud.add_child(drive_button)
	drive_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	drive_button.offset_left = 248
	drive_button.offset_right = 440
	drive_button.offset_top = -150
	drive_button.offset_bottom = -50
	drive_button.text = "OVERDRIVE"
	drive_button.add_theme_font_size_override("font_size",23)
	drive_button.pressed.connect(toggle_replay.bind(false,false,true))
	hud.add_child(memory_button)
	memory_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	memory_button.offset_left = -175
	memory_button.offset_right = 175
	memory_button.offset_top = -150
	memory_button.offset_bottom = -50
	memory_button.text = "LIMIT BREAKER"
	memory_button.add_theme_font_size_override("font_size",24)
	memory_button.pressed.connect(toggle_replay.bind(true))
	if not test:
		frames = load_clip("finish")
		memory_frames = load_clip("awakening")
		drive_clip = load_clip("drive")
	show_clips()

var transport = HBoxContainer.new()
var pause_button = Button.new()
var speed_button = Button.new()
var moment_button = Button.new()
var playhead = ProgressBar.new()
var frozen = false
var slow = false
var hold_tick = false
var moment = -1

var clean_button = Button.new()
var clean_view = Button.new()
var landing_button := Button.new()
var crossing_index := -1
var landing_mode := false
var landing_tail := 0

func start_landing():
	if cursor<0 or clean_view.visible or crossing_index<0: return
	landing_mode = true
	show_transport(false)
	if frozen: toggle_pause()
	display_clip(maxi(0,crossing_index-2*Engine.physics_ticks_per_second))

func frame_landing(index: int):
	var age := float(index+landing_tail-crossing_index)/Engine.physics_ticks_per_second
	var close := smoothstep(-2.,1.6,age)
	var target: Vector3 = fighters[0].position+Vector3.UP*.1
	# Keep the camera inside the player's lane to avoid adjacent finishers.
	camera.position = target+Vector3(lerpf(-1.2,1.1,close),lerpf(3.2,1.22,close),-3.65)
	camera.look_at(target)
	camera.fov = lerpf(63.,44.,close)

func setup_clean_view(hud):
	hud.add_child(clean_button)
	clean_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	clean_button.offset_left = 208
	clean_button.offset_right = 440
	clean_button.offset_top = -150
	clean_button.offset_bottom = -50
	clean_button.text = "CLEAN LOOP\nTap to return"
	clean_button.add_theme_font_size_override("font_size",22)
	clean_button.pressed.connect(start_clean_loop)
	clean_button.hide()
	hud.add_child(landing_button)
	landing_button.position = Vector2(56,152)
	landing_button.size = Vector2(208,92)
	landing_button.text = "LANDING"
	landing_button.add_theme_font_size_override("font_size",22)
	landing_button.pressed.connect(start_landing)
	landing_button.hide()
	# A transparent touch surface keeps the first returning tap off the controls.
	hud.add_child(clean_view)
	clean_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clean_view.self_modulate = Color.TRANSPARENT
	clean_view.focus_mode = Control.FOCUS_NONE
	clean_view.pressed.connect(leave_clean_loop)
	clean_view.hide()

func show_transport(enabled):
	transport.visible = enabled
	replay.visible = enabled
	playhead.visible = enabled
	landing_button.visible = enabled and crossing_index>=0
	clean_button.visible = enabled
	clean_view.visible = not enabled

func start_clean_loop():
	if cursor<0 or clean_view.visible: return
	show_transport(false)
	if frozen: toggle_pause()
	display_clip(0)

func leave_clean_loop():
	if cursor<0 or not clean_view.visible: return
	landing_mode = false
	landing_tail = 0
	show_transport(true)
	if not frozen: toggle_pause()
	display_clip(maxi(0,cursor-1))

func setup_transport(hud):
	setup_clean_view(hud)
	hud.add_child(transport)
	transport.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	transport.offset_left = 452
	transport.offset_right = -56
	transport.offset_top = -150
	transport.offset_bottom = -50
	transport.add_theme_constant_override("separation",8)
	var back = Button.new()
	var ahead = Button.new()
	for b in [back,pause_button,ahead,speed_button,moment_button]:
		transport.add_child(b)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",23)
	back.text = "−2 s"
	ahead.text = "+2 s"
	moment_button.text = "AWAKEN"
	back.pressed.connect(skip_clip.bind(-2))
	ahead.pressed.connect(skip_clip.bind(2))
	pause_button.pressed.connect(toggle_pause)
	speed_button.pressed.connect(toggle_speed)
	moment_button.pressed.connect(jump_moment)
	hud.add_child(playhead)
	playhead.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	playhead.offset_left = 56
	playhead.offset_right = -56
	playhead.offset_top = -171
	playhead.offset_bottom = -159
	playhead.show_percentage = false
	transport.hide()
	playhead.hide()

func toggle_pause():
	if cursor<0: return
	frozen = not frozen
	pause_button.text = "PLAY" if frozen else "PAUSE"

func toggle_speed():
	if cursor<0: return
	slow = not slow
	hold_tick = false
	speed_button.text = "0.5×" if slow else "1×"

func skip_clip(seconds):
	if cursor<0: return
	var index = maxi(0,cursor-1)+seconds*Engine.physics_ticks_per_second
	display_clip(clampi(index,0,playing.size()-1))
	if cursor==playing.size() and not frozen: toggle_pause()

func jump_moment():
	if cursor>=0 and moment>=0: display_clip(moment)

func display_clip(index):
	var frame = playing[index]
	title.text = "REPLAY    /    " + frame[2]
	var look = frame[4] if frame.size()>=5 else int(awakened and (moment<0 or index>=moment))
	render_race(frame[0],frame[1],look,frame[5] if frame.size()>=6 else Vector2.ZERO,
		frame[6] if frame.size()==7 else Vector2i(-1,0),index)
	if landing_mode:
		frame_landing(index)
		course_map.strength = 0.
	cursor = index+1
	playhead.value = cursor
	hold_tick = slow

var graphics_button = Button.new()
var diagnostics = Label.new()
var measuring = false
var sample_start = -1
var last_sample = 0
var sample_count = 0
var stalls = 0
var worst_ms = 0.
var report_ready = false

func start_graphics():
	if not selector.visible or running or cursor>=0: return
	selector.hide()
	measuring = true
	report_ready = false
	sample_start = -1
	sample_count = 0
	stalls = 0
	worst_ms = 0.
	toggle_replay(false,true)
	transport.hide()
	playhead.hide()
	clean_button.hide()
	diagnostics.text = "GRAPHICS TEST    /    Preparing"
	diagnostics.show()
	render_sample(0.)

func render_sample(seconds):
	# Four three-second passes and a 2.5 s transformation at the flight gate.
	var remaining = 0.
	var d = seconds*100./3.
	var look = 0
	if seconds>=9.:
		d = 300.+maxf(seconds-11.5,0.)*100./3.
		remaining = maxf(0.,11.5-seconds)
		look = 3
	var lanes = [d]
	for offset in [3.,-2.,5.,1.,-4.]:
		lanes.append(clampf(d+offset,0.,400.))
	title.text = "GRAPHICS TEST    /    "+STAGES[mini(3,int(d/100))]
	render_race(lanes,remaining,look)

func measure_frame(now):
	if report_ready: return
	if sample_start<0:
		sample_start = now
		last_sample = now
		return
	var ms = (now-last_sample)/1000.
	if ms<=0: return
	last_sample = now
	sample_count += 1
	worst_ms = maxf(worst_ms,ms)
	if ms>50.: stalls += 1
	var elapsed = (now-sample_start)/1000000.
	report_ready = elapsed>=14.5
	render_sample(minf(elapsed,14.5))
	var size = DisplayServer.window_get_size()
	diagnostics.text = "%s    /    %d × %d    /    %.1f FPS average\n%.1f ms longest frame    /    %d over 50 ms" % ["COMPLETE" if report_ready else "TESTING",size.x,size.y,sample_count/elapsed,worst_ms,stalls]

func _process(_dt):
	if wardrobe.visible and show_stride: preview_stride(_dt)
	if measuring and not report_ready: measure_frame(Time.get_ticks_usec())

func toggle_replay(memory = false, demo = false, drive = false):
	if selector.visible or overlay.visible or rebuild.visible: return
	if running: return
	if cursor < 0:
		playing = drive_clip if drive else (memory_frames if memory else frames)
		previewing = demo or (memory and awakened and memory_frames.is_empty())
		if previewing:
			playing = []
			var ticks = Engine.physics_ticks_per_second
			for tick in int(2.5*ticks):
				playing.append([[300.,314.,310.,305.,297.,293.],2.5-float(tick)/ticks,"PREVIEW",0])
		if playing.is_empty(): return
		var slot := "drive" if drive else "awakening" if memory else "finish"
		replay_agility = 0 if previewing else clip_agility.get(slot,0)
		if not previewing: apply_look(clip_looks.get(slot,0))
		course.hide()
		mastery.hide()
		edit_stats.hide()
		transfer.hide()
		playback_wind = playing[0][3] if playing[0].size()>=4 else 0
		place_gates(playback_wind)
		splits.hide()
		previous_title = title.text
		cursor = 0
		get_tree().quit_on_go_back = false
		training.hide()
		action.hide()
		drive_button.hide()
		memory_button.hide()
		replay.show()
		replay.text = "EXIT"
		replay.offset_right = 196
		frozen = false
		slow = false
		hold_tick = false
		moment = playing.find_custom(func(sample): return sample[1]>0)
		moment_button.text = "BOOST" if drive else "AWAKEN"
		if drive: moment = playing.find_custom(func(f): return f[5].y>0.)
		moment_button.visible = moment>=0
		pause_button.text = "PAUSE"
		speed_button.text = "1×"
		playhead.max_value = playing.size()
		playhead.value = 0
		crossing_index = -1 if drive or previewing else playing.find_custom(func(f): return f[0][0]>=400.)
		show_transport(true)
	else:
		measuring = false
		diagnostics.hide()
		cursor = -1
		get_tree().quit_on_go_back = true
		replay.offset_right = 440
		landing_button.hide()
		landing_mode = false
		landing_tail = 0
		clean_button.hide()
		clean_view.hide()
		transport.hide()
		playhead.hide()
		previewing = false
		apply_look(appearance)
		playing = []
		training.show()
		action.show()
		show_clips()
		show_course()
		splits.visible = splits.times.size()==4
		title.text = previous_title
		render_race()


var start_ticks = 0
var lights = []
var coach = Label.new()
var charge = ProgressBar.new()

# One second to get ready, then three sweeps, each with one attempt.
const START_SECONDS = 10
# Fraction of a three-second sweep on each side of center.
const TARGET_HALF = [14.5/180., 6.5/180., 2.5/180.]
const CENTER_SPEED = [1.,1.5,2.]

# Equal sweep durations. The middle 30% of time has constant, faster travel.
func indicator(slot: int, phase: float) -> float:
	var x := phase-.5
	var speed: float = CENTER_SPEED[slot]
	if absf(x)<=.15: return .5+x*speed
	return .5+signf(x)*lerpf(.15*speed,.5,(absf(x)-.15)/.35)

var zone := ColorRect.new()

func in_target(slot: int, phase: float) -> bool:
	return absf(phase-.5)<=TARGET_HALF[slot]+.000001

var attempts := 0
var locks := 0
var lock_button := Button.new()
var rail := ColorRect.new()
var needle := ColorRect.new()

func launch_level() -> int:
	return count_locks(locks)

func sweep_time() -> float:
	return 9.-float(start_ticks)/Engine.physics_ticks_per_second

# One draw for track-level arcs that become short launch streaks.
var grid_lights := MultiMeshInstance3D.new()
var launch_fx := MultiMeshInstance3D.new()

func setup_launch_fx():
	var pool := MultiMesh.new()
	pool.transform_format = MultiMesh.TRANSFORM_3D
	pool.use_colors = true
	var strip := BoxMesh.new()
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	strip.material = paint
	pool.mesh = strip
	pool.instance_count = 36
	var lamps := MultiMesh.new()
	lamps.transform_format = MultiMesh.TRANSFORM_3D
	lamps.use_colors = true
	lamps.mesh = strip
	lamps.instance_count = 6
	for j in 6:
		var band := floori(j/2.)
		var offset := Vector3(-1.25+(j%2*2-1)*.94,.009,.68-band*.68)
		lamps.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3(.105,.014,.48)),offset))
		lamps.set_instance_color(j,Color(["ff325a","ff9654","ffe28a"][band]))
	grid_lights.multimesh = lamps
	grid_lights.hide()
	add_child(grid_lights)
	var drive_pool := MultiMesh.new()
	drive_pool.transform_format = MultiMesh.TRANSFORM_3D
	drive_pool.use_colors = true
	drive_pool.mesh = strip
	drive_pool.instance_count = 36
	drive_fx.multimesh = drive_pool
	drive_fx.hide()
	add_child(drive_fx)
	launch_fx.multimesh = pool
	add_child(launch_fx)
	launch_fx.hide()

func frame_start(launch := Vector2i(-1,0)):
	var elapsed := clampf(START_SECONDS-float(start_ticks)/Engine.physics_ticks_per_second,0.,10.)
	var release := float(elapsed_ticks)/Engine.physics_ticks_per_second
	var power := launch_level()
	if launch.x>=0:
		elapsed = START_SECONDS
		release = float(launch.x)/Engine.physics_ticks_per_second
		power = launch.y
	var player = fighters[0]
	for i in 6:
		fighters[i].set_position_pose(elapsed,release,power if i==0 else 0)
	var cut := smoothstep(0.,1.1,elapsed)*(1.-smoothstep(0.,1.65,release))
	var angle := 2.57-.23*smoothstep(1.,10.,elapsed)
	var eye: Vector3 = player.position+Vector3(5.*sin(angle),1.05,5.*cos(angle))
	var target: Vector3 = player.position+Vector3(0,.14,-.27)
	camera.position = eye if cut>=1. else camera.position.lerp(eye,cut)
	camera.look_at((point(1.6-player.position.z)+Vector3.UP*1.45).lerp(target,cut))
	camera.fov = lerpf(camera.fov,53.-3.*smoothstep(7.,10.,elapsed),cut)
	grid_lights.visible = power>0 and release<1.25
	if grid_lights.visible: grid_lights.multimesh.visible_instance_count = power*2
	launch_fx.visible = power>0 and release<1.25
	if not launch_fx.visible: return
	var pool := launch_fx.multimesh
	pool.visible_instance_count = power*12
	launch_fx.position = Vector3(player.position.x,.04,player.position.z)
	var push := smoothstep(0.,.24,release)
	var fade := 1.-smoothstep(.65,1.25,release)
	for j in power*12:
		var band := floori(j/12.)
		var phase := j*TAU/12.+elapsed*(1.+band*.3)
		var radius := .53+band*.17+.036*sin(elapsed*7.)
		var arc := Vector3(radius*cos(phase),.009*band,radius*sin(phase))
		var trail := Vector3((1 if j%2 else -1)*(.32+.18*band),.015*band,.48+(j%12)*.19)
		var size := Vector3(.048,.026,lerpf(.2,.86,push))*maxf(.001,fade)
		var axis := Basis(Vector3.UP,lerp_angle(-phase,0.,push))*Basis.from_scale(size)
		pool.set_instance_transform(j,Transform3D(axis,arc.lerp(trail,push)))
		pool.set_instance_color(j,Color(["ff325a","ff9654","ffe28a"][band]))

func setup_launch(hud):
	setup_launch_fx()
	hud.add_child(lock_button)
	lock_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	lock_button.offset_left = -440
	lock_button.offset_right = -56
	lock_button.offset_top = -150
	lock_button.offset_bottom = -50
	lock_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	lock_button.add_theme_font_size_override("font_size",28)
	lock_button.pressed.connect(lock_start)
	lock_button.hide()
	hud.add_child(rail)
	rail.set_anchors_preset(Control.PRESET_CENTER)
	rail.offset_left = -300
	rail.offset_right = 300
	rail.offset_top = 122
	rail.offset_bottom = 152
	rail.color = Color("211737")
	rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.add_child(zone)
	zone.color = Color("13caa1")
	zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.add_child(needle)
	needle.size = Vector2(10,54)
	needle.position.y = -12
	needle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.hide()

# Practice uses the race's fixed clock, indicator and lock rules. Its state is local.
var practice_button := Button.new()
var drill := ColorRect.new()
var drill_rail: ColorRect
var drill_tap: Button
var drill_next := Button.new()
var drill_exit := Button.new()
var drill_header := Label.new()
var drill_status := Label.new()
var drill_stats := Label.new()
var drill_rows := []
var drill_ticks := 0
var drill_locks := 0
var drill_attempts := 0
var drill_count := 0
var drill_perfect := 0
var drill_hits := [0,0,0]

func setup_drill():
	practice_button.text = "START PRACTICE"
	practice_button.add_theme_font_size_override("font_size",24)
	practice_button.pressed.connect(open_drill)
	selector.add_child(drill)
	drill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	drill.color = Color("100c21")
	drill.hide()
	drill_rail = rail.duplicate(0)
	drill_tap = lock_button.duplicate(0)
	drill.add_child(drill_rail)
	drill.add_child(drill_tap)
	drill_tap.pressed.connect(drill_press)
	for b in [drill_next,drill_exit]:
		drill.add_child(b)
		b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		b.offset_left = -440
		b.offset_right = -56
		b.offset_top = -150
		b.offset_bottom = -50
		b.add_theme_font_size_override("font_size",26)
	drill_next.pressed.connect(begin_drill)
	drill_exit.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	drill_exit.offset_left = -252
	drill_exit.offset_right = -56
	drill_exit.offset_top = 38
	drill_exit.offset_bottom = 112
	drill_exit.text = "EXIT"
	drill_exit.pressed.connect(exit_drill)
	for i in 3:
		var card := Label.new()
		drill.add_child(card)
		card.set_anchors_preset(Control.PRESET_CENTER)
		card.offset_left = -536+360*i
		card.offset_right = card.offset_left+352
		card.offset_top = -167
		card.offset_bottom = 14
		card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		card.add_theme_font_size_override("font_size",28)
		var box := StyleBoxFlat.new()
		box.bg_color = Color("251e42")
		box.set_corner_radius_all(18)
		card.add_theme_stylebox_override("normal",box)
		drill_rows.append(card)
	for label in [drill_header,drill_status,drill_stats]:
		drill.add_child(label)
		label.position = Vector2(58,45)
		label.add_theme_font_size_override("font_size",26)
	drill_header.add_theme_font_size_override("font_size",34)
	drill_header.modulate = Color("c9afff")
	drill_stats.position.y = 119
	drill_status.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	drill_status.offset_left = 56
	drill_status.offset_right = 785
	drill_status.offset_top = -152
	drill_status.offset_bottom = -48
	drill_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func open_drill():
	if running or cursor>=0 or not selector.visible or wardrobe.visible: return
	drill.show()
	get_tree().quit_on_go_back = false
	drill_count = 10
	begin_drill()

func exit_drill():
	drill_ticks = 0
	drill.hide()
	get_tree().quit_on_go_back = true

func begin_drill():
	if not drill.visible or drill_ticks>0: return
	if drill_count==10:
		drill_count = 0
		drill_perfect = 0
		drill_hits.fill(0)
	drill_locks = 0
	drill_attempts = 0
	drill_ticks = START_SECONDS*Engine.physics_ticks_per_second
	drill_header.text = "START PRACTICE     /     %02d OF 10" % (drill_count+1)
	drill_stats.text = "One tap per sweep. A miss costs one lock. Skipping keeps your locks."
	for i in 3:
		drill_rows[i].text = "SWEEP %d\n—" % (i+1)
		drill_rows[i].modulate = Color("c9bfea")
	drill_next.hide()
	drill_rail.show()
	drill_tap.show()
	refresh_drill()

func drill_press():
	var hz := Engine.physics_ticks_per_second
	var t := 9.-float(drill_ticks)/hz
	if drill_ticks<=0 or t<0.: return
	var slot := floori(t/3.)
	var bit := 1<<slot
	if drill_attempts&bit: return
	drill_attempts |= bit
	var hit := in_target(slot,t/3.-slot)
	drill_locks = score_lock(drill_locks,bit,hit)
	if hit: drill_hits[slot] += 1
	var ms := roundi(1000.*(t-3.*slot-1.5))
	var timing := "Centered" if ms==0 else "%d ms %s" % [absi(ms),"early" if ms<0 else "late"]
	drill_rows[slot].text = "SWEEP %d\n%s\n%s" % [slot+1,"LOCKED" if hit else "MISSED",timing]
	drill_rows[slot].modulate = Color("62ffd3" if hit else "ff899a")
	refresh_drill()

func refresh_drill():
	var hz := Engine.physics_ticks_per_second
	var level := count_locks(drill_locks)
	for i in 3:
		if drill_ticks==(6-i*3)*hz and not drill_attempts&(1<<i):
			drill_rows[i].text = "SWEEP %d\nSkipped" % (i+1)
	if drill_ticks>0:
		draw_sweep(9.-float(drill_ticks)/hz,drill_attempts,drill_locks,drill_rail.get_child(0),drill_rail.get_child(1),drill_tap)
		drill_status.text = "%d / 3 locked     •     %.1f s left\nPractice only    /    No rewards or records" % [level,float(drill_ticks)/hz]
		return
	drill_count += 1
	if level==3: drill_perfect += 1
	drill_rail.hide()
	drill_tap.hide()
	drill_next.text = "NEW SET" if drill_count==10 else "NEXT START"
	drill_next.show()
	drill_stats.text = "Hits by sweep     1   %d/%d          2   %d/%d          3   %d/%d" % [drill_hits[0],drill_count,drill_hits[1],drill_count,drill_hits[2],drill_count]
	drill_status.text = "Launch level %d     •     Level 3 starts   %d / %d\nTiming uses game ticks at %d Hz" % [level,drill_perfect,drill_count,hz]

func count_locks(mask: int) -> int:
	return (mask&1)+((mask>>1)&1)+((mask>>2)&1)

func score_lock(mask: int, bit: int, hit: bool) -> int:
	if hit: return mask|bit
	return mask & ~(2 if mask&2 else 1)

func lock_start():
	if not running or pause_screen.visible or start_ticks<=0 or sweep_time()<0.: return
	var slot := floori(sweep_time()/3.)
	var bit := 1<<slot
	if attempts&bit: return
	attempts |= bit
	locks = score_lock(locks,bit,in_target(slot,sweep_time()/3.-slot))
	render_race()
	show_launch()

func show_launch():
	var t := sweep_time()
	var slot := maxi(0,floori(t/3.))
	var bit := 1<<slot
	var late := draw_sweep(t,attempts,locks,zone,needle,lock_button)
	var spent := (attempts&bit)!=0
	for i in 3:
		lights[i].color = Color("62ffd3") if locks&(1<<i) else Color("ff5369") if i<slot or (i==slot and (spent or late)) else Color("554976")
	coach.text = "One tap per sweep. Miss costs 1 lock.\n%d / 3 locked    •    Launch in %.1f s" % [launch_level(),maxf(.1,9.-t)]

func draw_sweep(t: float, taken: int, mask: int, target: ColorRect, marker: ColorRect, button: Button) -> bool:
	var slot := maxi(0,floori(t/3.))
	var bit := 1<<slot
	var phase := maxf(0.,t/3.-slot)
	var half_width: float = TARGET_HALF[slot]*CENTER_SPEED[slot]
	target.position.x = 600*(.5-half_width)
	target.size = Vector2(1200*half_width,30)
	var hit := in_target(slot,phase)
	var spent := (taken&bit)!=0
	var late: bool = phase>.5+TARGET_HALF[slot]+.000001
	marker.position.x = indicator(slot,phase)*600.-5.
	marker.color = Color("ffda72") if hit else Color.WHITE
	button.disabled = t<0. or spent
	button.text = "GET READY" if t<0. else ("TAP NOW" if hit else "LOCK CHARGE")
	if late: button.text = "WAIT"
	if spent: button.text = "LOCKED" if mask&bit else "MISSED"
	return late

func setup_start(hud):
	setup_launch(hud)
	hud.add_child(coach)
	coach.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	coach.offset_left = 56
	coach.offset_right = 780
	coach.offset_top = -145
	coach.offset_bottom = -50
	coach.add_theme_font_size_override("font_size",26)
	coach.add_theme_constant_override("outline_size",7)
	coach.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	coach.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coach.hide()
	for i in 3:
		var light = ColorRect.new()
		hud.add_child(light)
		light.set_anchors_preset(Control.PRESET_CENTER)
		light.offset_left = -183+126*i
		light.offset_right = -69+126*i
		light.offset_top = -114
		light.offset_bottom = -96
		light.mouse_filter = Control.MOUSE_FILTER_IGNORE
		light.hide()
		lights.append(light)
	hud.add_child(charge)
	charge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	charge.offset_left = -440
	charge.offset_right = -56
	charge.offset_top = -174
	charge.offset_bottom = -158
	charge.show_percentage = false
	charge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill = StyleBoxFlat.new()
	fill.bg_color = Color("ff315d")
	charge.add_theme_stylebox_override("fill",fill)
	charge.hide()

# Offline trials stay in memory during interruptions. Never advance on focus gain.
var suspend_button = Button.new()
var pause_screen = ColorRect.new()
var pause_status = Label.new()
var resume_button = Button.new()

func setup_pause(hud):
	hud.add_child(suspend_button)
	suspend_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	suspend_button.offset_left = -238
	suspend_button.offset_right = -56
	suspend_button.offset_top = 186
	suspend_button.offset_bottom = 278
	suspend_button.text = "PAUSE"
	suspend_button.add_theme_font_size_override("font_size",24)
	suspend_button.pressed.connect(pause_trial)
	suspend_button.hide()
	hud.add_child(pause_screen)
	pause_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_screen.color = Color("0e0924ef")
	pause_screen.hide()
	pause_screen.add_child(pause_status)
	pause_status.set_anchors_preset(Control.PRESET_CENTER)
	pause_status.offset_left = -490
	pause_status.offset_right = 490
	pause_status.offset_top = -162
	pause_status.offset_bottom = 8
	pause_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pause_status.add_theme_font_size_override("font_size",32)
	pause_status.modulate = Color("e3d6ff")
	pause_screen.add_child(resume_button)
	resume_button.set_anchors_preset(Control.PRESET_CENTER)
	resume_button.offset_left = -215
	resume_button.offset_right = 215
	resume_button.offset_top = 48
	resume_button.offset_bottom = 158
	resume_button.add_theme_font_size_override("font_size",28)
	resume_button.text = "RESUME TRIAL"
	resume_button.pressed.connect(resume_trial)

# Reconstruct an interrupted offline trial from its fixed ticks and recorded inputs.
# The profile includes the finish count, so a completed run cannot be claimed twice.
const CHECKPOINT = "user://paused_v1.txt"
var elapsed_ticks = 0
var activation_tick = -1
var rebuilding_race = false

func forget_pause():
	if not test and FileAccess.file_exists(CHECKPOINT):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CHECKPOINT))

func save_pause():
	var body = "%s|%d|%d|%d|%d|%d" % [profile_code(),selected_trial(),start_ticks,elapsed_ticks,activation_tick,int(surge)]
	body += "|%d|%d" % [attempts,locks]
	var path = ProjectSettings.globalize_path(CHECKPOINT)
	var out = FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not out: return false
	out.store_string(body+"|"+str(body.hash()))
	out.flush()
	var ok = out.get_error()==OK
	out.close()
	return ok and DirAccess.rename_absolute(path+".tmp",path)==OK

func recover_pause():
	if not FileAccess.file_exists(CHECKPOINT): return
	var source = FileAccess.open(CHECKPOINT,FileAccess.READ)
	if not source: return
	var raw = source.get_as_text() if source.get_length()<=256 else ""
	source.close()
	var fields = raw.split("|")
	if fields.size() not in [7,9] or fields[0]!=profile_code(): return
	if str("|".join(fields.slice(0,fields.size()-1)).hash())!=fields[-1]: return
	for i in range(1,fields.size()-1):
		if not fields[i].is_valid_int() or fields[i].length()>5: return
	var index = int(fields[1])
	var countdown = int(fields[2])
	var ticks = int(fields[3])
	var trigger = int(fields[4])
	var had_surge = int(fields[5])
	if index<0 or index>=UNLOCK_AT.size() or finishes<UNLOCK_AT[index]: return
	if countdown<0 or countdown>START_SECONDS*Engine.physics_ticks_per_second or ticks<0 or ticks>6000: return
	if trigger< -1 or trigger>ticks or had_surge not in [0,1]: return
	if countdown>0 and (trigger>=0 or ticks>0): return
	var tried := int(fields[6]) if fields.size()==9 else 0
	var hit_mask := int(fields[7]) if fields.size()==9 else 0
	if tried<0 or tried>7 or hit_mask<0 or (hit_mask & tried)!=hit_mask: return
	for slot in 3:
		var elapsed := 9.-float(countdown)/Engine.physics_ticks_per_second
		if tried&(1<<slot) and elapsed<slot*3.: return
		if hit_mask&(1<<slot) and elapsed+.000001<slot*3.+1.5-3.*TARGET_HALF[slot]: return
	if had_surge and not awakened: return
	rebuilding_race = true
	open_selector()
	choose_trial(index)
	if had_surge: awakened = false
	tap_action()
	start_ticks = countdown
	attempts = tried
	locks = hit_mask
	if countdown==0:
		action.disabled = false
		action.text = "CRIMSON OVERDRIVE"
		for tick in ticks:
			if tick==trigger: press()
			step(1./Engine.physics_ticks_per_second)
			capture_frame()
			if results.size()==6: break
		if trigger==ticks: press()
		update_pace()
	if results.size()==6 or surge!=bool(had_surge) or activation_tick!=trigger:
		forget_pause()
		get_tree().reload_current_scene.call_deferred()
		return
	render_race()
	guide()
	pause_trial()
	pause_status.text = pause_status.text.replace("PAUSED","RESTORED")
	rebuilding_race = false

func pause_trial():
	if not running or pause_screen.visible: return
	var state = "Overdrive ready"
	if used: state = "Overdrive spent"
	if boost>0: state = "Overdrive    /    %.2f s left" % boost
	if start_ticks>0: state = "Launch   %d / 3 locked" % launch_level()
	if reveal>0: state = "Limit Breaker"
	pause_status.text = "%s    /    PAUSED\n%d m    •    %.2f s\n%s" % [TRIAL_NAMES[selected_trial()],dist[0],player_time if dist[0]>=400 else race_time,state]
	if not test and not rebuilding_race and not save_pause():
		pause_status.text += "\nSave failed. Keep the app open."
	pause_screen.show()
	suspend_button.hide()
	action.disabled = true

func resume_trial():
	if not running or not pause_screen.visible: return
	forget_pause()
	pause_screen.hide()
	suspend_button.visible = reveal<=0
	action.disabled = used or reveal>0 or start_ticks>0 or dist[0]>=400

func _notification(what):
	if what not in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_GO_BACK_REQUEST]: return
	if not is_node_ready(): return
	if drill.visible:
		exit_drill()
		return
	if wardrobe.visible:
		if what==NOTIFICATION_WM_GO_BACK_REQUEST: close_look(false)
		return
	if running:
		pause_trial()
	elif measuring:
		toggle_replay()
	elif cursor>=0:
		if clean_view.visible: leave_clean_loop()
		elif not frozen: toggle_pause()

func tap_action():
	if running:
		press()
		return
	press()
	if not running: return
	start_ticks = START_SECONDS * Engine.physics_ticks_per_second
	action.disabled = true
	clock_label.hide()
	pace_label.hide()
	title.text = TRIAL_NAMES[selected_trial()]+"    /    400 m"
	charge.max_value = 5.0 + ranks[4]*.2
	render_race()
	guide()

func guide():
	suspend_button.visible = running and reveal<=0 and not pause_screen.visible
	var visible_now = running and reveal<=0 and dist[0]<400
	var seconds = ceili(float(start_ticks)/Engine.physics_ticks_per_second)
	for i in 3:
		lights[i].visible = visible_now and (seconds>0 or race_time<.5)
		lights[i].color = Color("62ffd3") if locks&(1<<i) else Color("554976")
	coach.visible = visible_now
	charge.visible = visible_now and boost>0
	if not visible_now:
		rail.hide()
		lock_button.hide()
		return
	rail.visible = visible_now and seconds>0
	lock_button.visible = rail.visible
	if running and cursor<0: action.visible = seconds==0 and reveal<=0
	if seconds>0:
		show_launch()
	elif boost>0:
		charge.value = boost
		coach.text = "OVERDRIVE    /    +85%% speed\nActivated at %.1f m" % splits.activation
	elif race_time<2. and launch_level()>0 and dist[0]<50.:
		coach.text = "Launch boost   +%d%%\nCrimson Overdrive ready" % (12*launch_level())
	elif used:
		coach.text = "Overdrive spent. Finish to earn a training point." if finishes==0 else ""
	elif storm and dist[0]<wind_start()+60:
		var hazard = "current" if tide else "headwind"
		var gap := ceili(wind_start()-dist[0])
		coach.text = "Save your boost for the %s at %d m." % [hazard,wind_start()]
		if gap>0 and gap<=20:
			coach.text = "%s in %d m   •   Wait to tap" % [hazard.capitalize(),gap]
		if wind_at(dist[0]): coach.text = "Tap now to break through the %s." % hazard
	else:
		coach.text = "One boost    /    %.1f seconds\nTap Crimson Overdrive when you’re ready." % charge.max_value
	coach.visible = not coach.text.is_empty()

func press():
	if pause_screen.visible or start_ticks>0: return
	if selector.visible or overlay.visible or rebuild.visible: return
	if cursor >= 0: return
	if running:
		if not used and reveal<=0 and dist[0]<400:
			activation_tick = elapsed_ticks
			splits.activation = dist[0]
			used = true
			boost = 5.0 + ranks[4]*.2
			if not lead.is_empty(): lead.pop_back()
			drive_pending = lead
			lead = []
			drive_pending.append(drive_sample("CRIMSON OVERDRIVE"))
			charge.max_value = boost
			action.disabled = true
		return
	course.hide()
	mastery.hide()
	edit_stats.hide()
	transfer.hide()
	splits.reset()
	attempts = 0
	locks = 0
	elapsed_ticks = 0
	reveal = 0.
	activation_tick = -1
	race_time = 0.0
	player_time = 0.0
	training.hide()
	replay.hide()
	memory_button.hide()
	drive_button.hide()
	drive_pending = []
	lead = []
	frames.clear()
	podium_ticks = 0
	dist.fill(0.)
	results.clear()
	running = true
	get_tree().quit_on_go_back = false
	used = false
	boost = 0.
	surge = false
	last_checkpoint = -1
	last_tenth = -1
	update_pace()
	action.text = "CRIMSON OVERDRIVE"

func step(dt):
	if pause_screen.visible or not running: return
	elapsed_ticks += 1
	if reveal>0:
		reveal -= dt
		if reveal<=0: action.disabled = used
		return
	var crossings = []
	for i in 6:
		if dist[i]>=400: continue
		var speed = SPEED[i]
		if tide: speed = TIDE_SPEEDS[i]
		elif sky: speed = SKY_SPEEDS[i]
		elif storm and i==1: speed = 6.5
		if wind_at(dist[i]) and (i!=0 or boost<=0): speed *= .5 if tide else .6
		if i==0:
			speed *= 1.0 + .02*ranks[int(dist[0]/100)]
			if elapsed_ticks<=2*Engine.physics_ticks_per_second: speed *= 1.+.12*launch_level()
			if boost>0: speed *= 1.85
			if surge: speed *= 1.45
		var before = dist[i]
		dist[i] = minf(400,before+speed*dt)
		if i==0: splits.track(before,dist[i],speed,race_time)
		if dist[i]>=400:
			var elapsed = (400.-before)/speed
			crossings.append([elapsed,i])
			if i==0: player_time = race_time+elapsed
	# Resolve close finishes by sub-tick time, independent of simulation order.
	crossings.sort_custom(func(a,b): return a[0]<b[0] if a[0]!=b[0] else a[1]<b[1])
	for crossing in crossings: results.append(crossing[1])
	race_time += dt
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
		if not test and not rebuilding_race:
			var save = FileAccess.open("user://limit.save",FileAccess.WRITE)
			if save: save.store_8(1)
		return
	title.text = "%s   /   %d m   /   #%d    %s" % [STAGES[mini(3,int(dist[0]/100))],dist[0],results.find(0)+1 if results.has(0) else place,"SURGE" if surge else ""]
	if storm:
		if dist[0]<wind_start():
			title.text += ("\nCURRENT IN %d m" if tide else "\nHEADWIND IN %d m") % ceili(wind_start()-dist[0])
		elif wind_at(dist[0]):
			if tide: title.text += "\n" + ("CURRENT BREAK" if boost>0 else "UNDERTOW    /    −50%")
			else: title.text += "\n" + ("WIND BREAK" if boost>0 else "HEADWIND    /    −40%")
		if not used: action.text = ("BREAK CURRENT" if tide else "PIERCE HEADWIND") if wind_at(dist[0]) else "CRIMSON OVERDRIVE"
	if used and boost<=0: action.text = "OVERDRIVE SPENT"
	if results.size()==6:
		if rebuilding_race: return
		forget_pause()
		splits.finish(wind_start(),surge)
		finishes += 1
		training.show()
		refresh_training()
		if not save_training(): summary.text = "Progress in memory only. Save failed."
		replay.text = "WATCH FINISH"
		replay.show()
		running = false
		get_tree().quit_on_go_back = true
		action.disabled = false
		action.text = "RACE AGAIN"
		show_course()
		title.text = "%s    /    #%d    /    %.2f s" % ["04 UNDERTOW" if tide else "03 SKYBREAK" if sky else "02 HEADWIND" if storm else "01 ASCENSION",results.find(0)+1,player_time]

# A fixed pool of crimson strips follows the course. Replay timing is
# independent of the current build, rank, playback speed and seek order.
var drive_fx := MultiMeshInstance3D.new()

func drive_clock() -> Vector2:
	if boost<=.00001 or dist[0]>=400.: return Vector2.ZERO
	return Vector2(maxf(0.,5.+ranks[4]*.2-boost),boost)

func drive_sample(label):
	var sample = [dist.duplicate(),reveal,label,wind_start(),mantle_state(),drive_clock()]
	if elapsed_ticks<120 and dist[0]<20.:
		sample.append(Vector2i(elapsed_ticks,launch_level()))
	return sample

func capture_frame():
	if not used and dist[0]<400.:
		if lead.size()>LEAD_TICKS: lead.pop_front()
		lead.append(drive_sample(title.text))
	elif not drive_pending.is_empty() and drive_pending.size()<DRIVE_LIMIT and drive_pending.back()[5].y>0.:
		drive_pending.append(drive_sample(title.text))
	if dist[0]>=275:
		frames.append([dist.duplicate(),reveal,title.text,wind_start(),mantle_state(),drive_clock()])

func show_drive(d: float, clock: Vector2, remaining: float):
	drive_fx.visible = remaining<=0. and clock.y>0. and d<400.
	if not drive_fx.visible: return
	launch_fx.hide()
	var age := clock.x
	var fade := smoothstep(0.,.35,clock.y)
	var punch := smoothstep(0.,.12,age)*(1.-smoothstep(.12,.65,age))*fade
	camera.fov += 7.*punch
	var player = fighters[0]
	var pool := drive_fx.multimesh
	drive_fx.position = player.position
	var swim := smoothstep(197.,203.,d)*(1.-smoothstep(297.,303.,d))
	var flight := smoothstep(299.,305.,d)
	var length := (2.9+flight*1.4+1.2*punch)*smoothstep(0.,.22,age)
	var center: Vector3 = point(d)
	var tangent: Vector3 = center-point(maxf(0.,d-1.))
	var pitch := atan2(tangent.y,-tangent.z)
	# Expanding segmented pressure ring normal to the direction of travel.
	var ring := Basis(Vector3.UP,atan2(-tangent.x,-tangent.z))*Basis(Vector3.RIGHT,pitch)
	for i in (16 if punch>.001 else 0):
		var angle := TAU*i/16.+age*1.8
		var axis := ring*Basis(Vector3.BACK,angle)
		var offset := axis.y*(.46+1.16*smoothstep(0.,.55,age))+ring.z*age*2.3
		var size := Vector3(.42,.065,.045)*maxf(.001,punch)
		pool.set_instance_transform(20+i,Transform3D(axis*Basis.from_scale(size),offset))
		pool.set_instance_color(20+i,Color("ffbf99") if i%4==0 else Color("ff1747"))
	pool.visible_instance_count = 36 if punch>.001 else 20
	# Two tapered wakes, with low spray in water and wider flight contrails.
	for side in [-1,1]:
		var last := Vector3(side*.31,.09,0)
		for i in 10:
			var u := (i+1)*.1
			var lag := length*u
			var wave := sin(8.*u-age*12.+side)
			var tip: Vector3 = point(maxf(0.,d-lag))-center
			tip.x += side*(.31+u*(.21+.34*flight+.4*swim)+wave*.06*u)
			tip.y += .09+u*(.13*wave+.17*flight)+swim*absf(wave)*.13
			var delta := tip-last
			var axis := Basis.IDENTITY
			if delta.length_squared()>.000001:
				axis = Basis.looking_at(delta,Vector3.UP)
			var width := (.13+.055*punch)*(1.-.82*u)*fade
			var size := Vector3(width,width*.74,maxf(.001,delta.length()*1.08))
			var slot := i+(10 if side>0 else 0)
			pool.set_instance_transform(slot,Transform3D(axis*Basis.from_scale(size),(tip+last)*.5))
			pool.set_instance_color(slot,Color("ffbd8b").lerp(Color("ed033a"),minf(1.,u*2.)))
			last = tip

func mantle_state():
	if not awakened: return 0
	return 3 if (running and (surge or boost>0)) else 1

# Each pass has a clear lead-in and exit away from gates and stage changes.
# Use only recorded distances. Blending both adjacent lanes prevents cuts
# when two opponents exchange places in a replay or a live race.
const SHOTS = [Vector2(20,74),Vector2(150,188),Vector2(250,286),Vector2(325,364)]
const SHOT_ANGLES = [2.16,1.18,1.94,2.04]
const SHOT_HEIGHTS = [4.9,7.5,5.7,5.4]

func track_field(positions):
	var meter: float = positions[0]
	var stage := clampi(int(meter/100.),0,3)
	var window: Vector2 = SHOTS[stage]
	var weight := smoothstep(window.x,window.x+12.,meter)*(1.-smoothstep(window.y-12.,window.y,meter))
	var side_view := smoothstep(285.,316.,meter)
	var finish_view := smoothstep(370.,399.,meter)
	var azimuth := .91+.18*sin(meter*.042)+.68*side_view+.65*finish_view
	var radius := 14.-1.5*side_view
	var height := 9.8+1.8*finish_view
	# Track from the exposed side of the wall and lift over the lip.
	var wall := smoothstep(87.,104.,meter)*(1.-smoothstep(192.,210.,meter))
	azimuth = lerpf(azimuth,.58+.18*sin(.068*meter),wall)
	height = lerpf(height,2.4+5.*smoothstep(183.,199.,meter),wall)
	radius = lerpf(radius,11.,wall)
	var air := smoothstep(304.,318.,meter)*(1.-smoothstep(379.,392.,meter))
	height -= air*5.4
	azimuth += air*.32*sin((meter-305.)*.09)
	var focus: Vector3 = point(meter+1.6)+Vector3.UP*1.45
	var anchor: Vector3 = point(meter)
	if weight>0.:
		var left := 1.-smoothstep(.65,5.5,absf(positions[2]-meter))
		var right := 1.-smoothstep(.65,5.5,absf(positions[3]-meter))
		# A packed field needs a wider composition than a breakaway pair.
		var spread := maxf(absf(positions[1]-meter),maxf(absf(positions[4]-meter),absf(positions[5]-meter)))
		weight *= maxf(left,right)*smoothstep(.5,4.,spread)
		var player: Vector3 = fighters[0].position
		var toward: Vector3 = (fighters[2].position-player)*left+(fighters[3].position-player)*right
		var pair := player+toward*(.38/maxf(1.,left+right))
		anchor = anchor.lerp(pair,weight)
		focus = focus.lerp(pair+Vector3.UP*.25+Vector3.FORWARD*.4,weight)
		azimuth = lerpf(azimuth,SHOT_ANGLES[stage],weight)
		height = lerpf(height,SHOT_HEIGHTS[stage],weight)
		radius = lerpf(radius,9.6,weight)
	# Keep the near lane below the player on screen. From above, favor
	# the downhill side of each turn so a higher rival cannot cross the sightline.
	var turn := smoothstep(300.,315.,meter)*(1.-smoothstep(383.,399.,meter))
	if turn>0.:
		var grade: float = (point(meter+4.).y-point(meter-4.).y)/8.
		azimuth = lerpf(azimuth,PI*.5-.49*atan(grade),turn)
		height += 2.7*turn
	camera.position = anchor+Vector3(sin(azimuth)*radius,height,cos(azimuth)*radius)
	# Move along the player sightline without copying stride or stroke bob.
	# The cliff needs its full width for six lanes, as do the opening grid
	# and the finish. Preserve the authored close shots for a contested pass.
	var street := smoothstep(8.,23.,meter)*(1.-smoothstep(78.,95.,meter))
	var channel := smoothstep(204.,220.,meter)*(1.-smoothstep(281.,303.,meter))
	var skyline := smoothstep(306.,322.,meter)*(1.-smoothstep(369.,391.,meter))
	var push := (.25*street+.28*channel+.18*skyline)*pow(1.-weight,2.)
	if push>0.:
		var target := Vector3(fighters[0].position.x,anchor.y,anchor.z)
		target.y += lerpf(1.12,.18,channel)
		camera.position = camera.position.lerp(target,push)
		focus = focus.lerp(target,push)
	camera.look_at(focus)
	camera.fov = lerpf(75.,54.,weight)

# Locate the first finish sample without storing extra pose data in saved clips.
func finish_age(history: Array, index: int, lane: int) -> int:
	var first := 0
	var last := index
	while first<last:
		var mid := (first+last)/2
		if history[mid][0][lane]>=400.: last = mid
		else: first = mid+1
	return index-first

var podium_ticks := 0

func check_finish_pose():
	var history := []
	for n in 181:
		history.append([[minf(400.,398.+.1*n),minf(400.,394.+.1*n),0.,0.,0.,0.]])
	assert(finish_age(history,180,0)==160 and finish_age(history,180,1)==120)
	for look in [0,5832,11663,11664,69983,FighterRig.LOOK_COUNT-1]:
		apply_look(look)
		var f = fighters[0]
		f.position = point(400.)
		f.pose(400.,0.)
		var feet := []
		for leg in f.limbs: feet.append(leg[4].to_global(Vector3(0,-.07,0)))
		var reference: Transform3D
		for tick in [0,14,42,90,150,360,720,90]:
			f.finish_pose(tick/60.,point(400.).y)
			for i in 2:
				var foot = f.limbs[i][4]
				assert(foot.to_global(Vector3(0,-.07,0)).distance_to(feet[i])<.0001)
				assert(foot.global_basis.is_equal_approx(Basis.IDENTITY))
				var boot = foot.get_child(0)
				var contacts := 0
				for v in boot.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					var delta: Vector3 = boot.to_global(v)-point(400.)
					var clearance := delta.y+.35*delta.z
					assert(clearance>-.0001)
					if absf(clearance)<.0001: contacts += 1
				assert(contacts==8)
			if tick==14: assert(f.position.y<point(400.).y+.89)
			if tick==42: assert(f.torso.rotation.x<-.43)
			if tick==90:
				if reference!=Transform3D.IDENTITY: assert(reference==f.torso.global_transform)
				reference=f.torso.global_transform
			if tick>=360: assert(absf(f.torso.rotation.x)<.07)
		f.position = point(150.)
		f.pose(150.,0.)
		for leg in f.limbs:
			assert(leg[4].get_child(0).transform==Transform3D.IDENTITY)
	apply_look(0)
	render_race()
	print("PASS: both outsoles follow the finish slope and reset on seek")
	print("PASS: staggered finishes, both models, planted soles, settling and reverse seek")

func render_race(positions = dist, remaining = reveal, look = -1, recorded = Vector2.ZERO, launch := Vector2i(-1,0), clip_index := -1):
	var clock: Vector2 = drive_clock() if running and cursor<0 else recorded
	var recovery := smoothstep(0.,.28,clock.x)*smoothstep(0.,.55,clock.y)
	var skill: float = (replay_agility if clip_index>=0 or measuring else ranks[3])/float(CAP)
	for i in 6:
		var f = fighters[i]
		f.position = point(positions[i])+Vector3.RIGHT*([2,0,1,3,4,5][i]-2.5)*2.5
		f.pose(positions[i],remaining if i==0 else 0.,recovery if i==0 else 0.,skill if i==0 else .16*i)
		if positions[i]>=400.:
			if clip_index>=0:
				f.finish_pose((finish_age(playing,clip_index,i)+landing_tail)/float(Engine.physics_ticks_per_second),point(400.).y)
			elif is_same(positions,dist) and not frames.is_empty():
				var age := finish_age(frames,frames.size()-1,i)+podium_ticks
				f.finish_pose(age/float(Engine.physics_ticks_per_second),point(400.).y)
	if look<0: look = mantle_state()
	fighters[0].pose_mantle(positions[0],remaining,look>0,look==3)
	course_map.visible = not clean_view.visible and (running or cursor>=0) and remaining<=0
	if course_map.visible: course_map.show_field(positions,playback_wind if cursor>=0 else wind_start())
	track_field(positions)
	water_light(positions[0])
	launch_fx.hide()
	grid_lights.hide()
	if running and cursor<0 and remaining<=0 and positions[0]<20. and elapsed_ticks<2*Engine.physics_ticks_per_second:
		frame_start()
	elif launch.x>=0: frame_start(launch)
	show_drive(positions[0],clock,remaining)
	if course_map.visible:
		course_map.locate(camera,fighters[0].torso,positions[0],get_viewport().get_visible_rect().size)
	cinematic.set_active(remaining > 0)
	dashboard.visible = running and cursor<0 and start_ticks==0 and remaining<=0
	if dashboard.visible: live_status()
	else: drive_skin(-1)
	title.visible = remaining <= 0 and not clean_view.visible and not dashboard.visible
	action.visible = remaining <= 0 and cursor < 0 and start_ticks==0
	if remaining > 0:
		var phase = 1.0 - remaining / 2.5

		cinematic.sample(phase,fighters[0].position,camera,previewing)

# Store Overdrive and closing stretch separately. Playback never touches simulation or saves.
func advance(dt):
	if drill.visible:
		if drill_ticks>0:
			drill_ticks -= 1
			refresh_drill()
		return
	if wardrobe.visible: return
	if measuring or pause_screen.visible: return
	if cursor >= 0:
		if frozen: return
		if hold_tick:
			hold_tick = false
			return
		if landing_mode:
			if cursor-1+landing_tail>=crossing_index+3*Engine.physics_ticks_per_second:
				leave_clean_loop()
				return
			if cursor==playing.size():
				# Extend only the pose clock when the saved finish ends early.
				landing_tail += 1
				display_clip(cursor-1)
				return
		if cursor == playing.size():
			if clean_view.visible:
				display_clip(0)
				return
			toggle_replay()
			return
		display_clip(cursor)
		return
	if running:
		if start_ticks>0:
			start_ticks -= 1
			if start_ticks==0:
				action.disabled = false
				action.text = "CRIMSON OVERDRIVE"
				update_pace()
				render_race()
			guide()
			# Once fully set, all charge transforms are absolute. Avoid
			# re-sampling six locomotion poses and the course map each tick.
			if sweep_time()>=.1: frame_start()
			else: render_race()
			return
		step(dt)
		update_pace()
		guide()
		capture_frame()
		if not running:
			if not drive_pending.is_empty():
				drive_clip = drive_pending
				if not save_clip("drive",drive_clip): summary.text = "Overdrive replay in memory only."
			if not save_clip("finish"): summary.text = "Could not save the finish replay."
			if surge and memory_frames.is_empty():
				memory_frames = frames.duplicate()
				if not save_clip("awakening"): summary.text = "Could not save the awakening replay."
			show_clips()
	elif results.size()==6 and not selector.visible and not overlay.visible and not rebuild.visible:
		podium_ticks += 1
	render_race()

func _physics_process(dt):
	advance(dt)

# Exercise the highest-detail appearance paths without changing player state.
func check_expression(rig):
	var face: MeshInstance3D = rig.expression_mesh
	var mesh: ArrayMesh = face.mesh
	assert(mesh.get_blend_shape_count()==3 and mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_NORMALIZED)
	var neutral: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var targets := mesh.surface_get_blend_shape_arrays(0)
	for index in 3:
		var target: PackedVector3Array = targets[index][Mesh.ARRAY_VERTEX]
		assert(neutral.size()==target.size())
		var moved := 0
		var gaze := 0
		for i in neutral.size():
			if neutral[i]==target[i]: continue
			var y: float = neutral[i].y-rig.rise
			assert(y>.69 and y<.91 and neutral[i].z<-.14 and neutral[i].distance_to(target[i])<.03)
			if y>.81 and target[i].x-neutral[i].x>.005: gaze += 1
			moved += 1
		assert(moved>100)
		if index==2: assert(gaze>10)
	for remaining in [1.52,1.05,1.52]:
		rig.pose(300.,remaining)
		var active := 1 if remaining>1.4 else 2
		assert(face.get_blend_shape_value(active)>.99)
		assert(is_zero_approx(face.get_blend_shape_value(3-active)))
		assert(is_zero_approx(face.get_blend_shape_value(0)))
	rig.finish_pose(6.,0.)
	assert(is_zero_approx(face.get_blend_shape_value(1)))
	rig.pose(300.,1.05)
	rig.pose(80.,0.)
	assert(is_zero_approx(face.get_blend_shape_value(2)))
	var exertion := face.get_blend_shape_value(0)
	assert(exertion>.7)
	rig.pose(300.,1.25)
	assert(face.get_blend_shape_value(0)>.99)
	rig.finish_pose(6.,0.)
	assert(is_zero_approx(face.get_blend_shape_value(0)))
	rig.pose(80.,0.)
	assert(face.get_blend_shape_value(0)==exertion)
	rig.pose(0.,0.)
	assert(is_zero_approx(face.get_blend_shape_value(0)))

func check_expression_clock(rig):
	var face: MeshInstance3D = rig.expression_mesh
	var samples: Array[Vector3] = []
	for tick in range(151):
		rig.pose(300.,(150-tick)/60.)
		var w := Vector3(face.get_blend_shape_value(0),face.get_blend_shape_value(1),face.get_blend_shape_value(2))
		assert(w[w.min_axis_index()]>=0. and w.x+w.y+w.z<=1.00001)
		if tick>0: assert(w.distance_to(samples[-1])<.32)
		samples.append(w)
	for tick in range(150,-1,-1):
		rig.pose(300.,(150-tick)/60.)
		for index in 3:
			assert(is_equal_approx(face.get_blend_shape_value(index),samples[tick][index]))

func check_fidelity_meshes():
	var peak := 0
	for gender in 2:
		for cut in 12:
			for texture in 5:
				var face: int = (cut+texture)%6
				var tone: int = (cut*5+texture*3)%18
				var build: int = (cut+texture)%3
				var height: int = (cut+texture*2)%3
				var look: int = face+6*(cut%6)+36*(tone%6)+648*build+1944*height+5832*gender+11664*(cut/6)+23328*(tone/6)
				look += FighterRig.BASE_LOOKS*((cut*11+texture*7)%243)+FighterRig.TEXTURE_STEP*texture
				var rig = FighterRig.new()
				add_child(rig)
				rig.build(COLORS[0],0,look)
				check_expression(rig)
				if cut==0 and texture==0: check_expression_clock(rig)
				var count := 0
				var triangles := 0
				for node in rig.find_children("*","MeshInstance3D",true,false):
					if not node.mesh is ArrayMesh: continue
					assert(node.mesh.get_surface_count()==1)
					count += 1
					var data: Array = node.mesh.surface_get_arrays(0)
					var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
					var ids: PackedInt32Array = data[Mesh.ARRAY_INDEX]
					assert(vertices.size()==data[Mesh.ARRAY_COLOR].size() and ids.size()%3==0)
					for v in vertices: assert(v.is_finite())
					for i in ids: assert(i>=0 and i<vertices.size())
					triangles += ids.size()/3
				assert(count==12 and triangles<=4200)
				peak = maxi(peak,triangles)
				rig.free()
	print("PASS: 120 looks, both face clocks forward and reverse, one surface per joint and bounded mesh cost ",peak)

func check_heights():
	var base_top := 0.
	for slot in 6:
		var index := slot%3
		apply_look(slot*1944)
		var f = fighters[0]
		var top = f.torso.get_child(0).mesh.get_aabb().end.y
		if index==0: base_top=top
		assert(absf(top-base_top-[0.,-.065,.065][index])<.001)
		for row in [5,6,27,28,55,56]:
			var side = row%2
			for offset in [-.36,0.,.36]:
				var at = 100.+((row+.5)*f.RUNG-.50+offset)/f.WALL_RATE
				f.position = point(at)
				f.position.x = rung_frames[row*6+2].origin.x
				f.pose(at,0.)
				var palm = rung_frames[row*6+2]*Vector3(0,1.15,0)
				var sole = rung_frames[(row-1)*6+2]*Vector3(0,.5,0)
				palm.x += (side*2-1)*.325
				sole.x -= (side*2-1)*.12
				assert(f.limbs[side][3].to_global(Vector3(0,-.35,0)).distance_to(palm)<.001)
				assert(f.limbs[1-side][4].to_global(Vector3(0,-.07,0)).distance_to(sole)<.001)
	apply_look(0)
	render_race()
	print("PASS: both models, three heights and 216 palm/sole targets")

func check_swim_cloth():
	for slot in 6:
		apply_look(slot*1944+648*(slot%3))
		var f = fighters[0]
		assert(f.scarf.get_parent()==f.torso and f.scarf.get_child_count()==5)
		assert(f.scarf.get_child(0).mesh.get_aabb().end.z<.10)
		for rival in fighters.slice(1): assert(rival.scarf.get_child_count()==1)
		for tab in ribbons:
			var rest = tab.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var bent = tab.mesh.surface_get_blend_shape_arrays(0)[0][Mesh.ARRAY_VERTEX]
			for i in 3: assert(rest[i]==bent[i])
			assert(rest[16]!=bent[16] and tab.mesh.get_aabb().size.y<.26)
		var lifted := [false,false]
		var caught := [false,false]
		var previous := [null,null]
		for tick in 301:
			var d := 220.+tick*.02
			f.position = point(d)
			f.pose(d,0.)
			for side in 2:
				var elbow = f.limbs[side][3]
				var hand: Vector3 = elbow.to_global(Vector3(0,-.35,0))-point(d)
				if previous[side]!=null: assert(previous[side].distance_to(hand)<.06)
				previous[side] = hand
				if hand.y>.03 and elbow.global_position.y-point(d).y>hand.y+.05: lifted[side]=true
				if hand.y<-.1 and hand.z<-.94: caught[side]=true
		assert(lifted.all(func(v):return v) and caught.all(func(v):return v))
		var saved := []
		for tab in ribbons: saved.append([tab.transform,tab.get_blend_shape_value(0)])
		var wake = f.foam_centers.duplicate()
		for d in [390.,12.,226.]:
			f.position = point(d)
			f.pose(d,0.)
		for i in 4:
			assert(saved[i]==[ribbons[i].transform,ribbons[i].get_blend_shape_value(0)])
		assert(f.foam_centers==wake)
	apply_look(0)
	render_race()
	print("PASS: collar, pinned pennants, elbow-led recovery, catch, wake and seek across six looks")

func check_street_stride():
	var contacts := 0
	for slot in 6:
		apply_look(slot*1944+216*(slot%3))
		var f = fighters[0]
		var previous := [0.,0.]
		for tick in range(4851):
			var d := tick*.02
			f.position = point(d)
			f.pose(d,0.)
			var step := roundi(d*FighterRig.RUN_RATE/PI)
			var anchor := step*PI/FighterRig.RUN_RATE
			for side in 2:
				var leg = f.limbs[side]
				var ankle = leg[4]
				for z in [-.237,.117]:
					assert(ankle.to_global(Vector3(0,-.07,z)).y>-.0001)
				assert(absf(leg[1].rotation.x-previous[side])<.12)
				previous[side] = leg[1].rotation.x
				if side==step%2 and d>=1. and d<=95. and absf(d-anchor)<=.32:
					var target := Vector3((2*side-1)*.12,0,-anchor)
					assert(ankle.to_global(Vector3(0,-.07,0)).distance_to(target)<.0001)
					assert(ankle.global_basis.is_equal_approx(Basis.IDENTITY))
					contacts += 1
	assert(contacts>10000)
	apply_look(0)
	render_race()
	print("PASS: planted strides, heel and toe clearance, knee continuity across six looks ",contacts)

func check_effort():
	var f = fighters[0]
	for d in [82.,151.,274.,369.]:
		var field = [d,d,d,d,d,d]
		render_race(field,0.,0)
		var normal = [f.torso.transform,f.limbs[0][3].transform,f.limbs[0][0].transform,f.limbs[0][1].transform]
		var rival = fighters[1].limbs[0][3].global_transform
		var root_pose = f.global_transform
		render_race(field,0.,0,Vector2(1.,4.))
		assert(root_pose==f.global_transform and rival==fighters[1].limbs[0][3].global_transform)
		if d==82.: assert(f.torso.rotation.x>normal[0].basis.get_euler().x+.12)
		if d==151.: assert(normal[1]==f.limbs[0][3].transform)
		if d==274.: assert(normal[2]!=f.limbs[0][0].transform and normal[1]==f.limbs[0][3].transform)
		if d==369.: assert(normal[1]!=f.limbs[0][3].transform and normal[3]!=f.limbs[0][1].transform)
		render_race([0.,0.,0.,0.,0.,0.],0.,0)
		render_race(field,0.,0,Vector2(5.,0.))
		assert(normal==[f.torso.transform,f.limbs[0][3].transform,f.limbs[0][0].transform,f.limbs[0][1].transform])
	print("PASS: effort, Overdrive recovery, opponent isolation, contact and reverse seek")

func check_wall_transitions():
	for slot in 6:
		apply_look(slot*1944)
		var f = fighters[0]
		for gate in [100.,200.]:
			var previous := []
			var poses := []
			for tick in 501:
				var d = gate-3.+tick*.01
				f.position = point(d)
				f.position.x = -1.25
				f.pose(d,0.)
				var points := [f.position,f.torso.to_global(Vector3(0,.8,0))]
				for j in f.limbs:
					points.append_array([j[1].global_position,j[4].global_position,j[3].global_position,j[3].to_global(Vector3(0,-.35,0))])
				for k in points.size():
					if previous.size(): assert(points[k].distance_to(previous[k])<.06)
					var local: Vector3 = points[k]-point(gate)
					if gate==100.: assert(local.y>0.)
					if gate==100. or (local.y<.035 and local.z>-.15):
						assert(local.dot(Vector3.UP.rotated(Vector3.RIGHT,atan(f.SLOPE)))+.11>.1)
				if d>=99.25 and d<=100.65:
					var grip = rung_frames[8]*Vector3(0,1.15,0)+Vector3.RIGHT*.325
					var step = rung_frames[2]*Vector3(0,.5,0)-Vector3.RIGHT*.12
					assert(points[9].distance_to(grip)<.001 and f.limbs[0][4].to_global(Vector3(0,-.07,0)).distance_to(step)<.001)
				if d>=198.35 and d<=199.55:
					for side in 2:
						var lip = point(200.)+Vector3(-1.25+.325*(2*side-1),.10,.09)
						assert(points[5+side*4].distance_to(lip)<.001)
				previous = points
				poses.append([f.torso.global_transform,f.limbs[1][3].global_transform])
			for tick in range(500,-1,-5):
				var d = gate-3.+tick*.01
				f.position = point(d)
				f.position.x = -1.25
				f.pose(d,0.)
				assert(f.torso.global_transform.is_equal_approx(poses[tick][0]))
				assert(f.limbs[1][3].global_transform.is_equal_approx(poses[tick][1]))
	apply_look(0)
	render_race()
	print("PASS: wall catch, opposite foot, lip press, clearance and reverse seeks across both models and three heights")

func check_air_route():
	# The corridor curves in all three axes but reconnects to both decks.
	assert(point(322.).y-point(340.).y>7.)
	assert(point(362.).y-point(380.).y>8.)
	assert(point(362.).y-point(340.).y>24.)
	for d in [300.,305.,390.,400.]: assert(FighterRig.air_offset(d)==Vector3.ZERO)
	for slot in [0,3]:
		apply_look(slot*1944)
		var f = fighters[0]
		var rookie := []
		for rank in [0,5,CAP]:
			var poses := []
			for tick in 1001:
				var d := 300.+tick*.1
				f.position = point(d)
				f.pose(d,0.,0.,rank/float(CAP))
				assert(f.global_transform.is_finite())
				if d>=390.:
					for limb in f.limbs:
						var foot = limb[4].global_position
						assert(foot.y-point(d).y+.35*(foot.z-point(d).z)>.04)
				poses.append([f.global_transform,f.limbs[0][3].global_transform,f.limbs[1][1].global_transform])
			if rank==0: rookie = poses
			else: assert(poses[500]!=rookie[500])
			for tick in range(1000,-1,-4):
				var d := 300.+tick*.1
				f.position = point(d)
				f.pose(d,0.,0.,rank/float(CAP))
				assert(poses[tick]==[f.global_transform,f.limbs[0][3].global_transform,f.limbs[1][1].global_transform])
	apply_look(0)
	var samples = [[[400.,400.,400.,400.,400.,400.],0.,"TEST",0]]
	var old_rank = ranks[3]
	ranks[3] = CAP
	assert(save_clip("airtest",samples))
	ranks[3] = old_rank
	clip_agility.erase("airtest")
	assert(load_clip("airtest")==samples and clip_agility.airtest==CAP)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(clip_path("airtest")))
	render_race()
	print("PASS: two flight drops, deck clearance, three skill levels, both models, seek and rank reload")

func check_flight_sightlines():
	# The rival on the camera side used to hide the player on the second ascent.
	for offset in [-4.,-2.,0.,1.5,2.,4.]:
		var prior
		for tick in 201:
			var d := 300.+tick*.5
			var field := [d,d-12.,minf(d+9.,400.),minf(d+offset,400.),d-4.,minf(d+14.,400.)]
			render_race(field,0.)
			var eye: Vector3 = camera.position
			if prior!=null: assert(eye.distance_to(prior)<1.3)
			prior = eye
			var chest: Vector3 = fighters[0].torso.to_global(Vector3.UP*.37)
			var uv: Vector2 = camera.unproject_position(chest)/get_viewport().get_visible_rect().size
			assert(uv.x>.2 and uv.x<.8 and uv.y>.2 and uv.y<.75)
			for lane in [3,4,5]:
				var rival: Vector3 = fighters[lane].torso.to_global(Vector3.UP*.37)
				var ray := Geometry3D.get_closest_point_to_segment(rival,eye,chest)
				assert(ray.distance_to(rival)>.55)
	render_race()
	print("PASS: 1206 separated flight shots, player framing, chest sightlines and camera continuity")

func check_pack_framing():
	# Screen height occupied by a camera-facing meter at the player's chest.
	# Normalizing by viewport height works on both 16:9 and wider phones.
	var view := get_viewport().get_visible_rect().size
	var checked := 0
	for slot in [0,3]:
		apply_look(slot*1944)
		var previous
		var views := []
		var pointers := []
		for tick in 801:
			var d := tick*.5
			render_race([d,d,d,d,d,d],0.)
			var chest: Vector3 = fighters[0].torso.to_global(Vector3.UP*.37)
			var p := camera.unproject_position(chest)
			var span := p.distance_to(camera.unproject_position(chest+camera.global_basis.y))/view.y
			course_map.locate(camera,fighters[0].torso,d,view)
			if d>=27. and d<=386.:
				assert(course_map.strength>.99 and course_map.tip.y<p.y and absf(course_map.tip.x-p.x)<.01)
			pointers.append(Vector3(course_map.tip.x,course_map.tip.y,course_map.strength))
			if (d>=23. and d<=78.) or (d>=220. and d<=281.) or (d>=322. and d<=369.):
				assert(span>.049)
			assert((p/view).distance_to(Vector2(.5,.5))<.18)
			for racer in fighters: assert(camera.is_position_in_frustum(racer.position))
			if previous!=null: assert(previous.distance_to(camera.position)<1.5)
			previous = camera.position
			views.append(camera.transform)
			checked += 1
		for tick in range(800,-1,-8):
			var d := tick*.5
			render_race([d,d,d,d,d,d],0.)
			assert(camera.transform.is_equal_approx(views[tick]))
			course_map.locate(camera,fighters[0].torso,d,view)
			if course_map.strength>0.: assert(pointers[tick].is_equal_approx(Vector3(course_map.tip.x,course_map.tip.y,course_map.strength)))
	apply_look(0)
	render_race()
	print("PASS: six-lane framing, player projection, camera travel and reverse seek ",checked)

func check_break_pose():
	var grid := [300.,314.,310.,305.,297.,293.]
	for look in [0,5832]:
		apply_look(look)
		var hero = fighters[0]
		var frames_seen := []
		for i in 150:
			render_race(grid,2.5-i/60.,3)
			var face: Vector3 = hero.torso.to_global(Vector3.UP*.83)
			assert(camera.is_position_in_frustum(face))
			assert(camera.to_local(face).z>camera.to_local(cinematic.shade.global_position).z)
			if i==63:
				assert(hero.torso.rotation.x<-.4 and hero.limbs[0][3].rotation.x>1.9)
				assert(cinematic.veil.albedo_color.a>.8 and not hero.mantle.visible)
			if i==93:
				assert(hero.limbs[1][2].rotation.z>1. and hero.mantle.visible)
			frames_seen.append([hero.torso.global_transform,hero.limbs[0][3].global_transform,hero.limbs[1][1].global_transform,camera.transform,cinematic.shade.transform,cinematic.veil.albedo_color])
		for i in range(149,-1,-1):
			render_race(grid,2.5-i/60.,3)
			var now := [hero.torso.global_transform,hero.limbs[0][3].global_transform,hero.limbs[1][1].global_transform,camera.transform,cinematic.shade.transform,cinematic.veil.albedo_color]
			for k in now.size(): assert(now[k].is_equal_approx(frames_seen[i][k]))
	apply_look(0)
	render_race()
	assert(not cinematic.visible)
	print("PASS: Limit Breaker brace, release, face framing and reverse seek across both models")

func check_handoff():
	var largest := 0.
	var cut := 0.
	for look in [0,5832]:
		apply_look(look)
		var hero = fighters[0]
		for d in [300.,312.,340.,355.,382.,395.]:
			var field := [d,d+1.,d,d+3.,d-7.,d-3.]
			var saved := []
			for tick in range(95,151):
				render_race(field,(150-tick)/60.,3)
				var face: Vector3 = hero.torso.to_global(Vector3.UP*.83)
				assert(camera.is_position_in_frustum(face))
				if tick>95:
					var prior = saved.back()
					var delta: float = camera.position.distance_to(prior[0].origin)
					largest = maxf(largest,delta)
					assert(delta<.8 and absf(camera.fov-prior[1])<2.)
					if tick==150:
						cut = maxf(cut,delta)
						assert(delta<.004 and not cinematic.visible)
						assert(absf(camera.fov-prior[1])<.01)
						if d>=312. and d<=382.: assert(hero.tips[0].y<0.)
				saved.append([camera.transform,camera.fov,hero.tips.duplicate()])
			for tick in range(150,94,-1):
				render_race(field,(150-tick)/60.,3)
				var expected = saved[tick-95]
				assert(camera.transform.is_equal_approx(expected[0]) and camera.fov==expected[1])
				assert(hero.tips==expected[2])
	apply_look(0)
	render_race()
	print("PASS: 12 awakening exits, swept mantle, reverse seeks, maximum camera step ",largest," exit ",cut)

func check_entrance():
	var minimum := INF
	var maximum := 0.
	for look in [0,5832]:
		apply_look(look)
		for d in [300.,312.,340.,355.,382.,395.]:
			for gap in [-1.,0.,1.]:
				var field := [d,d-4.,d-1.,d+gap,d+3.,d+1.]
				render_race(field,0.)
				var previous: Vector3 = camera.position
				var fov: float = camera.fov
				for tick in 150:
					render_race(field,(150-tick)/60.,3)
					var eye: Vector3 = camera.position
					var step_size := eye.distance_to(previous)
					if tick==0: assert(step_size<.001 and absf(camera.fov-fov)<.001)
					maximum = maxf(maximum,step_size)
					previous = eye
					for height in [.37,.83]:
						var target: Vector3 = fighters[0].torso.to_global(Vector3.UP*height)
						assert(camera.is_position_in_frustum(target))
						for j in range(1,6):
							var rival: Vector3 = fighters[j].torso.to_global(Vector3.UP*.37)
							var ray := Geometry3D.get_closest_point_to_segment(rival,eye,target)
							minimum = minf(minimum,ray.distance_to(rival))
	apply_look(0)
	render_race()
	assert(minimum>.8 and maximum<.8)
	print("PASS: 5400 packed awakening poses across both models, minimum chest clearance ",minimum," maximum camera step ",maximum)
