extends Control
## AAA Minimalist Pause Menu Overlay (Process Mode Always) with editorial brass styling & crisp controls footer.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Atmospheric dark monsoon vertical gradient veil
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.014, 0.022, 0.038, 0.90),
		Color(0.018, 0.028, 0.048, 0.82),
		Color(0.012, 0.018, 0.030, 0.92)
	])
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)

	var veil := TextureRect.new()
	veil.name = "PauseVeil"
	veil.texture = gtex
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(veil)

	var center := VBoxContainer.new()
	center.anchor_left = 0.5
	center.anchor_right = 0.5
	center.anchor_top = 0.5
	center.anchor_bottom = 0.5
	center.offset_left = -190.0
	center.offset_right = 190.0
	center.offset_top = -175.0
	center.offset_bottom = 175.0
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 10)
	add_child(center)

	var eyebrow := Label.new()
	eyebrow.text = "OLD DELHI MONSOON"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_color_override("font_color", Color(0.95, 0.72, 0.34, 0.85))
	eyebrow.add_theme_font_size_override("font_size", 11)
	center.add_child(eyebrow)

	var header := Label.new()
	header.text = "PAUSED"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_color_override("font_color", Color(0.97, 0.93, 0.85, 0.98))
	header.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	header.add_theme_constant_override("shadow_offset_y", 2)
	header.add_theme_font_size_override("font_size", 36)
	center.add_child(header)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(180, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rule.color = Color(0.95, 0.72, 0.32, 0.58)
	center.add_child(rule)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	center.add_child(spacer)

	_btn(center, "Resume", func() -> void:
		get_tree().paused = false
		visible = false
	)
	_btn(center, "Restart Last Checkpoint", func() -> void:
		get_tree().paused = false
		visible = false
		CheckpointManager.respawn_player_now()
	)
	_btn(center, "Chapters  (Stages 01–10)", func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://game/ui/stage_select.tscn")
	)
	_btn(center, "Return to Main Menu", func() -> void:
		get_tree().paused = false
		StageProgressManager.load_main_menu()
	)

	# Unobtrusive controls legend tucked cleanly at the bottom of the Pause screen (out of gameplay!)
	var legend := Label.new()
	legend.text = "A / D Move   ·   W / S Courtyard   ·   C Crouch   ·   Shift Sprint   ·   Space Jump   ·   E Grab / Pick Up   ·   F / RMB Throw   ·   R Reload"
	legend.anchor_left = 0.08
	legend.anchor_right = 0.92
	legend.anchor_top = 0.90
	legend.anchor_bottom = 0.96
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.add_theme_color_override("font_color", Color(0.74, 0.78, 0.84, 0.62))
	legend.add_theme_font_size_override("font_size", 12)
	add_child(legend)

func _btn(parent: Control, label: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(340, 44)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.05, 0.07, 0.11, 0.34)
	sb_norm.border_color = Color(0.95, 0.72, 0.32, 0.16)
	sb_norm.border_width_top = 1
	sb_norm.border_width_bottom = 1
	sb_norm.content_margin_top = 8
	sb_norm.content_margin_bottom = 8
	b.add_theme_stylebox_override("normal", sb_norm)

	var sb_hover := sb_norm.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.14)
	sb_hover.border_color = Color(0.98, 0.76, 0.34, 0.92)
	b.add_theme_stylebox_override("hover", sb_hover)
	b.add_theme_stylebox_override("focus", sb_hover)

	var sb_pressed := sb_hover.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.24)
	b.add_theme_stylebox_override("pressed", sb_pressed)

	b.add_theme_color_override("font_color", Color(0.86, 0.82, 0.75, 0.92))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.84, 0.48, 1.0))
	b.add_theme_font_size_override("font_size", 16)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		cb.call()
	)
	parent.add_child(b)
