extends Control
## Stage Select Gallery for all 10 Act I Old Delhi Stages.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.05, 0.086)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 80)
	margin.add_theme_constant_override("margin_right", 80)
	margin.add_theme_constant_override("margin_top", 56)
	margin.add_theme_constant_override("margin_bottom", 56)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	margin.add_child(vbox)

	var header := Label.new()
	header.text = "ACT I — SELECT STAGE (STAGES 01–10)"
	header.add_theme_font_size_override("font_size", 32)
	vbox.add_child(header)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 14)
	vbox.add_child(grid)

	for s in StageProgressManager.STAGES:
		var sid: int = int(s["id"])
		var b := Button.new()
		b.text = "Stage %02d — %s" % [sid, String(s["name"])]
		b.custom_minimum_size = Vector2(460, 58)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func() -> void:
			GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
			StageProgressManager.load_stage(sid)
		)
		grid.add_child(b)

	var back := Button.new()
	back.text = "Back to Main Menu"
	back.custom_minimum_size = Vector2(240, 46)
	back.pressed.connect(func() -> void: StageProgressManager.load_main_menu())
	vbox.add_child(back)
