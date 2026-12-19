extends Control
## AAA Tabbed Pause & Settings Overlay (Graphics + Controller/Controls + Audio).
## Supports both in-game Pause mode and standalone Main Menu Settings mode.

signal overlay_closed()

var _standalone_mode: bool = false
var _active_tab: String = "paused"

var _title_lbl: Label
var _eyebrow_lbl: Label
var _tab_bar: HBoxContainer
var _tab_btns: Dictionary = {}

var _paused_panel: Control
var _graphics_panel: Control
var _controls_panel: Control
var _resume_btn: Button
var _stage_status_lbl: Label

# Graphics widget refs for live sync
var _preset_btns: Array[Button] = []
var _res_btn: Button
var _msaa_btn: Button
var _shadow_btn: Button
var _rain_btn: Button
var _bloom_btn: Button
var _shake_btn: Button
var _fullscreen_btn: Button
var _vsync_btn: Button

# Controller & Audio widget refs for live sync
var _controller_status_lbl: Label
var _rebind_kb_btns: Dictionary = {}
var _rebind_pad_btns: Dictionary = {}
var _deadzone_slider: HSlider
var _deadzone_val_lbl: Label
var _vibration_btn: Button
var _prompt_mode_btn: Button
var _crouch_mode_btn: Button
var _master_slider: HSlider
var _sfx_slider: HSlider
var _ambient_slider: HSlider
var _music_slider: HSlider
var _master_val_lbl: Label
var _sfx_val_lbl: Label
var _ambient_val_lbl: Label
var _music_val_lbl: Label

var _legend_lbl: Label

# Live input capture state
var _capturing_action: StringName = &""
var _capturing_for_gamepad: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	var gsm := _gsm()
	if gsm:
		if not gsm.settings_updated.is_connected(_refresh_all_controls):
			gsm.settings_updated.connect(_refresh_all_controls)
		if not gsm.input_device_changed.is_connected(_on_device_changed):
			gsm.input_device_changed.connect(_on_device_changed)
	_refresh_all_controls()


func _gsm() -> Node:
	return get_node_or_null("/root/GameSettingsManager")


func is_capturing_rebind() -> bool:
	return _capturing_action != &""


func get_active_tab() -> String:
	return _active_tab


func handle_escape_pressed() -> void:
	if _capturing_action != &"":
		_cancel_capture()
		return
	if _standalone_mode:
		close_overlay()
		return
	if _active_tab != "paused":
		_switch_tab("paused")
		return
	close_overlay()


func open_pause_menu() -> void:
	_standalone_mode = false
	_cancel_capture()
	visible = true
	if _tab_btns.has("paused"):
		(_tab_btns["paused"] as Button).visible = true
	_switch_tab("paused")
	_refresh_all_controls()
	if _resume_btn:
		_resume_btn.grab_focus.call_deferred()


func open_settings_overlay(initial_tab: String = "graphics", standalone_mode: bool = false) -> void:
	_standalone_mode = standalone_mode
	_cancel_capture()
	visible = true
	if _tab_btns.has("paused"):
		(_tab_btns["paused"] as Button).visible = not standalone_mode
	var target := initial_tab if initial_tab in ["graphics", "controls"] else "graphics"
	_switch_tab(target)
	_refresh_all_controls()


func close_overlay() -> void:
	_cancel_capture()
	visible = false
	if not _standalone_mode:
		get_tree().paused = false
		GullyEventBus.pause_toggled.emit(false)
	overlay_closed.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return

	# Intercept input during live key/controller rebinding
	if _capturing_action != &"":
		if event is InputEventKey and event.pressed and not event.echo:
			var kev := event as InputEventKey
			if kev.keycode == KEY_ESCAPE:
				_cancel_capture()
				get_viewport().set_input_as_handled()
				return
			if not _capturing_for_gamepad:
				var gsm := _gsm()
				if gsm:
					gsm.rebind_action(_capturing_action, kev)
				GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
				_cancel_capture()
				get_viewport().set_input_as_handled()
				return
		elif _capturing_for_gamepad and event is InputEventJoypadButton and event.pressed:
			var gsm := _gsm()
			if gsm:
				gsm.rebind_action(_capturing_action, event)
			GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
			_cancel_capture()
			get_viewport().set_input_as_handled()
			return
		elif _capturing_for_gamepad and event is InputEventJoypadMotion and absf(event.axis_value) > 0.68:
			var snapped := InputEventJoypadMotion.new()
			snapped.axis = event.axis
			snapped.axis_value = 1.0 if event.axis_value > 0.0 else -1.0
			var gsm := _gsm()
			if gsm:
				gsm.rebind_action(_capturing_action, snapped)
			GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
			_cancel_capture()
			get_viewport().set_input_as_handled()
			return
		return

	# Standalone settings mode (Main Menu): Escape or Start closes back to Main Menu cleanly
	if _standalone_mode:
		var is_esc := event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")
		if not is_esc and event is InputEventKey:
			var kev2 := event as InputEventKey
			is_esc = kev2.pressed and not kev2.echo and (kev2.keycode == KEY_ESCAPE or kev2.physical_keycode == KEY_ESCAPE)
		if not is_esc and event is InputEventJoypadButton:
			var jbv := event as InputEventJoypadButton
			is_esc = jbv.pressed and (jbv.button_index == JOY_BUTTON_START or jbv.button_index == JOY_BUTTON_B)
		if is_esc:
			close_overlay()
			get_viewport().set_input_as_handled()


