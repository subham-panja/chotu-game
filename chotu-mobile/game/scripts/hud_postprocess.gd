class_name HudPostProcessController
extends CanvasLayer
## AAA Little Nightmares-Inspired Diegetic HUD & Post-Process Controller:
## - Zero permanent clutter (no static top-left telemetry box, no bottom-right controls dump)
## - Fullscreen TensionLens + Slow Noir Black-and-White Death Desaturation & Fade-to-Black
## - Subtle cinematic letterbox bars during Stage Intro and Death sequences
## - World-projected floating brass keycap interaction glyph (and dual [F] Throw / [E] Place prompt when carrying)
## - Ephemeral breathing top-left whisper only on meaningful state transitions (4D Courtyard / Hidden in Shadow)
## - Borderless cinema story subtitles over a soft bottom feather gradient
## - Minimal rotating brass diya autosave emblem on checkpoint reached

var _tension_rect: ColorRect
var _death_rect: ColorRect
var _hud_root: Control

# Cinematic letterbox bars (retracted at 0.0 during normal gameplay)
var _letterbox_top: ColorRect
var _letterbox_bot: ColorRect
var _letterbox_tween: Tween

# Cinematic borderless Stage Intro Title
var _stage_banner_box: VBoxContainer
var _stage_eyebrow: Label
var _stage_banner: Label
var _stage_rule: ColorRect
var _stage_banner_tween: Tween

# Ephemeral corner whisper (fades in gently only on Courtyard / Shadow cover changes, then disappears)
var _state_whisper_lbl: Label
var _state_whisper_tween: Tween
var _was_in_crawlspace: bool = false
var _was_4d_zone: bool = false
var _in_crawlspace: bool = false
var _in_hiding_spot: bool = false
var _hidden_veil_val: float = 0.0
var _giant_dread_target: float = 0.0
var _giant_dread_val: float = 0.0
var _current_tension: float = 0.0
var _threat_side_val: float = 0.0

# Minimal bottom-right Diya autosave emblem
var _autosave_box: HBoxContainer
var _autosave_diamond: ColorRect
var _autosave_label: Label
var _autosave_tween: Tween

# World-projected diegetic interaction glyph + brass hold-to-turn progress bar
var _world_hint_root: Control
var _single_hint_col: VBoxContainer
var _single_hint_row: HBoxContainer
var _single_key_label: Label
var _single_caption_label: Label
var _hold_progress_bg: ColorRect
var _hold_progress_fill: ColorRect
var _holding_hint_row: HBoxContainer
var _hint_tween: Tween
var _hint_active: bool = false
var _hint_world_pos: Vector3 = Vector3.ZERO
var _hint_screen_pos: Vector2 = Vector2.ZERO
var _hint_has_screen_pos: bool = false
var _hint_bob_time: float = 0.0

# Borderless cinema story subtitles over bottom-edge gradient feather
var _whisper_root: Control
var _whisper_label: Label
var _whisper_tween: Tween

# One-time faint cinema controls whisper on Stage 01 entry
var _controls_whisper_lbl: Label
var _controls_whisper_tween: Tween
var _controls_whisper_shown: bool = false

# Fullscreen stark monochrome Death Overlay
var _death_overlay: Control
var _death_title: Label
var _death_subtitle: Label
var _death_shader_tween: Tween
var _death_ui_tween: Tween

var _pause_instance: Control

# Minimal AAA top-left chapter & stealth emblem + top-right Settings trigger
var _chapter_crest_box: HBoxContainer
var _stealth_diamond: ColorRect
var _chapter_crest_lbl: Label
var _settings_corner_btn: Button
var _holding_throw_key_lbl: Label
var _holding_place_key_lbl: Label
var _death_footer_hint: Label

# Sleek bottom-center Throw Charge Power Gauge (0% -> 100%)
var _throw_charge_root: PanelContainer
var _throw_charge_lbl: Label
var _throw_charge_fill: ColorRect
var _throw_charge_tween: Tween

# Persistent compact Depth-Walk Exploration Badge (only shown inside W/S DepthWalkZones)
var _depth_hint_panel: PanelContainer
var _depth_hint_key_lbl: Label
var _depth_hint_caption_lbl: Label
var _depth_hint_tween: Tween
var _active_depth_label: String = ""

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_overlays()
	GullyEventBus.tension_changed.connect(_on_tension_changed)
	GullyEventBus.exposure_changed.connect(_on_exposure_changed)
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)
	GullyEventBus.checkpoint_activated.connect(_on_checkpoint_activated)
	GullyEventBus.player_died.connect(_on_player_died)
	GullyEventBus.player_respawned.connect(_on_player_respawned)
	GullyEventBus.interaction_hint_changed.connect(_on_interaction_hint)
	GullyEventBus.story_whisper_requested.connect(_on_story_whisper)
	GullyEventBus.movement_mode_changed.connect(_on_movement_mode_changed)
	GullyEventBus.throw_charge_changed.connect(_on_throw_charge_changed)
	GullyEventBus.hide_state_changed.connect(_on_hide_state_changed)
	GullyEventBus.giant_presence_changed.connect(_on_giant_presence_changed)
	var gsm := get_node_or_null("/root/GameSettingsManager")
	if gsm:
		if gsm.has_signal("settings_updated"):
			gsm.settings_updated.connect(_refresh_dynamic_glyphs)
		if gsm.has_signal("input_device_changed"):
			gsm.input_device_changed.connect(_on_input_device_changed)
	_refresh_dynamic_glyphs()

func _exit_tree() -> void:
	Engine.time_scale = 1.0

func _process(delta: float) -> void:
	var real_dt := delta / maxf(Engine.time_scale, 0.08)
	if _tension_rect and _tension_rect.material is ShaderMaterial:
		var tmat := _tension_rect.material as ShaderMaterial
		var flash := clampf(GullyChaosDirector.lightning_timer * 2.5, 0.0, 1.0)
		tmat.set_shader_parameter("lightning_flash", flash)

		# Smooth diegetic shadow-cover veil when tucked inside a crawlspace or hiding spot
		var target_veil := 1.0 if (_in_crawlspace or _in_hiding_spot) else 0.0
		_hidden_veil_val = lerpf(_hidden_veil_val, target_veil, clampf(real_dt * 4.6, 0.0, 1.0))
		tmat.set_shader_parameter("hidden_veil", _hidden_veil_val)

		# Horrific Giant stalking dread lens tint & vignette pulse
		_giant_dread_val = lerpf(_giant_dread_val, _giant_dread_target, clampf(real_dt * 3.2, 0.0, 1.0))
		tmat.set_shader_parameter("giant_dread", _giant_dread_val)

		# Directional screen-edge threat aura pointing toward nearest stalking predator
		var target_side := _compute_threat_side_target()
		_threat_side_val = lerpf(_threat_side_val, target_side, clampf(real_dt * 5.2, 0.0, 1.0))
		tmat.set_shader_parameter("threat_side", _threat_side_val)

	_update_world_hint_projection(real_dt)
	_update_stealth_crest(real_dt)

