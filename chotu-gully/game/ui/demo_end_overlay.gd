extends Control
## Act I Demo End Overlay displaying play time, deaths, and replay/menu options.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.05, 0.086)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.offset_left = -280
	vbox.offset_right = 280
	vbox.offset_top = -180
	vbox.offset_bottom = 180
	vbox.add_theme_constant_override("separation", 18)
	add_child(vbox)

	var title := Label.new()
	title.text = "ACT I COMPLETE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.98, 0.68, 0.25))
	vbox.add_child(title)

	var mins := int(CheckpointManager.play_time_seconds) / 60
	var secs := int(CheckpointManager.play_time_seconds) % 60
	var stats := Label.new()
	stats.text = "Time Played: %02d:%02d   ·   Deaths: %d   ·   Stages Cleared: 10 / 10" % [mins, secs, CheckpointManager.total_deaths]
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_size_override("font_size", 20)
	vbox.add_child(stats)

	var replay := Button.new()
	replay.text = "Replay Act I"
	replay.custom_minimum_size = Vector2(300, 48)
	replay.pressed.connect(func() -> void: StageProgressManager.load_stage(1))
	vbox.add_child(replay)

	var menu := Button.new()
	menu.text = "Return to Main Menu"
	menu.custom_minimum_size = Vector2(300, 48)
	menu.pressed.connect(func() -> void: StageProgressManager.load_main_menu())
	vbox.add_child(menu)
