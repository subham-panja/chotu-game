class_name HudPostProcessController
extends CanvasLayer
## AAA Minimal Atmospheric HUD & Post-Process Controller:
## - TensionLens + Slow Noir Black-and-White Death Desaturation & Fade-to-Black
## - Top-left stage crest, stealth exposure posture badge, and live acoustic noise meter
## - Golden Checkpoint Saved toast
## - Stylized [E] keycap interaction card & story whisper subtitle
## - Cinematic death cause banner + smooth color recovery on checkpoint reload
## - Quick [R] reload checkpoint & [Esc] pause

var _tension_rect: ColorRect
var _death_rect: ColorRect
var _hud_root: Control

# Top-left status cluster
var _stage_title_small: Label
var _checkpoint_tag: Label
var _stealth_dot: ColorRect
var _stealth_label: Label
var _noise_bars: Array[ColorRect] = []
var _noise_level: float = 0.0
var _current_tension: float = 0.0
var _current_exposure: float = 0.75
var _in_crawlspace: bool = false

# Center-top stage intro banner
var _stage_banner_box: VBoxContainer
var _stage_banner: Label
var _stage_sub_banner: Label

# Top-right checkpoint saved toast
var _cp_toast_panel: PanelContainer
var _cp_toast_label: Label
var _cp_toast_tween: Tween

# Bottom-center stylized [E] interact card
var _hint_panel: PanelContainer
var _interact_label: Label
var _hint_tween: Tween

# Bottom-center story whisper
var _whisper_panel: PanelContainer
var _whisper_label: Label
var _whisper_tween: Tween

# Bottom-right unobtrusive controls bar
var _controls_bar: PanelContainer
var _controls_label: Label
var _mode_badge_label: Label
var _is_4d_zone: bool = false

# Fullscreen dramatic Black & White death typography overlay
var _death_overlay: Control
var _death_title: Label
var _death_subtitle: Label
var _death_shader_tween: Tween
var _death_ui_tween: Tween

var _pause_instance: Control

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

func _process(delta: float) -> void:
	var real_dt := delta / maxf(Engine.time_scale, 0.08)
	_noise_level = maxf(0.0, _noise_level - real_dt * 1.15)
	_update_noise_bars()
	if _tension_rect and _tension_rect.material is ShaderMaterial:
		var flash := clampf(GullyChaosDirector.lightning_timer * 2.5, 0.0, 1.0)
		(_tension_rect.material as ShaderMaterial).set_shader_parameter("lightning_flash", flash)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
	elif event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_R and not get_tree().paused:
			CheckpointManager.manual_reload_checkpoint()

func _build_overlays() -> void:
	# 1. Tension lens vignette & chromatic aberration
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

	# 3. Gameplay HUD Root (fades smoothly out during death B&W sequence)
	_hud_root = Control.new()
	_hud_root.name = "GameplayHudRoot"
	_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_root)

	_build_top_left_cluster()
	_build_stage_intro_banner()
	_build_checkpoint_toast()
	_build_interact_card()
	_build_whisper_banner()
	_build_controls_strip()
	_build_death_overlay()

	# Auto-mount mobile touch controls if on mobile
	if PlatformBridge.is_mobile_platform() and ResourceLoader.exists("res://game/ui/mobile_touch_overlay.tscn"):
		var touch_scene := load("res://game/ui/mobile_touch_overlay.tscn") as PackedScene
		if touch_scene:
			add_child(touch_scene.instantiate())

func _make_glass_style(border_col: Color, left_accent: int = 3, radius: int = 5) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.10, 0.76)
	sb.border_color = border_col
	sb.border_width_left = left_accent
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	return sb