func _update_stealth_crest(real_dt: float) -> void:
	if _stealth_diamond == null:
		return
	var target_col := Color(0.92, 0.84, 0.66, 0.72)
	if _in_crawlspace or _in_hiding_spot:
		target_col = Color(0.45, 0.90, 0.78, 0.94)
	elif _giant_dread_val > 0.20:
		var g_pulse := 0.72 + 0.28 * sin(Time.get_ticks_msec() * 0.015)
		target_col = Color(0.96, 0.22, 0.16, 0.98 * g_pulse)
	elif _current_tension > 0.25:
		var pulse := 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.012)
		target_col = Color(1.0, 0.42, 0.22, 0.95 * pulse)
	_stealth_diamond.color = _stealth_diamond.color.lerp(target_col, clampf(real_dt * 6.0, 0.0, 1.0))

func _compute_threat_side_target() -> float:
	if _current_tension < 0.22:
		return 0.0
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty() or not (players[0] is Node3D):
		return 0.0
	var p_pos := (players[0] as Node3D).global_position
	var enemies := get_tree().get_nodes_in_group("enemy")
	var best_d := 16.0
	var best_dx := 0.0
	var found := false
	for e in enemies:
		if e is Node3D and is_instance_valid(e):
			var e_pos := (e as Node3D).global_position
			var d := p_pos.distance_to(e_pos)
			if d < best_d:
				best_d = d
				best_dx = e_pos.x - p_pos.x
				found = true
	if not found:
		return 0.0
	return clampf(best_dx / 5.5, -1.0, 1.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
	elif event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_R and not get_tree().paused:
			CheckpointManager.manual_reload_checkpoint()

func _build_overlays() -> void:
	# 1. Tension lens vignette, chromatic aberration & raindrop refraction
	_tension_rect = ColorRect.new()
	_tension_rect.name = "TensionLens"
	_tension_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tension_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t_shader := load("res://game/assets/vfx/tension_lens.gdshader") as Shader
	if t_shader:
		var mat := ShaderMaterial.new()
		mat.shader = t_shader
		_tension_rect.material = mat
	add_child(_tension_rect)

	# 1b. BackBufferCopy so DeathDesaturate reads the composited TensionLens frame cleanly
	var bbc := BackBufferCopy.new()
	bbc.name = "PostProcessBufferCopy"
	bbc.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(bbc)

	# 2. Noir Black-and-White Death Desaturation + Film Grain + Fade-to-Black Curtain
	_death_rect = ColorRect.new()
	_death_rect.name = "DeathDesaturate"
	_death_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var d_shader := load("res://game/assets/vfx/death_desaturate.gdshader") as Shader
	if d_shader:
		var dmat := ShaderMaterial.new()
		dmat.shader = d_shader
		dmat.set_shader_parameter("desat_amount", 0.0)
		dmat.set_shader_parameter("vignette_amount", 0.0)
		dmat.set_shader_parameter("grain_amount", 0.0)
		dmat.set_shader_parameter("fade_to_black", 0.0)
		_death_rect.material = dmat
	add_child(_death_rect)

	# 3. Subtle cinematic letterbox bars (only glide in during Stage Intro & Death)
	_build_letterbox_bars()

	# 4. Gameplay HUD Root (fades smoothly out during death B&W sequence)
	_hud_root = Control.new()
	_hud_root.name = "GameplayHudRoot"
	_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_root)

	_build_chapter_crest_and_settings_btn()
	_build_state_whisper()
	_build_stage_intro_banner()
	_build_autosave_emblem()
	_build_world_interaction_hint()
	_build_throw_charge_gauge()
	_build_depth_walk_hint()
	_build_story_subtitle()
	_build_controls_whisper()
	_build_death_overlay()

	# Auto-mount mobile touch controls if on mobile
	if PlatformBridge.is_mobile_platform() and ResourceLoader.exists("res://game/ui/mobile_touch_overlay.tscn"):
		var touch_scene := load("res://game/ui/mobile_touch_overlay.tscn") as PackedScene
		if touch_scene:
			add_child(touch_scene.instantiate())

func _build_letterbox_bars() -> void:
	_letterbox_top = ColorRect.new()
	_letterbox_top.name = "LetterboxTop"
	_letterbox_top.color = Color(0.01, 0.012, 0.018, 0.96)
	_letterbox_top.anchor_left = 0.0
	_letterbox_top.anchor_right = 1.0
	_letterbox_top.anchor_top = 0.0
	_letterbox_top.anchor_bottom = 0.0
	_letterbox_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_letterbox_top)

	_letterbox_bot = ColorRect.new()
	_letterbox_bot.name = "LetterboxBottom"
	_letterbox_bot.color = Color(0.01, 0.012, 0.018, 0.96)
	_letterbox_bot.anchor_left = 0.0
	_letterbox_bot.anchor_right = 1.0
	_letterbox_bot.anchor_top = 1.0
	_letterbox_bot.anchor_bottom = 1.0
	_letterbox_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_letterbox_bot)

func _set_letterbox(target_ratio: float, duration: float = 0.75) -> void:
	if _letterbox_top == null or _letterbox_bot == null:
		return
	if _letterbox_tween and _letterbox_tween.is_running():
		_letterbox_tween.kill()
	_letterbox_tween = create_tween().set_ignore_time_scale(true)
	_letterbox_tween.tween_property(_letterbox_top, "anchor_bottom", target_ratio, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_letterbox_tween.parallel().tween_property(_letterbox_bot, "anchor_top", 1.0 - target_ratio, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _build_chapter_crest_and_settings_btn() -> void:
	# Minimal top-left stealth crest & active chapter whisper (hairline, zero clutter)
	_chapter_crest_box = HBoxContainer.new()
	_chapter_crest_box.name = "ChapterStealthCrest"
	_chapter_crest_box.anchor_left = 0.024
	_chapter_crest_box.anchor_top = 0.026
	_chapter_crest_box.add_theme_constant_override("separation", 9)
	_chapter_crest_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_chapter_crest_box)

	var d_wrap := Control.new()
	d_wrap.custom_minimum_size = Vector2(12, 12)
	d_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_crest_box.add_child(d_wrap)

	_stealth_diamond = ColorRect.new()
	_stealth_diamond.size = Vector2(7, 7)
	_stealth_diamond.position = Vector2(2.5, 2.5)
	_stealth_diamond.pivot_offset = Vector2(3.5, 3.5)
	_stealth_diamond.rotation_degrees = 45.0
	_stealth_diamond.color = Color(0.92, 0.84, 0.66, 0.72)
	_stealth_diamond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d_wrap.add_child(_stealth_diamond)

	var stage_info := StageProgressManager.get_stage_info(StageProgressManager.current_stage_id)
	_chapter_crest_lbl = Label.new()
	_chapter_crest_lbl.text = "STAGE %02d  ·  %s" % [int(stage_info["id"]), String(stage_info["name"]).to_upper()]
	_chapter_crest_lbl.add_theme_color_override("font_color", Color(0.88, 0.84, 0.76, 0.66))
	_chapter_crest_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_chapter_crest_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_chapter_crest_lbl.add_theme_font_size_override("font_size", 11)
	_chapter_crest_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_crest_box.add_child(_chapter_crest_lbl)

	# Minimal top-right clickable Settings / Pause trigger (replaces any stage switcher clutter!)
	_settings_corner_btn = Button.new()
	_settings_corner_btn.name = "CornerSettingsButton"
	_settings_corner_btn.text = "[ESC]  SETTINGS"
	_settings_corner_btn.anchor_left = 1.0
	_settings_corner_btn.anchor_right = 1.0
	_settings_corner_btn.anchor_top = 0.0
	_settings_corner_btn.anchor_bottom = 0.0
	_settings_corner_btn.offset_left = -168.0
	_settings_corner_btn.offset_right = -24.0
	_settings_corner_btn.offset_top = 20.0
	_settings_corner_btn.offset_bottom = 48.0
	_settings_corner_btn.focus_mode = Control.FOCUS_NONE
	_settings_corner_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_settings_corner_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.045, 0.075, 0.44)
	sb.border_color = Color(0.95, 0.72, 0.32, 0.24)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	_settings_corner_btn.add_theme_stylebox_override("normal", sb)

	var sb_hov := sb.duplicate() as StyleBoxFlat
	sb_hov.bg_color = Color(0.96, 0.72, 0.30, 0.16)
	sb_hov.border_color = Color(0.98, 0.76, 0.34, 0.92)
	_settings_corner_btn.add_theme_stylebox_override("hover", sb_hov)
	_settings_corner_btn.add_theme_stylebox_override("pressed", sb_hov)
	_settings_corner_btn.add_theme_color_override("font_color", Color(0.88, 0.84, 0.76, 0.78))
	_settings_corner_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.84, 1.0))
	_settings_corner_btn.add_theme_font_size_override("font_size", 11)
	_settings_corner_btn.pressed.connect(func() -> void:
		toggle_pause()
	)
	_hud_root.add_child(_settings_corner_btn)

