extends Control
## Live Main Menu Diorama — Rule-of-Thirds Old Delhi monsoon presentation with Continue, New Game, Stage Select, Gym, and Quit.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.063, 0.106)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var left_col := VBoxContainer.new()
	left_col.anchor_left = 0.07
	left_col.anchor_top = 0.20
	left_col.anchor_right = 0.38
	left_col.anchor_bottom = 0.86
	left_col.add_theme_constant_override("separation", 14)
	add_child(left_col)

	var title := Label.new()
	title.text = "CHOTU"
	title.add_theme_color_override("font_color", Color(0.93, 0.89, 0.82))
	title.add_theme_font_size_override("font_size", 68)
	left_col.add_child(title)

	var sub := Label.new()
	sub.text = "OLD DELHI MONSOON · ACT I GRAYBOX"
	sub.add_theme_color_override("font_color", Color(0.72, 0.53, 0.23))
	sub.add_theme_font_size_override("font_size", 16)
	left_col.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 24)
	left_col.add_child(spacer)

	_add_btn(left_col, "Continue — Stage %02d" % CheckpointManager.active_stage_id, func() -> void:
		StageProgressManager.load_stage(CheckpointManager.active_stage_id)
	)
	_add_btn(left_col, "New Game (Prologue)", func() -> void:
		StageProgressManager.load_prologue()
	)
	_add_btn(left_col, "Stage Select (Stages 01–10)", func() -> void:
		get_tree().change_scene_to_file("res://game/ui/stage_select.tscn")
	)
	_add_btn(left_col, "Mechanics Gym Sandbox", func() -> void:
		StageProgressManager.load_gym()
	)
	_add_btn(left_col, "Quit", func() -> void:
		get_tree().quit()
	)

func _add_btn(parent: Control, label_text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = label_text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(320, 48)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		cb.call()
	)
	parent.add_child(b)
