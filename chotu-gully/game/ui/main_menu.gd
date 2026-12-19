extends Control
## AAA Live 3D Main Menu — Real-time Old Delhi monsoon gully diorama featuring
## the real 3D chotu_front.glb standing in the pouring rain gazing up at the storm,
## with flickering sodium lantern light, distant Giant Colossus silhouette in lightning flashes,
## subtle camera breathing/parallax, refined serif typography, and clean navigation.

const GLB_CHOTU := "res://assets/characters/chotu_front.glb"
const GLB_COBBLE := "res://assets/stage01/s01_wet_cobble_gutter_slab_34.glb"
const GLB_BRICK_WALL := "res://assets/stage01/s01_lakhori_brick_wall_34.glb"
const GLB_PAAN_STALL := "res://assets/stage01/s01_shuttered_paan_stall_34.glb"
const GLB_BEACON_WINDOW := "res://assets/stage01/s01_haveli_beacon_window_34.glb"
const GLB_AUTO_RICKSHAW := "res://assets/stage02/s02_delhi_auto_rickshaw_34.glb"
const GLB_JUTE_SACKS := "res://assets/stage01/s01_jute_sacks_34.glb"
const GLB_GIANT_COLOSSUS := "res://assets/enemies/giant_colossus_front.glb"

var _settings_overlay: Control = null
var _diorama_cam: Camera3D = null
var _lantern_light: OmniLight3D = null
var _lightning_light: DirectionalLight3D = null
var _chotu_proc_anim: ChotuProceduralAnimator = null
var _giant_silhouette: Node3D = null

var _cam_base_pos: Vector3 = Vector3(0.14, 0.76, 2.34)
var _cam_look_target: Vector3 = Vector3(0.32, 0.56, -0.45)
var _elapsed: float = 0.0
var _lightning_cooldown: float = 4.2
var _lightning_flash: float = 0.0
var _parallax_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_live_3d_diorama()
	_build_menu_overlay()

func _process(delta: float) -> void:
	_elapsed += delta

	# Gentle organic breathing + subtle cursor parallax on the 3D menu camera
	if _diorama_cam != null:
		var vp_size := get_viewport_rect().size
		var target_px := Vector2.ZERO
		if vp_size.x > 1.0 and vp_size.y > 1.0:
			var mpos := get_viewport().get_mouse_position()
			var norm := Vector2((mpos.x / vp_size.x) - 0.5, (mpos.y / vp_size.y) - 0.5)
			target_px = Vector2(clampf(norm.x, -0.5, 0.5) * 0.16, clampf(-norm.y, -0.5, 0.5) * 0.08)
		_parallax_offset = _parallax_offset.lerp(target_px, clampf(delta * 2.6, 0.0, 1.0))
		var breath_x := sin(_elapsed * 0.42) * 0.045
		var breath_y := cos(_elapsed * 0.58) * 0.025
		_diorama_cam.position = _cam_base_pos + Vector3(breath_x + _parallax_offset.x, breath_y + _parallax_offset.y, sin(_elapsed * 0.31) * 0.04)
		_diorama_cam.look_at(_cam_look_target + Vector3(_parallax_offset.x * 0.25, _parallax_offset.y * 0.20, 0.0), Vector3.UP)

	# Warm sodium gully lantern flicker
	if _lantern_light != null:
		var flicker := sin(_elapsed * 5.7) * 0.16 + sin(_elapsed * 13.3) * 0.08
		_lantern_light.light_energy = 3.6 + flicker

	# Occasional distant monsoon thunderstorm lightning revealing the Giant down the alley
	_lightning_cooldown -= delta
	if _lightning_cooldown <= 0.0:
		_lightning_flash = 1.0
		_lightning_cooldown = randf_range(6.0, 10.5)
	if _lightning_flash > 0.0:
		_lightning_flash = maxf(0.0, _lightning_flash - delta * 2.4)
	if _lightning_light != null:
		var double_spike := _lightning_flash * (0.65 + 0.35 * absf(sin(_lightning_flash * 14.0)))
		_lightning_light.light_energy = double_spike * 3.8

	# Chotu cycles organically between gazing up at the stormy sky & shivering in the rain
	if _chotu_proc_anim != null:
		var cycle := fmod(_elapsed, 11.0)
		if cycle < 6.5:
			_chotu_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.IDLE_SKY_GAZE, clampf(cycle / 6.5, 0.0, 1.0), 0.12, 0.0)
		else:
			_chotu_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.RAIN_SHIVER, clampf((cycle - 6.5) / 4.5, 0.0, 1.0), -0.08, 0.0)

	# Subtle looming breath on the distant Giant Colossus silhouette
	if _giant_silhouette != null:
		_giant_silhouette.rotation_degrees.z = sin(_elapsed * 0.65) * 1.4
		_giant_silhouette.position.y = sin(_elapsed * 1.1) * 0.03