func _build_state_whisper() -> void:
	_state_whisper_lbl = Label.new()
	_state_whisper_lbl.name = "StateWhisper"
	_state_whisper_lbl.anchor_left = 0.024
	_state_whisper_lbl.anchor_top = 0.056
	_state_whisper_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_state_whisper_lbl.modulate.a = 0.0
	_state_whisper_lbl.add_theme_color_override("font_color", Color(0.95, 0.78, 0.42, 0.92))
	_state_whisper_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.82))
	_state_whisper_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_state_whisper_lbl.add_theme_font_size_override("font_size", 12)
	_hud_root.add_child(_state_whisper_lbl)

func _show_state_whisper(text: String, tint: Color, hold: float = 2.1, max_alpha: float = 0.88) -> void:
	if _state_whisper_lbl == null:
		return
	if _state_whisper_tween and _state_whisper_tween.is_running():
		_state_whisper_tween.kill()
	_state_whisper_lbl.text = text
	_state_whisper_lbl.add_theme_color_override("font_color", tint)
	_state_whisper_tween = create_tween()
	_state_whisper_tween.tween_property(_state_whisper_lbl, "modulate:a", max_alpha, 0.32).set_trans(Tween.TRANS_SINE)
	_state_whisper_tween.tween_interval(hold)
	_state_whisper_tween.tween_property(_state_whisper_lbl, "modulate:a", 0.0, 0.85).set_trans(Tween.TRANS_SINE)

func _build_stage_intro_banner() -> void:
	_stage_banner_box = VBoxContainer.new()
	_stage_banner_box.name = "StageIntroBanner"
	_stage_banner_box.anchor_left = 0.16
	_stage_banner_box.anchor_right = 0.84
	_stage_banner_box.anchor_top = 0.145
	_stage_banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_banner_box.add_theme_constant_override("separation", 7)
	_stage_banner_box.modulate.a = 0.0

	_stage_eyebrow = Label.new()
	_stage_eyebrow.text = "ACT I  ·  OLD DELHI"
	_stage_eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_eyebrow.add_theme_color_override("font_color", Color(0.94, 0.72, 0.36, 0.88))
	_stage_eyebrow.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_stage_eyebrow.add_theme_constant_override("shadow_offset_y", 1)
	_stage_eyebrow.add_theme_font_size_override("font_size", 11)
	_stage_banner_box.add_child(_stage_eyebrow)

	_stage_banner = Label.new()
	_stage_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_banner.add_theme_color_override("font_color", Color(0.97, 0.93, 0.85, 0.98))
	_stage_banner.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	_stage_banner.add_theme_constant_override("shadow_offset_y", 2)
	_stage_banner.add_theme_font_size_override("font_size", 28)
	_stage_banner_box.add_child(_stage_banner)

	var rule_row := HBoxContainer.new()
	rule_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rule_row.add_theme_constant_override("separation", 10)
	rule_row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	rule_row.add_child(_make_brass_diamond(5.0))

	_stage_rule = ColorRect.new()
	_stage_rule.custom_minimum_size = Vector2(0, 1)
	_stage_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_stage_rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_stage_rule.color = Color(0.95, 0.72, 0.32, 0.78)
	rule_row.add_child(_stage_rule)

	rule_row.add_child(_make_brass_diamond(5.0))
	_stage_banner_box.add_child(rule_row)

	_hud_root.add_child(_stage_banner_box)

func _make_brass_diamond(size_px: float) -> Control:
	var wrap := Control.new()
	wrap.custom_minimum_size = Vector2(size_px + 4.0, size_px + 4.0)
	wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sq := ColorRect.new()
	sq.size = Vector2(size_px, size_px)
	sq.position = Vector2(2.0, 2.0)
	sq.pivot_offset = Vector2(size_px * 0.5, size_px * 0.5)
	sq.rotation_degrees = 45.0
	sq.color = Color(0.96, 0.74, 0.34, 0.85)
	sq.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(sq)
	return wrap

func _build_autosave_emblem() -> void:
	_autosave_box = HBoxContainer.new()
	_autosave_box.name = "AutosaveDiyaEmblem"
	_autosave_box.anchor_left = 1.0
	_autosave_box.anchor_right = 1.0
	_autosave_box.anchor_top = 1.0
	_autosave_box.anchor_bottom = 1.0
	_autosave_box.offset_left = -132.0
	_autosave_box.offset_right = -28.0
	_autosave_box.offset_top = -44.0
	_autosave_box.offset_bottom = -20.0
	_autosave_box.alignment = BoxContainer.ALIGNMENT_END
	_autosave_box.add_theme_constant_override("separation", 10)
	_autosave_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_autosave_box.modulate.a = 0.0

	_autosave_label = Label.new()
	_autosave_label.text = "SAVED"
	_autosave_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.56, 0.85))
	_autosave_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_autosave_label.add_theme_constant_override("shadow_offset_y", 1)
	_autosave_label.add_theme_font_size_override("font_size", 11)
	_autosave_box.add_child(_autosave_label)

	var diamond_wrap := Control.new()
	diamond_wrap.custom_minimum_size = Vector2(14, 14)
	diamond_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	diamond_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_autosave_box.add_child(diamond_wrap)

	_autosave_diamond = ColorRect.new()
	_autosave_diamond.size = Vector2(9, 9)
	_autosave_diamond.position = Vector2(2.5, 2.5)
	_autosave_diamond.pivot_offset = Vector2(4.5, 4.5)
	_autosave_diamond.rotation_degrees = 45.0
	_autosave_diamond.color = Color(1.0, 0.76, 0.30, 0.96)
	_autosave_diamond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diamond_wrap.add_child(_autosave_diamond)

	_hud_root.add_child(_autosave_box)

