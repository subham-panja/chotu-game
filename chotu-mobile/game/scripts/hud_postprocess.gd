class_name HudPostProcessController
extends CanvasLayer
## Zero-HUD atmospheric post-process controller (TensionLens, DeathDesaturate, world-anchored interact pill, pause).

var _tension_rect: ColorRect
var _death_rect: ColorRect
var _interact_label: Label
var _hint_panel: PanelContainer
var _stage_banner: Label
var _pause_instance: Control

func _ready() -> void:
	layer = 10
	_build_overlays()
	GullyEventBus.tension_changed.connect(_on_tension_changed)
	GullyEventBus.player_died.connect(_on_player_died)
	GullyEventBus.player_respawned.connect(_on_player_respawned)
	GullyEventBus.interaction_hint_changed.connect(_on_interaction_hint)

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

	# Minimalist diegetic interact prompt (hidden unless near prop)
	_hint_panel = PanelContainer.new()
	_hint_panel.visible = false
	_hint_panel.anchor_left = 0.5
	_hint_panel.anchor_right = 0.5
	_hint_panel.anchor_top = 0.84
	_hint_panel.anchor_bottom = 0.84
	_hint_panel.offset_left = -90.0
	_hint_panel.offset_right = 90.0
	_hint_panel.offset_top = -18.0
	_hint_panel.offset_bottom = 18.0
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_label = Label.new()
	_interact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_interact_label.add_theme_color_override("font_color", Color(0.93, 0.89, 0.82))
	_hint_panel.add_child(_interact_label)
	add_child(_hint_panel)

	# Whisper-quiet stage title toast (fades out after 3.2s)
	_stage_banner = Label.new()
	_stage_banner.anchor_left = 0.04
	_stage_banner.anchor_top = 0.04
	_stage_banner.add_theme_color_override("font_color", Color(0.93, 0.89, 0.82, 0.9))
	_stage_banner.add_theme_font_size_override("font_size", 22)
	add_child(_stage_banner)

	# Auto-mount mobile touch controls if on mobile or touch toggle enabled
	if PlatformBridge.is_mobile_platform() and ResourceLoader.exists("res://game/ui/mobile_touch_overlay.tscn"):
		var touch_scene := load("res://game/ui/mobile_touch_overlay.tscn") as PackedScene
		if touch_scene:
			add_child(touch_scene.instantiate())

func show_stage_title(title_text: String) -> void:
	_stage_banner.text = title_text
	_stage_banner.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.6)
	tw.tween_property(_stage_banner, "modulate:a", 0.0, 1.2)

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
		_interact_label.text = "[E] " + label