func _make_display_font(weight: int = 600, italic: bool = false) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray([
		"Cinzel",
		"Cormorant Garamond",
		"Playfair Display",
		"Palatino Linotype",
		"Georgia",
		"Times New Roman",
		"serif",
	])
	f.font_weight = weight
	f.font_italic = italic
	f.antialiasing = TextServer.FONT_ANTIALIASING_LCD
	return f

func _make_ui_font(weight: int = 400) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray([
		"Segoe UI",
		"Inter",
		"Helvetica Neue",
		"Arial",
		"sans-serif",
	])
	f.font_weight = weight
	f.antialiasing = TextServer.FONT_ANTIALIASING_LCD
	return f

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _play_chotu_idle_clip(chotu_root: Node) -> void:
	var anim := _find_animation_player(chotu_root)
	if anim == null:
		return
	var chosen := ""
	for clip_name in anim.get_animation_list():
		var low := String(clip_name).to_lower()
		if low == "idle" or low.contains("idle") or low.contains("breath"):
			chosen = String(clip_name)
			break
	if chosen.is_empty():
		var all_clips := anim.get_animation_list()
		if not all_clips.is_empty():
			chosen = String(all_clips[0])
	if not chosen.is_empty():
		var a_res := anim.get_animation(chosen)
		if a_res != null:
			a_res.loop_mode = Animation.LOOP_LINEAR
		anim.play(chosen, 0.2, 0.85)

