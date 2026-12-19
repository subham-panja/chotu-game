extends Control
## Act I Demo End Overlay — styled in cohesive Old Delhi wet-slate & aged-brass beveled aesthetic.

func _make_beveled_btn(label_text: String, primary: bool) -> Button:
	var b := Button.new()
	b.text = label_text
	b.custom_minimum_size = Vector2(320, 48)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.16, 0.115, 0.068, 0.90) if primary else Color(0.045, 0.064, 0.102, 0.86)
	sb_norm.border_color = Color(0.96, 0.75, 0.34, 0.84) if primary else Color(0.76, 0.64, 0.42, 0.38)
	sb_norm.border_width_left = 3
	sb_norm.border_width_top = 1
	sb_norm.border_width_right = 1
	sb_norm.border_width_bottom = 2
	sb_norm.set_corner_radius_all(4)
	sb_norm.shadow_color = Color(0.0, 0.0, 0.0, 0.62)
	sb_norm.shadow_size = 10
	sb_norm.shadow_offset = Vector2(0, 4)
	sb_norm.content_margin_left = 20
	sb_norm.content_margin_right = 20
	sb_norm.content_margin_top = 10
	sb_norm.content_margin_bottom = 10
	b.add_theme_stylebox_override("normal", sb_norm)

	var sb_hover := sb_norm.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.24) if primary else Color(0.10, 0.13, 0.19, 0.92)
	sb_hover.border_color = Color(1.0, 0.82, 0.42, 1.0)
	sb_hover.shadow_color = Color(0.96, 0.68, 0.22, 0.24)
	sb_hover.shadow_size = 14
	b.add_theme_stylebox_override("hover", sb_hover)
	b.add_theme_stylebox_override("focus", sb_hover)

	var sb_pressed := sb_norm.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.32)
	sb_pressed.border_width_top = 2
	sb_pressed.border_width_bottom = 1
	sb_pressed.shadow_size = 4
	sb_pressed.shadow_offset = Vector2(0, 1)
	b.add_theme_stylebox_override("pressed", sb_pressed)

	b.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80) if primary else Color(0.88, 0.84, 0.76))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.90))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.84, 0.48))
	b.add_theme_font_size_override("font_size", 16)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	return b

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.018, 0.026, 0.048, 1.0),
		Color(0.032, 0.046, 0.078, 1.0),
		Color(0.012, 0.018, 0.032, 1.0)
	])
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)

	var bg := TextureRect.new()
	bg.texture = gtex
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.028, 0.038, 0.062, 0.84)
	fsb.border_color = Color(0.95, 0.72, 0.34, 0.42)
	fsb.border_width_left = 1
	fsb.border_width_top = 2
	fsb.border_width_right = 1
	fsb.border_width_bottom = 2
	fsb.set_corner_radius_all(6)
	fsb.shadow_color = Color(0.0, 0.0, 0.0, 0.74)
	fsb.shadow_size = 24
	fsb.content_margin_left = 56
	fsb.content_margin_right = 56
	fsb.content_margin_top = 42
	fsb.content_margin_bottom = 42
	frame.add_theme_stylebox_override("panel", fsb)
	center.add_child(frame)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	frame.add_child(vbox)

	var display_font := SystemFont.new()
	display_font.font_names = PackedStringArray(["Cinzel", "Cormorant Garamond", "Playfair Display", "Georgia", "serif"])
	display_font.font_weight = 600

	var title := Label.new()
	title.text = "ACT I COMPLETE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", display_font)
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.99, 0.78, 0.36))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	title.add_theme_constant_override("shadow_offset_y", 3)
	vbox.add_child(title)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(220, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rule.color = Color(0.96, 0.74, 0.34, 0.56)
	vbox.add_child(rule)

	var mins := int(CheckpointManager.play_time_seconds) / 60
	var secs := int(CheckpointManager.play_time_seconds) % 60
	var stats := Label.new()
	stats.text = "Time Played: %02d:%02d   ·   Deaths: %d   ·   Stages Cleared: 10 / 10" % [mins, secs, CheckpointManager.total_deaths]
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_color_override("font_color", Color(0.88, 0.85, 0.79, 0.92))
	stats.add_theme_font_size_override("font_size", 17)
	vbox.add_child(stats)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 6)
	vbox.add_child(gap)

	var replay := _make_beveled_btn("Replay Act I", true)
	replay.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		StageProgressManager.load_stage(1)
	)
	vbox.add_child(replay)

	var menu := _make_beveled_btn("Return to Main Menu", false)
	menu.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		StageProgressManager.load_main_menu()
	)
	vbox.add_child(menu)