func _build_ui() -> void:
	# Atmospheric dark monsoon vertical gradient veil
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.012, 0.018, 0.032, 0.93),
		Color(0.016, 0.025, 0.044, 0.89),
		Color(0.010, 0.015, 0.026, 0.95)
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

	# Centered AAA architectural shell
	var shell_panel := PanelContainer.new()
	shell_panel.name = "SettingsShell"
	shell_panel.anchor_left = 0.5
	shell_panel.anchor_right = 0.5
	shell_panel.anchor_top = 0.5
	shell_panel.anchor_bottom = 0.5
	shell_panel.offset_left = -460.0
	shell_panel.offset_right = 460.0
	shell_panel.offset_top = -340.0
	shell_panel.offset_bottom = 330.0

	var shell_sb := StyleBoxFlat.new()
	shell_sb.bg_color = Color(0.024, 0.034, 0.054, 0.92)
	shell_sb.border_color = Color(0.95, 0.72, 0.32, 0.34)
	shell_sb.set_border_width_all(1)
	shell_sb.border_width_top = 2
	shell_sb.set_corner_radius_all(4)
	shell_sb.content_margin_left = 36
	shell_sb.content_margin_right = 36
	shell_sb.content_margin_top = 26
	shell_sb.content_margin_bottom = 24
	shell_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	shell_sb.shadow_size = 22
	shell_panel.add_theme_stylebox_override("panel", shell_sb)
	add_child(shell_panel)

	var root_col := VBoxContainer.new()
	root_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_col.add_theme_constant_override("separation", 12)
	shell_panel.add_child(root_col)

	# Header
	var header_box := VBoxContainer.new()
	header_box.add_theme_constant_override("separation", 3)
	root_col.add_child(header_box)

	_eyebrow_lbl = Label.new()
	_eyebrow_lbl.text = "OLD DELHI MONSOON  ·  SYSTEM"
	_eyebrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eyebrow_lbl.add_theme_color_override("font_color", Color(0.95, 0.72, 0.34, 0.86))
	_eyebrow_lbl.add_theme_font_size_override("font_size", 11)
	header_box.add_child(_eyebrow_lbl)

	_title_lbl = Label.new()
	_title_lbl.text = "PAUSED"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_color_override("font_color", Color(0.97, 0.93, 0.85, 0.98))
	_title_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.88))
	_title_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_title_lbl.add_theme_font_size_override("font_size", 30)
	header_box.add_child(_title_lbl)

	# Navigation Tabs (PAUSED / GRAPHICS / CONTROLLER & CONTROLS)
	_tab_bar = HBoxContainer.new()
	_tab_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_tab_bar.add_theme_constant_override("separation", 10)
	root_col.add_child(_tab_bar)

	_add_tab_button("paused", "PAUSED")
	_add_tab_button("graphics", "GRAPHICS")
	_add_tab_button("controls", "CONTROLLER & CONTROLS")

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 1)
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	divider.color = Color(0.95, 0.72, 0.32, 0.36)
	root_col.add_child(divider)

	# Tab Content Stack
	var content_holder := Control.new()
	content_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_col.add_child(content_holder)

	_paused_panel = _build_paused_tab()
	_graphics_panel = _build_graphics_tab()
	_controls_panel = _build_controls_tab()

	for p in [_paused_panel, _graphics_panel, _controls_panel]:
		p.set_anchors_preset(Control.PRESET_FULL_RECT)
		content_holder.add_child(p)

	# Dynamic Controls Legend Footer
	_legend_lbl = Label.new()
	_legend_lbl.anchor_left = 0.06
	_legend_lbl.anchor_right = 0.94
	_legend_lbl.anchor_top = 0.925
	_legend_lbl.anchor_bottom = 0.975
	_legend_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legend_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_legend_lbl.add_theme_color_override("font_color", Color(0.74, 0.78, 0.84, 0.64))
	_legend_lbl.add_theme_font_size_override("font_size", 12)
	add_child(_legend_lbl)