func _build_top_left_cluster() -> void:
	var card := PanelContainer.new()
	card.name = "StealthStatusCard"
	card.anchor_left = 0.022
	card.anchor_top = 0.032
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", _make_glass_style(Color(0.92, 0.67, 0.28, 0.65), 3, 5))

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	card.add_child(vbox)

	# Row 1: Stage crest + active checkpoint ID
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 10)
	vbox.add_child(header_row)

	_stage_title_small = Label.new()
	_stage_title_small.text = "STAGE 01"
	_stage_title_small.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80, 0.94))
	_stage_title_small.add_theme_font_size_override("font_size", 13)
	header_row.add_child(_stage_title_small)

	_checkpoint_tag = Label.new()
	_checkpoint_tag.text = CheckpointManager.active_checkpoint_id
	_checkpoint_tag.add_theme_color_override("font_color", Color(0.92, 0.68, 0.30, 0.85))
	_checkpoint_tag.add_theme_font_size_override("font_size", 12)
	header_row.add_child(_checkpoint_tag)

	# Row 2: Live Stealth Posture + 6-bar Acoustic Noise Meter
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 8)
	status_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_child(status_row)

	_stealth_dot = ColorRect.new()
	_stealth_dot.custom_minimum_size = Vector2(9, 9)
	_stealth_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_stealth_dot.color = Color(0.92, 0.69, 0.30)
	status_row.add_child(_stealth_dot)

	_stealth_label = Label.new()
	_stealth_label.text = "EXPOSED"
	_stealth_label.custom_minimum_size = Vector2(78, 0)
	_stealth_label.add_theme_color_override("font_color", Color(0.86, 0.89, 0.94, 0.92))
	_stealth_label.add_theme_font_size_override("font_size", 12)
	status_row.add_child(_stealth_label)

	var sound_tag := Label.new()
	sound_tag.text = "SOUND"
	sound_tag.add_theme_color_override("font_color", Color(0.56, 0.64, 0.76, 0.80))
	sound_tag.add_theme_font_size_override("font_size", 10)
	status_row.add_child(sound_tag)

	var bars_row := HBoxContainer.new()
	bars_row.add_theme_constant_override("separation", 3)
	bars_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status_row.add_child(bars_row)

	_noise_bars.clear()
	for i in range(6):
		var bar := ColorRect.new()
		bar.custom_minimum_size = Vector2(5, 8 + i * 2)
		bar.size_flags_vertical = Control.SIZE_SHRINK_END
		bar.color = Color(0.24, 0.30, 0.40, 0.45)
		bars_row.add_child(bar)
		_noise_bars.append(bar)

	# Row 3: Contextual movement mode tag (2-Way Alley vs 4-Way Courtyard)
	_mode_badge_label = Label.new()
	_mode_badge_label.text = "2-WAY ALLEY · A / D"
	_mode_badge_label.add_theme_color_override("font_color", Color(0.62, 0.72, 0.84, 0.78))
	_mode_badge_label.add_theme_font_size_override("font_size", 10)
	vbox.add_child(_mode_badge_label)

	_hud_root.add_child(card)

func _build_stage_intro_banner() -> void:
	_stage_banner_box = VBoxContainer.new()
	_stage_banner_box.name = "StageIntroBanner"
	_stage_banner_box.anchor_left = 0.22
	_stage_banner_box.anchor_right = 0.78
	_stage_banner_box.anchor_top = 0.14
	_stage_banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_banner_box.add_theme_constant_override("separation", 4)
	_stage_banner_box.modulate.a = 0.0

	_stage_banner = Label.new()
	_stage_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_banner.add_theme_color_override("font_color", Color(0.97, 0.92, 0.82, 0.98))
	_stage_banner.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_stage_banner.add_theme_constant_override("shadow_offset_y", 2)
	_stage_banner.add_theme_font_size_override("font_size", 32)
	_stage_banner_box.add_child(_stage_banner)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(210, 2)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	divider.color = Color(0.94, 0.68, 0.28, 0.82)
	_stage_banner_box.add_child(divider)

	_stage_sub_banner = Label.new()
	_stage_sub_banner.text = "OLD DELHI MONSOON · ACT I"
	_stage_sub_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_sub_banner.add_theme_color_override("font_color", Color(0.94, 0.72, 0.36, 0.88))
	_stage_sub_banner.add_theme_font_size_override("font_size", 13)
	_stage_banner_box.add_child(_stage_sub_banner)

	_hud_root.add_child(_stage_banner_box)

func _build_checkpoint_toast() -> void:
	_cp_toast_panel = PanelContainer.new()
	_cp_toast_panel.name = "CheckpointToast"
	_cp_toast_panel.anchor_left = 1.0
	_cp_toast_panel.anchor_right = 1.0
	_cp_toast_panel.anchor_top = 0.032
	_cp_toast_panel.offset_left = -258.0
	_cp_toast_panel.offset_right = -24.0
	_cp_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cp_toast_panel.modulate.a = 0.0
	_cp_toast_panel.add_theme_stylebox_override("panel", _make_glass_style(Color(0.96, 0.72, 0.28, 0.85), 3, 5))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_cp_toast_panel.add_child(row)

	var ember := ColorRect.new()
	ember.custom_minimum_size = Vector2(10, 10)
	ember.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ember.color = Color(1.0, 0.74, 0.28)
	row.add_child(ember)

	_cp_toast_label = Label.new()
	_cp_toast_label.text = "CHECKPOINT SAVED"
	_cp_toast_label.add_theme_color_override("font_color", Color(0.97, 0.91, 0.78))
	_cp_toast_label.add_theme_font_size_override("font_size", 13)
	row.add_child(_cp_toast_label)

	_hud_root.add_child(_cp_toast_panel)