func _make_keycap(key_text: String) -> PanelContainer:
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.09, 0.82)
	sb.border_color = Color(0.96, 0.74, 0.34, 0.92)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 4
	badge.add_theme_stylebox_override("panel", sb)

	var lbl := Label.new()
	lbl.name = "KeyGlyph"
	lbl.text = key_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	lbl.add_theme_font_size_override("font_size", 12)
	badge.add_child(lbl)
	return badge

func _make_diegetic_caption(text: String) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_color_override("font_color", Color(0.97, 0.93, 0.85, 0.96))
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.94))
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lbl

func _build_world_interaction_hint() -> void:
	_world_hint_root = Control.new()
	_world_hint_root.name = "WorldInteractGlyph"
	_world_hint_root.visible = false
	_world_hint_root.modulate.a = 0.0
	_world_hint_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_world_hint_root)

	# Standard single interaction glyph ([E] + borderless warm ivory caption + thin brass hold gauge)
	_single_hint_col = VBoxContainer.new()
	_single_hint_col.alignment = BoxContainer.ALIGNMENT_CENTER
	_single_hint_col.add_theme_constant_override("separation", 5)
	_single_hint_col.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_single_hint_row = HBoxContainer.new()
	_single_hint_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_single_hint_row.add_theme_constant_override("separation", 9)
	_single_hint_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var single_badge := _make_keycap("E")
	_single_key_label = single_badge.get_node("KeyGlyph") as Label
	_single_hint_row.add_child(single_badge)
	_single_caption_label = _make_diegetic_caption("")
	_single_hint_row.add_child(_single_caption_label)
	_single_hint_col.add_child(_single_hint_row)

	_hold_progress_bg = ColorRect.new()
	_hold_progress_bg.custom_minimum_size = Vector2(126.0, 3.0)
	_hold_progress_bg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hold_progress_bg.color = Color(0.06, 0.08, 0.12, 0.72)
	_hold_progress_bg.visible = false
	_hold_progress_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hold_progress_fill = ColorRect.new()
	_hold_progress_fill.anchor_left = 0.0
	_hold_progress_fill.anchor_top = 0.0
	_hold_progress_fill.anchor_bottom = 1.0
	_hold_progress_fill.anchor_right = 0.0
	_hold_progress_fill.color = Color(1.0, 0.76, 0.30, 0.96)
	_hold_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hold_progress_bg.add_child(_hold_progress_fill)
	_single_hint_col.add_child(_hold_progress_bg)

	_world_hint_root.add_child(_single_hint_col)

	# Holding carryable dual glyph ([HOLD F] Charge Throw  ·  [E] Place)
	_holding_hint_row = HBoxContainer.new()
	_holding_hint_row.visible = false
	_holding_hint_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_holding_hint_row.add_theme_constant_override("separation", 8)
	_holding_hint_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var throw_badge := _make_keycap("HOLD F")
	_holding_throw_key_lbl = throw_badge.get_node("KeyGlyph") as Label
	_holding_hint_row.add_child(throw_badge)
	_holding_hint_row.add_child(_make_diegetic_caption("Charge Throw"))
	var sep := _make_diegetic_caption("·")
	sep.add_theme_color_override("font_color", Color(0.95, 0.72, 0.34, 0.72))
	_holding_hint_row.add_child(sep)
	var place_badge := _make_keycap("E")
	_holding_place_key_lbl = place_badge.get_node("KeyGlyph") as Label
	_holding_hint_row.add_child(place_badge)
	_holding_hint_row.add_child(_make_diegetic_caption("Place"))
	_world_hint_root.add_child(_holding_hint_row)

func _build_throw_charge_gauge() -> void:
	_throw_charge_root = PanelContainer.new()
	_throw_charge_root.name = "ThrowPowerGauge"
	_throw_charge_root.anchor_left = 0.5
	_throw_charge_root.anchor_right = 0.5
	_throw_charge_root.anchor_top = 0.81
	_throw_charge_root.anchor_bottom = 0.81
	_throw_charge_root.offset_left = -112.0
	_throw_charge_root.offset_right = 112.0
	_throw_charge_root.offset_top = -18.0
	_throw_charge_root.offset_bottom = 18.0
	_throw_charge_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_throw_charge_root.visible = false
	_throw_charge_root.modulate.a = 0.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.04, 0.06, 0.82)
	sb.border_color = Color(0.96, 0.74, 0.34, 0.55)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 5
	sb.content_margin_bottom = 6
	_throw_charge_root.add_theme_stylebox_override("panel", sb)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_throw_charge_root.add_child(col)

	_throw_charge_lbl = Label.new()
	_throw_charge_lbl.text = "THROW POWER  0%"
	_throw_charge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_throw_charge_lbl.add_theme_color_override("font_color", Color(0.98, 0.86, 0.56, 0.96))
	_throw_charge_lbl.add_theme_font_size_override("font_size", 10)
	_throw_charge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_throw_charge_lbl)

	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(196.0, 5.0)
	bar_bg.color = Color(0.08, 0.10, 0.14, 0.88)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bar_bg)

	_throw_charge_fill = ColorRect.new()
	_throw_charge_fill.anchor_left = 0.0
	_throw_charge_fill.anchor_top = 0.0
	_throw_charge_fill.anchor_bottom = 1.0
	_throw_charge_fill.anchor_right = 0.0
	_throw_charge_fill.color = Color(1.0, 0.76, 0.28, 0.98)
	_throw_charge_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_bg.add_child(_throw_charge_fill)

	_hud_root.add_child(_throw_charge_root)

func _build_depth_walk_hint() -> void:
	_depth_hint_panel = PanelContainer.new()
	_depth_hint_panel.name = "DepthWalkZoneHint"
	_depth_hint_panel.anchor_left = 0.5
	_depth_hint_panel.anchor_right = 0.5
	_depth_hint_panel.anchor_top = 0.905
	_depth_hint_panel.anchor_bottom = 0.905
	_depth_hint_panel.offset_left = -165.0
	_depth_hint_panel.offset_right = 165.0
	_depth_hint_panel.offset_top = -15.0
	_depth_hint_panel.offset_bottom = 15.0
	_depth_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_depth_hint_panel.visible = false
	_depth_hint_panel.modulate.a = 0.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.045, 0.072, 0.72)
	sb.border_color = Color(0.95, 0.72, 0.34, 0.38)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 10
	sb.content_margin_right = 12
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	_depth_hint_panel.add_theme_stylebox_override("panel", sb)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_depth_hint_panel.add_child(row)

	var ws_badge := _make_keycap("W / S")
	_depth_hint_key_lbl = ws_badge.get_node("KeyGlyph") as Label
	row.add_child(ws_badge)

	_depth_hint_caption_lbl = Label.new()
	_depth_hint_caption_lbl.text = "Use W / S to explore this area"
	_depth_hint_caption_lbl.add_theme_color_override("font_color", Color(0.94, 0.90, 0.82, 0.92))
	_depth_hint_caption_lbl.add_theme_font_size_override("font_size", 11)
	_depth_hint_caption_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_depth_hint_caption_lbl)

	_hud_root.add_child(_depth_hint_panel)