func _add_tab_button(tab_id: String, label_text: String) -> void:
	var b := Button.new()
	b.text = label_text
	b.custom_minimum_size = Vector2(195, 34)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 12)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		_switch_tab(tab_id)
	)
	_tab_bar.add_child(b)
	_tab_btns[tab_id] = b


func _switch_tab(tab_id: String) -> void:
	_cancel_capture()
	_active_tab = tab_id
	_paused_panel.visible = (tab_id == "paused")
	_graphics_panel.visible = (tab_id == "graphics")
	_controls_panel.visible = (tab_id == "controls")

	# Keep the main Pause screen ultra-clean; reveal the Graphics / Controls tab bar only inside Settings
	if _tab_bar:
		_tab_bar.visible = (tab_id != "paused")
		if _tab_btns.has("paused"):
			var back_btn: Button = _tab_btns["paused"]
			back_btn.visible = not _standalone_mode
			back_btn.text = "← BACK"

	match tab_id:
		"paused":
			_title_lbl.text = "PAUSED"
			var s_info := StageProgressManager.get_stage_info(StageProgressManager.current_stage_id)
			_eyebrow_lbl.text = "STAGE %02d  ·  %s" % [int(s_info["id"]), String(s_info["name"]).to_upper()]
			if _stage_status_lbl:
				_stage_status_lbl.text = "PRESS [ESC] TO RESUME"
		"graphics":
			_title_lbl.text = "SETTINGS"
			_eyebrow_lbl.text = "DISPLAY  ·  SHADOWS  ·  MONSOON ATMOSPHERE"
		"controls":
			_title_lbl.text = "SETTINGS"
			_eyebrow_lbl.text = "CONTROLS  ·  GAMEPAD  ·  AUDIO"

	for k in _tab_btns.keys():
		var btn: Button = _tab_btns[k]
		var is_sel := (String(k) == tab_id)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.96, 0.72, 0.30, 0.18) if is_sel else Color(0.05, 0.07, 0.11, 0.45)
		sb.border_color = Color(0.98, 0.76, 0.34, 0.95) if is_sel else Color(0.95, 0.72, 0.32, 0.18)
		sb.border_width_bottom = 2 if is_sel else 1
		sb.border_width_top = 1
		sb.border_width_left = 1
		sb.border_width_right = 1
		sb.set_corner_radius_all(3)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("focus", sb)
		btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78) if is_sel else Color(0.78, 0.80, 0.84, 0.82))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88))


func _build_paused_tab() -> Control:
	var center := VBoxContainer.new()
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 12)

	_stage_status_lbl = Label.new()
	_stage_status_lbl.text = "PRESS [ESC] TO RESUME"
	_stage_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_status_lbl.add_theme_color_override("font_color", Color(0.74, 0.80, 0.88, 0.68))
	_stage_status_lbl.add_theme_font_size_override("font_size", 11)
	center.add_child(_stage_status_lbl)

	var top_sp := Control.new()
	top_sp.custom_minimum_size = Vector2(0, 6)
	center.add_child(top_sp)

	_resume_btn = _add_primary_btn(center, "Resume", func() -> void:
		close_overlay()
	, true)
	_add_primary_btn(center, "Restart Checkpoint", func() -> void:
		close_overlay()
		CheckpointManager.respawn_player_now()
	)
	_add_primary_btn(center, "Settings", func() -> void:
		_switch_tab("graphics")
	)
	_add_primary_btn(center, "Main Menu", func() -> void:
		_cancel_capture()
		visible = false
		get_tree().paused = false
		StageProgressManager.load_main_menu()
	)
	_add_primary_btn(center, "Quit Game", func() -> void:
		get_tree().quit()
	)
	return center