func _build_interact_card() -> void:
	_hint_panel = PanelContainer.new()
	_hint_panel.name = "InteractPromptCard"
	_hint_panel.visible = false
	_hint_panel.modulate.a = 0.0
	_hint_panel.anchor_left = 0.5
	_hint_panel.anchor_right = 0.5
	_hint_panel.anchor_top = 0.77
	_hint_panel.anchor_bottom = 0.77
	_hint_panel.offset_left = -148.0
	_hint_panel.offset_right = 148.0
	_hint_panel.offset_top = -24.0
	_hint_panel.offset_bottom = 24.0
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_theme_stylebox_override("panel", _make_glass_style(Color(0.95, 0.70, 0.28, 0.90), 1, 6))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	_hint_panel.add_child(row)

	var key_badge := PanelContainer.new()
	var ksb := StyleBoxFlat.new()
	ksb.bg_color = Color(0.94, 0.69, 0.28, 0.22)
	ksb.border_color = Color(0.96, 0.74, 0.34, 0.95)
	ksb.set_border_width_all(1)
	ksb.set_corner_radius_all(4)
	ksb.content_margin_left = 9
	ksb.content_margin_right = 9
	ksb.content_margin_top = 2
	ksb.content_margin_bottom = 2
	key_badge.add_theme_stylebox_override("panel", ksb)
	var key_lbl := Label.new()
	key_lbl.text = "E"
	key_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
	key_lbl.add_theme_font_size_override("font_size", 15)
	key_badge.add_child(key_lbl)
	row.add_child(key_badge)

	_interact_label = Label.new()
	_interact_label.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84))
	_interact_label.add_theme_font_size_override("font_size", 16)
	row.add_child(_interact_label)

	_hud_root.add_child(_hint_panel)

func _build_whisper_banner() -> void:
	_whisper_panel = PanelContainer.new()
	_whisper_panel.name = "StoryWhisperPanel"
	_whisper_panel.anchor_left = 0.16
	_whisper_panel.anchor_right = 0.84
	_whisper_panel.anchor_top = 0.855
	_whisper_panel.anchor_bottom = 0.935
	_whisper_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_whisper_panel.modulate.a = 0.0
	var wsb := StyleBoxFlat.new()
	wsb.bg_color = Color(0.03, 0.05, 0.08, 0.62)
	wsb.border_color = Color(0.90, 0.68, 0.32, 0.28)
	wsb.border_width_top = 1
	wsb.border_width_bottom = 1
	wsb.set_corner_radius_all(4)
	wsb.content_margin_left = 20
	wsb.content_margin_right = 20
	wsb.content_margin_top = 8
	wsb.content_margin_bottom = 8
	_whisper_panel.add_theme_stylebox_override("panel", wsb)

	_whisper_label = Label.new()
	_whisper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_whisper_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_whisper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_whisper_label.add_theme_color_override("font_color", Color(0.96, 0.90, 0.78, 1.0))
	_whisper_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_whisper_label.add_theme_constant_override("shadow_offset_y", 2)
	_whisper_label.add_theme_font_size_override("font_size", 18)
	_whisper_panel.add_child(_whisper_label)
	_hud_root.add_child(_whisper_panel)

func _build_controls_strip() -> void:
	_controls_bar = PanelContainer.new()
	_controls_bar.name = "ControlsStrip"
	_controls_bar.anchor_left = 1.0
	_controls_bar.anchor_right = 1.0
	_controls_bar.anchor_top = 1.0
	_controls_bar.anchor_bottom = 1.0
	_controls_bar.offset_left = -560.0
	_controls_bar.offset_right = -20.0
	_controls_bar.offset_top = -40.0
	_controls_bar.offset_bottom = -14.0
	_controls_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.03, 0.05, 0.09, 0.56)
	csb.set_corner_radius_all(4)
	csb.content_margin_left = 12
	csb.content_margin_right = 12
	csb.content_margin_top = 4
	csb.content_margin_bottom = 4
	_controls_bar.add_theme_stylebox_override("panel", csb)

	_controls_label = Label.new()
	_controls_label.text = "A/D Move (2-Way)  ·  C Crouch  ·  Shift Sprint  ·  Space Jump  ·  E Grab / Pick Up  ·  R Reload  ·  Esc Pause"
	_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_controls_label.add_theme_color_override("font_color", Color(0.70, 0.77, 0.88, 0.78))
	_controls_label.add_theme_font_size_override("font_size", 11)
	_controls_bar.add_child(_controls_label)
	_hud_root.add_child(_controls_bar)

