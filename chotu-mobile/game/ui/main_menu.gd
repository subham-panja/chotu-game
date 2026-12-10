extends Control
## Live 3D Old Delhi Monsoon Main Menu Diorama — Little Nightmares scale & AAA atmospheric editorial UI.

const CHOTU_GLB := "res://assets/characters/chotu_front.glb"
const COBBLE_GLB := "res://assets/stage01/s01_wet_cobble_gutter_slab_34.glb"
const WALL_GLB := "res://assets/stage01/s01_lakhori_brick_wall_34.glb"
const RICKSHAW_GLB := "res://assets/stage02/s02_delhi_auto_rickshaw_34.glb"
const SACKS_GLB := "res://assets/stage01/s01_jute_sacks_34.glb"
const CROW_GLB := "res://assets/enemies/crow_sentry_front.glb"

var _diorama_cam: Camera3D
var _cam_time: float = 0.0
var _cam_base_pos: Vector3 = Vector3(-0.32, 1.24, 4.35)
var _cam_look_target: Vector3 = Vector3(0.76, 0.88, -0.35)
var _settings_overlay: Control = null

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_3d_diorama()
	_build_menu_overlay()

func _build_3d_diorama() -> void:
	var svc := SubViewportContainer.new()
	svc.name = "DioramaContainer"
	svc.set_anchors_preset(Control.PRESET_FULL_RECT)
	svc.stretch = true
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(svc)

	var sv := SubViewport.new()
	sv.name = "DioramaViewport"
	sv.handle_input_locally = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svc.add_child(sv)

	var root := Node3D.new()
	root.name = "MenuDioramaRoot"
	sv.add_child(root)

	GrayboxStageFactory.setup_monsoon_environment(root)
	GrayboxStageFactory.add_tiled_cobble_floor(root, "MenuCobbles", -6.0, 9.0, 0.0, 4.2, COBBLE_GLB)
	GrayboxStageFactory.add_tiled_lakhori_walls(root, -7.0, 10.0, 0.0, -2.75, WALL_GLB, Color(0.84, 0.74, 0.68))
	GrayboxStageFactory.add_alley_atmosphere_dressing(root, -6.0, 9.0, 0.0)

	# Warm Old Delhi wrought-iron wall lantern + distant golden Haveli beacon
	GrayboxStageFactory.add_warm_lantern(root, "MenuLantern", Vector3(1.15, 3.05, -2.18), Color(1.0, 0.68, 0.28), 3.1, 10.5)
	GrayboxStageFactory.add_haveli_beacon_landmark(root, Vector3(4.4, 4.1, -6.6), 4.0, -12.0)

	# Monumental Little Nightmares-scaled Auto-Rickshaw (2.65m) & wall-flush Jute Sacks (1.48m)
	GrayboxStageFactory.add_glb_prop(
		root, "MenuRickshaw", Vector3(3.45, 0.0, -0.78), RICKSHAW_GLB, 2.65, 72.0,
		{"roughness": 0.44, "metallic": 0.25, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		root, "MenuSacks", Vector3(-0.35, 0.0, -2.18), SACKS_GLB, 1.48, 22.0,
		{"roughness": 0.85}
	)
	GrayboxStageFactory.add_puddle(root, "MenuPuddle", 1.35, 0.0, 3.2)
	GrayboxStageFactory.add_ground_mist_band(root, "MenuGroundMist", Vector3(1.5, 0.22, -0.4), Vector2(14.0, 4.6), 0.14)
	GrayboxStageFactory.add_awning_rain_runoff(root, "MenuRickshawRunoff", Vector3(3.3, 2.55, -0.15), 2.35)

	# Oversized ominous crow sentry watching from the rickshaw canopy
	if ResourceLoader.exists(CROW_GLB):
		var crow_holder := Node3D.new()
		crow_holder.name = "MenuCrow"
		crow_holder.position = Vector3(3.32, 2.62, -0.68)
		root.add_child(crow_holder)
		var crow_model := GlbAssetLoader.mount_uniform_grounded(
			crow_holder, CROW_GLB, 0.86, -42.0, Vector3.ZERO,
			{"name": "CrowMenuGlb", "roughness": 0.44, "enable_rim": true}
		)
		if crow_model:
			var cap := _find_anim_player(crow_model)
			if cap and cap.has_animation("idle"):
				var canim := cap.get_animation("idle")
				if canim:
					canim.loop_mode = Animation.LOOP_LINEAR
				cap.play("idle")

	# Grounded alley cat prowling along the wet rear cobble curb & roosting pigeons by the jute sacks
	var menu_cat := AlleyCat.new()
	menu_cat.name = "MenuAlleyCat"
	menu_cat.position = Vector3(1.7, 0.0, -1.85)
	menu_cat.patrol_span_x = 1.7
	menu_cat.patrol_speed = 1.25
	menu_cat.ambient_prowl_only = true
	root.add_child(menu_cat)

	var menu_pigeons := PigeonFlock.new()
	menu_pigeons.name = "MenuPigeons"
	menu_pigeons.position = Vector3(0.45, 0.0, -1.48)
	menu_pigeons.pigeon_count = 3
	menu_pigeons.roost_y = 0.0
	menu_pigeons.roost_span_x = 1.15
	menu_pigeons.ambient_only = true
	root.add_child(menu_pigeons)

	# Tiny 0.66m Chotu idling in the monsoon rain — dwarfed by the towering Old Delhi lane!
	var chotu_holder := Node3D.new()
	chotu_holder.name = "MenuChotu"
	chotu_holder.position = Vector3(1.22, 0.0, 0.28)
	root.add_child(chotu_holder)
	var chotu_model := GlbAssetLoader.mount_uniform_grounded(
		chotu_holder, CHOTU_GLB, 0.66, -28.0, Vector3.ZERO,
		{"name": "ChotuMenuGlb", "roughness": 0.56, "enable_rim": true}
	)
	if chotu_model:
		var ap := _find_anim_player(chotu_model)
		if ap and ap.has_animation("idle"):
			var anim := ap.get_animation("idle")
			if anim:
				anim.loop_mode = Animation.LOOP_LINEAR
			ap.play("idle")

	_diorama_cam = Camera3D.new()
	_diorama_cam.name = "DioramaCamera"
	_diorama_cam.position = _cam_base_pos
	_diorama_cam.fov = 34.0
	_diorama_cam.current = true
	root.add_child(_diorama_cam)
	_diorama_cam.look_at(_cam_look_target, Vector3.UP)

func _build_menu_overlay() -> void:
	# Smooth horizontal monsoon gradient scrim melting seamlessly into the 3D alley
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.015, 0.024, 0.042, 0.90),
		Color(0.015, 0.024, 0.042, 0.66),
		Color(0.015, 0.024, 0.042, 0.0)
	])
	grad.offsets = PackedFloat32Array([0.0, 0.34, 0.64])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.0, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)

	var scrim := TextureRect.new()
	scrim.name = "LeftGradientScrim"
	scrim.texture = gtex
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)

	var left_col := VBoxContainer.new()
	left_col.anchor_left = 0.062
	left_col.anchor_top = 0.14
	left_col.anchor_right = 0.40
	left_col.anchor_bottom = 0.88
	left_col.add_theme_constant_override("separation", 8)
	add_child(left_col)

	var eyebrow := Label.new()
	eyebrow.text = "OLD DELHI MONSOON  ·  ACT I"
	eyebrow.add_theme_color_override("font_color", Color(0.95, 0.72, 0.34, 0.90))
	eyebrow.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	eyebrow.add_theme_constant_override("shadow_offset_y", 1)
	eyebrow.add_theme_font_size_override("font_size", 13)
	left_col.add_child(eyebrow)

	var title := Label.new()
	title.text = "CHOTU"
	title.add_theme_color_override("font_color", Color(0.98, 0.94, 0.87))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	title.add_theme_constant_override("shadow_offset_y", 3)
	title.add_theme_font_size_override("font_size", 74)
	left_col.add_child(title)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(180, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule.color = Color(0.95, 0.72, 0.32, 0.65)
	left_col.add_child(rule)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 26)
	left_col.add_child(spacer)

	var continue_sid := StageProgressManager.get_continue_stage_id()
	var unlocked_count := StageProgressManager.get_unlocked_count()
	var play_label := "Play  —  Stage 01: The Flooded Back-Alley" if (unlocked_count == 1 and not StageProgressManager.is_stage_completed(1)) else ("Continue  —  Stage %02d" % continue_sid)

	var first_btn := _add_btn(left_col, play_label, func() -> void:
		StageProgressManager.load_stage(continue_sid)
	)
	_add_btn(left_col, "Chapters  (%d / 10 Unlocked)" % unlocked_count, func() -> void:
		get_tree().change_scene_to_file("res://game/ui/stage_select.tscn")
	)
	_add_btn(left_col, "Settings  (Graphics & Controller)", func() -> void:
		_open_settings_overlay()
	)
	_add_btn(left_col, "Quit", func() -> void:
		get_tree().quit()
	)

	var footer := Label.new()
	footer.text = "HEADPHONES RECOMMENDED  ·  KEYBOARD OR CONTROLLER"
	footer.anchor_left = 0.062
	footer.anchor_top = 0.915
	footer.anchor_right = 0.48
	footer.anchor_bottom = 0.96
	footer.add_theme_color_override("font_color", Color(0.72, 0.75, 0.80, 0.52))
	footer.add_theme_font_size_override("font_size", 11)
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(footer)

	if first_btn:
		first_btn.grab_focus()