func _build_graphics_tab() -> Control:
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)

	# Quality Preset Segmented Bar
	var preset_row := _make_setting_row(list, "Quality Preset", "Sets resolution, shadows, AA, rain & bloom")
	var preset_box := HBoxContainer.new()
	preset_box.add_theme_constant_override("separation", 6)
	preset_row.add_child(preset_box)
	_preset_btns.clear()
	var preset_names := ["Low", "Medium", "High", "Ultra"]
	for i in range(preset_names.size()):
		var idx := i
		var pb := _make_option_btn(preset_names[i], 76, func() -> void:
			var gsm := _gsm()
			if gsm:
				gsm.apply_preset(idx)
		)
		preset_box.add_child(pb)
		_preset_btns.append(pb)

	# Resolution Scale
	var res_row := _make_setting_row(list, "3D Resolution Scale", "Internal render sharpness")
	_res_btn = _make_option_btn("100%", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			var steps := [0.65, 0.80, 0.90, 1.0]
			var cur := float(gsm.get("resolution_scale"))
			var next_idx := 0
			for s_i in range(steps.size()):
				if absf(steps[s_i] - cur) < 0.04:
					next_idx = (s_i + 1) % steps.size()
					break
			gsm.set("resolution_scale", steps[next_idx])
			gsm.apply_all(true)
	)
	res_row.add_child(_res_btn)

	# Anti-Aliasing
	var msaa_row := _make_setting_row(list, "Anti-Aliasing (MSAA)", "Smooths geometric edges")
	_msaa_btn = _make_option_btn("2x MSAA", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.set("msaa_mode", (int(gsm.get("msaa_mode")) + 1) % 3)
			gsm.apply_all(true)
	)
	msaa_row.add_child(_msaa_btn)

	# Shadow Quality
	var shadow_row := _make_setting_row(list, "Shadow Quality", "Moonlight & lantern directional shadows")
	_shadow_btn = _make_option_btn("High", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.set("shadow_quality", (int(gsm.get("shadow_quality")) + 1) % 3)
			gsm.apply_all(true)
	)
	shadow_row.add_child(_shadow_btn)

	# Rain & Monsoon Fog Density
	var rain_row := _make_setting_row(list, "Monsoon Rain & Fog", "Raindrop particles, splashes & mist curtains")
	_rain_btn = _make_option_btn("High", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.set("rain_density", (int(gsm.get("rain_density")) + 1) % 3)
			gsm.apply_all(true)
	)
	rain_row.add_child(_rain_btn)

	# Bloom & Glow
	var bloom_row := _make_setting_row(list, "Bloom & Lantern Glow", "Warm halation around street lamps & fire")
	_bloom_btn = _make_option_btn("On", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.set("bloom_enabled", not bool(gsm.get("bloom_enabled")))
			gsm.apply_all(true)
	)
	bloom_row.add_child(_bloom_btn)

	# Camera Shake
	var shake_row := _make_setting_row(list, "Camera Shake Intensity", "Giant stomps, thunder & landing impacts")
	_shake_btn = _make_option_btn("100%", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			var cur := float(gsm.get("camera_shake_scale"))
			var next_val := 0.5 if cur > 0.75 else (0.0 if cur > 0.25 else 1.0)
			gsm.set("camera_shake_scale", next_val)
			gsm.apply_all(true)
	)
	shake_row.add_child(_shake_btn)

	# Display Mode
	var fs_row := _make_setting_row(list, "Display Mode", "Windowed or Fullscreen")
	_fullscreen_btn = _make_option_btn("Windowed", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.set("fullscreen", not bool(gsm.get("fullscreen")))
			gsm.apply_all(true)
	)
	fs_row.add_child(_fullscreen_btn)

	# VSync
	var vsync_row := _make_setting_row(list, "Vertical Sync (VSync)", "Eliminates screen tearing")
	_vsync_btn = _make_option_btn("On", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.set("vsync", not bool(gsm.get("vsync")))
			gsm.apply_all(true)
	)
	vsync_row.add_child(_vsync_btn)

	# Footer Actions
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	outer.add_child(foot)

	foot.add_child(_make_option_btn("Reset Graphics", 165, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.reset_graphics_to_default()
	))
	foot.add_child(_make_option_btn("Done", 130, func() -> void:
		if _standalone_mode:
			close_overlay()
		else:
			_switch_tab("paused")
	))
	return outer