func _build_death_overlay() -> void:
	_death_overlay = Control.new()
	_death_overlay.name = "DeathCinematicOverlay"
	_death_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_death_overlay.modulate.a = 0.0

	var center := VBoxContainer.new()
	center.anchor_left = 0.15
	center.anchor_right = 0.85
	center.anchor_top = 0.38
	center.anchor_bottom = 0.62
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 12)
	_death_overlay.add_child(center)

	var top_rule := ColorRect.new()
	top_rule.custom_minimum_size = Vector2(260, 1)
	top_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_rule.color = Color(0.88, 0.88, 0.90, 0.65)
	center.add_child(top_rule)

	_death_title = Label.new()
	_death_title.text = "CLAIMED BY THE GULLY"
	_death_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_title.add_theme_color_override("font_color", Color(0.95, 0.95, 0.96, 0.98))
	_death_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_death_title.add_theme_constant_override("shadow_offset_y", 3)
	_death_title.add_theme_font_size_override("font_size", 42)
	center.add_child(_death_title)

	var bot_rule := ColorRect.new()
	bot_rule.custom_minimum_size = Vector2(180, 1)
	bot_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bot_rule.color = Color(0.82, 0.82, 0.85, 0.48)
	center.add_child(bot_rule)

	_death_subtitle = Label.new()
	_death_subtitle.text = "Returning to last checkpoint..."
	_death_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_subtitle.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, 0.90))
	_death_subtitle.add_theme_font_size_override("font_size", 15)
	center.add_child(_death_subtitle)

	add_child(_death_overlay)

func show_stage_title(title_text: String) -> void:
	if _stage_title_small:
		_stage_title_small.text = title_text.to_upper()
	if _checkpoint_tag:
		_checkpoint_tag.text = CheckpointManager.active_checkpoint_id
	if _stage_banner:
		_stage_banner.text = title_text.to_upper()
	if _stage_banner_box:
		_stage_banner_box.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_stage_banner_box, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)
		tw.tween_interval(2.6)
		tw.tween_property(_stage_banner_box, "modulate:a", 0.0, 1.15).set_trans(Tween.TRANS_SINE)

func _on_checkpoint_activated(checkpoint_id: String, _world_pos: Vector3, _stage_id: int) -> void:
	if _checkpoint_tag:
		_checkpoint_tag.text = checkpoint_id
	if _cp_toast_label:
		_cp_toast_label.text = "CHECKPOINT REACHED · " + checkpoint_id
	if _cp_toast_tween and _cp_toast_tween.is_running():
		_cp_toast_tween.kill()
	_cp_toast_tween = create_tween()
	_cp_toast_tween.tween_property(_cp_toast_panel, "modulate:a", 1.0, 0.30).set_trans(Tween.TRANS_SINE)
	_cp_toast_tween.tween_interval(2.4)
	_cp_toast_tween.tween_property(_cp_toast_panel, "modulate:a", 0.0, 0.75).set_trans(Tween.TRANS_SINE)

