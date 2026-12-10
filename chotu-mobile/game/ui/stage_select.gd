extends Control
## AAA Chapter Select Gallery for all 10 Act I Old Delhi Stages.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Deep monsoon charcoal-navy vertical gradient backdrop
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.020, 0.030, 0.052, 1.0),
		Color(0.032, 0.044, 0.072, 1.0),
		Color(0.015, 0.022, 0.036, 1.0)
	])
	grad.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)

	var bg := TextureRect.new()
	bg.name = "MonsoonBackdrop"
	bg.texture = gtex
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 84)
	margin.add_theme_constant_override("margin_right", 84)
	margin.add_theme_constant_override("margin_top", 52)
	margin.add_theme_constant_override("margin_bottom", 48)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	var eyebrow := Label.new()
	eyebrow.text = "ACT I  ·  OLD DELHI MONSOON"
	eyebrow.add_theme_color_override("font_color", Color(0.95, 0.72, 0.34, 0.88))
	eyebrow.add_theme_font_size_override("font_size", 12)
	vbox.add_child(eyebrow)

	var header := Label.new()
	header.text = "SELECT CHAPTER"
	header.add_theme_color_override("font_color", Color(0.97, 0.93, 0.85, 0.98))
	header.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	header.add_theme_constant_override("shadow_offset_y", 2)
	header.add_theme_font_size_override("font_size", 34)
	vbox.add_child(header)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(220, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule.color = Color(0.95, 0.72, 0.32, 0.58)
	vbox.add_child(rule)

	var top_gap := Control.new()
	top_gap.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(top_gap)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 12)
	vbox.add_child(grid)

	var active_sid := CheckpointManager.active_stage_id
	for s in StageProgressManager.STAGES:
		var sid: int = int(s["id"])
		var is_active := (sid == active_sid)
		var b := Button.new()
		var active_marker := "   ·   ACTIVE" if is_active else ""
		b.text = "%02d   —   %s%s" % [sid, String(s["name"]), active_marker]
		b.custom_minimum_size = Vector2(440, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var sb_norm := StyleBoxFlat.new()
		sb_norm.bg_color = Color(0.05, 0.075, 0.12, 0.72) if not is_active else Color(0.11, 0.10, 0.08, 0.80)
		sb_norm.border_color = Color(0.95, 0.72, 0.32, 0.72 if is_active else 0.22)
		sb_norm.border_width_left = 3 if is_active else 2
		sb_norm.border_width_top = 1
		sb_norm.border_width_right = 1
		sb_norm.border_width_bottom = 1
		sb_norm.set_corner_radius_all(3)
		sb_norm.content_margin_left = 18
		sb_norm.content_margin_right = 16
		b.add_theme_stylebox_override("normal", sb_norm)

		var sb_hover := sb_norm.duplicate() as StyleBoxFlat
		sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.16)
		sb_hover.border_color = Color(0.98, 0.76, 0.34, 0.98)
		sb_hover.border_width_left = 3
		sb_hover.content_margin_left = 22
		b.add_theme_stylebox_override("hover", sb_hover)
		b.add_theme_stylebox_override("focus", sb_hover)

		b.add_theme_color_override("font_color", Color(0.96, 0.90, 0.78) if is_active else Color(0.84, 0.80, 0.74, 0.92))
		b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88))
		b.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.88))
		b.add_theme_font_size_override("font_size", 16)
		b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
		b.pressed.connect(func() -> void:
			GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
			StageProgressManager.load_stage(sid)
		)
		grid.add_child(b)

	var bot_gap := Control.new()
	bot_gap.custom_minimum_size = Vector2(0, 10)
	vbox.add_child(bot_gap)

	var back := Button.new()
	back.text = "←   Return to Main Menu"
	back.alignment = HORIZONTAL_ALIGNMENT_LEFT
	back.custom_minimum_size = Vector2(260, 44)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var b_norm := StyleBoxFlat.new()
	b_norm.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	b_norm.border_color = Color(0.95, 0.72, 0.30, 0.0)
	b_norm.border_width_left = 2
	b_norm.content_margin_left = 12
	b_norm.content_margin_right = 14
	back.add_theme_stylebox_override("normal", b_norm)

	var b_hover := b_norm.duplicate() as StyleBoxFlat
	b_hover.bg_color = Color(0.96, 0.72, 0.30, 0.12)
	b_hover.border_color = Color(0.98, 0.76, 0.34, 0.95)
	b_hover.content_margin_left = 18
	back.add_theme_stylebox_override("hover", b_hover)
	back.add_theme_stylebox_override("focus", b_hover)

	back.add_theme_color_override("font_color", Color(0.84, 0.80, 0.73, 0.88))
	back.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88))
	back.add_theme_font_size_override("font_size", 16)
	back.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	back.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		StageProgressManager.load_main_menu()
	)
	vbox.add_child(back)