func _build_controls_tab() -> Control:
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)

	# Connected Controller Status Banner
	_controller_status_lbl = Label.new()
	_controller_status_lbl.text = "INPUT DEVICE  ·  KEYBOARD & MOUSE"
	_controller_status_lbl.add_theme_color_override("font_color", Color(0.95, 0.76, 0.36, 0.92))
	_controller_status_lbl.add_theme_font_size_override("font_size", 12)
	list.add_child(_controller_status_lbl)

	# Controller & Feel Settings
	var dz_row := _make_setting_row(list, "Analog Stick Deadzone", "Prevents unwanted gamepad stick drift")
	var dz_wrap := HBoxContainer.new()
	dz_wrap.add_theme_constant_override("separation", 10)
	_deadzone_slider = HSlider.new()
	_deadzone_slider.min_value = 0.10
	_deadzone_slider.max_value = 0.45
	_deadzone_slider.step = 0.01
	_deadzone_slider.custom_minimum_size = Vector2(150, 24)
	_deadzone_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_deadzone_slider.value_changed.connect(func(v: float) -> void:
		var gsm := _gsm()
		if gsm and absf(float(gsm.get("deadzone")) - v) > 0.005:
			gsm.set("deadzone", v)
			gsm.apply_all(true)
	)
	dz_wrap.add_child(_deadzone_slider)
	_deadzone_val_lbl = _make_value_label("22%")
	dz_wrap.add_child(_deadzone_val_lbl)
	dz_row.add_child(dz_wrap)

	var vib_row := _make_setting_row(list, "Controller Vibration", "Haptic feedback on Giant stomps, valves & landings")
	_vibration_btn = _make_option_btn("On", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			var next_vib := not bool(gsm.get("vibration_enabled"))
			gsm.set("vibration_enabled", next_vib)
			gsm.apply_all(true)
			if next_vib:
				gsm.rumble(0.35, 0.55, 0.16)
	)
	vib_row.add_child(_vibration_btn)

	var pm_row := _make_setting_row(list, "Button Prompt Icons", "Switch between Keyboard or Controller glyphs")
	_prompt_mode_btn = _make_option_btn("Auto", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			var modes := ["auto", "keyboard", "gamepad"]
			var cur := String(gsm.get("prompt_mode"))
			var idx := modes.find(cur)
			gsm.set("prompt_mode", modes[(idx + 1) % modes.size()])
			gsm.apply_all(true)
	)
	pm_row.add_child(_prompt_mode_btn)

	var crouch_row := _make_setting_row(list, "Crouch Input Mode", "Hold button or tap once to toggle crouch")
	_crouch_mode_btn = _make_option_btn("Hold", 180, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.set("crouch_toggle", not bool(gsm.get("crouch_toggle")))
			gsm.apply_all(true)
	)
	crouch_row.add_child(_crouch_mode_btn)

	# Section: Live Key & Controller Rebinding
	_add_section_header(list, "KEY & CONTROLLER REBINDING   (CLICK ANY SLOT TO REBIND)")

	var col_hdr := HBoxContainer.new()
	col_hdr.add_theme_constant_override("separation", 10)
	var act_h := Label.new()
	act_h.text = "ACTION"
	act_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_h.add_theme_color_override("font_color", Color(0.70, 0.74, 0.80, 0.75))
	act_h.add_theme_font_size_override("font_size", 11)
	col_hdr.add_child(act_h)

	var kb_h := Label.new()
	kb_h.text = "KEYBOARD"
	kb_h.custom_minimum_size = Vector2(148, 0)
	kb_h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kb_h.add_theme_color_override("font_color", Color(0.70, 0.74, 0.80, 0.75))
	kb_h.add_theme_font_size_override("font_size", 11)
	col_hdr.add_child(kb_h)

	var pad_h := Label.new()
	pad_h.text = "CONTROLLER"
	pad_h.custom_minimum_size = Vector2(148, 0)
	pad_h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pad_h.add_theme_color_override("font_color", Color(0.70, 0.74, 0.80, 0.75))
	pad_h.add_theme_font_size_override("font_size", 11)
	col_hdr.add_child(pad_h)
	list.add_child(col_hdr)

	_rebind_kb_btns.clear()
	_rebind_pad_btns.clear()
	for action in GameSettingsManagerClass.REBINDABLE_ACTIONS:
		var act_name: StringName = action
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var lbl := Label.new()
		lbl.text = String(GameSettingsManagerClass.ACTION_LABELS.get(act_name, String(act_name)))
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_color_override("font_color", Color(0.90, 0.86, 0.80, 0.94))
		lbl.add_theme_font_size_override("font_size", 13)
		row.add_child(lbl)

		var kb_btn := _make_option_btn("--", 148, func() -> void:
			_begin_capture(act_name, false)
		)
		row.add_child(kb_btn)
		_rebind_kb_btns[act_name] = kb_btn

		var pad_btn := _make_option_btn("--", 148, func() -> void:
			_begin_capture(act_name, true)
		)
		row.add_child(pad_btn)
		_rebind_pad_btns[act_name] = pad_btn

		list.add_child(row)

	# Section: Audio Volume Mix
	_add_section_header(list, "AUDIO MIX")

	var m_pack := _add_volume_row(list, "Master Volume", "master_volume")
	_master_slider = m_pack["slider"]
	_master_val_lbl = m_pack["label"]

	var s_pack := _add_volume_row(list, "Sound Effects & Foley", "sfx_volume")
	_sfx_slider = s_pack["slider"]
	_sfx_val_lbl = s_pack["label"]

	var a_pack := _add_volume_row(list, "Monsoon Rain & Ambience", "ambient_volume")
	_ambient_slider = a_pack["slider"]
	_ambient_val_lbl = a_pack["label"]

	var mu_pack := _add_volume_row(list, "Adaptive Music & Tension", "music_volume")
	_music_slider = mu_pack["slider"]
	_music_val_lbl = mu_pack["label"]

	# Footer Actions
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	outer.add_child(foot)

	foot.add_child(_make_option_btn("Reset Controls & Audio", 210, func() -> void:
		var gsm := _gsm()
		if gsm:
			gsm.reset_controls_to_default()
	))
	foot.add_child(_make_option_btn("Done", 130, func() -> void:
		if _standalone_mode:
			close_overlay()
		else:
			_switch_tab("paused")
	))
	return outer