func _on_story_whisper(text: String, duration: float) -> void:
	if _whisper_tween and _whisper_tween.is_running():
		_whisper_tween.kill()
	_whisper_label.text = text
	_whisper_tween = create_tween()
	_whisper_tween.tween_property(_whisper_panel, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	_whisper_tween.tween_interval(maxf(1.6, duration))
	_whisper_tween.tween_property(_whisper_panel, "modulate:a", 0.0, 0.90).set_trans(Tween.TRANS_SINE)

func _on_exposure_changed(exposure: float, in_crawlspace: bool) -> void:
	_current_exposure = exposure
	_in_crawlspace = in_crawlspace
	_refresh_stealth_badge()

func _on_tension_changed(tension: float, _tier: int) -> void:
	_current_tension = tension
	if _tension_rect and _tension_rect.material is ShaderMaterial:
		(_tension_rect.material as ShaderMaterial).set_shader_parameter("tension", tension)
	_refresh_stealth_badge()

func _refresh_stealth_badge() -> void:
	if _stealth_dot == null or _stealth_label == null:
		return
	if _current_tension >= 0.58 and not _in_crawlspace:
		_stealth_label.text = "HUNTED"
		_stealth_dot.color = Color(0.98, 0.28, 0.22)
		_stealth_label.add_theme_color_override("font_color", Color(1.0, 0.62, 0.56))
	elif _in_crawlspace:
		_stealth_label.text = "HIDDEN"
		_stealth_dot.color = Color(0.28, 0.84, 0.64)
		_stealth_label.add_theme_color_override("font_color", Color(0.68, 0.95, 0.84))
	elif _current_exposure <= 0.40:
		_stealth_label.text = "CROUCHED"
		_stealth_dot.color = Color(0.46, 0.74, 0.98)
		_stealth_label.add_theme_color_override("font_color", Color(0.76, 0.88, 0.98))
	else:
		_stealth_label.text = "EXPOSED"
		_stealth_dot.color = Color(0.95, 0.69, 0.28)
		_stealth_label.add_theme_color_override("font_color", Color(0.94, 0.88, 0.76))

func _on_noise_emitted(_pos: Vector3, intensity: float, _radius: float, _tag: StringName) -> void:
	_noise_level = maxf(_noise_level, clampf(intensity, 0.0, 1.0))

func _update_noise_bars() -> void:
	var count := _noise_bars.size()
	for i in range(count):
		var threshold := float(i + 1) / float(count)
		var bar := _noise_bars[i]
		if _noise_level >= threshold - 0.12:
			if i >= 4:
				bar.color = Color(0.98, 0.34, 0.24, 0.95)
			elif i >= 2:
				bar.color = Color(0.96, 0.72, 0.28, 0.92)
			else:
				bar.color = Color(0.48, 0.78, 0.96, 0.90)
		else:
			bar.color = Color(0.24, 0.30, 0.40, 0.35)

func _on_movement_mode_changed(is_4d: bool, zone_label: String) -> void:
	_is_4d_zone = is_4d
	if _mode_badge_label:
		if is_4d:
			var z_tag := zone_label.to_upper() if not zone_label.is_empty() else "COURTYARD"
			_mode_badge_label.text = "4-WAY %s · W / A / S / D" % z_tag
			_mode_badge_label.add_theme_color_override("font_color", Color(0.96, 0.76, 0.34, 0.95))
		else:
			_mode_badge_label.text = "2-WAY ALLEY · A / D"
			_mode_badge_label.add_theme_color_override("font_color", Color(0.62, 0.72, 0.84, 0.78))
	if _controls_label:
		if is_4d:
			_controls_label.text = "W/A/S/D Move (4-Way 3D)  ·  C Crouch  ·  Shift Sprint  ·  Space Jump  ·  E Grab / Pick Up  ·  Esc Pause"
		else:
			_controls_label.text = "A/D Move (2-Way)  ·  C Crouch  ·  Shift Sprint  ·  Space Jump  ·  E Grab / Pick Up  ·  R Reload  ·  Esc Pause"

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

	_death_title.text = _death_caption_for_cause(cause)
	_death_subtitle.text = "Returning to %s..." % CheckpointManager.active_checkpoint_id

	# Fade gameplay HUD gently out and display stark monochrome death title
	_death_ui_tween = create_tween().set_ignore_time_scale(true)
	_death_ui_tween.tween_property(_hud_root, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	_death_ui_tween.parallel().tween_property(_death_overlay, "modulate:a", 1.0, 0.90).set_delay(0.35).set_trans(Tween.TRANS_SINE)

	# Slow, dramatic Black & White color drain (1.42s) -> brief cold hold (0.24s) -> smooth fade to black (0.62s)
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

func _on_interaction_hint(visible_hint: bool, label: String, _pos: Vector3) -> void:
	if visible_hint:
		_interact_label.text = label
		if not _hint_panel.visible:
			_hint_panel.visible = true
			if _hint_tween and _hint_tween.is_running():
				_hint_tween.kill()
			_hint_tween = create_tween()
			_hint_tween.tween_property(_hint_panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE)
	else:
		if _hint_panel.visible:
			if _hint_tween and _hint_tween.is_running():
				_hint_tween.kill()
			_hint_tween = create_tween()
			_hint_tween.tween_property(_hint_panel, "modulate:a", 0.0, 0.14).set_trans(Tween.TRANS_SINE)
			_hint_tween.tween_callback(func() -> void: _hint_panel.visible = false)

func toggle_pause() -> void:
	if _pause_instance == null and ResourceLoader.exists("res://game/ui/pause_menu.tscn"):
		var p_scene := load("res://game/ui/pause_menu.tscn") as PackedScene
		if p_scene:
			_pause_instance = p_scene.instantiate() as Control
			add_child(_pause_instance)
	var next_paused := not get_tree().paused
	get_tree().paused = next_paused
	if _pause_instance:
		_pause_instance.visible = next_paused
	GullyAudioManager.play_ui("sfx_ui_pause_open_close_oneshot")
	GullyEventBus.pause_toggled.emit(next_paused)