func _build_live_3d_diorama() -> void:
	var base_fill := ColorRect.new()
	base_fill.name = "DarkBaseFill"
	base_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	base_fill.color = Color(0.012, 0.018, 0.030, 1.0)
	base_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base_fill)

	var vp_container := SubViewportContainer.new()
	vp_container.name = "LiveChotuDioramaContainer"
	vp_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	vp_container.stretch = true
	vp_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vp_container)

	var vp := SubViewport.new()
	vp.name = "LiveChotuDioramaViewport"
	vp.own_world_3d = true
	vp.transparent_bg = false
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp_container.add_child(vp)

	var world_root := Node3D.new()
	world_root.name = "MenuDioramaWorld"
	vp.add_child(world_root)

	# 1. Haunted Old Delhi Monsoon Sky & Fog
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.018, 0.028, 0.052)
	sky_mat.sky_horizon_color = Color(0.055, 0.088, 0.135)
	sky_mat.ground_bottom_color = Color(0.014, 0.020, 0.030)
	sky_mat.ground_horizon_color = Color(0.042, 0.068, 0.105)
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.28
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.glow_enabled = true
	env.glow_intensity = 0.42
	env.glow_bloom = 0.16
	env.fog_enabled = true
	env.fog_light_color = Color(0.052, 0.082, 0.128)
	env.fog_light_energy = 0.72
	env.fog_density = 0.052
	var we := WorldEnvironment.new()
	we.environment = env
	world_root.add_child(we)

	# 2. Cinematic Camera framed on real 3D Chotu (right-of-center golden ratio)
	_diorama_cam = Camera3D.new()
	_diorama_cam.name = "MenuDioramaCamera"
	_diorama_cam.fov = 33.0
	_diorama_cam.position = _cam_base_pos
	var cam_attrs := CameraAttributesPractical.new()
	cam_attrs.dof_blur_far_enabled = true
	cam_attrs.dof_blur_far_distance = 5.4
	cam_attrs.dof_blur_far_transition = 5.2
	cam_attrs.dof_blur_amount = 0.11
	_diorama_cam.attributes = cam_attrs
	world_root.add_child(_diorama_cam)
	_diorama_cam.current = true
	_diorama_cam.look_at(_cam_look_target, Vector3.UP)

	# 3. Lighting: cool monsoon moonlight rim + flickering warm sodium gully lantern + lightning flash
	var moon := DirectionalLight3D.new()
	moon.name = "MonsoonMoonRim"
	moon.light_color = Color(0.58, 0.76, 1.0)
	moon.light_energy = 0.72
	moon.shadow_enabled = true
	moon.rotation_degrees = Vector3(-36.0, 142.0, 0.0)
	world_root.add_child(moon)

	_lantern_light = OmniLight3D.new()
	_lantern_light.name = "SodiumAlleyLantern"
	_lantern_light.position = Vector3(1.85, 2.05, 0.95)
	_lantern_light.light_color = Color(1.0, 0.66, 0.26)
	_lantern_light.light_energy = 3.6
	_lantern_light.omni_range = 10.5
	_lantern_light.shadow_enabled = true
	world_root.add_child(_lantern_light)

	var chotu_fill := OmniLight3D.new()
	chotu_fill.name = "ChotuWarmKeyRim"
	chotu_fill.position = Vector3(0.12, 1.08, 1.38)
	chotu_fill.light_color = Color(0.92, 0.78, 0.56)
	chotu_fill.light_energy = 0.95
	chotu_fill.omni_range = 4.2
	world_root.add_child(chotu_fill)

	_lightning_light = DirectionalLight3D.new()
	_lightning_light.name = "MenuLightningFlash"
	_lightning_light.light_color = Color(0.64, 0.80, 1.0)
	_lightning_light.light_energy = 0.0
	_lightning_light.rotation_degrees = Vector3(-24.0, -165.0, 0.0)
	world_root.add_child(_lightning_light)

	# 4. Real 3D Chotu (chotu_front.glb) standing on wet cobbles gazing up into the monsoon sky
	var chotu_holder := Node3D.new()
	chotu_holder.name = "MenuChotuHero"
	chotu_holder.position = Vector3(0.68, 0.0, 0.24)
	world_root.add_child(chotu_holder)
	if ResourceLoader.exists(GLB_CHOTU):
		var chotu_model := GlbAssetLoader.mount_uniform_grounded(
			chotu_holder,
			GLB_CHOTU,
			0.72,
			-22.0,
			Vector3.ZERO,
			{
				"name": "ChotuMenuGlb",
				"roughness": 0.62,
				"enable_rim": true,
			}
		)
		if chotu_model != null:
			_play_chotu_idle_clip(chotu_model)
			_chotu_proc_anim = ChotuProceduralAnimator.new()
			_chotu_proc_anim.name = "MenuChotuAnimator"
			chotu_holder.add_child(_chotu_proc_anim)
			_chotu_proc_anim.bind_skeleton(chotu_model)
			_chotu_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.IDLE_SKY_GAZE, 0.35, 0.12, 0.0)

	# 5. Wet Old Delhi Cobblestone Gully Floor + Glossy Rain Puddle Reflection Plane
	var wet_floor := MeshInstance3D.new()
	wet_floor.name = "WetAlleyBase"
	var fplane := PlaneMesh.new()
	fplane.size = Vector2(18.0, 26.0)
	wet_floor.mesh = fplane
	wet_floor.position = Vector3(0.4, -0.02, -6.5)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.06, 0.08, 0.10)
	fmat.roughness = 0.22
	fmat.metallic = 0.18
	wet_floor.material_override = fmat
	world_root.add_child(wet_floor)

	if ResourceLoader.exists(GLB_COBBLE):
		for zi in range(4):
			GlbAssetLoader.mount_box_fitted(
				world_root,
				GLB_COBBLE,
				Vector3(5.6, 0.45, 4.2),
				0.0,
				Vector3(0.45, 0.02, 1.4 - float(zi) * 3.85),
				{
					"name": "MenuCobble_%02d" % zi,
					"align_top": true,
					"roughness": 0.26,
					"metallic": 0.10,
				}
			)

	# 6. Flanking Lakhori Brick Alley Walls + Shuttered Paan Stall + Auto Rickshaw + Haveli Beacon
	if ResourceLoader.exists(GLB_BRICK_WALL):
		for wi in range(3):
			var z_pos := -0.4 - float(wi) * 4.8
			GlbAssetLoader.mount_box_fitted(
				world_root, GLB_BRICK_WALL, Vector3(5.2, 4.8, 0.85), 90.0, Vector3(-2.55, 0.0, z_pos),
				{"name": "LeftAlleyWall_%02d" % wi, "align_bottom": true, "roughness": 0.78, "tint": Color(0.58, 0.62, 0.72)}
			)
			GlbAssetLoader.mount_box_fitted(
				world_root, GLB_BRICK_WALL, Vector3(5.2, 4.8, 0.85), -90.0, Vector3(3.55, 0.0, z_pos),
				{"name": "RightAlleyWall_%02d" % wi, "align_bottom": true, "roughness": 0.78, "tint": Color(0.68, 0.64, 0.62)}
			)

	if ResourceLoader.exists(GLB_PAAN_STALL):
		GlbAssetLoader.mount_uniform_grounded(
			world_root, GLB_PAAN_STALL, 2.75, -64.0, Vector3(2.38, 0.0, -2.15),
			{"name": "MenuPaanStall", "roughness": 0.68, "enable_rim": true}
		)

	if ResourceLoader.exists(GLB_JUTE_SACKS):
		GlbAssetLoader.mount_uniform_grounded(
			world_root, GLB_JUTE_SACKS, 0.88, 22.0, Vector3(1.65, 0.0, -0.58),
			{"name": "MenuJuteSacks", "roughness": 0.84}
		)

	if ResourceLoader.exists(GLB_AUTO_RICKSHAW):
		GlbAssetLoader.mount_uniform_grounded(
			world_root, GLB_AUTO_RICKSHAW, 1.85, 24.0, Vector3(-0.92, 0.0, -4.65),
			{"name": "MenuAutoRickshaw", "roughness": 0.48, "enable_rim": true}
		)
		var auto_lamp := OmniLight3D.new()
		auto_lamp.position = Vector3(-0.22, 0.65, -3.75)
		auto_lamp.light_color = Color(1.0, 0.76, 0.34)
		auto_lamp.light_energy = 1.45
		auto_lamp.omni_range = 4.6
		world_root.add_child(auto_lamp)

	if ResourceLoader.exists(GLB_BEACON_WINDOW):
		GlbAssetLoader.mount_uniform_grounded(
			world_root, GLB_BEACON_WINDOW, 2.4, 0.0, Vector3(0.52, 3.25, -12.6),
			{"name": "MenuHaveliBeacon", "roughness": 0.45, "keep_emissive": true, "emissive_energy": 1.65}
		)
		var beacon_glow := OmniLight3D.new()
		beacon_glow.position = Vector3(0.52, 4.15, -11.4)
		beacon_glow.light_color = Color(1.0, 0.68, 0.28)
		beacon_glow.light_energy = 4.5
		beacon_glow.omni_range = 14.0
		world_root.add_child(beacon_glow)

	# 7. Distant Silhouetted Giant Colossus lurking deep down the foggy alley
	if ResourceLoader.exists(GLB_GIANT_COLOSSUS):
		_giant_silhouette = Node3D.new()
		_giant_silhouette.name = "MenuGiantLurk"
		_giant_silhouette.position = Vector3(1.18, 0.0, -9.4)
		world_root.add_child(_giant_silhouette)
		GlbAssetLoader.mount_uniform_grounded(
			_giant_silhouette, GLB_GIANT_COLOSSUS, 4.5, -12.0, Vector3.ZERO,
			{"name": "GiantMenuGlb", "roughness": 0.85, "enable_rim": true, "tint": Color(0.28, 0.32, 0.42)}
		)

	# 8. Real 3D Falling Monsoon Rain Streaks inside the SubViewport
	var rain_3d := GPUParticles3D.new()
	rain_3d.name = "MenuRain3D"
	rain_3d.position = Vector3(0.5, 4.2, -1.2)
	rain_3d.amount = 240
	rain_3d.lifetime = 0.82
	rain_3d.preprocess = 0.8
	rain_3d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rpm := ParticleProcessMaterial.new()
	rpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rpm.emission_box_extents = Vector3(3.6, 0.5, 4.5)
	rpm.direction = Vector3(-0.14, -1.0, 0.0)
	rpm.spread = 3.0
	rpm.initial_velocity_min = 6.2
	rpm.initial_velocity_max = 8.4
	rpm.gravity = Vector3(-0.6, -4.5, 0.0)
	rain_3d.process_material = rpm
	var rmesh := QuadMesh.new()
	rmesh.size = Vector2(0.011, 0.34)
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	rmat.albedo_color = Color(0.76, 0.88, 1.0, 0.36)
	rmesh.material = rmat
	rain_3d.draw_pass_1 = rmesh
	world_root.add_child(rain_3d)