func _add_volume_row(parent: Control, label_text: String, prop_name: String) -> Dictionary:
	var row := _make_setting_row(parent, label_text, "")
	var wrap := HBoxContainer.new()
	wrap.add_theme_constant_override("separation", 10)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.custom_minimum_size = Vector2(150, 24)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.value_changed.connect(func(v: float) -> void:
		var gsm := _gsm()
		if gsm and absf(float(gsm.get(prop_name)) - v) > 0.005:
			gsm.set(prop_name, v)
			gsm.apply_all(true)
	)
	wrap.add_child(sl)
	var vl := _make_value_label("100%")
	wrap.add_child(vl)
	row.add_child(wrap)
	return {"slider": sl, "label": vl}


func _begin_capture(action: StringName, for_gamepad: bool) -> void:
	_capturing_action = action
	_capturing_for_gamepad = for_gamepad
	_refresh_rebind_labels()


func _cancel_capture() -> void:
	_capturing_action = &""
	_capturing_for_gamepad = false
	_refresh_rebind_labels()


func _on_device_changed(_is_gamepad: bool) -> void:
	_refresh_device_and_legend()


func _refresh_all_controls() -> void:
	var gsm := _gsm()
	if gsm == null:
		return

	# Graphics presets highlight
	var cur_preset := int(gsm.get("quality_preset"))
	for i in range(_preset_btns.size()):
		var b := _preset_btns[i]
		var active := (i == cur_preset)
		b.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56) if active else Color(0.84, 0.82, 0.78, 0.88))

	if _res_btn:
		_res_btn.text = "%d%%" % int(roundf(float(gsm.get("resolution_scale")) * 100.0))
	if _msaa_btn:
		var m_idx := clampi(int(gsm.get("msaa_mode")), 0, 2)
		_msaa_btn.text = GameSettingsManagerClass.MSAA_NAMES[m_idx]
	if _shadow_btn:
		var s_idx := clampi(int(gsm.get("shadow_quality")), 0, 2)
		_shadow_btn.text = GameSettingsManagerClass.SHADOW_NAMES[s_idx]
	if _rain_btn:
		var r_idx := clampi(int(gsm.get("rain_density")), 0, 2)
		_rain_btn.text = GameSettingsManagerClass.RAIN_NAMES[r_idx]
	if _bloom_btn:
		_bloom_btn.text = "On" if bool(gsm.get("bloom_enabled")) else "Off"
	if _shake_btn:
		var sc := float(gsm.get("camera_shake_scale"))
		_shake_btn.text = "Off" if sc <= 0.05 else ("%d%%" % int(roundf(sc * 100.0)))
	if _fullscreen_btn:
		_fullscreen_btn.text = "Fullscreen" if bool(gsm.get("fullscreen")) else "Windowed"
	if _vsync_btn:
		_vsync_btn.text = "On" if bool(gsm.get("vsync")) else "Off"

	# Controls & Audio
	if _deadzone_slider:
		var dz := float(gsm.get("deadzone"))
		_deadzone_slider.set_value_no_signal(dz)
		if _deadzone_val_lbl:
			_deadzone_val_lbl.text = "%d%%" % int(roundf(dz * 100.0))
	if _vibration_btn:
		_vibration_btn.text = "On" if bool(gsm.get("vibration_enabled")) else "Off"
	if _prompt_mode_btn:
		var pm := String(gsm.get("prompt_mode"))
		_prompt_mode_btn.text = "Auto" if pm == "auto" else ("Controller" if pm == "gamepad" else "Keyboard")
	if _crouch_mode_btn:
		_crouch_mode_btn.text = "Toggle" if bool(gsm.get("crouch_toggle")) else "Hold"

	_sync_volume_widget(_master_slider, _master_val_lbl, float(gsm.get("master_volume")))
	_sync_volume_widget(_sfx_slider, _sfx_val_lbl, float(gsm.get("sfx_volume")))
	_sync_volume_widget(_ambient_slider, _ambient_val_lbl, float(gsm.get("ambient_volume")))
	_sync_volume_widget(_music_slider, _music_val_lbl, float(gsm.get("music_volume")))

	_refresh_rebind_labels()
	_refresh_device_and_legend()


