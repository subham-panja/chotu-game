extends Control
## AAA Chapter Select Gallery — Enforces strict progressive unlocking (pass Stage N to unlock Stage N+1).

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Deep monsoon charcoal-navy vertical gradient backdrop
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.018, 0.028, 0.048, 1.0),
		Color(0.028, 0.040, 0.068, 1.0),
		Color(0.013, 0.020, 0.034, 1.0)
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
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_bottom", 44)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var display_font := SystemFont.new()
	display_font.font_names = PackedStringArray(["Cinzel", "Cormorant Garamond", "Playfair Display", "Georgia", "Times New Roman", "serif"])
	display_font.font_weight = 600

	var header := Label.new()
	header.text = "CHAPTERS"
	header.add_theme_font_override("font", display_font)
	header.add_theme_color_override("font_color", Color(0.97, 0.93, 0.85, 0.98))
	header.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.88))
	header.add_theme_constant_override("shadow_offset_y", 2)
	header.add_theme_font_size_override("font_size", 40)
	vbox.add_child(header)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(200, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule.color = Color(0.95, 0.72, 0.32, 0.58)
	vbox.add_child(rule)

	var top_gap := Control.new()
	top_gap.custom_minimum_size = Vector2(0, 10)
	vbox.add_child(top_gap)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 12)
	vbox.add_child(grid)

	var frontier_sid := StageProgressManager.current_stage_id
	for s in StageProgressManager.STAGES:
		var sid: int = int(s["id"])
		var stage_name := String(s["name"])
		var unlocked := StageProgressManager.is_stage_unlocked(sid)
		var completed := StageProgressManager.is_stage_completed(sid)
		var is_frontier := unlocked and (sid == frontier_sid) and not completed

		var b := Button.new()
		b.custom_minimum_size = Vector2(440, 64)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT

		if unlocked:
			var status_tag := "COMPLETED" if completed else ("ACTIVE" if is_frontier else "PLAY")
			b.text = "%02d   —   %s\n%s" % [sid, stage_name, status_tag]
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

			var sb_norm := StyleBoxFlat.new()
			sb_norm.bg_color = Color(0.14, 0.105, 0.068, 0.88) if is_frontier else Color(0.048, 0.068, 0.110, 0.84)
			sb_norm.border_color = Color(0.98, 0.76, 0.34, 0.88) if is_frontier else Color(0.84, 0.68, 0.38, 0.46 if completed else 0.30)
			sb_norm.border_width_left = 3
			sb_norm.border_width_top = 1
			sb_norm.border_width_right = 1
			sb_norm.border_width_bottom = 2
			sb_norm.set_corner_radius_all(4)
			sb_norm.shadow_color = Color(0.0, 0.0, 0.0, 0.56)
			sb_norm.shadow_size = 8
			sb_norm.shadow_offset = Vector2(0, 3)
			sb_norm.content_margin_left = 18
			sb_norm.content_margin_right = 16
			sb_norm.content_margin_top = 8
			sb_norm.content_margin_bottom = 8
			b.add_theme_stylebox_override("normal", sb_norm)

			var sb_hover := sb_norm.duplicate() as StyleBoxFlat
			sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.22)
			sb_hover.border_color = Color(1.0, 0.82, 0.42, 1.0)
			sb_hover.shadow_color = Color(0.96, 0.68, 0.22, 0.22)
			sb_hover.shadow_size = 12
			sb_hover.content_margin_left = 22
			b.add_theme_stylebox_override("hover", sb_hover)
			b.add_theme_stylebox_override("focus", sb_hover)

			var sb_pressed := sb_norm.duplicate() as StyleBoxFlat
			sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.30)
			sb_pressed.border_width_top = 2
			sb_pressed.border_width_bottom = 1
			sb_pressed.shadow_size = 3
			b.add_theme_stylebox_override("pressed", sb_pressed)

			b.add_theme_color_override("font_color", Color(0.98, 0.92, 0.80) if is_frontier else Color(0.88, 0.84, 0.76, 0.94))
			b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88))
			b.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.88))
			b.add_theme_font_size_override("font_size", 14)
			b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
			b.pressed.connect(func() -> void:
				GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
				StageProgressManager.load_stage(sid)
			)
		else:
			b.text = "%02d   —   %s\nLOCKED  ·  PASS STAGE %02d TO UNLOCK" % [sid, stage_name, sid - 1]
			b.disabled = true
			b.focus_mode = Control.FOCUS_NONE
			b.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN

			var sb_locked := StyleBoxFlat.new()
			sb_locked.bg_color = Color(0.028, 0.036, 0.054, 0.56)
			sb_locked.border_color = Color(0.32, 0.38, 0.48, 0.18)
			sb_locked.border_width_left = 2
			sb_locked.border_width_top = 1
			sb_locked.border_width_right = 1
			sb_locked.border_width_bottom = 1
			sb_locked.set_corner_radius_all(3)
			sb_locked.content_margin_left = 18
			sb_locked.content_margin_right = 16
			sb_locked.content_margin_top = 8
			sb_locked.content_margin_bottom = 8
			b.add_theme_stylebox_override("disabled", sb_locked)
			b.add_theme_stylebox_override("normal", sb_locked)
			b.add_theme_color_override("font_disabled_color", Color(0.46, 0.50, 0.58, 0.62))
			b.add_theme_font_size_override("font_size", 14)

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
	b_norm.bg_color = Color(0.035, 0.048, 0.078, 0.62)
	b_norm.border_color = Color(0.95, 0.72, 0.30, 0.28)
	b_norm.border_width_left = 2
	b_norm.border_width_bottom = 1
	b_norm.set_corner_radius_all(3)
	b_norm.content_margin_left = 14
	b_norm.content_margin_right = 16
	b_norm.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	b_norm.shadow_size = 6
	back.add_theme_stylebox_override("normal", b_norm)

	var b_hover := b_norm.duplicate() as StyleBoxFlat
	b_hover.bg_color = Color(0.96, 0.72, 0.30, 0.18)
	b_hover.border_color = Color(1.0, 0.80, 0.38, 0.98)
	b_hover.border_width_left = 3
	b_hover.content_margin_left = 20
	back.add_theme_stylebox_override("hover", b_hover)
	back.add_theme_stylebox_override("focus", b_hover)

	var b_pressed := b_hover.duplicate() as StyleBoxFlat
	b_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.28)
	back.add_theme_stylebox_override("pressed", b_pressed)

	back.add_theme_color_override("font_color", Color(0.84, 0.80, 0.73, 0.88))
	back.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88))
	back.add_theme_font_size_override("font_size", 16)
	back.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	back.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		StageProgressManager.load_main_menu()
	)
	vbox.add_child(back)

func _input(event: InputEvent) -> void:
	var is_esc := false
	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo and (kev.keycode == KEY_ESCAPE or kev.physical_keycode == KEY_ESCAPE):
			is_esc = true
	elif event is InputEventJoypadButton:
		var jbv := event as InputEventJoypadButton
		if jbv.pressed and jbv.button_index == JOY_BUTTON_B:
			is_esc = true
	if is_esc or event.is_action_pressed("ui_cancel"):
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		StageProgressManager.load_main_menu()
		get_viewport().set_input_as_handled()