func _build_menu_overlay() -> void:
	# Subtle left-side scrim so the title and minimal navigation remain crisp over the 3D diorama
	var left_grad := Gradient.new()
	left_grad.colors = PackedColorArray([
		Color(0.008, 0.013, 0.022, 0.88),
		Color(0.008, 0.013, 0.022, 0.52),
		Color(0.008, 0.013, 0.022, 0.0)
	])
	left_grad.offsets = PackedFloat32Array([0.0, 0.30, 0.56])
	var left_gtex := GradientTexture2D.new()
	left_gtex.gradient = left_grad
	left_gtex.fill_from = Vector2(0.0, 0.5)
	left_gtex.fill_to = Vector2(1.0, 0.5)

	var left_scrim := TextureRect.new()
	left_scrim.name = "LeftGradientScrim"
	left_scrim.texture = left_gtex
	left_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	left_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	left_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	left_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(left_scrim)

	# Gentle bottom vignette feather to cradle the Father's narration quote
	var bot_grad := Gradient.new()
	bot_grad.colors = PackedColorArray([
		Color(0.008, 0.012, 0.020, 0.0),
		Color(0.008, 0.012, 0.020, 0.74)
	])
	bot_grad.offsets = PackedFloat32Array([0.0, 1.0])
	var bot_gtex := GradientTexture2D.new()
	bot_gtex.gradient = bot_grad
	bot_gtex.fill_from = Vector2(0.5, 0.68)
	bot_gtex.fill_to = Vector2(0.5, 1.0)

	var bot_scrim := TextureRect.new()
	bot_scrim.name = "BottomGradientScrim"
	bot_scrim.texture = bot_gtex
	bot_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	bot_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bot_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	bot_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bot_scrim)

	var title_font := _make_display_font(600, false)
	var quote_font := _make_display_font(400, true)
	var menu_font := _make_ui_font(500)

	var left_col := VBoxContainer.new()
	left_col.name = "MainMenuColumn"
	left_col.anchor_left = 0.068
	left_col.anchor_top = 0.16
	left_col.anchor_right = 0.38
	left_col.anchor_bottom = 0.76
	left_col.add_theme_constant_override("separation", 10)
	add_child(left_col)

	var title := Label.new()
	title.name = "GameTitleLabel"
	title.text = "CHOTU"
	title.add_theme_font_override("font", title_font)
	title.add_theme_color_override("font_color", Color(0.97, 0.93, 0.85, 0.98))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 4)
	title.add_theme_constant_override("outline_size", 1)
	title.add_theme_color_override("font_outline_color", Color(0.96, 0.76, 0.38, 0.24))
	title.add_theme_font_size_override("font_size", 82)
	left_col.add_child(title)

	var subtitle := Label.new()
	subtitle.name = "GameSubtitleLabel"
	subtitle.text = "GULLY OF SHADOWS"
	subtitle.add_theme_font_override("font", title_font)
	subtitle.add_theme_color_override("font_color", Color(0.95, 0.74, 0.36, 0.86))
	subtitle.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	subtitle.add_theme_constant_override("shadow_offset_y", 2)
	subtitle.add_theme_font_size_override("font_size", 15)
	left_col.add_child(subtitle)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(168, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule.color = Color(0.95, 0.73, 0.34, 0.62)
	left_col.add_child(rule)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 32)
	left_col.add_child(spacer)

	var continue_sid := StageProgressManager.get_continue_stage_id()
	var first_btn := _add_btn(left_col, "Continue", menu_font, func() -> void:
		StageProgressManager.load_stage(continue_sid)
	)
	_add_btn(left_col, "Chapters", menu_font, func() -> void:
		get_tree().change_scene_to_file("res://game/ui/stage_select.tscn")
	)
	_add_btn(left_col, "Settings", menu_font, func() -> void:
		_open_settings_overlay()
	)
	_add_btn(left_col, "Quit", menu_font, func() -> void:
		get_tree().quit()
	)

	# Father's haunting words echoing in the monsoon rain as Chotu gazes up at the sky
	var narration_box := VBoxContainer.new()
	narration_box.name = "FatherNarrationPanel"
	narration_box.anchor_left = 0.068
	narration_box.anchor_top = 0.77
	narration_box.anchor_right = 0.56
	narration_box.anchor_bottom = 0.945
	narration_box.alignment = BoxContainer.ALIGNMENT_END
	narration_box.add_theme_constant_override("separation", 6)
	narration_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(narration_box)

	var quote_lbl := Label.new()
	quote_lbl.name = "FatherNarrationQuote"
	quote_lbl.text = "\"Never hurt the small, Chotu... never crush what cannot fight back.\nFor one day, God will make you small too — and let the world walk over you.\""
	quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote_lbl.add_theme_font_override("font", quote_font)
	quote_lbl.add_theme_color_override("font_color", Color(0.92, 0.88, 0.80, 0.86))
	quote_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	quote_lbl.add_theme_constant_override("shadow_offset_y", 2)
	quote_lbl.add_theme_font_size_override("font_size", 17)
	quote_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	narration_box.add_child(quote_lbl)

	var attrib_lbl := Label.new()
	attrib_lbl.name = "FatherNarrationAttrib"
	attrib_lbl.text = "— Father"
	attrib_lbl.add_theme_font_override("font", title_font)
	attrib_lbl.add_theme_color_override("font_color", Color(0.95, 0.74, 0.36, 0.78))
	attrib_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	attrib_lbl.add_theme_constant_override("shadow_offset_y", 1)
	attrib_lbl.add_theme_font_size_override("font_size", 13)
	attrib_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	narration_box.add_child(attrib_lbl)

	if first_btn:
		first_btn.grab_focus()