func _process(delta: float) -> void:
	if _diorama_cam:
		_cam_time += delta
		var drift := Vector3(sin(_cam_time * 0.32) * 0.14, sin(_cam_time * 0.48) * 0.04, 0.0)
		_diorama_cam.position = _cam_base_pos + drift
		_diorama_cam.look_at(_cam_look_target, Vector3.UP)

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var found := _find_anim_player(c)
		if found:
			return found
	return null

func _add_btn(parent: Control, label_text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = label_text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(360, 44)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb_norm.border_color = Color(0.95, 0.72, 0.30, 0.0)
	sb_norm.border_width_left = 2
	sb_norm.content_margin_left = 14
	sb_norm.content_margin_right = 12
	sb_norm.content_margin_top = 8
	sb_norm.content_margin_bottom = 8
	b.add_theme_stylebox_override("normal", sb_norm)

	var sb_hover := sb_norm.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.12)
	sb_hover.border_color = Color(0.98, 0.76, 0.34, 0.98)
	sb_hover.content_margin_left = 20
	b.add_theme_stylebox_override("hover", sb_hover)
	b.add_theme_stylebox_override("focus", sb_hover)

	var sb_pressed := sb_hover.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.22)
	b.add_theme_stylebox_override("pressed", sb_pressed)

	b.add_theme_color_override("font_color", Color(0.84, 0.80, 0.73, 0.90))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.84, 0.48, 1.0))
	b.add_theme_font_size_override("font_size", 17)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		cb.call()
	)
	parent.add_child(b)
	return b

func _open_settings_overlay() -> void:
	if _settings_overlay == null and ResourceLoader.exists("res://game/ui/pause_menu.tscn"):
		var p_scene := load("res://game/ui/pause_menu.tscn") as PackedScene
		if p_scene:
			_settings_overlay = p_scene.instantiate() as Control
			add_child(_settings_overlay)
	if _settings_overlay and _settings_overlay.has_method("open_settings_overlay"):
		_settings_overlay.open_settings_overlay("graphics", true)
