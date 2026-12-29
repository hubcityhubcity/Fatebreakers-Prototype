extends ColorRect

signal submitted(values)
var baseline = []
var draft = []
var budget = 0
var cap = 0
var effects = []
var cells = []
var status
var apply_button
var undo

func button(parent, label, callback):
	var b = Button.new()
	b.text = label
	b.custom_minimum_size.y = 94
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",26)
	parent.add_child(b)
	b.pressed.connect(callback)
	return b

func line(parent, size_px):
	var l = Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",size_px)
	parent.add_child(l)
	return l

func build(skills, labels, limit):
	effects = labels
	cap = limit
	color = Color("110d25fc")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel = VBoxContainer.new()
	add_child(panel)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -554
	panel.offset_right = 554
	panel.offset_top = -296
	panel.offset_bottom = 296
	panel.add_theme_constant_override("separation",16)
	line(panel,34).text = "REBUILD   /   TRAINING"
	status = line(panel,24)
	var row = HBoxContainer.new()
	panel.add_child(row)
	row.add_theme_constant_override("separation",14)
	for i in skills.size():
		var col = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(col)
		line(col,23).text = skills[i]
		var plus = button(col,"+",adjust.bind(i,1))
		var value = line(col,30)
		var effect = line(col,20)
		var minus = button(col,"−",adjust.bind(i,-1))
		cells.append([plus,value,effect,minus])
	line(panel,21).text = "Remove points with − and assign them with +. Unspent points stay available."
	var controls = HBoxContainer.new()
	panel.add_child(controls)
	controls.add_theme_constant_override("separation",12)
	button(controls,"CANCEL",hide)
	undo = button(controls,"RESET DRAFT",reset)
	apply_button = button(controls,"APPLY",submit)
	hide()

func begin(values, earned):
	baseline = values.duplicate()
	budget = earned
	reset()
	show()

func reset():
	draft = baseline.duplicate()
	refresh()

func free_points():
	return budget - draft.reduce(func(a,b): return a+b,0)

func adjust(index, amount):
	if not visible or abs(amount)!=1: return
	if amount>0 and free_points()<=0: return
	draft[index] = clampi(draft[index]+amount,0,cap)
	refresh()

func refresh():
	var left = free_points()
	status.text = "%d of %d points available   •   %d ranks per stat" % [left,budget,cap]
	for i in cells.size():
		var cell = cells[i]
		cell[0].disabled = left<=0 or draft[i]>=cap
		cell[1].text = "%d  →  %d" % [baseline[i],draft[i]]
		cell[1].modulate = Color("6ef2d0") if draft[i]!=baseline[i] else Color.WHITE
		var bonus = "+%.1f s" % (draft[i]*.2) if i==4 else "+%d%%" % (draft[i]*2)
		cell[2].text = effects[i]+"  "+bonus
		cell[3].disabled = draft[i]<=0
	undo.disabled = draft==baseline
	apply_button.disabled = undo.disabled or left<0

func submit():
	if visible and not apply_button.disabled:
		submitted.emit(draft.duplicate())
