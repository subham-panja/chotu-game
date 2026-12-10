extends Control
## Live 3D Old Delhi Monsoon Main Menu Diorama — Rule-of-Thirds presentation featuring animated Chotu + real GLB props.

const CHOTU_GLB := "res://assets/characters/chotu_front.glb"
const COBBLE_GLB := "res://assets/stage01/s01_wet_cobble_gutter_slab_34.glb"
const WALL_GLB := "res://assets/stage01/s01_lakhori_brick_wall_34.glb"
const RICKSHAW_GLB := "res://assets/stage02/s02_delhi_auto_rickshaw_34.glb"
const SACKS_GLB := "res://assets/stage01/s01_jute_sacks_34.glb"
const BEACON_GLB := "res://assets/stage01/s01_haveli_beacon_window_34.glb"
const CROW_GLB := "res://assets/enemies/crow_sentry_front.glb"

var _diorama_cam: Camera3D
var _cam_time: float = 0.0
var _cam_base_pos: Vector3 = Vector3(-0.35, 1.55, 4.95)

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

	# Warm Old Delhi street lantern + golden Haveli window behind Chotu
	GrayboxStageFactory.add_warm_lantern(root, "MenuLantern", Vector3(1.15, 3.1, -1.75), Color(1.0, 0.68, 0.28), 3.0, 10.0)
	GrayboxStageFactory.add_haveli_beacon_landmark(root, Vector3(4.2, 4.0, -6.5), 3.8, -12.0)

	# Auto-rickshaw parked in right background + jute sacks + puddle
	GrayboxStageFactory.add_glb_prop(
		root, "MenuRickshaw", Vector3(3.35, 0.0, -0.65), RICKSHAW_GLB, 2.05, 72.0,
		{"roughness": 0.44, "metallic": 0.25, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		root, "MenuSacks", Vector3(-0.35, 0.0, -1.45), SACKS_GLB, 1.05, 24.0,
		{"roughness": 0.85}
	)
	GrayboxStageFactory.add_puddle(root, "MenuPuddle", 1.35, 0.0, 3.2)
	GrayboxStageFactory.add_ground_mist_band(root, "MenuGroundMist", Vector3(1.5, 0.24, -0.4), Vector2(14.0, 4.6), 0.14)
	GrayboxStageFactory.add_awning_rain_runoff(root, "MenuRickshawRunoff", Vector3(3.2, 2.0, -0.1), 2.2)

	# Ambient perched crow watching from the rickshaw canopy
	if ResourceLoader.exists(CROW_GLB):
		var crow_holder := Node3D.new()
		crow_holder.name = "MenuCrow"
		crow_holder.position = Vector3(3.25, 2.04, -0.58)
		root.add_child(crow_holder)
		var crow_model := GlbAssetLoader.mount_uniform_grounded(
			crow_holder, CROW_GLB, 0.56, -42.0, Vector3.ZERO,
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
	menu_cat.position = Vector3(1.6, 0.0, -1.78)
	menu_cat.patrol_span_x = 1.8
	menu_cat.patrol_speed = 1.35
	menu_cat.ambient_prowl_only = true
	root.add_child(menu_cat)

	var menu_pigeons := PigeonFlock.new()
	menu_pigeons.name = "MenuPigeons"
	menu_pigeons.position = Vector3(0.45, 0.0, -1.45)
	menu_pigeons.pigeon_count = 3
	menu_pigeons.roost_y = 0.0
	menu_pigeons.roost_span_x = 1.1
	menu_pigeons.ambient_only = true
	root.add_child(menu_pigeons)

	# Hero Chotu idling in the rain on the right rule-of-thirds vertical!
	var chotu_holder := Node3D.new()
	chotu_holder.name = "MenuChotu"
	chotu_holder.position = Vector3(1.25, 0.0, 0.25)
	root.add_child(chotu_holder)
	var chotu_model := GlbAssetLoader.mount_uniform_grounded(
		chotu_holder, CHOTU_GLB, 1.08, -28.0, Vector3.ZERO,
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
	_diorama_cam.fov = 38.0
	_diorama_cam.current = true
	root.add_child(_diorama_cam)
	_diorama_cam.look_at(Vector3(0.65, 1.05, -0.35), Vector3.UP)

func _build_menu_overlay() -> void:
	# Subtle left-edge dark monsoon vignette gradient for crisp menu legibility
	var scrim := ColorRect.new()
	scrim.name = "LeftScrim"
	scrim.color = Color(0.03, 0.05, 0.09, 0.62)
	scrim.anchor_left = 0.0
	scrim.anchor_top = 0.0
	scrim.anchor_right = 0.44
	scrim.anchor_bottom = 1.0
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)

	var left_col := VBoxContainer.new()
	left_col.anchor_left = 0.06
	left_col.anchor_top = 0.16
	left_col.anchor_right = 0.39
	left_col.anchor_bottom = 0.88
	left_col.add_theme_constant_override("separation", 14)
	add_child(left_col)

	var title := Label.new()
	title.text = "CHOTU"
	title.add_theme_color_override("font_color", Color(0.96, 0.92, 0.85))
	title.add_theme_font_size_override("font_size", 70)
	left_col.add_child(title)

	var sub := Label.new()
	sub.text = "OLD DELHI MONSOON · ACT I"
	sub.add_theme_color_override("font_color", Color(0.95, 0.69, 0.30))
	sub.add_theme_font_size_override("font_size", 16)
	left_col.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 22)
	left_col.add_child(spacer)

	_add_btn(left_col, "Continue — Stage %02d" % CheckpointManager.active_stage_id, func() -> void:
		StageProgressManager.load_stage(CheckpointManager.active_stage_id)
	)
	_add_btn(left_col, "Play Stage 01 — The Flooded Back-Alley", func() -> void:
		StageProgressManager.load_stage(1)
	)
	_add_btn(left_col, "Play Stage 02 — Auto-Rickshaw Yard", func() -> void:
		StageProgressManager.load_stage(2)
	)
	_add_btn(left_col, "Stage Select (Stages 01–10)", func() -> void:
		get_tree().change_scene_to_file("res://game/ui/stage_select.tscn")
	)
	_add_btn(left_col, "Mechanics Gym Sandbox", func() -> void:
		StageProgressManager.load_gym()
	)
	_add_btn(left_col, "Quit", func() -> void:
		get_tree().quit()
	)

func _process(delta: float) -> void:
	if _diorama_cam:
		_cam_time += delta
		var drift := Vector3(sin(_cam_time * 0.35) * 0.16, sin(_cam_time * 0.5) * 0.05, 0.0)
		_diorama_cam.position = _cam_base_pos + drift
		_diorama_cam.look_at(Vector3(0.65, 1.05, -0.35), Vector3.UP)

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var found := _find_anim_player(c)
		if found:
			return found
	return null

func _add_btn(parent: Control, label_text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = "  " + label_text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(340, 46)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.19, 0.84)
	sb.border_color = Color(0.86, 0.62, 0.28, 0.45)
	sb.border_width_left = 3
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	b.add_theme_stylebox_override("normal", sb)

	var sb_h := sb.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(0.15, 0.21, 0.31, 0.94)
	sb_h.border_color = Color(1.0, 0.72, 0.30, 0.95)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("focus", sb_h)

	b.add_theme_color_override("font_color", Color(0.95, 0.92, 0.86))
	b.add_theme_font_size_override("font_size", 16)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		cb.call()
	)
	parent.add_child(b)