func _sync_volume_widget(sl: HSlider, lbl: Label, val: float) -> void:
	if sl:
		sl.set_value_no_signal(val)
	if lbl:
		lbl.text = "%d%%" % int(roundf(val * 100.0))


func _refresh_rebind_labels() -> void:
	var gsm := _gsm()
	if gsm == null:
		return
	for act_name in _rebind_kb_btns.keys():
		var kb_btn: Button = _rebind_kb_btns[act_name]
		if _capturing_action == act_name and not _capturing_for_gamepad:
			kb_btn.text = "PRESS KEY..."
			kb_btn.add_theme_color_override("font_color", Color(1.0, 0.80, 0.34))
		else:
			kb_btn.text = gsm.get_binding_label(act_name, false)
			kb_btn.add_theme_color_override("font_color", Color(0.92, 0.90, 0.84))
	for act_name in _rebind_pad_btns.keys():
		var pad_btn: Button = _rebind_pad_btns[act_name]
		if _capturing_action == act_name and _capturing_for_gamepad:
			pad_btn.text = "PRESS BTN..."
			pad_btn.add_theme_color_override("font_color", Color(1.0, 0.80, 0.34))
		else:
			pad_btn.text = gsm.get_binding_label(act_name, true)
			pad_btn.add_theme_color_override("font_color", Color(0.92, 0.90, 0.84))


func _refresh_device_and_legend() -> void:
	var gsm := _gsm()
	var pads := Input.get_connected_joypads()
	if _controller_status_lbl:
		if pads.size() > 0:
			var pad_name := Input.get_joy_name(pads[0])
			_controller_status_lbl.text = "CONTROLLER CONNECTED  ·  %s" % (pad_name.to_upper() if not pad_name.is_empty() else "GAMEPAD READY")
		else:
			_controller_status_lbl.text = "NO CONTROLLER DETECTED  ·  CONNECT XBOX / DUALSENSE / STANDARD GAMEPAD ANYTIME"
	if _legend_lbl and gsm:
		_legend_lbl.text = "[%s/%s] Move   ·   [%s] Jump   ·   [%s] Crouch   ·   [HOLD %s] Hide   ·   [%s] Interact   ·   [HOLD %s] Throw   ·   [%s] Pause" % [
			gsm.get_action_glyph(&"move_left"),
			gsm.get_action_glyph(&"move_right"),
			gsm.get_action_glyph(&"jump"),
			gsm.get_action_glyph(&"crouch"),
			gsm.get_action_glyph(&"hide_cover"),
			gsm.get_action_glyph(&"interact"),
			gsm.get_action_glyph(&"throw_item"),
			gsm.get_pause_glyph(),
		]


func _add_section_header(parent: Control, title_text: String) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	parent.add_child(spacer)

	var lbl := Label.new()
	lbl.text = title_text
	lbl.add_theme_color_override("font_color", Color(0.95, 0.72, 0.34, 0.88))
	lbl.add_theme_font_size_override("font_size", 11)
	parent.add_child(lbl)

	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(0, 1)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.color = Color(0.95, 0.72, 0.32, 0.24)
	parent.add_child(line)


