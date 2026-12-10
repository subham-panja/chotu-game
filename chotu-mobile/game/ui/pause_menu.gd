extends Control
## Pause Menu Overlay (Process Mode Always) with Resume, Restart Checkpoint, Touch Controls Toggle, and Main Menu.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	dim.color = Color(0.027, 0.043, 0.071, 0.80)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -210
	panel.offset_right = 210
	panel.offset_top = -180
	panel.offset_bottom = 180
	add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var header := Label.new()
	header.text = "PAUSED"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 28)
	box.add_child(header)

	_btn(box, "Resume", func() -> void:
		get_tree().paused = false
		visible = false
	)
	_btn(box, "Restart Last Checkpoint", func() -> void:
		get_tree().paused = false
		visible = false
		CheckpointManager.respawn_player_now()
	)
	_btn(box, "Stage Select", func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://game/ui/stage_select.tscn")
	)
	_btn(box, "Return to Main Menu", func() -> void:
		StageProgressManager.load_main_menu()
	)

func _btn(parent: Control, label: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(360, 44)
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		cb.call()
	)
	parent.add_child(b)