func _update_world_hint_projection(real_dt: float) -> void:
	if not _hint_active or not _world_hint_root:
		return
	var vp := get_viewport()
	if vp == null:
		return
	var cam := vp.get_camera_3d()
	var vp_size := vp.get_visible_rect().size
	var active_row: Control = _holding_hint_row if _holding_hint_row.visible else _single_hint_col
	var row_size := active_row.get_combined_minimum_size()

	if cam == null:
		_world_hint_root.visible = true
		_world_hint_root.position = Vector2(vp_size.x * 0.5 - row_size.x * 0.5, vp_size.y * 0.74)
		return

	var anchor_world := _hint_world_pos + Vector3(0.0, 0.34, 0.0)
	var projected: Vector2
	if cam.is_position_behind(anchor_world):
		# Fallback to crisp bottom-center anchor instead of hiding the prompt
		projected = Vector2(vp_size.x * 0.5, vp_size.y * 0.76)
	else:
		projected = cam.unproject_position(anchor_world)
		projected.x = clampf(projected.x, 110.0, maxf(110.0, vp_size.x - 110.0))
		projected.y = clampf(projected.y, 72.0, maxf(72.0, vp_size.y - 118.0))
	_world_hint_root.visible = true

	if not _hint_has_screen_pos:
		_hint_screen_pos = projected
		_hint_has_screen_pos = true
	else:
		_hint_screen_pos = _hint_screen_pos.lerp(projected, clampf(real_dt * 14.0, 0.0, 1.0))

	_hint_bob_time += real_dt
	var bob_y := sin(_hint_bob_time * 3.1) * 2.2
	_world_hint_root.position = Vector2(_hint_screen_pos.x - row_size.x * 0.5, _hint_screen_pos.y - row_size.y - 10.0 + bob_y)

func _build_story_subtitle() -> void:
	_whisper_root = Control.new()
	_whisper_root.name = "CinemaStorySubtitle"
	_whisper_root.anchor_left = 0.0
	_whisper_root.anchor_right = 1.0
	_whisper_root.anchor_top = 0.80
	_whisper_root.anchor_bottom = 1.0
	_whisper_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_whisper_root.modulate.a = 0.0

	# Soft bottom-edge gradient feather — zero boxy card!
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.01, 0.015, 0.025, 0.0), Color(0.01, 0.015, 0.025, 0.68)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)

	var feather := TextureRect.new()
	feather.texture = gtex
	feather.set_anchors_preset(Control.PRESET_FULL_RECT)
	feather.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	feather.stretch_mode = TextureRect.STRETCH_SCALE
	feather.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_whisper_root.add_child(feather)

	_whisper_label = Label.new()
	_whisper_label.anchor_left = 0.16
	_whisper_label.anchor_right = 0.84
	_whisper_label.anchor_top = 0.34
	_whisper_label.anchor_bottom = 0.84
	_whisper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_whisper_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_whisper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_whisper_label.add_theme_color_override("font_color", Color(0.97, 0.92, 0.82, 0.98))
	_whisper_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.94))
	_whisper_label.add_theme_constant_override("shadow_offset_y", 2)
	_whisper_label.add_theme_font_size_override("font_size", 15)
	_whisper_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_whisper_root.add_child(_whisper_label)

	_hud_root.add_child(_whisper_root)

func _build_controls_whisper() -> void:
	_controls_whisper_lbl = Label.new()
	_controls_whisper_lbl.name = "FirstStageControlsWhisper"
	_controls_whisper_lbl.anchor_left = 0.14
	_controls_whisper_lbl.anchor_right = 0.86
	_controls_whisper_lbl.anchor_top = 0.935
	_controls_whisper_lbl.anchor_bottom = 0.975
	_controls_whisper_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_controls_whisper_lbl.text = "[A/D] Move   ·   [C] Crouch   ·   [Shift] Sprint   ·   [E] Interact   ·   [F] Throw   ·   [Esc] Pause"
	_controls_whisper_lbl.add_theme_color_override("font_color", Color(0.86, 0.88, 0.92, 0.78))
	_controls_whisper_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.88))
	_controls_whisper_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_controls_whisper_lbl.add_theme_font_size_override("font_size", 11)
	_controls_whisper_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_controls_whisper_lbl.modulate.a = 0.0
	_hud_root.add_child(_controls_whisper_lbl)

func _show_first_stage_controls_whisper() -> void:
	if _controls_whisper_shown or _controls_whisper_lbl == null or PlatformBridge.is_mobile_platform():
		return
	_controls_whisper_shown = true
	if _controls_whisper_tween and _controls_whisper_tween.is_running():
		_controls_whisper_tween.kill()
	_controls_whisper_tween = create_tween()
	_controls_whisper_tween.tween_interval(3.8)
	_controls_whisper_tween.tween_property(_controls_whisper_lbl, "modulate:a", 0.62, 0.75).set_trans(Tween.TRANS_SINE)
	_controls_whisper_tween.tween_interval(5.2)
	_controls_whisper_tween.tween_property(_controls_whisper_lbl, "modulate:a", 0.0, 1.15).set_trans(Tween.TRANS_SINE)

func _build_death_overlay() -> void:
	_death_overlay = Control.new()
	_death_overlay.name = "DeathCinematicOverlay"
	_death_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_death_overlay.modulate.a = 0.0

	var center := VBoxContainer.new()
	center.anchor_left = 0.15
	center.anchor_right = 0.85
	center.anchor_top = 0.36
	center.anchor_bottom = 0.64
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 12)
	_death_overlay.add_child(center)

	var top_rule := ColorRect.new()
	top_rule.custom_minimum_size = Vector2(220, 1)
	top_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_rule.color = Color(0.88, 0.88, 0.90, 0.52)
	center.add_child(top_rule)

	_death_title = Label.new()
	_death_title.text = "CLAIMED BY THE GULLY"
	_death_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_title.add_theme_color_override("font_color", Color(0.95, 0.95, 0.96, 0.98))
	_death_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_death_title.add_theme_constant_override("shadow_offset_y", 3)
	_death_title.add_theme_font_size_override("font_size", 32)
	center.add_child(_death_title)

	var bot_rule := ColorRect.new()
	bot_rule.custom_minimum_size = Vector2(150, 1)
	bot_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bot_rule.color = Color(0.82, 0.82, 0.85, 0.38)
	center.add_child(bot_rule)

	_death_subtitle = Label.new()
	_death_subtitle.text = "Returning to last shelter..."
	_death_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_subtitle.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, 0.86))
	_death_subtitle.add_theme_font_size_override("font_size", 13)
	center.add_child(_death_subtitle)

	_death_footer_hint = Label.new()
	_death_footer_hint.text = "[R] Reload   ·   [ESC] Settings"
	_death_footer_hint.anchor_left = 0.2
	_death_footer_hint.anchor_right = 0.8
	_death_footer_hint.anchor_top = 0.89
	_death_footer_hint.anchor_bottom = 0.94
	_death_footer_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_footer_hint.add_theme_color_override("font_color", Color(0.72, 0.74, 0.78, 0.56))
	_death_footer_hint.add_theme_font_size_override("font_size", 11)
	_death_overlay.add_child(_death_footer_hint)

	add_child(_death_overlay)