func _add_btn(parent: Control, label_text: String, font_res: Font, cb: Callable) -> Button:
	var b := Button.new()
	b.text = label_text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(260, 44)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.02, 0.03, 0.05, 0.34)
	sb_norm.border_color = Color(0.95, 0.72, 0.30, 0.22)
	sb_norm.border_width_left = 2
	sb_norm.border_width_bottom = 1
	sb_norm.set_corner_radius_all(3)
	sb_norm.content_margin_left = 14
	sb_norm.content_margin_right = 18
	sb_norm.content_margin_top = 9
	sb_norm.content_margin_bottom = 9
	b.add_theme_stylebox_override("normal", sb_norm)

	var sb_hover := sb_norm.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.16)
	sb_hover.border_color = Color(1.0, 0.80, 0.38, 0.98)
	sb_hover.border_width_left = 3
	sb_hover.shadow_color = Color(0.96, 0.68, 0.22, 0.22)
	sb_hover.shadow_size = 12
	sb_hover.content_margin_left = 20
	b.add_theme_stylebox_override("hover", sb_hover)
	b.add_theme_stylebox_override("focus", sb_hover)

	var sb_pressed := sb_hover.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.28)
	sb_pressed.border_width_top = 1
	sb_pressed.border_width_bottom = 0
	sb_pressed.shadow_size = 4
	b.add_theme_stylebox_override("pressed", sb_pressed)

	b.add_theme_font_override("font", font_res)
	b.add_theme_color_override("font_color", Color(0.86, 0.82, 0.75, 0.88))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.84, 0.48, 1.0))
	b.add_theme_font_size_override("font_size", 19)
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
