class_name HudPostProcessController
extends CanvasLayer
## Zero-HUD atmospheric post-process controller (TensionLens, DeathDesaturate,
## diegetic interact prompt, story whisper subtitles, soft onboarding controls hint, and pause).

var _tension_rect: ColorRect
var _death_rect: ColorRect
var _interact_label: Label
var _hint_panel: PanelContainer
var _whisper_label: Label
var _stage_banner: Label
var _controls_hint: Label
var _pause_instance: Control
var _whisper_tween: Tween

func _ready() -> void:
	layer = 10
	_build_overlays()
	GullyEventBus.tension_changed.connect(_on_tension_changed)
	GullyEventBus.player_died.connect(_on_player_died)
	GullyEventBus.player_respawned.connect(_on_player_respawned)
	GullyEventBus.interaction_hint_changed.connect(_on_interaction_hint)
	GullyEventBus.story_whisper_requested.connect(_on_story_whisper)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()

func _build_overlays() -> void:
	# Tension vignette & chromatic aberration
	_tension_rect = ColorRect.new()
	_tension_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tension_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t_shader := load("res://game/assets/vfx/tension_lens.gdshader") as Shader
	if t_shader:
		var mat := ShaderMaterial.new()
		mat.shader = t_shader
		_tension_rect.material = mat
	add_child(_tension_rect)

	# Death desaturation curtain
	_death_rect = ColorRect.new()
	_death_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var d_shader := load("res://game/assets/vfx/death_desaturate.gdshader") as Shader
	if d_shader:
		var dmat := ShaderMaterial.new()
		dmat.shader = d_shader
		_death_rect.material = dmat
	add_child(_death_rect)

	# Minimalist diegetic interact prompt (hidden unless near interactive prop)
	_hint_panel = PanelContainer.new()
	_hint_panel.visible = false
	_hint_panel.anchor_left = 0.5
	_hint_panel.anchor_right = 0.5
	_hint_panel.anchor_top = 0.80
	_hint_panel.anchor_bottom = 0.80
	_hint_panel.offset_left = -120.0
	_hint_panel.offset_right = 120.0
	_hint_panel.offset_top = -20.0
	_hint_panel.offset_bottom = 20.0
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.11, 0.82)
	sb.border_color = Color(0.88, 0.64, 0.24, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	_hint_panel.add_theme_stylebox_override("panel", sb)

	_interact_label = Label.new()
	_interact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_interact_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80))
	_interact_label.add_theme_font_size_override("font_size", 16)
	_hint_panel.add_child(_interact_label)
	add_child(_hint_panel)

	# Atmospheric story whisper subtitle (triggered by interactive clues & beats)
	_whisper_label = Label.new()
	_whisper_label.anchor_left = 0.18
	_whisper_label.anchor_right = 0.82
	_whisper_label.anchor_top = 0.88
	_whisper_label.anchor_bottom = 0.95
	_whisper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_whisper_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_whisper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_whisper_label.add_theme_color_override("font_color", Color(0.94, 0.87, 0.72, 1.0))
	_whisper_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_whisper_label.add_theme_constant_override("shadow_offset_x", 1)
	_whisper_label.add_theme_constant_override("shadow_offset_y", 2)
	_whisper_label.add_theme_font_size_override("font_size", 19)
	_whisper_label.modulate.a = 0.0
	_whisper_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_whisper_label)

	# Whisper-quiet stage title toast (fades out after 3.2s)
	_stage_banner = Label.new()
	_stage_banner.anchor_left = 0.04
	_stage_banner.anchor_top = 0.04
	_stage_banner.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80, 0.94))
	_stage_banner.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	_stage_banner.add_theme_constant_override("shadow_offset_y", 2)
	_stage_banner.add_theme_font_size_override("font_size", 24)
	add_child(_stage_banner)

	# Subtle PC controls hint that fades cleanly after a few seconds
	_controls_hint = Label.new()
	_controls_hint.anchor_left = 0.04
	_controls_hint.anchor_top = 0.095
	_controls_hint.text = "A / D Move   ·   Shift Sprint   ·   C / Ctrl Crouch   ·   Space Jump   ·   E Interact / Grab"
	_controls_hint.add_theme_color_override("font_color", Color(0.68, 0.75, 0.86, 0.82))
	_controls_hint.add_theme_font_size_override("font_size", 13)
	add_child(_controls_hint)

	# Auto-mount mobile touch controls if on mobile
	if PlatformBridge.is_mobile_platform() and ResourceLoader.exists("res://game/ui/mobile_touch_overlay.tscn"):
		var touch_scene := load("res://game/ui/mobile_touch_overlay.tscn") as PackedScene
		if touch_scene:
			add_child(touch_scene.instantiate())

func show_stage_title(title_text: String) -> void:
	_stage_banner.text = title_text
	_stage_banner.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(3.0)
	tw.tween_property(_stage_banner, "modulate:a", 0.0, 1.3)

	if _controls_hint:
		_controls_hint.modulate.a = 0.85
		var ctw := create_tween()
		ctw.tween_interval(6.5)
		ctw.tween_property(_controls_hint, "modulate:a", 0.0, 1.5)

func _on_story_whisper(text: String, duration: float) -> void:
	if _whisper_tween and _whisper_tween.is_running():
		_whisper_tween.kill()
	_whisper_label.text = text
	_whisper_tween = create_tween()
	_whisper_tween.tween_property(_whisper_label, "modulate:a", 1.0, 0.35)
	_whisper_tween.tween_interval(maxf(1.5, duration))
	_whisper_tween.tween_property(_whisper_label, "modulate:a", 0.0, 0.9)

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

func _on_tension_changed(tension: float, _tier: int) -> void:
	if _tension_rect and _tension_rect.material is ShaderMaterial:
		(_tension_rect.material as ShaderMaterial).set_shader_parameter("tension", tension)

func _on_player_died(_cause: StringName, _pos: Vector3) -> void:
	if _death_rect and _death_rect.material is ShaderMaterial:
		var mat := _death_rect.material as ShaderMaterial
		var tw := create_tween()
		tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("desat_amount", v), 0.0, 1.0, 0.35)
		tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("fade_to_black", v), 0.0, 1.0, 0.35)

func _on_player_respawned(_pos: Vector3) -> void:
	if _death_rect and _death_rect.material is ShaderMaterial:
		var mat := _death_rect.material as ShaderMaterial
		mat.set_shader_parameter("desat_amount", 0.0)
		mat.set_shader_parameter("fade_to_black", 0.0)

func _on_interaction_hint(visible_hint: bool, label: String, _pos: Vector3) -> void:
	_hint_panel.visible = visible_hint
	if visible_hint:
		_interact_label.text = "[E]  " + label