func _make_setting_row(parent: Control, title_text: String, subtitle_text: String) -> HBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.056, 0.088, 0.54)
	sb.border_color = Color(0.95, 0.72, 0.32, 0.12)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(panel)

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)

	var txt_col := VBoxContainer.new()
	txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_col.add_theme_constant_override("separation", 1)
	row.add_child(txt_col)

	var title := Label.new()
	title.text = title_text
	title.add_theme_color_override("font_color", Color(0.94, 0.90, 0.84, 0.96))
	title.add_theme_font_size_override("font_size", 14)
	txt_col.add_child(title)

	if not subtitle_text.is_empty():
		var sub := Label.new()
		sub.text = subtitle_text
		sub.add_theme_color_override("font_color", Color(0.66, 0.70, 0.78, 0.72))
		sub.add_theme_font_size_override("font_size", 11)
		txt_col.add_child(sub)

	return row


func _make_value_label(initial_text: String) -> Label:
	var lbl := Label.new()
	lbl.text = initial_text
	lbl.custom_minimum_size = Vector2(44, 0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl.add_theme_color_override("font_color", Color(0.98, 0.84, 0.50))
	lbl.add_theme_font_size_override("font_size", 13)
	return lbl


func _make_option_btn(label_text: String, min_width: float, cb: Callable) -> Button:
	var b := Button.new()
	b.text = label_text
	b.custom_minimum_size = Vector2(min_width, 32)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.056, 0.082, 0.128, 0.86)
	sb_norm.border_color = Color(0.95, 0.74, 0.34, 0.38)
	sb_norm.border_width_left = 1
	sb_norm.border_width_top = 1
	sb_norm.border_width_right = 1
	sb_norm.border_width_bottom = 2
	sb_norm.set_corner_radius_all(4)
	sb_norm.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
	sb_norm.shadow_size = 5
	sb_norm.shadow_offset = Vector2(0, 2)
	sb_norm.content_margin_left = 11
	sb_norm.content_margin_right = 11
	b.add_theme_stylebox_override("normal", sb_norm)

	var sb_hover := sb_norm.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.22)
	sb_hover.border_color = Color(1.0, 0.82, 0.42, 0.98)
	sb_hover.shadow_color = Color(0.96, 0.68, 0.22, 0.20)
	sb_hover.shadow_size = 8
	b.add_theme_stylebox_override("hover", sb_hover)
	b.add_theme_stylebox_override("focus", sb_hover)

	var sb_pressed := sb_norm.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.30)
	sb_pressed.border_width_top = 2
	sb_pressed.border_width_bottom = 1
	sb_pressed.shadow_size = 2
	b.add_theme_stylebox_override("pressed", sb_pressed)

	b.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.84, 0.48))
	b.add_theme_font_size_override("font_size", 12)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		cb.call()
	)
	return b


func _add_primary_btn(parent: Control, label: String, cb: Callable, highlight_primary: bool = false) -> Button:
	var b := Button.new()
	b.text = label
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(380, 42)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.16, 0.115, 0.068, 0.88) if highlight_primary else Color(0.048, 0.072, 0.112, 0.76)
	sb_norm.border_color = Color(0.96, 0.74, 0.34, 0.80) if highlight_primary else Color(0.95, 0.72, 0.32, 0.30)
	sb_norm.border_width_top = 1
	sb_norm.border_width_bottom = 2
	sb_norm.border_width_left = 3
	sb_norm.border_width_right = 2
	sb_norm.set_corner_radius_all(4)
	sb_norm.shadow_color = Color(0.0, 0.0, 0.0, 0.56)
	sb_norm.shadow_size = 8
	sb_norm.shadow_offset = Vector2(0, 3)
	b.add_theme_stylebox_override("normal", sb_norm)

	var sb_hover := sb_norm.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.24)
	sb_hover.border_color = Color(1.0, 0.82, 0.42, 1.0)
	sb_hover.shadow_color = Color(0.96, 0.68, 0.22, 0.24)
	sb_hover.shadow_size = 12
	b.add_theme_stylebox_override("hover", sb_hover)
	b.add_theme_stylebox_override("focus", sb_hover)

	var sb_pressed := sb_hover.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.32)
	sb_pressed.border_width_top = 2
	sb_pressed.border_width_bottom = 1
	sb_pressed.shadow_size = 3
	b.add_theme_stylebox_override("pressed", sb_pressed)

	b.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 0.98) if highlight_primary else Color(0.90, 0.86, 0.78, 0.94))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.84, 0.48, 1.0))
	b.add_theme_font_size_override("font_size", 15)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		cb.call()
	)
	parent.add_child(b)
	return b