func show_stage_title(title_text: String, eyebrow_text: String = "ACT I  ·  OLD DELHI") -> void:
	if _chapter_crest_lbl:
		_chapter_crest_lbl.text = "STAGE %02d  ·  %s" % [StageProgressManager.current_stage_id, title_text.to_upper()]
	if _stage_eyebrow:
		_stage_eyebrow.text = eyebrow_text.to_upper()
	if _stage_banner:
		_stage_banner.text = title_text.to_upper()
	if _stage_banner_box:
		if _stage_banner_tween and _stage_banner_tween.is_running():
			_stage_banner_tween.kill()
		_stage_banner_box.modulate.a = 0.0
		_stage_banner_box.offset_top = 12.0
		if _stage_rule:
			_stage_rule.custom_minimum_size = Vector2(0.0, 1.0)
		_set_letterbox(0.048, 0.65)
		_stage_banner_tween = create_tween()
		_stage_banner_tween.tween_property(_stage_banner_box, "modulate:a", 1.0, 0.65).set_trans(Tween.TRANS_SINE)
		_stage_banner_tween.parallel().tween_property(_stage_banner_box, "offset_top", 0.0, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if _stage_rule:
			_stage_banner_tween.parallel().tween_property(_stage_rule, "custom_minimum_size:x", 220.0, 0.90).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_stage_banner_tween.tween_interval(2.45)
		_stage_banner_tween.tween_property(_stage_banner_box, "modulate:a", 0.0, 1.05).set_trans(Tween.TRANS_SINE)
		_stage_banner_tween.parallel().tween_callback(func() -> void: _set_letterbox(0.0, 0.95))
	_show_first_stage_controls_whisper()

func _on_checkpoint_activated(_checkpoint_id: String, _world_pos: Vector3, _stage_id: int) -> void:
	if _autosave_box == null:
		return
	if _autosave_tween and _autosave_tween.is_running():
		_autosave_tween.kill()
	_autosave_diamond.rotation_degrees = 45.0
	_autosave_tween = create_tween()
	_autosave_tween.tween_property(_autosave_box, "modulate:a", 0.92, 0.35).set_trans(Tween.TRANS_SINE)
	_autosave_tween.parallel().tween_property(_autosave_diamond, "rotation_degrees", 225.0, 1.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_autosave_tween.tween_interval(0.95)
	_autosave_tween.tween_property(_autosave_box, "modulate:a", 0.0, 0.80).set_trans(Tween.TRANS_SINE)

func _on_story_whisper(text: String, duration: float) -> void:
	if _whisper_root == null or _whisper_label == null:
		return
	if _whisper_tween and _whisper_tween.is_running():
		_whisper_tween.kill()
	_whisper_label.text = text
	_whisper_tween = create_tween()
	_whisper_tween.tween_property(_whisper_root, "modulate:a", 1.0, 0.38).set_trans(Tween.TRANS_SINE)
	_whisper_tween.tween_interval(maxf(1.8, duration))
	_whisper_tween.tween_property(_whisper_root, "modulate:a", 0.0, 0.95).set_trans(Tween.TRANS_SINE)

func _on_exposure_changed(_exposure: float, in_crawlspace: bool) -> void:
	_in_crawlspace = in_crawlspace
	if in_crawlspace and not _was_in_crawlspace:
		_show_state_whisper("HIDDEN IN SHADOW", Color(0.62, 0.88, 0.78, 0.90), 1.65, 0.78)
	_was_in_crawlspace = in_crawlspace

func _on_tension_changed(tension: float, _tier: int) -> void:
	_current_tension = tension
	if _tension_rect and _tension_rect.material is ShaderMaterial:
		(_tension_rect.material as ShaderMaterial).set_shader_parameter("tension", tension)

func _on_noise_emitted(_pos: Vector3, _intensity: float, _radius: float, _tag: StringName) -> void:
	# Acoustic presence is conveyed diegetically via shockwave rings, audio, and predator reactions.
	pass

func _on_movement_mode_changed(is_4d: bool, zone_label: String) -> void:
	if is_4d == _was_4d_zone:
		return
	_was_4d_zone = is_4d
	_active_depth_label = zone_label
	var gsm := get_node_or_null("/root/GameSettingsManager")
	var in_g: String = gsm.get_action_glyph(&"move_in") if gsm else "W"
	var out_g: String = gsm.get_action_glyph(&"move_out") if gsm else "S"

	if is_4d:
		var z_tag := zone_label.to_upper() if not zone_label.is_empty() else "OPEN ALCOVE"
		_show_state_whisper("%s  ·  USE [%s/%s] TO EXPLORE" % [z_tag, in_g, out_g], Color(0.96, 0.76, 0.38, 0.92), 2.5, 0.88)
		if _depth_hint_panel:
			if _depth_hint_tween and _depth_hint_tween.is_running():
				_depth_hint_tween.kill()
			if _depth_hint_key_lbl:
				_depth_hint_key_lbl.text = "%s / %s" % [in_g, out_g]
			if _depth_hint_caption_lbl:
				var area_name := zone_label if not zone_label.is_empty() else "this area"
				_depth_hint_caption_lbl.text = "Use %s / %s to explore %s" % [in_g, out_g, area_name]
			_depth_hint_panel.visible = true
			_depth_hint_tween = create_tween()
			_depth_hint_tween.tween_property(_depth_hint_panel, "modulate:a", 0.94, 0.28).set_trans(Tween.TRANS_SINE)
	else:
		_show_state_whisper("NARROW GULLY", Color(0.74, 0.80, 0.88, 0.72), 1.35, 0.56)
		if _depth_hint_panel and _depth_hint_panel.visible:
			if _depth_hint_tween and _depth_hint_tween.is_running():
				_depth_hint_tween.kill()
			_depth_hint_tween = create_tween()
			_depth_hint_tween.tween_property(_depth_hint_panel, "modulate:a", 0.0, 0.25).set_trans(Tween.TRANS_SINE)
			_depth_hint_tween.tween_callback(func() -> void: _depth_hint_panel.visible = false)

func _on_throw_charge_changed(active: bool, power: float) -> void:
	if _throw_charge_root == null:
		return
	var p := clampf(power, 0.0, 1.0)
	if active:
		if _throw_charge_tween and _throw_charge_tween.is_running():
			_throw_charge_tween.kill()
		_throw_charge_root.visible = true
		if _throw_charge_lbl:
			_throw_charge_lbl.text = "THROW POWER   %d%%" % int(roundf(p * 100.0))
		if _throw_charge_fill:
			_throw_charge_fill.anchor_right = p
			_throw_charge_fill.color = Color(0.98, 0.78, 0.30, 0.98).lerp(Color(1.0, 0.34, 0.16, 0.98), p)
		if _throw_charge_root.modulate.a < 0.99:
			_throw_charge_tween = create_tween()
			_throw_charge_tween.tween_property(_throw_charge_root, "modulate:a", 1.0, 0.12).set_trans(Tween.TRANS_SINE)
	else:
		if _throw_charge_root.visible:
			if _throw_charge_tween and _throw_charge_tween.is_running():
				_throw_charge_tween.kill()
			_throw_charge_tween = create_tween()
			_throw_charge_tween.tween_property(_throw_charge_root, "modulate:a", 0.0, 0.14).set_trans(Tween.TRANS_SINE)
			_throw_charge_tween.tween_callback(func() -> void: _throw_charge_root.visible = false)

func _on_hide_state_changed(is_hidden: bool, spot_label: String) -> void:
	_in_hiding_spot = is_hidden
	if is_hidden:
		var gsm := get_node_or_null("/root/GameSettingsManager")
		var hide_g: String = gsm.get_action_glyph(&"hide_cover") if gsm else "H"
		var place := spot_label.to_upper() if not spot_label.is_empty() else "COVER"
		_show_state_whisper("HIDDEN IN %s  ·  HOLD [%s] TO UNHIDE" % [place, hide_g], Color(0.50, 0.92, 0.80, 0.92), 2.4, 0.90)

func _on_giant_presence_changed(intensity: float, _world_pos: Vector3) -> void:
	_giant_dread_target = clampf(intensity, 0.0, 1.0)

func _death_caption_for_cause(cause: StringName) -> String:
	match cause:
		&"dog_bite", &"dog_stalker":
			return "CAUGHT BY THE HOUND"
		&"rat_swarm":
			return "OVERWHELMED BY THE SWARM"
		&"gutter_fall", &"nala_flood":
			return "SWEPT BY THE MONSOON"
		&"rooftop_fall", &"kadhai_pit":
			return "LOST IN THE DARK"
		&"giant_searchlight":
			return "SPOTTED IN THE SEARCHLIGHT"
		&"giant_grab", &"giant_crush":
			return "SEIZED BY THE GIANT"
		&"alley_cat":
			return "AMBUSHED FROM ABOVE"
		&"rooftop_bandar":
			return "PELTED BY THE MACAQUE"
		&"steam_scald":
			return "SCALDED BY STEAM"
		&"manual_reload":
			return "RELOADING CHECKPOINT"
		_:
			return "CLAIMED BY THE GULLY"

func _on_player_died(cause: StringName, _pos: Vector3) -> void:
	if _death_shader_tween and _death_shader_tween.is_running():
		_death_shader_tween.kill()
	if _death_ui_tween and _death_ui_tween.is_running():
		_death_ui_tween.kill()

	_on_throw_charge_changed(false, 0.0)
	_death_title.text = _death_caption_for_cause(cause)
	_death_subtitle.text = "Returning to last shelter..."
	_set_letterbox(0.068, 0.85)

	# Fade gameplay HUD gently out and display stark monochrome death title
	_death_ui_tween = create_tween().set_ignore_time_scale(true)
	_death_ui_tween.tween_property(_hud_root, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_SINE)
	_death_ui_tween.parallel().tween_property(_death_overlay, "modulate:a", 1.0, 0.90).set_delay(0.32).set_trans(Tween.TRANS_SINE)

	# Slow, dramatic Black & White color drain -> brief cold hold -> smooth fade to black
	if _death_rect and _death_rect.material is ShaderMaterial:
		var mat := _death_rect.material as ShaderMaterial
		_death_shader_tween = create_tween().set_ignore_time_scale(true)
		_death_shader_tween.tween_method(func(v: float) -> void: mat.set_shader_parameter("desat_amount", v), 0.0, 1.0, 1.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_death_shader_tween.parallel().tween_method(func(v: float) -> void: mat.set_shader_parameter("vignette_amount", v), 0.0, 0.90, 1.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_death_shader_tween.parallel().tween_method(func(v: float) -> void: mat.set_shader_parameter("grain_amount", v), 0.0, 0.72, 1.20).set_trans(Tween.TRANS_SINE)
		_death_shader_tween.tween_interval(0.24)
		_death_shader_tween.tween_method(func(v: float) -> void: mat.set_shader_parameter("fade_to_black", v), 0.0, 1.0, 0.62).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

func _on_player_respawned(_pos: Vector3) -> void:
	if _death_shader_tween and _death_shader_tween.is_running():
		_death_shader_tween.kill()
	if _death_ui_tween and _death_ui_tween.is_running():
		_death_ui_tween.kill()

	_in_hiding_spot = false
	_giant_dread_target = 0.0
	_on_throw_charge_changed(false, 0.0)
	_set_letterbox(0.0, 0.90)
	_death_ui_tween = create_tween().set_ignore_time_scale(true)
	_death_ui_tween.tween_property(_death_overlay, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	_death_ui_tween.parallel().tween_property(_hud_root, "modulate:a", 1.0, 0.65).set_delay(0.20).set_trans(Tween.TRANS_SINE)

	# Smoothly open from black and bleed monsoon color back into the world!
	if _death_rect and _death_rect.material is ShaderMaterial:
		var mat := _death_rect.material as ShaderMaterial
		_death_shader_tween = create_tween().set_ignore_time_scale(true)
		_death_shader_tween.tween_interval(0.10)
		_death_shader_tween.tween_method(func(v: float) -> void: mat.set_shader_parameter("fade_to_black", v), 1.0, 0.0, 0.68).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_death_shader_tween.parallel().tween_method(func(v: float) -> void: mat.set_shader_parameter("desat_amount", v), 1.0, 0.0, 0.92).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_death_shader_tween.parallel().tween_method(func(v: float) -> void: mat.set_shader_parameter("vignette_amount", v), 0.90, 0.0, 0.85).set_trans(Tween.TRANS_SINE)
		_death_shader_tween.parallel().tween_method(func(v: float) -> void: mat.set_shader_parameter("grain_amount", v), 0.72, 0.0, 0.75).set_trans(Tween.TRANS_SINE)

func _extract_hold_progress(raw_label: String) -> Dictionary:
	var open_idx := raw_label.rfind("(")
	var pct_idx := raw_label.rfind("%)")
	if open_idx > 0 and pct_idx > open_idx:
		var num_str := raw_label.substr(open_idx + 1, pct_idx - open_idx - 1).strip_edges()
		if num_str.is_valid_int():
			var pct := clampf(float(num_str.to_int()) / 100.0, 0.0, 1.0)
			return {
				"caption": raw_label.substr(0, open_idx).strip_edges(),
				"progress": pct,
				"has_progress": true,
			}
	return { "caption": raw_label, "progress": 0.0, "has_progress": false }

func _on_interaction_hint(visible_hint: bool, label: String, world_pos: Vector3) -> void:
	_hint_active = visible_hint
	if visible_hint:
		# CRITICAL FIX: always kill any in-flight fade-out tween so its hide callback cannot erase an active prompt!
		if _hint_tween and _hint_tween.is_running():
			_hint_tween.kill()

		_hint_world_pos = world_pos
		var gsm := get_node_or_null("/root/GameSettingsManager")
		var interact_g: String = gsm.get_action_glyph(&"interact") if gsm else "E"
		var throw_g: String = gsm.get_action_glyph(&"throw_item") if gsm else "F"
		var hide_g: String = gsm.get_action_glyph(&"hide_cover") if gsm else "H"

		var is_holding := (label == "HOLDING_DECOY")
		_holding_hint_row.visible = is_holding
		_single_hint_col.visible = not is_holding
		if is_holding:
			if _holding_throw_key_lbl:
				_holding_throw_key_lbl.text = "HOLD " + throw_g
			if _holding_place_key_lbl:
				_holding_place_key_lbl.text = interact_g
		else:
			var key_glyph := interact_g
			var caption_text := label
			var has_prog := false
			var prog_val := 0.0
			var bar_color := Color(1.0, 0.76, 0.30, 0.96)

			if label.begins_with("HOLD_HIDE:"):
				var inner := label.substr(10)
				var parsed := _extract_hold_progress(inner)
				key_glyph = "HOLD " + hide_g
				caption_text = String(parsed["caption"])
				has_prog = bool(parsed["has_progress"])
				prog_val = float(parsed["progress"])
				bar_color = Color(0.45, 0.92, 0.80, 0.96)
			elif label.begins_with("THROW_CHARGE:"):
				var pct_int := label.substr(13).to_int()
				key_glyph = "RELEASE " + throw_g
				caption_text = "Throw (%d%%)" % pct_int
				has_prog = true
				prog_val = clampf(float(pct_int) / 100.0, 0.0, 1.0)
				bar_color = Color(0.98, 0.78, 0.30, 0.96).lerp(Color(1.0, 0.34, 0.16, 0.98), prog_val)
			elif label == "Need Heavy Block to Smash":
				key_glyph = "!"
				caption_text = "Bring Heavy Block to Smash"
			else:
				var parsed := _extract_hold_progress(label)
				caption_text = String(parsed["caption"])
				has_prog = bool(parsed["has_progress"])
				prog_val = float(parsed["progress"])
				if caption_text.begins_with("Hold to "):
					key_glyph = "HOLD " + interact_g
					caption_text = caption_text.substr(8)
				elif caption_text.begins_with("Turning ") or caption_text.begins_with("Push") or caption_text.begins_with("Drag") or caption_text.begins_with("Pull"):
					key_glyph = "HOLD " + interact_g

			_single_key_label.text = key_glyph
			_single_caption_label.text = caption_text
			if _hold_progress_bg and _hold_progress_fill:
				_hold_progress_bg.visible = has_prog
				_hold_progress_fill.anchor_right = prog_val if has_prog else 0.0
				_hold_progress_fill.color = bar_color

		var was_hidden := (not _world_hint_root.visible) or (_world_hint_root.modulate.a < 0.05)
		_world_hint_root.visible = true
		if was_hidden:
			_hint_has_screen_pos = false
			_update_world_hint_projection(0.0)
		if _world_hint_root.modulate.a < 0.99:
			_hint_tween = create_tween()
			_hint_tween.tween_property(_world_hint_root, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_SINE)
	else:
		if _hold_progress_bg:
			_hold_progress_bg.visible = false
		if _world_hint_root.visible:
			if _hint_tween and _hint_tween.is_running():
				_hint_tween.kill()
			_hint_tween = create_tween()
			_hint_tween.tween_property(_world_hint_root, "modulate:a", 0.0, 0.12).set_trans(Tween.TRANS_SINE)
			_hint_tween.tween_callback(func() -> void:
				if not _hint_active:
					_world_hint_root.visible = false
					_hint_has_screen_pos = false
			)

func _on_input_device_changed(_is_gamepad: bool) -> void:
	_refresh_dynamic_glyphs()

func _refresh_dynamic_glyphs() -> void:
	var gsm := get_node_or_null("/root/GameSettingsManager")
	var interact_g: String = gsm.get_action_glyph(&"interact") if gsm else "E"
	var throw_g: String = gsm.get_action_glyph(&"throw_item") if gsm else "F"
	var hide_g: String = gsm.get_action_glyph(&"hide_cover") if gsm else "H"
	var pause_g: String = gsm.get_pause_glyph() if gsm else "ESC"
	var left_g: String = gsm.get_action_glyph(&"move_left") if gsm else "A"
	var right_g: String = gsm.get_action_glyph(&"move_right") if gsm else "D"
	var in_g: String = gsm.get_action_glyph(&"move_in") if gsm else "W"
	var out_g: String = gsm.get_action_glyph(&"move_out") if gsm else "S"
	var crouch_g: String = gsm.get_action_glyph(&"crouch") if gsm else "C"
	var sprint_g: String = gsm.get_action_glyph(&"sprint") if gsm else "SHIFT"

	if _single_key_label:
		_single_key_label.text = interact_g
	if _holding_throw_key_lbl:
		_holding_throw_key_lbl.text = "HOLD " + throw_g
	if _holding_place_key_lbl:
		_holding_place_key_lbl.text = interact_g
	if _depth_hint_key_lbl:
		_depth_hint_key_lbl.text = "%s / %s" % [in_g, out_g]
	if _depth_hint_caption_lbl and _was_4d_zone:
		var area_name := _active_depth_label if not _active_depth_label.is_empty() else "this area"
		_depth_hint_caption_lbl.text = "Use %s / %s to explore %s" % [in_g, out_g, area_name]
	if _settings_corner_btn:
		_settings_corner_btn.text = "[%s]  SETTINGS" % pause_g
	if _controls_whisper_lbl:
		_controls_whisper_lbl.text = "[%s/%s] Move   ·   [%s] Crouch   ·   [%s] Run   ·   [%s] Interact   ·   [HOLD %s] Hide   ·   [HOLD %s] Throw   ·   [%s] Settings" % [
			left_g, right_g, crouch_g, sprint_g, interact_g, hide_g, throw_g, pause_g
		]
	if _death_footer_hint:
		_death_footer_hint.text = "[R] Reload   ·   [%s] Settings" % pause_g

func toggle_pause() -> void:
	if _pause_instance == null and ResourceLoader.exists("res://game/ui/pause_menu.tscn"):
		var p_scene := load("res://game/ui/pause_menu.tscn") as PackedScene
		if p_scene:
			_pause_instance = p_scene.instantiate() as Control
			add_child(_pause_instance)
	var next_paused := not get_tree().paused
	get_tree().paused = next_paused
	if _pause_instance:
		if next_paused and _pause_instance.has_method("open_pause_menu"):
			_pause_instance.open_pause_menu()
		else:
			_pause_instance.visible = next_paused
	GullyAudioManager.play_ui("sfx_ui_pause_open_close_oneshot")
	GullyEventBus.pause_toggled.emit(next_paused)
