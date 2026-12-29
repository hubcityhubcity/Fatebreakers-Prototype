extends ColorRect

var marks = []
var times = []
var best = {}
var heading = Label.new()
var cells = []
var path = "user://records.cfg"
var activation = -1.

func setup(test, stages):
	hide()
	color = Color("100e26f5")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_left = 56
	offset_right = -56
	offset_top = -472
	offset_bottom = -330
	add_child(heading)
	heading.position = Vector2(20,7)
	heading.add_theme_font_size_override("font_size",22)
	var row = HBoxContainer.new()
	add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_top = 40
	for stage in stages:
		var column = VBoxContainer.new()
		row.add_child(column)
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var labels = []
		for i in 3:
			var label = Label.new()
			column.add_child(label)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size",26 if i==1 else 19)
			labels.append(label)
		labels[0].text = stage
		labels[0].modulate = Color("c6b8ff")
		cells.append(labels)
	if test: path = "user://test-records.cfg"
	else: reload()

func reload():
	var cfg = ConfigFile.new()
	best.clear()
	if not FileAccess.file_exists(path) or cfg.load(path)!=OK: return
	for key in ["0","140","310","240"]:
		var values = cfg.get_value("splits",key,[])
		if typeof(values)!=TYPE_ARRAY or values.size()!=4: continue
		if values.all(func(v): return typeof(v)==TYPE_FLOAT and is_finite(v) and v>0 and v<120):
			best[key] = values

func save_records():
	var cfg = ConfigFile.new()
	for key in best: cfg.set_value("splits",key,best[key])
	var target = ProjectSettings.globalize_path(path)
	return cfg.save(target+".tmp")==OK and DirAccess.rename_absolute(target+".tmp",target)==OK

func reset():
	hide()
	marks.clear()
	times.clear()
	activation = -1.

func track(before, after, speed, clock):
	# Interpolate each checkpoint within the physics tick.
	while marks.size()<4:
		var boundary = 100.*(marks.size()+1)
		if after<boundary or before>=boundary: break
		var crossing = clock+(boundary-before)/speed
		times.append(crossing if marks.is_empty() else crossing-marks.back())
		marks.append(crossing)

func total(values):
	return values.reduce(func(a,b): return a+b,0.)

# Round each stage exactly as in the FB2 transfer code.
func elapsed_ms(values,count):
	var ms = 0
	for i in count:
		ms += clampi(roundi(values[i]*1000),1,119999)
	return ms

func finish(course, surge):
	if times.size()!=4: return
	var key = str(course)
	var prior = best.get(key,[])
	var status = "SURGE RUN  •  Unranked"
	if not surge:
		status = "First record" if prior.is_empty() else "Best %.3f s" % (elapsed_ms(prior,4)/1000.)
		if prior.is_empty() or elapsed_ms(times,4)<elapsed_ms(prior,4):
			if not prior.is_empty(): status = "New best  •  %.3f s faster" % ((elapsed_ms(prior,4)-elapsed_ms(times,4))/1000.)
			best[key] = times.duplicate()
			if not save_records(): status = "Record in memory only"
	var trigger = "Unused" if activation<0 else "%.1f m" % activation
	heading.text = "%s     /     Overdrive  %s" % [status,trigger]
	if not prior.is_empty(): heading.text += "     /     Splits vs prior best"
	for i in 4:
		cells[i][1].text = "%.2f s" % times[i]
		var delta = cells[i][2]
		delta.text = "—"
		delta.modulate = Color.WHITE
		if not prior.is_empty():
			var gap = times[i]-prior[i]
			if absf(gap)<.005:
				delta.text = "Even"
			else:
				delta.text = "%.2f s %s" % [absf(gap),"faster" if gap<0 else "slower"]
				delta.modulate = Color("61e8c1" if gap<0 else "ffaf81")
	show()
