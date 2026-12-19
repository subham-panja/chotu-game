class_name GrayboxStageFactory
extends Node
## Programmatic World Builder for all 10 Act I Stages + Mechanics Gym.
## Supports both real GLB-dressed interactive stages (Stage 01, Stage 02, Gym) and graybox stages (03-10).

const GLB_COBBLE_SLAB := "res://assets/stage01/s01_wet_cobble_gutter_slab_34.glb"
const GLB_LAKHORI_WALL := "res://assets/stage01/s01_lakhori_brick_wall_34.glb"
const GLB_HAVELI_BEACON := "res://assets/stage01/s01_haveli_beacon_window_34.glb"

static func setup_monsoon_environment(root: Node3D, stage_id: int = 1) -> DirectionalLight3D:
	# Per-stage AAA cinematic lighting & atmospheric profiles so EVERY stage has its own unmistakable identity!
	var bg_col := Color(0.042, 0.068, 0.115)
	var amb_col := Color(0.20, 0.28, 0.42)
	var amb_energy := 1.18
	var fog_col := Color(0.085, 0.125, 0.195)
	var moon_col := Color(0.58, 0.72, 0.92)
	var moon_energy := 1.42
	var moon_rot := Vector3(-40.0, -26.0, 0.0)
	var exposure := 1.24

	match stage_id:
		1:
			# Stage 01: Old Delhi Monsoon Back-Alley — moody cold blue-slate horror fog with vivid amber pools
			bg_col = Color(0.032, 0.050, 0.092)
			amb_col = Color(0.18, 0.24, 0.37)
			amb_energy = 0.96
			fog_col = Color(0.072, 0.102, 0.172)
			moon_col = Color(0.62, 0.76, 0.98)
			moon_energy = 1.58
			moon_rot = Vector3(-40.0, -26.0, 0.0)
			exposure = 1.18
		2:
			# Stage 02: Industrial Auto-Rickshaw Scrapyard — cold mercury-vapor teal & wet oil-slick slate!
			bg_col = Color(0.026, 0.066, 0.076)
			amb_col = Color(0.15, 0.30, 0.33)
			amb_energy = 1.24
			fog_col = Color(0.055, 0.120, 0.135)
			moon_col = Color(0.46, 0.80, 0.84)
			moon_energy = 1.50
			moon_rot = Vector3(-48.0, 22.0, 0.0)
			exposure = 1.26
		3:
			# Stage 03: Boiling Chai Bazaar — smoldering copper embers & warm terracotta steam
			bg_col = Color(0.082, 0.046, 0.032)
			amb_col = Color(0.36, 0.23, 0.15)
			amb_energy = 1.26
			fog_col = Color(0.165, 0.098, 0.062)
			moon_col = Color(0.95, 0.74, 0.54)
			moon_energy = 1.38
			moon_rot = Vector3(-36.0, -18.0, 0.0)
			exposure = 1.25
		4:
			# Stage 04: Halwai & Spice Lane — rich saffron-turmeric gold & warm bazaar shadow
			bg_col = Color(0.078, 0.056, 0.026)
			amb_col = Color(0.38, 0.28, 0.14)
			amb_energy = 1.28
			fog_col = Color(0.175, 0.128, 0.058)
			moon_col = Color(0.98, 0.82, 0.52)
			moon_energy = 1.40
			moon_rot = Vector3(-38.0, 16.0, 0.0)
			exposure = 1.26
		5:
			# Stage 05: Tailor's Cloth Gully — moody crimson-plum dye shadows & midnight indigo
			bg_col = Color(0.058, 0.038, 0.074)
			amb_col = Color(0.28, 0.19, 0.32)
			amb_energy = 1.22
			fog_col = Color(0.115, 0.076, 0.142)
			moon_col = Color(0.76, 0.66, 0.92)
			moon_energy = 1.38
			moon_rot = Vector3(-42.0, -32.0, 0.0)
			exposure = 1.25
		6:
			# Stage 06: Tangled Wire Ascent — high-altitude electric storm steel-violet sky
			bg_col = Color(0.034, 0.052, 0.098)
			amb_col = Color(0.22, 0.31, 0.48)
			amb_energy = 1.28
			fog_col = Color(0.078, 0.110, 0.192)
			moon_col = Color(0.62, 0.78, 1.0)
			moon_energy = 1.56
			moon_rot = Vector3(-34.0, 28.0, 0.0)
			exposure = 1.28
		7:
			# Stage 07: Bandar Rooftops — open silver-blue monsoon cloudbank moonlight
			bg_col = Color(0.048, 0.068, 0.118)
			amb_col = Color(0.26, 0.34, 0.48)
			amb_energy = 1.30
			fog_col = Color(0.095, 0.132, 0.210)
			moon_col = Color(0.74, 0.84, 1.0)
			moon_energy = 1.58
			moon_rot = Vector3(-32.0, -20.0, 0.0)
			exposure = 1.26
		8:
			# Stage 08: Flooded Storm Nala — deep subterranean emerald-slate culvert
			bg_col = Color(0.022, 0.052, 0.062)
			amb_col = Color(0.14, 0.26, 0.30)
			amb_energy = 1.22
			fog_col = Color(0.048, 0.105, 0.122)
			moon_col = Color(0.45, 0.74, 0.82)
			moon_energy = 1.35
			moon_rot = Vector3(-52.0, -14.0, 0.0)
			exposure = 1.24
		9:
			# Stage 09: Raddi Press & Giant Sweeper — dusty sepia newsprint & tungsten shadows
			bg_col = Color(0.064, 0.054, 0.042)
			amb_col = Color(0.30, 0.26, 0.20)
			amb_energy = 1.24
			fog_col = Color(0.132, 0.112, 0.088)
			moon_col = Color(0.88, 0.80, 0.66)
			moon_energy = 1.40
			moon_rot = Vector3(-42.0, 20.0, 0.0)
			exposure = 1.24
		10:
			# Stage 10: Haveli Courtyard Finale — dramatic crimson-gold beacon cutting black storm
			bg_col = Color(0.055, 0.036, 0.048)
			amb_col = Color(0.28, 0.20, 0.24)
			amb_energy = 1.26
			fog_col = Color(0.125, 0.082, 0.098)
			moon_col = Color(0.92, 0.76, 0.68)
			moon_energy = 1.48
			moon_rot = Vector3(-38.0, -24.0, 0.0)
			exposure = 1.26

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = bg_col
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = amb_col
	env.ambient_light_energy = amb_energy
	# Godot 4.8 Forward+ AgX tonemapping + DEPTH-ONLY Fog starting past the core playable lane
	# so gameplay on Z=0 stays 100% crisp while Layer 2/3/4 separate cleanly in moody monsoon haze (Demo 1-4!)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = exposure
	env.tonemap_white = 5.0
	env.ssao_enabled = true
	env.ssao_radius = 0.72
	env.ssao_intensity = 1.45
	env.ssao_power = 1.42
	env.ssil_enabled = false
	env.ssr_enabled = false
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = fog_col
	env.fog_depth_begin = 11.8 if stage_id == 1 else 10.5
	env.fog_depth_end = 58.0 if stage_id == 1 else 44.0
	env.fog_depth_curve = 1.12
	env.fog_aerial_perspective = 0.36 if stage_id == 1 else 0.44
	env.volumetric_fog_enabled = false
	env.glow_enabled = true
	env.glow_intensity = 0.54
	env.glow_bloom = 0.16

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	root.add_child(world_env)

	var moon := DirectionalLight3D.new()
	moon.name = "Moonlight"
	moon.light_color = moon_col
	moon.light_energy = moon_energy
	moon.shadow_enabled = true
	moon.shadow_blur = 1.8
	moon.rotation_degrees = moon_rot
	root.add_child(moon)

	var storm := ThunderstormController.new()
	storm.name = "ThunderstormController"
	root.add_child(storm)
	storm.moonlight_path = storm.get_path_to(moon)

	var rain := MonsoonRainRig.new()
	rain.name = "MonsoonRainRig"
	root.add_child(rain)
	return moon

static func add_warm_lantern(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	color: Color = Color(1.0, 0.68, 0.30),
	energy: float = 2.2,
	light_range: float = 9.0,
	spark_mode: bool = false,
	show_bulb: bool = true
) -> FlickeringLight:
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = pos

	var light := FlickeringLight.new()
	light.name = "LanternLight"
	light.light_color = color
	light.base_energy = energy
	light.light_energy = energy
	light.omni_range = light_range
	light.omni_attenuation = 1.35
	light.spark_mode = spark_mode
	light.flicker_amplitude = 0.35 if spark_mode else 0.18
	holder.add_child(light)

	if show_bulb:
		var pendulum := Node3D.new()
		pendulum.name = "LanternPendulum"
		pendulum.position = Vector3(0.0, 0.16, 0.0)
		holder.add_child(pendulum)

		# Use real GLB fixtures instead of hardcoded BoxMesh/SphereMesh/CylinderMesh lampposts
		const GLB_HANG_LANTERN := "res://assets/parallax/px_fg_hanging_lantern_hook_34.glb"
		const GLB_SIGN_BRACKET := "res://assets/stage06/s06_hanging_sign_bracket_34.glb"
		const GLB_STREET_LAMP := "res://assets/parallax/px_mid_colonial_streetlamp_34.glb"
		var fixture_mounted := false
		if not spark_mode and ResourceLoader.exists(GLB_HANG_LANTERN) and pos.z <= -0.5:
			GlbAssetLoader.mount_uniform_grounded(
				pendulum, GLB_HANG_LANTERN, 0.92, 90.0 if (int(absf(pos.x)) % 2 == 0) else -90.0,
				Vector3(0.0, -0.78, -0.18),
				{"name": "LanternHookGlb", "roughness": 0.56, "keep_emissive": true, "emissive_energy": 2.4, "cast_shadow": false}
			)
			fixture_mounted = true
		elif not spark_mode and ResourceLoader.exists(GLB_STREET_LAMP) and pos.z > -0.5 and pos.y >= 3.2:
			GlbAssetLoader.mount_uniform_grounded(
				holder, GLB_STREET_LAMP, clampf(pos.y, 3.6, 5.2), 90.0,
				Vector3(0.0, -pos.y, -1.05),
				{"name": "ColonialStreetlampGlb", "roughness": 0.56, "keep_emissive": true, "emissive_energy": 2.2, "cast_shadow": false}
			)
			fixture_mounted = true
		elif not spark_mode and ResourceLoader.exists(GLB_SIGN_BRACKET):
			GlbAssetLoader.mount_uniform_grounded(
				pendulum, GLB_SIGN_BRACKET, 0.85, 0.0, Vector3(0.0, -0.68, -0.15),
				{"name": "LanternBracketGlb", "roughness": 0.62, "keep_emissive": true, "emissive_energy": 2.0, "cast_shadow": false}
			)
			fixture_mounted = true

		# Small subtle glowing filament core inside the GLB lantern housing
		var core := MeshInstance3D.new()
		core.name = "BulbCore"
		core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sph := SphereMesh.new()
		sph.radius = 0.075 if fixture_mounted else 0.10
		sph.height = sph.radius * 2.0
		core.mesh = sph
		core.position = Vector3(0.0, -0.16, 0.0)
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = color
		bmat.emission_enabled = true
		bmat.emission = color
		bmat.emission_energy_multiplier = 3.0
		core.material_override = bmat
		pendulum.add_child(core)

		var sway_tw := pendulum.create_tween().set_loops()
		var sway_dur := 1.45 + fmod(absf(pos.x) * 0.17, 0.65)
		sway_tw.tween_property(pendulum, "rotation_degrees:z", 4.2, sway_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		sway_tw.tween_property(pendulum, "rotation_degrees:z", -4.2, sway_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		if not spark_mode and ResourceLoader.exists("res://game/assets/vfx/volumetric_light_shaft.gdshader"):
			var cone_mesh := MeshInstance3D.new()
			cone_mesh.name = "VolumetricLanternCone"
			var vc := CylinderMesh.new()
			vc.top_radius = 0.16
			vc.bottom_radius = clampf(light_range * 0.22, 1.3, 2.5)
			# Strictly clamp cone height so shafts NEVER poke below floor plane (pos.y - 0.12)
			vc.height = clampf(pos.y - 0.12, 1.4, 3.8)
			vc.radial_segments = 12
			cone_mesh.mesh = vc
			cone_mesh.position = Vector3(0.0, -vc.height * 0.5, 0.0)
			cone_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var sm := ShaderMaterial.new()
			sm.shader = load("res://game/assets/vfx/volumetric_light_shaft.gdshader")
			sm.set_shader_parameter("shaft_color", Color(color.r, color.g, color.b, 1.0))
			sm.set_shader_parameter("intensity", clampf(energy * 0.036, 0.05, 0.11))
			sm.set_shader_parameter("dust_speed", 0.25)
			cone_mesh.material_override = sm
			holder.add_child(cone_mesh)

	parent.add_child(holder)
	return light

static func add_tiled_cobble_floor(
	parent: Node3D,
	node_name: String,
	start_x: float,
	end_x: float,
	top_y: float = 0.0,
	depth_z: float = 3.6,
	glb_path: String = GLB_COBBLE_SLAB
) -> StaticBody3D:
	var span := maxf(end_x - start_x, 1.0)
	var center_x := (start_x + end_x) * 0.5
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	body.position = Vector3(center_x, top_y - 1.5, 0.0)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(span, 3.0, depth_z)
	col.shape = shape
	body.add_child(col)

	# Deep continuous dark stone foundation apron (down to floor_y - 3.5m) so camera tilts never reveal a floating plank
	var curb := MeshInstance3D.new()
	curb.name = "FoundationCurb"
	var cm := BoxMesh.new()
	cm.size = Vector3(span + 0.6, 3.60, depth_z + 0.6)
	curb.mesh = cm
	curb.position = Vector3(0.0, -0.35, -0.15)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.06, 0.075, 0.105)
	cmat.roughness = 0.72
	curb.material_override = cmat
	body.add_child(curb)

	# Walkable cobblestone surface uses real GLB stone slabs (no full-floor water sheet painted on top;
	# standing water is reserved strictly for localized PuddleZone pools and open drain pits).
	if ResourceLoader.exists(glb_path):
		var tile_w := 3.4
		var count := maxi(1, int(ceil(span / tile_w)))
		var actual_w := span / float(count)
		for i in range(count):
			var local_x := -span * 0.5 + actual_w * (float(i) + 0.5)
			GlbAssetLoader.mount_box_fitted(
				body,
				glb_path,
				Vector3(actual_w + 0.06, 0.44, depth_z + 0.45),
				0.0,
				Vector3(local_x, 1.525, -0.10),
				{
					"name": "CobbleTile_%02d" % i,
					"align_top": true,
					"roughness": 0.44,
					"metallic": 0.06,
					"tint": Color(0.88, 0.90, 0.94),
				}
			)
	else:
		var fallback := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(span, 3.0, depth_z)
		fallback.mesh = bm
		var smat := StandardMaterial3D.new()
		smat.albedo_color = Color(0.14, 0.16, 0.20)
		smat.roughness = 0.52
		smat.metallic = 0.05
		fallback.material_override = smat
		body.add_child(fallback)

	# Crisp weathered sandstone road-end curb caps so every drop-off / water gap is unmistakably readable!
	var edge_mat := StandardMaterial3D.new()
	edge_mat.albedo_color = Color(0.44, 0.47, 0.52)
	edge_mat.roughness = 0.32
	edge_mat.metallic = 0.08
	edge_mat.rim_enabled = true
	edge_mat.rim = 0.45
	edge_mat.rim_tint = 0.65
	for side_sign in [-1.0, 1.0]:
		var end_cap := MeshInstance3D.new()
		end_cap.name = "RoadEndCurb_%s" % ("L" if side_sign < 0.0 else "R")
		var ebm := BoxMesh.new()
		ebm.size = Vector3(0.32, 0.22, depth_z + 0.42)
		end_cap.mesh = ebm
		end_cap.position = Vector3(side_sign * (span * 0.5 - 0.14), 1.41, -0.10)
		end_cap.material_override = edge_mat
		body.add_child(end_cap)

		var apron := MeshInstance3D.new()
		apron.name = "GutterWallFace_%s" % ("L" if side_sign < 0.0 else "R")
		var abm := BoxMesh.new()
		abm.size = Vector3(0.22, 1.35, depth_z + 0.36)
		apron.mesh = abm
		apron.position = Vector3(side_sign * (span * 0.5 - 0.09), 0.66, -0.10)
		apron.material_override = cmat
		body.add_child(apron)

	parent.add_child(body)
	return body

static func add_tiled_lakhori_walls(
	parent: Node3D,
	start_x: float,
	end_x: float,
	base_y: float = 0.0,
	wall_z: float = -3.15,
	glb_path: String = GLB_LAKHORI_WALL,
	tint: Color = Color(0.84, 0.78, 0.74),
	opts: Dictionary = {}
) -> void:
	var holder := Node3D.new()
	holder.name = "LakhoriWallBackdrop"
	parent.add_child(holder)

	# Continuous solid masonry rear boundary flush with the brick wall face (Z = wall_z + 0.80 = -2.35)
	var wall_span := maxf(end_x - start_x, 0.5)
	var wall_body := StaticBody3D.new()
	wall_body.name = "LakhoriRearWallCollider"
	wall_body.collision_layer = 1
	wall_body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	wall_body.position = Vector3((start_x + end_x) * 0.5, base_y + 6.5, wall_z + 0.40)
	var wcol := CollisionShape3D.new()
	var wbox := BoxShape3D.new()
	wbox.size = Vector3(wall_span, 15.0, 0.80)
	wcol.shape = wbox
	wall_body.add_child(wcol)
	holder.add_child(wall_body)

	const PX_WALL_PANEL := "res://assets/parallax/px_crumbling_plaster_brick_panel_34.glb"
	const PX_WOOD_DOOR := "res://assets/parallax/px_recessed_wooden_haveli_door_34.glb"
	const PX_DRAIN_PIPE := "res://assets/parallax/px_alley_drain_pipe_cluster_34.glb"
	const PX_LAUNDRY_LINE := "res://assets/parallax/px_hanging_monsoon_laundry_line_34.glb"
	const PX_CORBEL_LEDGE := "res://assets/parallax/px_mossy_stone_corbel_ledge_34.glb"
	const PX_SHRINE_NICHE := "res://assets/parallax/px_corner_shrine_niche_34.glb"

	var s01_hero := bool(opts.get("stage_01_hero", false))
	var target_tile_w := 5.6
	var count := maxi(1, int(ceil(wall_span / target_tile_w)))
	var actual_w := wall_span / float(count)
	var tile_h := 4.55
	var wall_depth := 0.56 if s01_hero else 0.92
	var wall_vis_z := (wall_z + 0.36) if s01_hero else wall_z
	var has_glb := ResourceLoader.exists(glb_path)
	var has_px_panel := ResourceLoader.exists(PX_WALL_PANEL)
	var has_px_door := ResourceLoader.exists(PX_WOOD_DOOR)
	var has_px_pipe := ResourceLoader.exists(PX_DRAIN_PIPE)
	var has_px_laundry := ResourceLoader.exists(PX_LAUNDRY_LINE)
	var has_px_corbel := ResourceLoader.exists(PX_CORBEL_LEDGE)
	var has_px_shrine := ResourceLoader.exists(PX_SHRINE_NICHE)

	var anim_rig := ParallaxMicroAnimator.new()
	anim_rig.name = "WallMicroAnimator"
	holder.add_child(anim_rig)

	var ledge_mat := StandardMaterial3D.new()
	ledge_mat.albedo_color = Color(0.16, 0.14, 0.16)
	ledge_mat.roughness = 0.80

	for idx in range(count):
		var cx := start_x + actual_w * (float(idx) + 0.5)
		if has_glb or has_px_panel:
			var chosen_wall := PX_WALL_PANEL if (has_px_panel and (idx % 2 == 1 or not has_glb)) else glb_path
			var shade := 0.94 if (idx % 2 == 0) else 0.86
			GlbAssetLoader.mount_box_fitted(
				holder,
				chosen_wall,
				Vector3(actual_w + 0.04, tile_h, wall_depth),
				0.0,
				Vector3(cx, base_y - 0.10, wall_vis_z),
				{
					"name": "LakhoriWall_%02d" % idx,
					"align_bottom": true,
					"roughness": 0.78,
					"tint": Color(tint.r * shade, tint.g * shade, tint.b * shade),
					"cast_shadow": false,
				}
			)
			# Layer 2 recessed wooden haveli doors, monsoon drain pipes, stone corbels & warm diya shrines
			var skip_doors := bool(opts.get("skip_doors", false))
			var door_z := (wall_vis_z + 0.24) if s01_hero else (wall_z + 0.38)
			if has_px_door and not skip_doors and actual_w >= 3.2 and idx % 3 == 1:
				GlbAssetLoader.mount_uniform_grounded(
					holder, PX_WOOD_DOOR, 2.28, 0.0, Vector3(cx + 0.25, base_y, door_z),
					{"name": "RecessedHaveliDoor_%02d" % idx, "roughness": 0.80, "cast_shadow": false}
				)
			if has_px_pipe and not s01_hero and idx % 3 == 2:
				GlbAssetLoader.mount_uniform_grounded(
					holder, PX_DRAIN_PIPE, 4.45, 0.0, Vector3(cx - actual_w * 0.40, base_y, door_z + 0.08),
					{"name": "WallDrainPipe_%02d" % idx, "roughness": 0.62, "metallic": 0.35, "cast_shadow": false}
				)
			elif actual_w >= 3.6 and idx % 3 == 2 and ResourceLoader.exists("res://assets/stage06/s06_hanging_sign_bracket_34.glb"):
				GlbAssetLoader.mount_uniform_grounded(
					holder, "res://assets/stage06/s06_hanging_sign_bracket_34.glb", 1.25, 0.0,
					Vector3(cx - actual_w * 0.28, base_y + 3.05, door_z + 0.16),
					{"name": "WallSignBracket_%02d" % idx, "roughness": 0.70, "tint": Color(0.76, 0.78, 0.86), "cast_shadow": false}
				)
			if has_px_shrine and idx % 5 == 3:
				GlbAssetLoader.mount_uniform_grounded(
					holder, PX_SHRINE_NICHE, 1.05, 0.0, Vector3(cx - 1.1, base_y + 1.38, wall_z + 0.46),
					{"name": "WallShrineNiche_%02d" % idx, "roughness": 0.74, "keep_emissive": true, "emissive_energy": 1.8, "cast_shadow": false}
				)
				var diya := FlickeringLight.new()
				diya.name = "ShrineDiyaGlow_%02d" % idx
				diya.position = Vector3(cx - 1.1, base_y + 1.78, wall_z + 0.86)
				diya.light_color = Color(1.0, 0.58, 0.22)
				diya.base_energy = 1.45
				diya.omni_range = 4.6
				diya.flicker_amplitude = 0.24
				diya.flicker_speed = 4.8
				holder.add_child(diya)
			if has_px_laundry and idx % 3 == 0:
				var laundry_pivot := Node3D.new()
				laundry_pivot.name = "WallLaundryPivot_%02d" % idx
				laundry_pivot.position = Vector3(cx, base_y + 3.85, wall_z + 0.76)
				holder.add_child(laundry_pivot)
				GlbAssetLoader.mount_uniform_grounded(
					laundry_pivot, PX_LAUNDRY_LINE, 1.55, 0.0, Vector3(0.0, -1.35, 0.0),
					{"name": "WallLaundryLine_%02d" % idx, "roughness": 0.86, "tint": Color(0.84, 0.82, 0.86), "cast_shadow": false}
				)
				anim_rig.register_sway(laundry_pivot, 0.065, 1.05, float(idx) * 1.1, Vector3(1.0, 0.0, 0.25))
			elif actual_w >= 4.0 and idx % 4 == 1 and ResourceLoader.exists("res://assets/stage05/s05_hanging_tarp_canopy_34.glb"):
				var tarp_pivot := Node3D.new()
				tarp_pivot.name = "WallTarpAwning_%02d" % idx
				tarp_pivot.position = Vector3(cx, base_y + 3.92, wall_z + 0.74)
				holder.add_child(tarp_pivot)
				GlbAssetLoader.mount_uniform_grounded(
					tarp_pivot, "res://assets/stage05/s05_hanging_tarp_canopy_34.glb", 1.32, 0.0, Vector3(0.0, -1.08, 0.0),
					{"name": "WallTarpCanopy_%02d" % idx, "roughness": 0.84, "tint": Color(0.68, 0.72, 0.80), "cast_shadow": false}
				)
				anim_rig.register_sway(tarp_pivot, 0.032, 1.18, float(idx) * 0.9, Vector3(1.0, 0.0, 0.15))

			# Keep wall roofline low & architectural (NO giant flat black UpperMasonry wall blocking the skyline!)
			var cornice := MeshInstance3D.new()
			cornice.name = "Cornice_%02d" % idx
			cornice.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var cbm := BoxMesh.new()
			cbm.size = Vector3(actual_w + 0.04, 0.26, 0.62 if s01_hero else 0.72)
			cornice.mesh = cbm
			cornice.position = Vector3(cx, base_y + tile_h - 0.06, (wall_vis_z + 0.08) if s01_hero else (wall_z + 0.36))
			cornice.material_override = ledge_mat
			holder.add_child(cornice)
			# Subtle architectural corbel bracket at occasional eaves only (avoiding visual clutter)
			if has_px_corbel and actual_w >= 4.2 and idx % 3 == 0:
				GlbAssetLoader.mount_uniform_grounded(
					holder, PX_CORBEL_LEDGE, 0.68, 0.0,
					Vector3(cx, base_y + tile_h - 0.68, (wall_vis_z + 0.20) if s01_hero else (wall_z + 0.48)),
					{"name": "CorbelLedge_%02d" % idx, "roughness": 0.80, "enable_rim": true, "cast_shadow": false}
				)
		else:
			add_decor_box(
				holder,
				"LakhoriWall_%02d" % idx,
				Vector3(cx, base_y + 2.4, wall_z),
				Vector3(actual_w, 4.8, 0.9),
				tint
			)

static func add_open_vista_parapet(
	parent: Node3D,
	node_name: String,
	start_x: float,
	end_x: float,
	base_y: float = 0.0,
	parapet_z: float = -2.75,
	tint: Color = Color(0.56, 0.44, 0.38),
	opts: Dictionary = {}
) -> Node3D:
	## Low weathered Delhi courtyard parapet wall with flanking stone pillars.
	## Keeps Chotu safely bounded along the rear track while leaving the upper sky completely OPEN
	## so towering Giant Colossi behind the courtyard loom dramatically in full view!
	var holder := Node3D.new()
	holder.name = node_name
	parent.add_child(holder)

	var span := maxf(end_x - start_x, 4.0)
	var cx := (start_x + end_x) * 0.5

	# Solid rear track guard collider aligned flush with the visible parapet wall & pillars (ZERO ghost-walking!)
	var guard := StaticBody3D.new()
	guard.name = "VistaRearGuard"
	guard.collision_layer = 1
	guard.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	guard.position = Vector3(cx, base_y + 3.5, parapet_z + 0.04)
	var gcol := CollisionShape3D.new()
	var gbox := BoxShape3D.new()
	gbox.size = Vector3(span, 8.0, 0.98)
	gcol.shape = gbox
	guard.add_child(gcol)
	holder.add_child(guard)

	var use_s01_stone := bool(opts.get("use_stage01_stone", false))
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.20, 0.16, 0.15) if use_s01_stone else Color(tint.r * 0.42, tint.g * 0.40, tint.b * 0.44)
	stone_mat.roughness = 0.88
	var coping_mat := StandardMaterial3D.new()
	coping_mat.albedo_color = Color(0.28, 0.23, 0.21) if use_s01_stone else Color(tint.r * 0.56, tint.g * 0.52, tint.b * 0.54)
	coping_mat.roughness = 0.74
	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.10, 0.11, 0.14)
	iron_mat.metallic = 0.65
	iron_mat.roughness = 0.48

	# Waist-high stone parapet wall (1.18m high — leaves 9+ meters of clear vista above!)
	var wall := MeshInstance3D.new()
	wall.name = "ParapetWall"
	var wbm := BoxMesh.new()
	wbm.size = Vector3(span, 1.18, 0.55)
	wall.mesh = wbm
	wall.position = Vector3(cx, base_y + 0.59, parapet_z)
	wall.material_override = stone_mat
	holder.add_child(wall)

	var coping := MeshInstance3D.new()
	coping.name = "ParapetCoping"
	var cbm := BoxMesh.new()
	cbm.size = Vector3(span + 0.2, 0.16, 0.72)
	coping.mesh = cbm
	coping.position = Vector3(cx, base_y + 1.24, parapet_z)
	coping.material_override = coping_mat
	holder.add_child(coping)

	# Low broken wrought-iron railing pickets along the parapet top for eerie silhouette depth
	var rail := MeshInstance3D.new()
	rail.name = "TopIronRail"
	var rbm := BoxMesh.new()
	rbm.size = Vector3(span, 0.06, 0.06)
	rail.mesh = rbm
	rail.position = Vector3(cx, base_y + 1.78, parapet_z)
	rail.material_override = iron_mat
	holder.add_child(rail)

	var picket_x := start_x + 1.0
	var p_idx := 0
	while picket_x < end_x - 0.8:
		var picket := MeshInstance3D.new()
		picket.name = "Picket_%02d" % p_idx
		var pkm := CylinderMesh.new()
		pkm.top_radius = 0.022
		pkm.bottom_radius = 0.024
		pkm.height = 0.52
		picket.mesh = pkm
		picket.position = Vector3(picket_x, base_y + 1.54, parapet_z)
		picket.material_override = iron_mat
		holder.add_child(picket)
		picket_x += 1.65
		p_idx += 1

	# Reserve px_mossy_stone_corbel_ledge_34.glb strictly for the tall flanking end-pillars (clean unobstructed parapet!)
	const PX_CORBEL := "res://assets/parallax/px_mossy_stone_corbel_ledge_34.glb"
	var has_corbel := ResourceLoader.exists(PX_CORBEL)

	# Framing sandstone end-pillars where the full Lakhori brick wall resumes
	var has_lakhori_wall := ResourceLoader.exists(GLB_LAKHORI_WALL)
	for side_x in [start_x + 0.45, end_x - 0.45]:
		var side_tag := "L" if side_x < cx else "R"
		if use_s01_stone and has_lakhori_wall:
			GlbAssetLoader.mount_box_fitted(
				holder, GLB_LAKHORI_WALL, Vector3(1.10, 3.75, 0.72), 0.0,
				Vector3(side_x, base_y - 0.04, parapet_z),
				{"name": "VistaPillar_%s" % side_tag, "align_bottom": true, "roughness": 0.82, "tint": Color(0.76, 0.70, 0.66), "cast_shadow": false}
			)
		else:
			var pillar := MeshInstance3D.new()
			pillar.name = "VistaPillar_%s" % side_tag
			var plm := BoxMesh.new()
			plm.size = Vector3(0.95, 3.6, 0.92)
			pillar.mesh = plm
			pillar.position = Vector3(side_x, base_y + 1.8, parapet_z)
			pillar.material_override = stone_mat
			holder.add_child(pillar)

			var cap := MeshInstance3D.new()
			cap.name = "VistaPillarCap_%s" % side_tag
			var capm := BoxMesh.new()
			capm.size = Vector3(1.22, 0.24, 1.18)
			cap.mesh = capm
			cap.position = Vector3(side_x, base_y + 3.68, parapet_z)
			cap.material_override = coping_mat
			holder.add_child(cap)
		if has_corbel:
			GlbAssetLoader.mount_uniform_grounded(
				holder, PX_CORBEL, 0.92, 0.0, Vector3(side_x, base_y + 2.95, parapet_z + 0.34),
				{"name": "VistaPillarCorbel_%s" % side_tag, "roughness": 0.80, "enable_rim": true, "cast_shadow": false}
			)
	return holder

static func add_alley_atmosphere_dressing(
	parent: Node3D,
	start_x: float,
	end_x: float,
	base_y: float = 0.0,
	include_fg_posts: bool = true
) -> void:
	## Adds Old Delhi sagging overhead monsoon cables & subtle foreground parallax silhouettes (Z = +2.85).
	var holder := Node3D.new()
	holder.name = "AlleyAtmosphereDressing"
	parent.add_child(holder)

	var wire_mat := StandardMaterial3D.new()
	wire_mat.albedo_color = Color(0.06, 0.07, 0.09)
	wire_mat.roughness = 0.5
	var fg_mat := StandardMaterial3D.new()
	fg_mat.albedo_color = Color(0.05, 0.06, 0.09)
	fg_mat.roughness = 0.85

	# Sagging Old Delhi overhead power cables divided into natural catenary pole-to-pole spans
	var span_len := 18.0
	var sx := start_x
	var span_idx := 0
	while sx < end_x:
		var ex := minf(sx + span_len, end_x)
		var seg_span := maxf(ex - sx, 4.0)
		var segs := 6
		for w in range(3):
			var base_wy := base_y + 4.45 + float(w) * 0.40
			var wz := -2.05 + float(w) * 1.48
			var sag := 0.38 + float(w) * 0.10
			for s in range(segs):
				var t0 := float(s) / float(segs)
				var t1 := float(s + 1) / float(segs)
				var x0 := lerpf(sx, ex, t0)
				var x1 := lerpf(sx, ex, t1)
				var y0 := base_wy - 4.0 * sag * t0 * (1.0 - t0)
				var y1 := base_wy - 4.0 * sag * t1 * (1.0 - t1)
				var p0 := Vector3(x0, y0, wz)
				var p1 := Vector3(x1, y1, wz)
				var seg_vec := p1 - p0
				var seg_len := seg_vec.length()
				if seg_len < 0.05:
					continue
				var wire := MeshInstance3D.new()
				wire.name = "Cable_%d_%d_%d" % [span_idx, w, s]
				var cm := CylinderMesh.new()
				cm.top_radius = 0.016
				cm.bottom_radius = 0.016
				cm.height = seg_len + 0.02
				wire.mesh = cm
				wire.position = (p0 + p1) * 0.5
				wire.rotation_degrees = Vector3(0.0, 0.0, rad_to_deg(atan2(seg_vec.y, seg_vec.x)) - 90.0)
				wire.material_override = wire_mat
				wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				holder.add_child(wire)
		sx += span_len
		span_idx += 1

	# Hardcoded FgArchJamb/FgArchEave BoxMesh pillars removed per improvement_v1.md so no vertical slabs slice across play_start lenses
	var _unused_fg_flag := include_fg_posts
	if _unused_fg_flag:
		pass

static func add_haveli_beacon_landmark(
	parent: Node3D,
	pos: Vector3,
	target_height: float = 5.4,
	yaw_deg: float = 0.0
) -> Node3D:
	var holder := Node3D.new()
	holder.name = "HaveliBeaconWindow"
	holder.position = pos

	# Anchor every HaveliBeaconWindow onto a real grounded 3-story Haveli facade so ZERO beacons float in sky!
	const BEACON_HAVELI_GLB := "res://assets/parallax/px_haveli_jharokha_facade_34.glb"
	const BEACON_UPPER_GLB := "res://assets/stage06/s06_upper_colonial_facade_34.glb"
	var support_h := maxf(pos.y + target_height * 0.85, 9.6)
	var support_glb := BEACON_HAVELI_GLB if ResourceLoader.exists(BEACON_HAVELI_GLB) else BEACON_UPPER_GLB
	if ResourceLoader.exists(support_glb):
		GlbAssetLoader.mount_uniform_grounded(
			holder, support_glb, support_h, yaw_deg,
			Vector3(0.0, -pos.y - 0.5, -1.65),
			{"name": "BeaconSupportHaveli", "roughness": 0.86, "tint": Color(0.56, 0.62, 0.74), "cast_shadow": false}
		)

	if ResourceLoader.exists(GLB_HAVELI_BEACON):
		GlbAssetLoader.mount_uniform_grounded(
			holder,
			GLB_HAVELI_BEACON,
			target_height,
			yaw_deg,
			Vector3.ZERO,
			{
				"name": "BeaconGlb",
				"roughness": 0.45,
				"keep_emissive": true,
				"emissive_energy": 1.45,
			}
		)
	else:
		add_decor_box(holder, "BeaconFallback", Vector3(0.0, target_height * 0.5, 0.0), Vector3(3.0, target_height, 1.0), Color(1.0, 0.67, 0.27), "", true)

	var glow := FlickeringLight.new()
	glow.name = "HaveliBeaconGlow"
	glow.position = Vector3(0.0, target_height * 0.52, 1.4)
	glow.light_color = Color(1.0, 0.70, 0.28)
	glow.base_energy = 5.5
	glow.flicker_amplitude = 0.4
	glow.flicker_speed = 2.6
	glow.omni_range = 24.0
	holder.add_child(glow)

	if ResourceLoader.exists("res://game/assets/vfx/volumetric_light_shaft.gdshader"):
		var ray := MeshInstance3D.new()
		ray.name = "HaveliGodRayShaft"
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.15
		cyl.bottom_radius = 4.6
		cyl.height = 12.0
		cyl.radial_segments = 16
		ray.mesh = cyl
		ray.position = Vector3(0.0, target_height * 0.45 - 3.2, 4.6)
		ray.rotation_degrees = Vector3(48.0, 0.0, 0.0)
		ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rmat := ShaderMaterial.new()
		rmat.shader = load("res://game/assets/vfx/volumetric_light_shaft.gdshader")
		rmat.set_shader_parameter("shaft_color", Color(1.0, 0.72, 0.30, 1.0))
		rmat.set_shader_parameter("intensity", 0.28)
		rmat.set_shader_parameter("dust_speed", 0.48)
		ray.material_override = rmat
		holder.add_child(ray)

	var spot := SpotLight3D.new()
	spot.name = "HaveliBeaconSpot"
	spot.position = Vector3(0.0, target_height * 0.55, 1.2)
	spot.rotation_degrees = Vector3(-38.0, 0.0, 0.0)
	spot.light_color = Color(1.0, 0.74, 0.34)
	spot.light_energy = 7.5
	spot.spot_range = 24.0
	spot.spot_angle = 42.0
	spot.shadow_enabled = false
	holder.add_child(spot)

	parent.add_child(holder)
	return holder

static func add_glb_prop(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	glb_path: String,
	target_height: float,
	yaw_deg: float = 0.0,
	opts: Dictionary = {}
) -> Node3D:
	# ALL world GLB props have solid collision by default (zero ghost-walking!) unless explicitly marked no_collision: true
	var wants_solid := not bool(opts.get("no_collision", false))
	var root_node: Node3D
	if wants_solid:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
		root_node = body
	else:
		root_node = Node3D.new()

	root_node.name = node_name
	root_node.position = pos

	var mount := Node3D.new()
	mount.name = "ModelMount"
	mount.set_meta("glb_slot", glb_path)
	root_node.add_child(mount)

	var model: Node3D = null
	if ResourceLoader.exists(glb_path):
		if opts.has("box_size"):
			model = GlbAssetLoader.mount_box_fitted(mount, glb_path, opts["box_size"] as Vector3, yaw_deg, opts.get("model_offset", Vector3.ZERO) as Vector3, opts)
		else:
			model = GlbAssetLoader.mount_uniform_grounded(mount, glb_path, target_height, yaw_deg, opts.get("model_offset", Vector3.ZERO) as Vector3, opts)

	if model == null:
		var fallback := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = opts.get("box_size", Vector3(target_height, target_height, target_height)) as Vector3
		fallback.mesh = bm
		fallback.position = Vector3(0.0, bm.size.y * 0.5, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = opts.get("fallback_color", Color(0.32, 0.28, 0.25)) as Color
		fallback.material_override = mat
		root_node.add_child(fallback)

	if wants_solid:
		if bool(opts.get("fit_solid_to_aabb", false)) and model != null:
			# Exact visual AABB box collider so Chotu can NEVER walk inside solid shops/stalls/vehicles
			var aabb := GlbAssetLoader.compute_local_aabb(mount)
			var margin_xz := float(opts.get("solid_margin_xz", 0.94))
			var margin_y := float(opts.get("solid_margin_y", 0.96))
			var col := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = Vector3(
				maxf(aabb.size.x * margin_xz, 0.30),
				maxf(aabb.size.y * margin_y, 0.30),
				maxf(aabb.size.z * margin_xz, 0.30)
			)
			col.position = aabb.get_center()
			col.shape = shape
			root_node.add_child(col)
		elif opts.has("solid_size"):
			var col := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			var sz := opts["solid_size"] as Vector3
			shape.size = sz
			col.position = opts.get("solid_offset", Vector3(0.0, sz.y * 0.5, 0.0)) as Vector3
			col.shape = shape
			root_node.add_child(col)
		elif model != null:
			# Silhouette-accurate Jolt convex mesh colliders eliminate invisible box-corner walls!
			var built := GlbAssetLoader.build_mesh_colliders(root_node as CollisionObject3D, mount, opts)
			if built <= 0:
				var col := CollisionShape3D.new()
				var shape := BoxShape3D.new()
				var aabb := GlbAssetLoader.compute_local_aabb(mount)
				var margin_xz := float(opts.get("solid_margin_xz", 0.88))
				shape.size = Vector3(
					maxf(aabb.size.x * margin_xz, 0.26),
					maxf(aabb.size.y * 0.94, 0.26),
					maxf(aabb.size.z * margin_xz, 0.26)
				)
				col.position = aabb.get_center()
				col.shape = shape
				root_node.add_child(col)
		else:
			var col := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			var fsz := opts.get("box_size", Vector3(target_height, target_height, target_height)) as Vector3
			shape.size = fsz
			col.position = Vector3(0.0, fsz.y * 0.5, 0.0)
			col.shape = shape
			root_node.add_child(col)

	parent.add_child(root_node)
	return root_node

static func add_glb_crawlspace(
	parent: Node3D,
	node_name: String,
	center_x: float,
	floor_y: float,
	width_x: float,
	clearance_y: float,
	roof_h: float,
	glb_path: String,
	yaw_deg: float = 0.0,
	entry_sfx: String = "",
	opts: Dictionary = {}
) -> Node3D:
	# Mount visual GLB FIRST so we measure its real AABB and build exact, zero-invisible-wall colliders!
	var visual := Node3D.new()
	visual.name = node_name + "_Visual"
	var ground_at_floor := bool(opts.get("ground_at_floor", false))
	var lower_glb_pre := glb_path.to_lower()
	var is_auto_rickshaw := lower_glb_pre.contains("auto_rickshaw")
	var lift_y := float(opts.get("visual_y_offset", 0.0))
	if is_auto_rickshaw and ground_at_floor:
		# s02_delhi_auto_rickshaw_34.glb front wheel sits ~5.6cm higher than rear tires:
		# pitch nose down slightly & settle rubber contact patches firmly onto wet cobbles!
		lift_y -= 0.036
		var nose_sign := 1.0 if yaw_deg >= 0.0 else -1.0
		visual.rotation_degrees.z = -1.75 * nose_sign
	var visual_y := (floor_y + lift_y) if ground_at_floor else (floor_y + clearance_y + lift_y)
	var visual_z := float(opts.get("visual_z", -0.18))
	visual.position = Vector3(center_x, visual_y, visual_z)

	var mount := Node3D.new()
	mount.name = "ModelMount"
	mount.set_meta("glb_slot", glb_path)
	visual.add_child(mount)

	var mounted: Node3D = null
	if ResourceLoader.exists(glb_path):
		var repeat_x := int(opts.get("repeat_x", 1))
		if repeat_x > 1:
			var step_x := width_x / float(repeat_x)
			var target_h := float(opts.get("target_height", roof_h + 0.12))
			for r in range(repeat_x):
				var lx := -width_x * 0.5 + step_x * (float(r) + 0.5)
				mounted = GlbAssetLoader.mount_uniform_grounded(mount, glb_path, target_h, yaw_deg, Vector3(lx, 0.0, 0.0), opts)
		elif opts.has("box_size"):
			mounted = GlbAssetLoader.mount_box_fitted(mount, glb_path, opts["box_size"] as Vector3, yaw_deg, Vector3.ZERO, opts)
		else:
			var target_h := float(opts.get("target_height", roof_h + (clearance_y if ground_at_floor else 0.1)))
			mounted = GlbAssetLoader.mount_uniform_grounded(mount, glb_path, target_h, yaw_deg, Vector3.ZERO, opts)

	var real_w := width_x
	var measured_raw_w := width_x
	var real_roof_h := roof_h
	var real_z_depth := 1.50
	var center_offset_x := 0.0
	var center_offset_z := 0.0
	if mounted != null:
		var measured := GlbAssetLoader.compute_local_aabb(mount)
		if measured.size.x > 0.25:
			measured_raw_w = measured.size.x
			# Never let the roof collider protrude wider than the visible cover mesh!
			real_w = clampf(minf(width_x, measured.size.x * 0.86), 0.78, width_x)
			center_offset_x = measured.get_center().x
		if opts.has("roof_top_y_override"):
			var seat_top_world := floor_y + float(opts["roof_top_y_override"])
			real_roof_h = maxf(seat_top_world - (floor_y + clearance_y), 0.16)
		elif measured.size.y > 0.25:
			var top_world := visual_y + measured.end.y
			real_roof_h = maxf(top_world - (floor_y + clearance_y), 0.50)
		if measured.size.z > 0.25:
			real_z_depth = clampf(measured.size.z * 0.86, 1.05, 1.88)
			center_offset_z = measured.get_center().z
	else:
		var fallback := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(width_x, roof_h, 1.70)
		fallback.mesh = bm
		fallback.position = Vector3(0.0, roof_h * 0.5, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = opts.get("fallback_color", Color(0.22, 0.30, 0.32)) as Color
		fallback.material_override = mat
		visual.add_child(fallback)

	# Grounded mossy Lakhori brick piers tucked cleanly behind the Z = 0.0 crawl lane WITH solid StaticBody3D colliders
	# so shutters never float AND Chotu NEVER ghost-walks through support masonry!
	if bool(opts.get("add_support_piers", false)):
		var pier_h := maxf(visual_y - floor_y + 0.12, 0.32)
		var pier_mat := StandardMaterial3D.new()
		pier_mat.albedo_color = Color(0.26, 0.17, 0.14)
		pier_mat.roughness = 0.90
		var cap_mat := StandardMaterial3D.new()
		cap_mat.albedo_color = Color(0.18, 0.21, 0.16)
		cap_mat.roughness = 0.92
		var pier_z := center_offset_z - maxf(real_z_depth * 0.46, 0.62)
		for sx: float in [-1.0, 1.0]:
			var ptag := "L" if sx < 0.0 else "R"
			var px_local: float = center_offset_x + sx * (real_w * 0.44)
			var pier_body := StaticBody3D.new()
			pier_body.name = "SupportPierBody_%s" % ptag
			pier_body.collision_layer = 1
			pier_body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
			pier_body.position = Vector3(px_local, -pier_h * 0.5 + 0.06, pier_z)
			var pcol := CollisionShape3D.new()
			var pbox := BoxShape3D.new()
			pbox.size = Vector3(0.46, pier_h + 0.08, 0.62)
			pcol.shape = pbox
			pier_body.add_child(pcol)
			visual.add_child(pier_body)

			var pier := MeshInstance3D.new()
			pier.name = "SupportPier_%s" % ptag
			var pm := BoxMesh.new()
			pm.size = Vector3(0.42, pier_h, 0.58)
			pier.mesh = pm
			pier.position = Vector3(px_local, -pier_h * 0.5 + 0.06, pier_z)
			pier.material_override = pier_mat
			visual.add_child(pier)

			var cap := MeshInstance3D.new()
			cap.name = "SupportPierCap_%s" % ptag
			var cm := BoxMesh.new()
			cm.size = Vector3(0.48, 0.08, 0.64)
			cap.mesh = cm
			cap.position = Vector3(px_local, 0.04, pier_z)
			cap.material_override = cap_mat
			visual.add_child(cap)
	parent.add_child(visual)

	# Upper solid obstacle centered tightly on the visible mesh Z footprint (zero floating invisible ceilings in 4D zones!)
	var roof_depth := clampf(real_z_depth, 1.05, 1.92)
	var roof_center_z := visual_z + center_offset_z
	var roof := StaticBody3D.new()
	roof.name = node_name + "_Roof"
	roof.collision_layer = 1
	roof.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	roof.position = Vector3(center_x + center_offset_x, floor_y + clearance_y + real_roof_h * 0.5, roof_center_z)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(real_w, real_roof_h, roof_depth)
	col.shape = shape
	roof.add_child(col)
	parent.add_child(roof)

	var zone := CrawlspaceZone.new()
	zone.name = node_name + "_Zone"
	zone.entry_sfx_id = entry_sfx
	zone.position = Vector3(center_x + center_offset_x, floor_y + clearance_y * 0.5, roof_center_z)
	var zcol := CollisionShape3D.new()
	var zbox := BoxShape3D.new()
	zbox.size = Vector3(maxf(real_w - 0.10, 0.68), clearance_y, roof_depth)
	zcol.shape = zbox
	zone.add_child(zcol)
	parent.add_child(zone)

	# Physical solid front & rear wheel colliders for Auto-Rickshaws aligned to the actual GLB axles!
	# Chotu must step laterally left/right around the front wheel like a real human (via 4D W/S or natural shoulder sidestep).
	var lower_glb := glb_path.to_lower()
	var wants_wheels := bool(opts.get("vehicle_wheels", lower_glb.contains("auto_rickshaw")))
	if wants_wheels:
		var front_sign := 1.0 if yaw_deg >= 0.0 else -1.0
		var front_wheel_x := center_x + center_offset_x + front_sign * maxf(measured_raw_w * 0.415, 1.10)
		var front_wheel := StaticBody3D.new()
		front_wheel.name = node_name + "_FrontWheel"
		front_wheel.add_to_group("vehicle_wheel")
		front_wheel.collision_layer = 1
		front_wheel.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
		front_wheel.position = Vector3(front_wheel_x, floor_y + clearance_y * 0.52, roof_center_z)
		var fw_col := CollisionShape3D.new()
		var fw_box := BoxShape3D.new()
		fw_box.size = Vector3(0.46, clearance_y + 0.06, 0.30)
		fw_col.shape = fw_box
		front_wheel.add_child(fw_col)
		parent.add_child(front_wheel)

		# Rear left & right tires flanking the wide open underside chassis crawl tunnel
		var rear_wheel_x := center_x + center_offset_x - front_sign * maxf(measured_raw_w * 0.355, 0.98)
		var rear_half_z := clampf(roof_depth * 0.42, 0.52, 0.78)
		for side_z in [-1.0, 1.0]:
			var rw := StaticBody3D.new()
			rw.name = "%s_RearWheel_%s" % [node_name, "L" if side_z < 0.0 else "R"]
			rw.add_to_group("vehicle_wheel")
			rw.collision_layer = 1
			rw.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
			rw.position = Vector3(rear_wheel_x, floor_y + clearance_y * 0.52, roof_center_z + side_z * rear_half_z)
			var rw_col := CollisionShape3D.new()
			var rw_box := BoxShape3D.new()
			rw_box.size = Vector3(0.48, clearance_y + 0.06, 0.24)
			rw_col.shape = rw_box
			rw.add_child(rw_col)
			parent.add_child(rw)

	return visual

static func add_smooth_step_ramp(
	parent: Node3D,
	node_name: String,
	start_x: float,
	end_x: float,
	start_y: float,
	end_y: float,
	depth_z: float = 3.2,
	flat_top_end_x: float = NAN
) -> StaticBody3D:
	## Smooth collision-only wedge ramp beneath stone stairs with optional flat top-landing plateau so Chotu never snags or sinks.
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	var hz := depth_z * 0.5
	var base_y := minf(start_y, end_y) - 0.35
	var dir_sign := 1.0 if end_x >= start_x else -1.0
	var top_ext_x := flat_top_end_x if not is_nan(flat_top_end_x) else (end_x + dir_sign * 0.12)
	var shape := ConvexPolygonShape3D.new()
	shape.points = PackedVector3Array([
		Vector3(start_x, base_y, -hz),
		Vector3(start_x, base_y, hz),
		Vector3(top_ext_x, base_y, -hz),
		Vector3(top_ext_x, base_y, hz),
		Vector3(start_x, start_y, -hz),
		Vector3(start_x, start_y, hz),
		Vector3(end_x, end_y, -hz),
		Vector3(end_x, end_y, hz),
		Vector3(top_ext_x, end_y, -hz),
		Vector3(top_ext_x, end_y, hz),
	])
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	parent.add_child(body)
	return body

static func add_glb_push_crate(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	min_x: float,
	max_x: float,
	glb_path: String = "res://assets/stage02/s02_raddi_push_crate_34.glb"
) -> InteractableProp:
	var crate := InteractableProp.new()
	crate.name = node_name
	crate.position = pos
	crate.min_x_limit = min_x
	crate.max_x_limit = max_x
	crate.mass = 12.0

	var mount := Node3D.new()
	mount.name = "ModelMount"
	mount.set_meta("glb_slot", glb_path)
	crate.add_child(mount)

	var crate_h := 0.96
	var crate_w := 0.98
	var crate_d := 0.98
	var mounted: Node3D = null
	if ResourceLoader.exists(glb_path):
		mounted = GlbAssetLoader.mount_uniform_grounded(
			mount,
			glb_path,
			crate_h,
			0.0,
			Vector3(0.0, -crate_h * 0.5, 0.0),
			{
				"name": "CrateGlb",
				"roughness": 0.72,
				"enable_rim": true,
			}
		)
		if mounted != null:
			var aabb := GlbAssetLoader.compute_local_aabb(mount)
			if aabb.size.x > 0.25:
				crate_w = clampf(aabb.size.x * 0.88, 0.74, 1.24)
			if aabb.size.z > 0.25:
				crate_d = clampf(aabb.size.z * 0.88, 0.74, 1.24)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(crate_w, crate_h, crate_d)
	col.shape = box
	crate.add_child(col)

	if mounted == null:
		var mesh := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(crate_w, crate_h, crate_d)
		mesh.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.45, 0.31, 0.19)
		mesh.material_override = mat
		crate.add_child(mesh)

	parent.add_child(crate)
	return crate

static func add_inspectable_clue(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	label: String,
	whisper_text: String,
	glb_path: String,
	target_height: float,
	yaw_deg: float = 0.0,
	opts: Dictionary = {}
) -> InspectableClueProp:
	var prop := InspectableClueProp.new()
	prop.name = node_name
	prop.position = pos
	prop.clue_id = String(opts.get("clue_id", node_name))
	prop.interact_label = label
	prop.inspected_label = String(opts.get("inspected_label", label))
	prop.whisper_text = whisper_text
	prop.whisper_duration = float(opts.get("whisper_duration", 4.6))
	prop.interact_sfx_id = String(opts.get("sfx_id", "sfx_ui_menu_select_oneshot"))
	var emits_noise := bool(opts.get("emits_noise", false))
	prop.noise_on_interact = float(opts.get("noise_intensity", 0.45)) if emits_noise else 0.0
	prop.noise_radius = float(opts.get("noise_radius", 10.0))
	prop.one_shot_pulse_light = not bool(opts.get("one_shot", false))
	prop.highlight_color = opts.get("highlight_color", Color(1.0, 0.68, 0.28)) as Color
	prop.highlight_energy = float(opts.get("highlight_energy", 0.9))

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = opts.get("trigger_size", Vector3(2.2, 2.0, 2.4)) as Vector3
	col.shape = box
	col.position = opts.get("trigger_offset", Vector3(0.0, 0.7, 0.0)) as Vector3
	prop.add_child(col)

	if not bool(opts.get("no_light", false)) and prop.highlight_energy > 0.01:
		var accent := FlickeringLight.new()
		accent.name = "AccentLight"
		accent.position = opts.get("light_offset", Vector3(0.0, minf(target_height * 0.8 + 0.25, 1.4), 0.45)) as Vector3
		accent.light_color = prop.highlight_color
		accent.base_energy = prop.highlight_energy
		accent.light_energy = prop.highlight_energy
		accent.omni_range = 3.2
		accent.flicker_amplitude = 0.16
		accent.flicker_speed = 3.2
		prop.add_child(accent)

	if not glb_path.is_empty() and ResourceLoader.exists(glb_path):
		var mount_prop := Node3D.new()
		mount_prop.name = "ModelMount"
		prop.add_child(mount_prop)
		var m_inst := GlbAssetLoader.mount_uniform_grounded(
			mount_prop,
			glb_path,
			target_height,
			yaw_deg,
			opts.get("model_offset", Vector3.ZERO) as Vector3,
			opts
		)
		if not bool(opts.get("no_collision", false)) and m_inst != null:
			var sbody := StaticBody3D.new()
			sbody.name = "SolidPropCollider"
			sbody.collision_layer = 1
			sbody.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
			var aabb := GlbAssetLoader.compute_local_aabb(mount_prop)
			var scol := CollisionShape3D.new()
			var sbox := BoxShape3D.new()
			sbox.size = Vector3(maxf(aabb.size.x * 0.90, 0.28), maxf(aabb.size.y * 0.94, 0.28), maxf(aabb.size.z * 0.88, 0.24))
			scol.position = aabb.get_center()
			scol.shape = sbox
			sbody.add_child(scol)
			prop.add_child(sbody)

	parent.add_child(prop)
	return prop

static func add_camera_zone(
	parent: Node3D,
	zone_id: String,
	pos: Vector3,
	size: Vector3,
	offset: Vector3,
	fov: float = 40.0,
	pitch: float = -6.0
) -> CameraZone3D:
	var cz := CameraZone3D.new()
	cz.name = zone_id
	cz.zone_id = zone_id
	cz.position = pos
	cz.camera_offset = offset
	cz.camera_fov = fov
	cz.camera_pitch = pitch
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	cz.add_child(col)
	parent.add_child(cz)
	return cz

static func add_solid_box(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size: Vector3,
	color: Color,
	glb_slot: String = "",
	use_wet_shader: bool = false
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	body.position = pos

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)

	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "GrayboxMesh"
	var bm := BoxMesh.new()
	bm.size = size
	mesh_inst.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	# Damp monsoon stone sheen when flagged wet, without painting standing water across the entire walkway
	mat.roughness = 0.48 if use_wet_shader else 0.72
	mat.metallic = 0.06 if use_wet_shader else 0.0
	mesh_inst.material_override = mat
	body.add_child(mesh_inst)

	if not glb_slot.is_empty():
		var mount := Node3D.new()
		mount.name = "ModelMount"
		mount.set_meta("glb_slot", glb_slot)
		body.add_child(mount)

	parent.add_child(body)
	return body

static func add_decor_box(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size: Vector3,
	color: Color,
	glb_slot: String = "",
	emissive: bool = false
) -> Node3D:
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = pos

	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "GrayboxMesh"
	var bm := BoxMesh.new()
	bm.size = size
	mesh_inst.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.68
	if emissive:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 2.4
	mesh_inst.material_override = mat
	holder.add_child(mesh_inst)

	if not glb_slot.is_empty():
		var mount := Node3D.new()
		mount.name = "ModelMount"
		mount.set_meta("glb_slot", glb_slot)
		holder.add_child(mount)

	parent.add_child(holder)
	return holder

static func add_crawlspace(
	parent: Node3D,
	node_name: String,
	center_x: float,
	floor_y: float,
	width_x: float,
	clearance_y: float,
	roof_h: float,
	color: Color,
	glb_slot: String,
	entry_sfx: String = ""
) -> void:
	# Upper solid obstacle blocking standing capsule (1.0u) while admitting crouch (0.55u)
	add_solid_box(
		parent,
		node_name + "_Roof",
		Vector3(center_x, floor_y + clearance_y + roof_h * 0.5, 0.0),
		Vector3(width_x, roof_h, 2.2),
		color,
		glb_slot
	)
	var zone := CrawlspaceZone.new()
	zone.name = node_name + "_Zone"
	zone.entry_sfx_id = entry_sfx
	zone.position = Vector3(center_x, floor_y + clearance_y * 0.5, 0.0)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width_x, clearance_y, 2.0)
	col.shape = box
	zone.add_child(col)
	parent.add_child(zone)

static func add_puddle(parent: Node3D, node_name: String, center_x: float, floor_y: float, width_x: float) -> void:
	var zone := PuddleZone.new()
	zone.name = node_name
	zone.position = Vector3(center_x, floor_y + 0.008, 0.0)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width_x, 0.24, 1.45)
	col.shape = box
	col.position = Vector3(0.0, 0.08, 0.0)
	zone.add_child(col)

	# Soft organically feathered flat rainwater puddle (zero chunky blue rectangles!)
	var mesh := MeshInstance3D.new()
	var pm := QuadMesh.new()
	pm.size = Vector2(width_x, 1.38)
	mesh.mesh = pm
	mesh.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if ResourceLoader.exists("res://game/assets/vfx/wet_walkway_water.gdshader"):
		var smat := ShaderMaterial.new()
		smat.shader = load("res://game/assets/vfx/wet_walkway_water.gdshader")
		smat.set_shader_parameter("base_color", Color(0.032, 0.052, 0.078))
		smat.set_shader_parameter("wetness", 0.86)
		smat.set_shader_parameter("puddle_level", 0.62)
		smat.set_shader_parameter("edge_feather", true)
		mesh.material_override = smat
		mesh.add_to_group("wet_surface_vfx")
	else:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.04, 0.06, 0.09, 0.56)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.06
		mesh.material_override = mat
	zone.add_child(mesh)
	parent.add_child(zone)

static func add_checkpoint(parent: Node3D, cp_id: String, stage_id: int, pos: Vector3) -> void:
	var cp := CheckpointZone.new()
	cp.name = cp_id
	cp.checkpoint_id = cp_id
	cp.stage_id = stage_id
	cp.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.5, 3.0, 2.4)
	col.shape = box
	cp.add_child(col)
	parent.add_child(cp)

static func add_kill_pit(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, cause: StringName) -> void:
	var pit := KillPitZone.new()
	pit.name = node_name
	pit.cause_tag = cause
	pit.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	pit.add_child(col)

	var water := MeshInstance3D.new()
	water.name = "TorrentWaterSurface"
	var bm := BoxMesh.new()
	bm.size = Vector3(size.x + 0.55, 0.24, size.z + 1.1)
	water.mesh = bm
	# Position water clearly visible inside the gutter chasm so road ends & rushing floodwater read unmistakably!
	water.position = Vector3(0.0, size.y * 0.34, 0.05)
	if ResourceLoader.exists("res://game/assets/vfx/gutter_torrent_water.gdshader"):
		var smat := ShaderMaterial.new()
		smat.shader = load("res://game/assets/vfx/gutter_torrent_water.gdshader")
		water.material_override = smat
	pit.add_child(water)

	# Dedicated shadowless cool moonlight reflection glow illuminating the rushing torrent & flanking stone road lips
	var water_glow := OmniLight3D.new()
	water_glow.name = "WaterSurfaceReflectionLight"
	water_glow.position = Vector3(0.0, size.y * 0.5 + 0.42, 0.65)
	water_glow.light_color = Color(0.58, 0.80, 0.98)
	water_glow.light_energy = 1.95
	water_glow.omni_range = clampf(size.x * 0.85, 5.2, 22.0)
	water_glow.omni_attenuation = 1.15
	water_glow.shadow_enabled = false
	pit.add_child(water_glow)

	# Continuous monsoon gutter foam spray rising from rushing storm water
	var foam := GPUParticles3D.new()
	foam.name = "VFX_GutterFoamTorrent"
	foam.position = Vector3(0.0, size.y * 0.34 + 0.18, 0.05)
	foam.amount = clampi(int(size.x * 10.0), 18, 64)
	foam.lifetime = 0.72
	foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var f_pm := ParticleProcessMaterial.new()
	f_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	f_pm.emission_box_extents = Vector3(size.x * 0.46, 0.06, size.z * 0.38)
	f_pm.direction = Vector3(0.20, 1.0, 0.30)
	f_pm.spread = 42.0
	f_pm.initial_velocity_min = 0.75
	f_pm.initial_velocity_max = 1.85
	f_pm.gravity = Vector3(0.0, -4.5, 0.0)
	f_pm.scale_min = 0.72
	f_pm.scale_max = 1.35
	f_pm.color = Color(0.84, 0.92, 1.0, 0.78)
	foam.process_material = f_pm
	var f_qm := QuadMesh.new()
	f_qm.size = Vector2(0.075, 0.075)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var f_sh := ShaderMaterial.new()
		f_sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		f_sh.set_shader_parameter("tint_color", Vector3(0.84, 0.92, 1.0))
		f_sh.set_shader_parameter("opacity", 0.76)
		f_sh.set_shader_parameter("softness", 2.4)
		f_sh.set_shader_parameter("hot_core", 0.32)
		f_qm.material = f_sh
	else:
		var f_mat := StandardMaterial3D.new()
		f_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		f_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		f_mat.albedo_color = Color(0.84, 0.92, 1.0, 0.74)
		f_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		f_qm.material = f_mat
	foam.draw_pass_1 = f_qm
	pit.add_child(foam)

	parent.add_child(pit)

static func add_push_crate(parent: Node3D, node_name: String, pos: Vector3, min_x: float, max_x: float) -> InteractableProp:
	return add_glb_push_crate(parent, node_name, pos, min_x, max_x)

static func add_steam_and_valve(parent: Node3D, steam_pos: Vector3, valve_pos: Vector3, continuous: bool, valve_glb_path: String = "", floor_y: float = INF) -> void:
	var hazard := SteamHazard.new()
	hazard.name = "SteamHazard"
	hazard.is_continuous = continuous
	hazard.position = steam_pos
	var hcol := CollisionShape3D.new()
	var hbox := BoxShape3D.new()
	# Lethal core fits tightly inside the visible hot plume so outer mist never unfairly kills Chotu!
	hbox.size = Vector3(1.15, 2.25, 1.30)
	hcol.shape = hbox
	hazard.add_child(hcol)

	var sv := MeshInstance3D.new()
	sv.name = "SteamVisual"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.62
	cyl.height = 2.6
	sv.mesh = cyl
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.86, 0.91, 0.96, 0.28)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sv.material_override = smat
	hazard.add_child(sv)
	parent.add_child(hazard)

	var resolved_floor_y := floor_y if not is_inf(floor_y) else maxf(0.0, valve_pos.y - 1.45)
	if valve_pos.y > 2.5 and is_inf(floor_y):
		resolved_floor_y = maxf(2.90, valve_pos.y - 1.45)
	var pipe_drop := clampf(valve_pos.y - resolved_floor_y, 0.85, 2.60)

	var valve := SteamValve.new()
	valve.name = "SteamValve"
	valve.position = valve_pos
	valve.floor_y = resolved_floor_y
	# Trigger extends all the way down to the floor so tiny Chotu can grab the pipe rungs from the ground and climb up!
	var vcol := CollisionShape3D.new()
	var vbox := BoxShape3D.new()
	vbox.size = Vector3(1.55, pipe_drop + 0.95, 1.55)
	vcol.shape = vbox
	vcol.position = Vector3(0.0, -pipe_drop * 0.5 + 0.25, 0.15)
	valve.add_child(vcol)

	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.24, 0.26, 0.29)
	pmat.metallic = 0.65
	pmat.roughness = 0.45
	var rung_mat := StandardMaterial3D.new()
	rung_mat.albedo_color = Color(0.56, 0.38, 0.24)
	rung_mat.metallic = 0.72
	rung_mat.roughness = 0.38

	# Full grounded vertical iron riser pipe + riveted copper climb rungs so climbing to high valves is 100% physical
	var pipe := MeshInstance3D.new()
	pipe.name = "ValvePipeStem"
	var pm := CylinderMesh.new()
	pm.top_radius = 0.085
	pm.bottom_radius = 0.095
	pm.height = pipe_drop + 0.35
	pipe.mesh = pm
	pipe.position = Vector3(0.0, -pipe_drop * 0.5 + 0.10, -0.14)
	pipe.material_override = pmat
	valve.add_child(pipe)

	var flange := MeshInstance3D.new()
	flange.name = "ValveFloorFlange"
	var fm := CylinderMesh.new()
	fm.top_radius = 0.20
	fm.bottom_radius = 0.24
	fm.height = 0.10
	flange.mesh = fm
	flange.position = Vector3(0.0, -pipe_drop + 0.05, -0.14)
	flange.material_override = pmat
	valve.add_child(flange)

	var rung_count := maxi(2, int(floor(pipe_drop / 0.34)))
	for r in range(rung_count):
		var ry := -pipe_drop + 0.26 + float(r) * 0.33
		if ry > -0.22:
			break
		var rung := MeshInstance3D.new()
		rung.name = "PipeClimbRung_%02d" % r
		var rm := BoxMesh.new()
		rm.size = Vector3(0.34, 0.042, 0.09)
		rung.mesh = rm
		rung.position = Vector3(0.0, ry, -0.04)
		rung.material_override = rung_mat
		valve.add_child(rung)

	var wheel_holder := Node3D.new()
	wheel_holder.name = "WheelVisual"
	var split_mounted := false
	if not valve_glb_path.is_empty() and ResourceLoader.exists(valve_glb_path):
		# Mount full GLB onto a stationary housing node, then partition vertices at Z >= 0.34
		# so the iron pipe T-junction & flange stay locked stationary while ONLY the red spoked wheel spins!
		var pipe_housing := Node3D.new()
		pipe_housing.name = "ValvePipeHousing"
		valve.add_child(pipe_housing)
		var mounted_valve := GlbAssetLoader.mount_uniform_grounded(
			pipe_housing, valve_glb_path, 0.54, 0.0, Vector3(0.0, -0.27, 0.0),
			{"name": "ValveGlb", "roughness": 0.42, "metallic": 0.55, "enable_rim": true}
		)
		if mounted_valve != null:
			var glb_mi := _find_first_mesh_in_tree(mounted_valve)
			if glb_mi != null:
				const WHEEL_HUB_LOCAL := Vector3(-0.002, 0.026, 0.618)
				var split := GlbAssetLoader.split_mesh_by_bounds(
					glb_mi,
					Vector3(-1.0, -1.0, 0.34),
					Vector3(1.0, 1.0, 1.0),
					WHEEL_HUB_LOCAL
				)
				var body_mesh: ArrayMesh = split["body_mesh"]
				var part_mesh: ArrayMesh = split["part_mesh"]
				var shared_mat: Material = split["material"]
				if body_mesh != null and part_mesh != null and int(split["part_tris"]) > 30:
					glb_mi.mesh = body_mesh
					if shared_mat != null:
						glb_mi.set_surface_override_material(0, shared_mat)
					# Compute exact transform from glb_mi local space to valve local space
					var xform := Transform3D.IDENTITY
					var cursor: Node = glb_mi
					while cursor != null and cursor != valve:
						if cursor is Node3D:
							xform = (cursor as Node3D).transform * xform
						cursor = cursor.get_parent()
					wheel_holder.position = xform * WHEEL_HUB_LOCAL
					var wheel_mi := MeshInstance3D.new()
					wheel_mi.name = "SpokedWheelMesh"
					wheel_mi.mesh = part_mesh
					wheel_mi.scale = xform.basis.get_scale()
					if shared_mat != null:
						wheel_mi.set_surface_override_material(0, shared_mat)
					wheel_holder.add_child(wheel_mi)
					split_mounted = true
			if not split_mounted:
				pipe_housing.queue_free()
	if not split_mounted:
		var wheel := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.10
		torus.outer_radius = 0.18
		wheel.mesh = torus
		wheel.rotation_degrees = Vector3(90, 0, 0)
		var vmat := StandardMaterial3D.new()
		vmat.albedo_color = Color(0.84, 0.22, 0.16)
		vmat.emission_enabled = true
		vmat.emission = Color(0.65, 0.16, 0.10)
		vmat.emission_energy_multiplier = 0.45
		vmat.metallic = 0.4
		vmat.roughness = 0.35
		wheel.material_override = vmat
		wheel_holder.add_child(wheel)
	valve.add_child(wheel_holder)
	parent.add_child(valve)
	valve.target_hazard_path = valve.get_path_to(hazard)

static func _find_first_mesh_in_tree(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_first_mesh_in_tree(child)
		if found != null:
			return found
	return null

static func add_climbable(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, label: String, glb_slot: String) -> ClimbableCable:
	var cable := ClimbableCable.new()
	cable.name = node_name
	cable.label = label
	cable.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	cable.add_child(col)

	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(minf(size.x, 0.3), size.y, 0.3)
	mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.28, 0.32, 0.36)
	mesh.material_override = mat
	cable.add_child(mesh)

	var mount := Node3D.new()
	mount.name = "ModelMount"
	mount.set_meta("glb_slot", glb_slot)
	cable.add_child(mount)
	parent.add_child(cable)
	return cable

static func add_exit_portal(parent: Node3D, stage_id: int, pos: Vector3) -> void:
	var portal := StageExitZone.new()
	portal.name = "StageExitPortal"
	portal.completed_stage_id = stage_id
	portal.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 4.6, 4.4)
	col.shape = box
	portal.add_child(col)

	# Atmospheric backlit open doorway / archway lantern + soft golden volumetric shaft (replaces flat orange BoxMesh!)
	const EXIT_DOOR_GLB := "res://assets/parallax/px_recessed_wooden_haveli_door_34.glb"
	if ResourceLoader.exists(EXIT_DOOR_GLB):
		GlbAssetLoader.mount_uniform_grounded(
			portal, EXIT_DOOR_GLB, 2.65, -90.0, Vector3(0.25, -1.75, 0.0),
			{"name": "ExitDoorwayGlb", "roughness": 0.72, "tint": Color(0.92, 0.80, 0.66), "cast_shadow": false}
		)
	if ResourceLoader.exists("res://game/assets/vfx/volumetric_light_shaft.gdshader"):
		var shaft := MeshInstance3D.new()
		shaft.name = "ExitLightShaft"
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.55
		cyl.bottom_radius = 1.95
		cyl.height = 3.6
		cyl.radial_segments = 16
		shaft.mesh = cyl
		shaft.position = Vector3(-0.75, -0.15, 0.0)
		shaft.rotation_degrees = Vector3(0.0, 0.0, -76.0)
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/volumetric_light_shaft.gdshader")
		sm.set_shader_parameter("shaft_color", Color(1.0, 0.74, 0.34, 1.0))
		sm.set_shader_parameter("intensity", 0.24)
		sm.set_shader_parameter("dust_speed", 0.32)
		shaft.material_override = sm
		portal.add_child(shaft)

	var beacon := FlickeringLight.new()
	beacon.name = "PortalBeaconLight"
	beacon.position = Vector3(-0.6, 0.6, 0.4)
	beacon.light_color = Color(1.0, 0.74, 0.34)
	beacon.base_energy = 3.6
	beacon.omni_range = 11.5
	portal.add_child(beacon)
	parent.add_child(portal)

static func add_backdrop_walls(parent: Node3D, start_x: float, end_x: float, base_y: float, tint: Color) -> void:
	add_tiled_lakhori_walls(parent, start_x, end_x, base_y, -3.15, GLB_LAKHORI_WALL, tint)
	add_haveli_beacon_landmark(parent, Vector3(end_x - 10.0, base_y + 18.0, -34.0), 6.2, 0.0)

static func add_depth_walk_zone(
	parent: Node3D,
	zone_id: String,
	zone_label: String,
	center_pos: Vector3,
	box_size: Vector3,
	z_min: float = -1.35,
	z_max: float = 1.25,
	return_z: float = 0.0
) -> DepthWalkZone:
	var dz := DepthWalkZone.new()
	dz.name = zone_id
	dz.zone_id = zone_id
	dz.zone_label = zone_label
	dz.z_min = z_min
	dz.z_max = z_max
	dz.return_z_center = return_z
	dz.position = center_pos

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = box_size
	col.shape = box
	dz.add_child(col)
	parent.add_child(dz)
	return dz

static func add_carryable_prop(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	label: String = "Clay Kulhad",
	prop_kind: String = "kulhad",
	glb_path: String = ""
) -> CarryableProp:
	var item := CarryableProp.new()
	item.name = node_name
	item.prop_label = label
	item.prop_kind = prop_kind
	item.position = pos

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	if prop_kind == "heavy_tin":
		box.size = Vector3(0.42, 0.44, 0.32)
		item.hold_offset_local = Vector3(0.30, 0.36, 0.0)
		item.drop_sfx_id = "sfx_s2_tin_can_rattle_oneshot"
		item.drop_noise_intensity = 0.98
		item.drop_noise_radius = 28.0
	else:
		box.size = Vector3(0.30, 0.28, 0.30)
	col.shape = box
	item.add_child(col)

	var visual_root := Node3D.new()
	visual_root.name = "IntactVisual"
	item.add_child(visual_root)

	var resolved_glb := glb_path
	if resolved_glb.is_empty() and prop_kind == "heavy_tin":
		const HEAVY_TIN_GLB := "res://assets/stage02/s02_heavy_ghee_tin_34.glb"
		if ResourceLoader.exists(HEAVY_TIN_GLB):
			resolved_glb = HEAVY_TIN_GLB

	var mounted: Node3D = null
	if not resolved_glb.is_empty() and ResourceLoader.exists(resolved_glb):
		var target_h := 0.42 if prop_kind == "heavy_tin" else 0.34
		var y_off := -0.20 if prop_kind == "heavy_tin" else -0.14
		mounted = GlbAssetLoader.mount_uniform_grounded(
			visual_root, resolved_glb, target_h, 0.0, Vector3(0.0, y_off, 0.0),
			{"name": "CarryGlb", "roughness": 0.46 if prop_kind == "heavy_tin" else 0.68, "metallic": 0.58 if prop_kind == "heavy_tin" else 0.0, "enable_rim": true}
		)

	if mounted == null:
		var mesh := MeshInstance3D.new()
		mesh.name = "CarryMesh"
		var mat := StandardMaterial3D.new()
		mat.roughness = 0.62
		mat.rim_enabled = true
		mat.rim = 0.45
		mat.rim_tint = 0.72
		if prop_kind == "heavy_tin":
			# Vintage 15kg Indian mustard-oil / dalda ghee rectangular tin canister with brass pour cap & wire handle
			var tm := BoxMesh.new()
			tm.size = Vector3(0.34, 0.40, 0.24)
			mesh.mesh = tm
			mat.albedo_color = Color(0.66, 0.36, 0.16)
			mat.metallic = 0.56
			mat.roughness = 0.44
			mesh.material_override = mat
			visual_root.add_child(mesh)

			var band := MeshInstance3D.new()
			band.name = "TinLabelBand"
			var bbm := BoxMesh.new()
			bbm.size = Vector3(0.352, 0.14, 0.252)
			band.mesh = bbm
			var band_mat := StandardMaterial3D.new()
			band_mat.albedo_color = Color(0.76, 0.56, 0.18)
			band_mat.metallic = 0.35
			band_mat.roughness = 0.52
			band.material_override = band_mat
			visual_root.add_child(band)

			var cap := MeshInstance3D.new()
			cap.name = "TinPourCap"
			var capm := CylinderMesh.new()
			capm.top_radius = 0.036
			capm.bottom_radius = 0.040
			capm.height = 0.038
			cap.mesh = capm
			cap.position = Vector3(0.08, 0.215, 0.03)
			var cap_mat := StandardMaterial3D.new()
			cap_mat.albedo_color = Color(0.74, 0.72, 0.66)
			cap_mat.metallic = 0.82
			cap_mat.roughness = 0.32
			cap.material_override = cap_mat
			visual_root.add_child(cap)

			var handle := MeshInstance3D.new()
			handle.name = "TinWireHandle"
			var hm := BoxMesh.new()
			hm.size = Vector3(0.14, 0.018, 0.018)
			handle.mesh = hm
			handle.position = Vector3(-0.04, 0.228, 0.0)
			handle.material_override = cap_mat
			visual_root.add_child(handle)
		elif prop_kind == "brick":
			var bm := BoxMesh.new()
			bm.size = Vector3(0.32, 0.15, 0.19)
			mesh.mesh = bm
			mat.albedo_color = Color(0.68, 0.30, 0.20)
			item.drop_sfx_id = "sfx_s1_shutter_creak_oneshot"
			item.drop_noise_intensity = 0.90
			item.drop_noise_radius = 22.0
			mesh.material_override = mat
			visual_root.add_child(mesh)
		elif prop_kind == "lota":
			var cm := CylinderMesh.new()
			cm.top_radius = 0.095
			cm.bottom_radius = 0.145
			cm.height = 0.28
			mesh.mesh = cm
			mat.albedo_color = Color(0.88, 0.68, 0.28)
			mat.metallic = 0.78
			mat.roughness = 0.28
			item.drop_sfx_id = "sfx_s2_kulhad_clink_oneshot"
			item.drop_noise_intensity = 0.96
			item.drop_noise_radius = 26.0
			mesh.material_override = mat
			visual_root.add_child(mesh)
		else:
			var km := CylinderMesh.new()
			km.top_radius = 0.13
			km.bottom_radius = 0.085
			km.height = 0.26
			mesh.mesh = km
			mat.albedo_color = Color(0.76, 0.40, 0.23)
			item.drop_sfx_id = "sfx_s2_kulhad_clink_oneshot"
			item.drop_noise_intensity = 0.92
			item.drop_noise_radius = 24.0
			mesh.material_override = mat
			visual_root.add_child(mesh)

	# Subtle warm glint so throwable decoys read naturally in monsoon shadow
	var glint := OmniLight3D.new()
	glint.name = "CarryGlint"
	glint.position = Vector3(0.0, 0.24 if prop_kind == "heavy_tin" else 0.20, 0.18)
	glint.light_color = Color(1.0, 0.76, 0.40) if prop_kind != "brick" else Color(0.95, 0.56, 0.36)
	glint.light_energy = 0.42 if prop_kind == "heavy_tin" else 0.36
	glint.omni_range = 1.8 if prop_kind == "heavy_tin" else 1.6
	visual_root.add_child(glint)

	parent.add_child(item)
	return item

static func add_ground_mist_band(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size_xz: Vector2 = Vector2(22.0, 5.2),
	density: float = 0.15,
	tint: Color = Color(0.42, 0.55, 0.72, 1.0)
) -> MeshInstance3D:
	var mist := MeshInstance3D.new()
	mist.name = node_name
	var pm := PlaneMesh.new()
	pm.size = size_xz
	mist.mesh = pm
	mist.position = pos
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if ResourceLoader.exists("res://game/assets/vfx/monsoon_ground_mist.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/monsoon_ground_mist.gdshader")
		sm.set_shader_parameter("mist_color", tint)
		sm.set_shader_parameter("opacity", minf(density, 0.17))
		mist.material_override = sm
		mist.add_to_group("wet_surface_vfx")
	parent.add_child(mist)
	return mist

static func add_awning_rain_runoff(parent: Node3D, node_name: String, pos: Vector3, span_x: float = 4.0) -> GPUParticles3D:
	var runoff := GPUParticles3D.new()
	runoff.name = node_name
	runoff.position = pos
	runoff.amount = clampi(int(span_x * 8.0), 16, 48)
	runoff.lifetime = 0.56
	runoff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(span_x * 0.5, 0.03, 0.05)
	pm.direction = Vector3(-0.06, -1.0, 0.10)
	pm.spread = 5.0
	pm.initial_velocity_min = 3.4
	pm.initial_velocity_max = 5.6
	pm.gravity = Vector3(0.0, -9.8, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 0.92
	pm.color = Color(0.70, 0.82, 0.94, 0.52)
	runoff.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.0085, 0.24)
	if ResourceLoader.exists("res://game/assets/vfx/rain_drop_streak.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/rain_drop_streak.gdshader")
		sh.set_shader_parameter("rain_tint", Vector3(0.70, 0.80, 0.92))
		sh.set_shader_parameter("alpha_scale", 0.34)
		sh.set_shader_parameter("lightning_flash", 0.0)
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		mat.albedo_color = Color(0.76, 0.88, 1.0, 0.45)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	runoff.draw_pass_1 = qm
	parent.add_child(runoff)
	return runoff

static func add_meter_spark_vfx(parent: Node3D, node_name: String, pos: Vector3) -> GPUParticles3D:
	var sparks := GPUParticles3D.new()
	sparks.name = node_name
	sparks.position = pos
	sparks.amount = 14
	sparks.lifetime = 0.38
	sparks.explosiveness = 0.76
	sparks.randomness = 0.65
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.25, 1.0)
	pm.spread = 65.0
	pm.initial_velocity_min = 1.8
	pm.initial_velocity_max = 4.4
	pm.gravity = Vector3(0.0, -10.5, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 1.15
	pm.color = Color(0.78, 0.92, 1.0, 0.96)
	sparks.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.036, 0.036)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(0.76, 0.92, 1.0))
		sh.set_shader_parameter("opacity", 0.92)
		sh.set_shader_parameter("softness", 2.0)
		sh.set_shader_parameter("hot_core", 0.85)
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.78, 0.92, 1.0, 0.92)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	sparks.draw_pass_1 = qm
	parent.add_child(sparks)
	return sparks

static func add_tiled_deck_glb(
	parent: Node3D,
	node_name: String,
	start_x: float,
	end_x: float,
	top_y: float,
	depth_z: float,
	glb_path: String,
	fallback_color: Color = Color(0.24, 0.18, 0.14),
	roughness: float = 0.46,
	tile_width: float = 3.2,
	clip_max_y: float = 999.0
) -> StaticBody3D:
	## Builds a solid elevated Little Nightmares counter/marble deck tiled seamlessly with real GLB modules.
	## Automatically strips overhead canopy roofs on s03_chai_stall_counter_34.glb (clip_max_y = -0.10)
	## and NEVER spawns a colored strip DeckTopCap over real GLB geometry!
	var span := maxf(end_x - start_x, 1.0)
	var center_x := (start_x + end_x) * 0.5
	var deck_h := 3.0
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	body.position = Vector3(center_x, top_y - deck_h * 0.5, 0.0)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(span, deck_h, depth_z)
	col.shape = shape
	body.add_child(col)

	var has_glb := GlbAssetLoader.exists_or_fallback(glb_path)
	var eff_clip_y := clip_max_y
	if glb_path.contains("s03_chai_stall_counter") and (eff_clip_y >= 900.0 or eff_clip_y < -0.15):
		# Keep all 1,207 wooden plank tabletop tris intact (band Y = -0.25); strip canopy roof above Y = -0.10!
		eff_clip_y = -0.10

	if has_glb:
		# Deep dark inset substructure down to floor_y - 3.5m so decks never look like floating hollow planks
		var sub_h := maxf(deck_h + 1.25, 3.6)
		var base_box := MeshInstance3D.new()
		base_box.name = "DeckSubstructure"
		var bm := BoxMesh.new()
		bm.size = Vector3(span - 0.04, sub_h, maxf(depth_z - 0.16, 1.2))
		base_box.mesh = bm
		base_box.position = Vector3(0.0, -0.52 - sub_h * 0.5 + deck_h * 0.5, 0.0)
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = fallback_color.darkened(0.58)
		bmat.roughness = 0.88
		base_box.material_override = bmat
		body.add_child(base_box)

		var count := maxi(1, int(ceil(span / maxf(tile_width, 1.8))))
		var actual_w := span / float(count)
		var tile_h := 1.48 if glb_path.contains("s04_halwai_marble_slab") else 1.85
		for i in range(count):
			var lx := -span * 0.5 + actual_w * (float(i) + 0.5)
			GlbAssetLoader.mount_clipped_deck_tile(
				body,
				glb_path,
				Vector3(actual_w + 0.06, tile_h, depth_z + 0.24),
				Vector3(lx, deck_h * 0.5 + 0.004, -0.02),
				eff_clip_y,
				{
					"name": "DeckTile_%02d" % i,
					"roughness": roughness,
					"metallic": 0.06,
				}
			)
	else:
		# Fallback visual ONLY when no GLB exists on disk
		var base_box := MeshInstance3D.new()
		base_box.name = "DeckSubstructure"
		var bm := BoxMesh.new()
		bm.size = Vector3(span, deck_h - 0.08, depth_z)
		base_box.mesh = bm
		base_box.position = Vector3(0.0, -0.04, 0.0)
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = fallback_color.darkened(0.28)
		bmat.roughness = 0.78
		base_box.material_override = bmat
		body.add_child(base_box)

		var sheen := MeshInstance3D.new()
		sheen.name = "DeckTopCap"
		var sm := BoxMesh.new()
		sm.size = Vector3(span, 0.04, depth_z + 0.04)
		sheen.mesh = sm
		sheen.position = Vector3(0.0, deck_h * 0.5 - 0.02, 0.0)
		var smat := StandardMaterial3D.new()
		smat.albedo_color = fallback_color
		smat.roughness = maxf(roughness, 0.44)
		smat.metallic = 0.05
		sheen.material_override = smat
		body.add_child(sheen)

	parent.add_child(body)
	return body

static func add_horizontal_samovar_steam_jet(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	dir_x: float = 1.0,
	length_x: float = 3.2,
	cycle_on: float = 2.0,
	cycle_off: float = 3.2
) -> SteamHazard:
	## Demo 4 (00:01-00:02) rhythmic chest-height horizontal steam jet from a brass samovar nozzle.
	## Crouching (is_crouching / crawl) passes cleanly underneath; standing upright scalds Chotu.
	var steam := SteamHazard.new()
	steam.name = node_name
	steam.position = pos
	steam.is_continuous = false
	steam.cycle_on_sec = cycle_on
	steam.cycle_off_sec = cycle_off
	steam.jet_direction = Vector3(1.0 if dir_x >= 0.0 else -1.0, 0.0, 0.0)
	steam.crouch_safe = true

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(length_x * 0.88, 0.48, 1.05)
	col.shape = box
	steam.add_child(col)

	var vis := MeshInstance3D.new()
	vis.name = "SteamVisual"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.24
	cyl.bottom_radius = 0.12
	cyl.height = length_x
	vis.mesh = cyl
	vis.rotation_degrees = Vector3(0.0, 0.0, -90.0 if dir_x >= 0.0 else 90.0)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.90, 0.94, 0.99, 0.14)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vis.material_override = smat
	steam.add_child(vis)

	parent.add_child(steam)
	return steam

static func add_seesaw_kettle_setpiece(
	parent: Node3D,
	seesaw_x: float,
	floor_y: float,
	kettle_glb_path: String,
	steam_valve_glb_path: String = ""
) -> Dictionary:
	## Demo 4 (00:05-00:09) interactive set-piece:
	## Wooden crate fulcrum -> tilting SeesawPlank -> elevated crate shelf -> TippingKettleProp.
	## Chotu walks up the seesaw plank onto the shelf, tips the aluminum kettle [E],
	## kettle falls & slams the seesaw plank -> huge overhead steam blast & ChaiStallGiant distraction!
	var root := Node3D.new()
	root.name = "SeesawKettleSetpiece"
	parent.add_child(root)

	# 1. Solid wooden crate fulcrum centered at seesaw_x
	var fulcrum := StaticBody3D.new()
	fulcrum.name = "SeesawFulcrumCrate"
	fulcrum.collision_layer = 1
	fulcrum.collision_mask = (1 << 1) | (1 << 2)
	fulcrum.position = Vector3(seesaw_x, floor_y + 0.37, 0.0)
	var fcol := CollisionShape3D.new()
	var fbox := BoxShape3D.new()
	fbox.size = Vector3(0.85, 0.74, 1.55)
	fcol.shape = fbox
	fulcrum.add_child(fcol)
	var fmesh := MeshInstance3D.new()
	var fbm := BoxMesh.new()
	fbm.size = Vector3(0.85, 0.74, 1.55)
	fmesh.mesh = fbm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.28, 0.18, 0.11)
	fmat.roughness = 0.88
	fmesh.material_override = fmat
	fulcrum.add_child(fmesh)
	root.add_child(fulcrum)

	# 2. Pivoting wooden SeesawPlank resting on the fulcrum
	# rest_tilt_deg = +16.0 deg -> left (-X) end dips to floor_y + 0.21 (easy walk-on),
	# right (+X) end reaches floor_y + 1.48 (flush with elevated crate shelf!).
	var seesaw := SeesawPlank.new()
	seesaw.name = "ChaiSeesawPlank"
	seesaw.position = Vector3(seesaw_x, floor_y + 0.78, 0.0)
	seesaw.plank_length = 4.6
	seesaw.plank_width = 1.45
	seesaw.plank_thickness = 0.14
	seesaw.rest_tilt_deg = 16.0
	seesaw.max_tilt_deg = 17.5
	root.add_child(seesaw)

	# 3. Elevated wooden crate shelf at seesaw_x + 3.25 (top flush at floor_y + 1.48)
	var shelf := StaticBody3D.new()
	shelf.name = "KettleCrateShelf"
	shelf.collision_layer = 1
	shelf.collision_mask = (1 << 1) | (1 << 2)
	shelf.position = Vector3(seesaw_x + 3.25, floor_y + 0.74, 0.0)
	var scol := CollisionShape3D.new()
	var sbox := BoxShape3D.new()
	sbox.size = Vector3(2.15, 1.48, 1.85)
	scol.shape = sbox
	shelf.add_child(scol)
	var smesh := MeshInstance3D.new()
	var sbm := BoxMesh.new()
	sbm.size = Vector3(2.15, 1.48, 1.85)
	smesh.mesh = sbm
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.32, 0.21, 0.13)
	smat.roughness = 0.86
	smesh.material_override = smat
	shelf.add_child(smesh)
	root.add_child(shelf)

	# 3b. Low kettle pedestal crate (0.26m tall, top at floor_y + 1.74) for crisp visible drop arc onto the seesaw!
	var pedestal := StaticBody3D.new()
	pedestal.name = "KettlePedestalCrate"
	pedestal.collision_layer = 1
	pedestal.collision_mask = (1 << 1) | (1 << 2)
	pedestal.position = Vector3(seesaw_x + 2.48, floor_y + 1.61, 0.0)
	var pcol := CollisionShape3D.new()
	var pbox := BoxShape3D.new()
	pbox.size = Vector3(0.86, 0.26, 0.92)
	pcol.shape = pbox
	pedestal.add_child(pcol)
	var pmesh := MeshInstance3D.new()
	var pbm := BoxMesh.new()
	pbm.size = Vector3(0.86, 0.26, 0.92)
	pmesh.mesh = pbm
	pmesh.material_override = fmat
	pedestal.add_child(pmesh)
	root.add_child(pedestal)

	# 4. Tipping Aluminum Chai Kettle perched on the pedestal edge of the elevated crate shelf
	var kettle := TippingKettleProp.new()
	kettle.name = "TippingChaiKettle"
	kettle.position = Vector3(seesaw_x + 2.42, floor_y + 1.74, 0.0)
	kettle.kettle_glb_path = kettle_glb_path
	kettle.kettle_height = 1.15
	kettle.tip_dir_x = -1.0
	kettle.overhead_steam_pos = Vector3(seesaw_x + 0.1, floor_y + 3.02, -0.68)
	root.add_child(kettle)
	kettle.seesaw_path = kettle.get_path_to(seesaw)

	# 5. Overhead industrial brass steam pipe & red valve directly above the seesaw (matching Demo 4 00:08!)
	var pipe := MeshInstance3D.new()
	pipe.name = "OverheadSteamPipe"
	var pm := CylinderMesh.new()
	pm.top_radius = 0.11
	pm.bottom_radius = 0.11
	pm.height = 7.2
	pipe.mesh = pm
	pipe.position = Vector3(seesaw_x + 0.4, floor_y + 3.45, -0.78)
	pipe.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.36, 0.28, 0.20)
	pmat.metallic = 0.68
	pmat.roughness = 0.42
	pipe.material_override = pmat
	root.add_child(pipe)

	if not steam_valve_glb_path.is_empty() and GlbAssetLoader.exists_or_fallback(steam_valve_glb_path):
		add_glb_prop(
			root, "OverheadRedSteamValve", Vector3(seesaw_x + 0.1, floor_y + 3.02, -0.68),
			steam_valve_glb_path, 0.72, 0.0,
			{"roughness": 0.40, "metallic": 0.58, "no_collision": true}
		)

	return {"root": root, "seesaw": seesaw, "kettle": kettle, "shelf": shelf, "fulcrum": fulcrum}

static func add_angithi_ember_vfx(parent: Node3D, node_name: String, pos: Vector3) -> Node3D:
	## Glowing Old Delhi charcoal brazier embers + flickering firelight + rising heat-haze shimmer.
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = pos

	var glow := FlickeringLight.new()
	glow.name = "AngithiFireLight"
	glow.position = Vector3(0.0, 0.42, 0.18)
	glow.light_color = Color(1.0, 0.44, 0.14)
	glow.base_energy = 2.6
	glow.light_energy = 2.6
	glow.flicker_amplitude = 0.42
	glow.flicker_speed = 7.4
	glow.omni_range = 6.2
	holder.add_child(glow)

	var embers := GPUParticles3D.new()
	embers.name = "VFX_CharcoalEmbers"
	embers.position = Vector3(0.0, 0.15, 0.0)
	embers.amount = 22
	embers.lifetime = 1.65
	embers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.42
	pm.direction = Vector3(0.05, 1.0, 0.0)
	pm.spread = 28.0
	pm.initial_velocity_min = 0.65
	pm.initial_velocity_max = 1.55
	pm.gravity = Vector3(0.18, 0.35, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 1.20
	pm.color = Color(1.0, 0.54, 0.16, 0.95)
	embers.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.042, 0.042)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(1.0, 0.48, 0.12))
		sh.set_shader_parameter("opacity", 0.94)
		sh.set_shader_parameter("softness", 2.0)
		sh.set_shader_parameter("hot_core", 0.92)
		qm.material = sh
	embers.draw_pass_1 = qm
	holder.add_child(embers)

	if ResourceLoader.exists("res://game/assets/vfx/brazier_heat_haze.gdshader"):
		var haze := MeshInstance3D.new()
		haze.name = "VFX_BrazierHeatHaze"
		haze.position = Vector3(0.0, 1.15, 0.22)
		haze.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var hq := QuadMesh.new()
		hq.size = Vector2(1.55, 2.15)
		haze.mesh = hq
		var hmat := ShaderMaterial.new()
		hmat.shader = load("res://game/assets/vfx/brazier_heat_haze.gdshader")
		hmat.set_shader_parameter("distortion_strength", 0.014)
		hmat.set_shader_parameter("rise_speed", 1.85)
		hmat.set_shader_parameter("ember_tint", Color(1.0, 0.46, 0.14))
		hmat.set_shader_parameter("tint_opacity", 0.15)
		haze.material_override = hmat
		holder.add_child(haze)

	parent.add_child(holder)
	return holder

static func add_boiling_cauldron_vfx(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	radius: float = 0.85,
	steam_tint: Color = Color(0.96, 0.92, 0.84)
) -> Node3D:
	## Aromatic curling steam plumes + rising heat distortion for brass samovars, milk cauldrons & kadhai pits.
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = pos

	var plume := GPUParticles3D.new()
	plume.name = "VFX_BoilingPlume"
	plume.amount = 34
	plume.lifetime = 2.1
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(radius, 0.08, radius * 0.65)
	pm.direction = Vector3(0.04, 1.0, 0.0)
	pm.spread = 24.0
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 1.05
	pm.gravity = Vector3(0.14, 0.28, 0.0)
	pm.scale_min = 0.48
	pm.scale_max = 1.18
	pm.color = Color(steam_tint.r, steam_tint.g, steam_tint.b, 0.22)
	plume.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.72, 0.72)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(steam_tint.r, steam_tint.g, steam_tint.b, 0.24))
		sh.set_shader_parameter("softness", 3.2)
		qm.material = sh
	plume.draw_pass_1 = qm
	holder.add_child(plume)

	if ResourceLoader.exists("res://game/assets/vfx/brazier_heat_haze.gdshader"):
		var haze := MeshInstance3D.new()
		haze.name = "VFX_CauldronHeatHaze"
		haze.position = Vector3(0.0, 1.25, 0.25)
		haze.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var hq := QuadMesh.new()
		hq.size = Vector2(maxf(radius * 2.4, 1.6), 2.3)
		haze.mesh = hq
		var hmat := ShaderMaterial.new()
		hmat.shader = load("res://game/assets/vfx/brazier_heat_haze.gdshader")
		hmat.set_shader_parameter("distortion_strength", 0.011)
		hmat.set_shader_parameter("rise_speed", 1.45)
		hmat.set_shader_parameter("ember_tint", Color(1.0, 0.68, 0.32))
		hmat.set_shader_parameter("tint_opacity", 0.09)
		haze.material_override = hmat
		holder.add_child(haze)

	parent.add_child(holder)
	return holder

static func add_spice_dust_vfx(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	span_x: float = 10.0,
	spice_color: Color = Color(0.98, 0.72, 0.22)
) -> GPUParticles3D:
	## Golden floating turmeric & saffron spice dust motes drifting through Stage 04 lantern beams.
	var dust := GPUParticles3D.new()
	dust.name = node_name
	dust.position = pos
	dust.amount = clampi(int(span_x * 4.5), 24, 72)
	dust.lifetime = 3.4
	dust.preprocess = 1.5
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(span_x * 0.5, 1.5, 1.4)
	pm.direction = Vector3(0.18, 0.32, 0.0)
	pm.spread = 45.0
	pm.initial_velocity_min = 0.08
	pm.initial_velocity_max = 0.28
	pm.gravity = Vector3(0.02, 0.04, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 1.25
	pm.color = Color(spice_color.r, spice_color.g, spice_color.b, 0.68)
	dust.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.038, 0.038)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(spice_color.r, spice_color.g, spice_color.b))
		sh.set_shader_parameter("opacity", 0.66)
		sh.set_shader_parameter("softness", 2.4)
		sh.set_shader_parameter("hot_core", 0.42)
		qm.material = sh
	dust.draw_pass_1 = qm
	parent.add_child(dust)
	return dust

static func add_hiding_spot(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	label: String,
	hide_offset: Vector3 = Vector3(0.0, 0.0, -0.58),
	exit_offset: Vector3 = Vector3(0.0, 0.0, 0.56),
	trigger_size: Vector3 = Vector3(2.15, 1.9, 2.25),
	box_style: String = "crate"
) -> HidingSpot:
	## Dedicated press-and-hold physical 3D wooden crate / brass trunk hiding shelter protecting Chotu from Rats, Dogs, Giants, Cats & Bandars.
	var spot := HidingSpot.new()
	spot.name = node_name
	spot.position = pos
	spot.spot_label = label
	spot.box_style = box_style
	spot.hide_anchor_offset = hide_offset
	spot.exit_offset = exit_offset
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = trigger_size
	col.shape = box
	col.position = Vector3(0.0, trigger_size.y * 0.5, 0.0)
	spot.add_child(col)
	parent.add_child(spot)
	return spot

static func add_breakable_wall(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	wall_size: Vector3 = Vector3(4.2, 4.4, 0.72),
	glb_path: String = GLB_LAKHORI_WALL
) -> BreakableWall:
	## Destructible Old Delhi Lakhori brick wall that a hunting Giant Colossus smashes through with flying rubble.
	var bw := BreakableWall.new()
	bw.name = node_name
	bw.position = pos
	bw.wall_size = wall_size
	bw.glb_model_path = glb_path
	parent.add_child(bw)
	return bw

static func add_z_axis_side_alley(
	parent: Node3D,
	node_name: String,
	center_x: float,
	floor_y: float = 0.0,
	width_x: float = 4.2,
	depth_z: float = 13.5,
	place_archway: bool = true,
	block_entry: bool = true,
	opts: Dictionary = {}
) -> Node3D:
	## Carves a deep 3D Old Delhi cross-alley receding along -Z between perpendicular Lakhori brick walls,
	## framed by s01_rat_drain_archway_34.glb along the Z-axis, deep sodium/cold lanterns, overhead wires,
	## and an impassable Z-mouth barrier so gameplay remains crisp 2.5D while delivering true 3D parallax depth.
	const GLB_ARCH := "res://assets/stage01/s01_rat_drain_archway_34.glb"
	const GLB_SACKS := "res://assets/stage01/s01_jute_sacks_34.glb"
	var alley := Node3D.new()
	alley.name = node_name
	alley.position = Vector3(center_x, floor_y, 0.0)
	parent.add_child(alley)

	var wall_tint: Color = opts.get("wall_tint", Color(0.78, 0.70, 0.65))
	var lamp_color: Color = opts.get("lamp_color", Color(1.0, 0.64, 0.24))
	var lamp_energy: float = float(opts.get("lamp_energy", 2.4))
	var second_arch: bool = bool(opts.get("second_archway", true))
	var half_w := width_x * 0.5
	var start_z := -2.65
	var end_z := start_z - depth_z

	# 1. Receding wet cobblestone alley floor strip grounded cleanly flush at Y = 0.0!
	var floor_tiles := maxi(3, int(ceil(depth_z / 3.4)))
	var tile_d := depth_z / float(floor_tiles)
	for i in range(floor_tiles):
		var z_mid := start_z - tile_d * (float(i) + 0.5)
		if ResourceLoader.exists(GLB_COBBLE_SLAB):
			GlbAssetLoader.mount_box_fitted(
				alley,
				GLB_COBBLE_SLAB,
				Vector3(width_x + 0.6, 0.42, tile_d + 0.14),
				90.0,
				Vector3(0.0, 0.0, z_mid),
				{
					"name": "ZAlleyCobble_%d" % i,
					"align_top": true,
					"roughness": 0.34,
					"metallic": 0.08,
					"tint": Color(0.80, 0.82, 0.86),
					"cast_shadow": false,
				}
			)

	# Center wet monsoon drain reflection channel down the -Z alley
	var drain := MeshInstance3D.new()
	drain.name = "ZAlleyWetDrain"
	var dm := BoxMesh.new()
	dm.size = Vector3(0.68, 0.03, depth_z)
	drain.mesh = dm
	drain.position = Vector3(0.0, 0.015, (start_z + end_z) * 0.5)
	drain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.05, 0.09, 0.14)
	dmat.roughness = 0.08
	dmat.metallic = 0.26
	drain.material_override = dmat
	alley.add_child(drain)

	# 2. Left & Right perpendicular Z-axis Lakhori brick walls grounded cleanly at Y = 0.0!
	var wall_seg_len := 3.6
	var seg_count := maxi(3, int(ceil(depth_z / wall_seg_len)))
	var actual_seg := depth_z / float(seg_count)
	var upper_mat := StandardMaterial3D.new()
	upper_mat.albedo_color = Color(wall_tint.r * 0.26, wall_tint.g * 0.26, wall_tint.b * 0.30)
	upper_mat.roughness = 0.88

	const GLB_UPPER_FACADE := "res://assets/stage06/s06_upper_colonial_facade_34.glb"
	const GLB_SIGN_BRACKET := "res://assets/stage06/s06_hanging_sign_bracket_34.glb"
	const GLB_SARI_CURTAINS := "res://assets/stage05/s05_hanging_sari_curtains_34.glb"
	var has_upper_glb := ResourceLoader.exists(GLB_UPPER_FACADE)

	for side in [-1.0, 1.0]:
		var wall_x: float = side * (half_w + 0.32)
		var rot_y: float = 90.0 if side < 0.0 else -90.0
		for i in range(seg_count):
			var seg_z := (start_z - 0.16) - actual_seg * (float(i) + 0.5)
			if ResourceLoader.exists(GLB_LAKHORI_WALL):
				GlbAssetLoader.mount_box_fitted(
					alley,
					GLB_LAKHORI_WALL,
					Vector3(actual_seg + 0.14, 4.65, 0.70),
					rot_y,
					Vector3(wall_x, 0.0, seg_z),
					{
						"name": "ZWall_%s_%d" % ["L" if side < 0.0 else "R", i],
						"align_bottom": true,
						"roughness": 0.82,
						"tint": wall_tint.darkened(float(i) * 0.07),
						"cast_shadow": false,
					}
				)
			# Upper second-story Old Delhi colonial facade GLB seated directly atop lower wall at Y = 4.55!
			if has_upper_glb and i < 2:
				GlbAssetLoader.mount_box_fitted(
					alley,
					GLB_UPPER_FACADE,
					Vector3(actual_seg + 0.16, 4.0, 0.95),
					rot_y,
					Vector3(wall_x - side * 0.14, 4.55, seg_z),
					{
						"name": "ZWallUpperGlb_%s_%d" % ["L" if side < 0.0 else "R", i],
						"align_bottom": true,
						"roughness": 0.84,
						"tint": wall_tint.darkened(0.16 + float(i) * 0.07),
						"cast_shadow": false,
					}
				)
			else:
				var upper := MeshInstance3D.new()
				upper.name = "ZWallUpper_%s_%d" % ["L" if side < 0.0 else "R", i]
				upper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var um := BoxMesh.new()
				um.size = Vector3(0.85, 3.8, actual_seg + 0.12)
				upper.mesh = um
				upper.position = Vector3(wall_x - side * 0.18, 6.4, seg_z)
				upper.material_override = upper_mat
				alley.add_child(upper)

		# Overhanging carved cornice / balcony beam framing the narrow alley sky
		var cornice := MeshInstance3D.new()
		cornice.name = "ZAlleyCornice_%s" % ("L" if side < 0.0 else "R")
		cornice.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cm := BoxMesh.new()
		cm.size = Vector3(0.68, 0.24, depth_z)
		cornice.mesh = cm
		cornice.position = Vector3(side * (half_w - 0.14), 4.58, (start_z + end_z) * 0.5)
		cornice.material_override = upper_mat
		alley.add_child(cornice)

	# Authentic Old Delhi overhanging iron shop signboard & wind-swaying laundry/sari drapes inside Z-axis alley
	const PX_MUGHAL_ARCH := "res://assets/parallax/px_mughal_cusped_archway_34.glb"
	const PX_ALLEY_LAUNDRY := "res://assets/parallax/px_hanging_monsoon_laundry_line_34.glb"
	var alley_anim := ParallaxMicroAnimator.new()
	alley_anim.name = "ZAlleyMicroAnimator"
	alley.add_child(alley_anim)

	if ResourceLoader.exists(GLB_SIGN_BRACKET):
		var sign_pivot := Node3D.new()
		sign_pivot.name = "ZAlleySignPivot"
		sign_pivot.position = Vector3(-half_w + 0.55, 3.85, start_z - 2.6)
		alley.add_child(sign_pivot)
		GlbAssetLoader.mount_uniform_grounded(
			sign_pivot, GLB_SIGN_BRACKET, 1.35, 90.0,
			Vector3(0.0, -1.0, 0.0),
			{"name": "ZAlleySignBracket", "roughness": 0.72, "cast_shadow": false}
		)
		alley_anim.register_sway(sign_pivot, 0.045, 1.35, center_x * 0.3, Vector3(0.2, 0.0, 1.0))

	var cloth_glb := PX_ALLEY_LAUNDRY if ResourceLoader.exists(PX_ALLEY_LAUNDRY) else (GLB_SARI_CURTAINS if ResourceLoader.exists(GLB_SARI_CURTAINS) else "")
	if not cloth_glb.is_empty():
		var sari_pivot := Node3D.new()
		sari_pivot.name = "ZAlleySariPivot"
		sari_pivot.position = Vector3(0.0, 4.35, start_z - 4.4)
		alley.add_child(sari_pivot)
		GlbAssetLoader.mount_uniform_grounded(
			sari_pivot, cloth_glb, 2.15, 0.0,
			Vector3(0.0, -1.60, 0.0),
			{"name": "ZAlleyHangingSaris", "roughness": 0.82, "tint": Color(0.72, 0.68, 0.76), "cast_shadow": false}
		)
		alley_anim.register_sway(sari_pivot, 0.085, 1.12, center_x * 0.5, Vector3(1.0, 0.0, 0.25))

	# 3. Hero Z-axis Mughal / Rat Drain Archway GLB GROUNDED at Y = 0.0 right at the alley mouth!

	var chosen_arch := PX_MUGHAL_ARCH if ResourceLoader.exists(PX_MUGHAL_ARCH) else GLB_ARCH
	if place_archway and ResourceLoader.exists(chosen_arch):
		GlbAssetLoader.mount_box_fitted(
			alley,
			chosen_arch,
			Vector3(width_x + 0.52, 4.55, 0.86),
			0.0,
			Vector3(0.0, 0.0, start_z + 0.12),
			{
				"name": "ZAlleyEntranceArchway",
				"align_bottom": true,
				"roughness": 0.68,
				"tint": Color(0.92, 0.90, 0.92),
				"enable_rim": true,
				"cast_shadow": false,
			}
		)
		if second_arch and depth_z >= 10.0 and ResourceLoader.exists(GLB_ARCH):
			GlbAssetLoader.mount_box_fitted(
				alley,
				GLB_ARCH,
				Vector3(width_x + 0.30, 4.35, 1.30),
				0.0,
				Vector3(0.0, 0.0, start_z - 5.8),
				{
					"name": "ZAlleyDeepArchway",
					"align_bottom": true,
					"roughness": 0.76,
					"tint": Color(0.76, 0.78, 0.84),
					"cast_shadow": false,
				}
			)

	# 4. Distant back-end alley wall grounded at Y = 0.0 & warm flickering distant window deep in the -Z fog
	if ResourceLoader.exists(GLB_LAKHORI_WALL):
		GlbAssetLoader.mount_box_fitted(
			alley,
			GLB_LAKHORI_WALL,
			Vector3(width_x + 1.2, 7.6, 0.8),
			0.0,
			Vector3(0.0, 0.0, end_z - 0.2),
			{
				"name": "ZAlleyBackWall",
				"align_bottom": true,
				"roughness": 0.88,
				"tint": wall_tint.darkened(0.42),
				"cast_shadow": false,
			}
		)
	var far_win := MeshInstance3D.new()
	far_win.name = "ZAlleyDistantGlowWindow"
	var fw_m := BoxMesh.new()
	fw_m.size = Vector3(0.76, 1.22, 0.08)
	far_win.mesh = fw_m
	far_win.position = Vector3(0.28, 2.85, end_z + 0.24)
	far_win.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fw_mat := StandardMaterial3D.new()
	fw_mat.albedo_color = lamp_color
	fw_mat.emission_enabled = true
	fw_mat.emission = lamp_color
	fw_mat.emission_energy_multiplier = 2.8
	far_win.material_override = fw_mat
	alley.add_child(far_win)
	alley_anim.register_window_flicker(fw_mat, 2.8, 0.45, 2.4, center_x * 0.7)

	# Deep alley warm/cold lantern illuminating the grounded archway & brick walls + overhead power cables
	add_warm_lantern(alley, "ZAlleyMidLantern", Vector3(-half_w + 0.55, 3.15, start_z - 3.2), lamp_color, lamp_energy * 1.15, 12.0, false, true)
	add_warm_lantern(alley, "ZAlleyFarGlow", Vector3(0.0, 2.1, end_z + 2.0), lamp_color, lamp_energy * 0.80, 9.5, false, false)

	var wire_mat := StandardMaterial3D.new()
	wire_mat.albedo_color = Color(0.07, 0.08, 0.10)
	wire_mat.roughness = 0.62
	for w_i in range(4):
		var wz := start_z - 1.6 - float(w_i) * 2.6
		var wire := MeshInstance3D.new()
		wire.name = "ZAlleyCable_%d" % w_i
		var wm := CylinderMesh.new()
		wm.top_radius = 0.018
		wm.bottom_radius = 0.018
		wm.height = width_x + 0.6
		wire.mesh = wm
		wire.position = Vector3(0.0, 3.85 + float(w_i % 2) * 0.55, wz)
		wire.rotation_degrees = Vector3(0.0, float((w_i % 3) - 1) * 9.0, 90.0)
		wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wire.material_override = wire_mat
		alley.add_child(wire)

	# Deep decorative jute sacks inside the alley for silhouette storytelling
	if ResourceLoader.exists(GLB_SACKS):
		GlbAssetLoader.mount_uniform_grounded(
			alley, GLB_SACKS, 1.38, 32.0, Vector3(half_w - 0.85, 0.0, start_z - 4.8),
			{"name": "ZAlleyDeepSacks", "roughness": 0.88, "cast_shadow": false}
		)

	# 5. Soft monsoon mist curtain inside the alley for atmospheric aerial perspective
	add_ground_mist_band(alley, "ZAlleyMist", Vector3(0.0, 0.55, start_z - depth_z * 0.52), Vector2(width_x + 0.8, depth_z * 0.85), 0.16, Color(0.46, 0.60, 0.78, 1.0))

	# 6. Solid invisible Z-axis blocker flush across the mouth so Chotu stays cleanly on the 2.5D alley path!
	if block_entry:
		var blocker := StaticBody3D.new()
		blocker.name = "ZAlleyWalkBlocker"
		blocker.collision_layer = 1
		blocker.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
		blocker.position = Vector3(0.0, 2.2, start_z + 0.18)
		var bcol := CollisionShape3D.new()
		var bbox := BoxShape3D.new()
		bbox.size = Vector3(width_x, 4.4, 0.42)
		bcol.shape = bbox
		blocker.add_child(bcol)
		alley.add_child(blocker)

	return alley

static func add_foreground_parallax_framing(
	parent: Node3D,
	start_x: float,
	end_x: float,
	floor_y: float = 0.0,
	theme: String = "default"
) -> Node3D:
	## Layer 0 True 3D Foreground Parallax Rig (Z = +2.85..+3.55, zero collision, shadow-off)
	## Frustum-calibrated for FOV 44° / pitch -3.8° so top corrugated eaves, swinging storm lanterns,
	## sagging overhead cables, and bottom silhouettes (kettles, bicycle wheels, tires) actually sweep
	## through the top & bottom 18% of the lens in soft near-DOF blur — just like demo_3 & demo_4!
	const PX_FG_EAVE := "res://assets/parallax/px_fg_corrugated_eave_drip_34.glb"
	const PX_FG_KETTLE_CRATE := "res://assets/parallax/px_fg_tea_kettle_crate_cluster_34.glb"
	const PX_FG_BIKE_WHEEL := "res://assets/parallax/px_fg_bicycle_wheel_scrap_34.glb"
	const PX_FG_BALCONY_RAIL := "res://assets/parallax/px_fg_wrought_iron_balcony_rail_34.glb"
	const PX_FG_LANTERN_HOOK := "res://assets/parallax/px_fg_hanging_lantern_hook_34.glb"
	const FG_POLE := "res://assets/stage06/s06_delhi_tangled_utility_pole_34.glb"
	const FG_SIGN := "res://assets/stage06/s06_hanging_sign_bracket_34.glb"
	const FG_TARP := "res://assets/stage05/s05_hanging_tarp_canopy_34.glb"
	const FG_RAFTER := "res://assets/stage05/s05_pigeon_rafter_beam_34.glb"
	const FG_SACKS := "res://assets/stage01/s01_jute_sacks_34.glb"
	const FG_TIRES := "res://assets/stage02/s02_scrap_tire_stack_34.glb"
	const FG_GRATE := "res://assets/stage01/s01_rusted_storm_grate_34.glb"
	const FG_KETTLE := "res://assets/stage03/s03_aluminum_chai_kettle_34.glb"
	const FG_TURMERIC := "res://assets/stage04/s04_open_turmeric_sack_34.glb"

	var fg := Node3D.new()
	fg.name = "ForegroundParallaxRig"
	parent.add_child(fg)

	var fg_anim := ParallaxMicroAnimator.new()
	fg_anim.name = "FgMicroAnimator"
	fg.add_child(fg_anim)

	var dark_stone := StandardMaterial3D.new()
	dark_stone.albedo_color = Color(0.036, 0.044, 0.062)
	dark_stone.roughness = 0.65

	var cable_mat := StandardMaterial3D.new()
	cable_mat.albedo_color = Color(0.018, 0.022, 0.032)
	cable_mat.roughness = 0.45

	var s01_hero := (theme == "stage_01_hero")

	# Continuous grounded dark stone foreground curb lip framing the very bottom lens edge across ALL Stages 01-06
	var total_w := maxf(end_x - start_x, 8.0)
	var curb := MeshInstance3D.new()
	curb.name = "FgLowParapetCurb"
	var cm := BoxMesh.new()
	cm.size = Vector3(total_w, 0.56, 0.48)
	curb.mesh = cm
	curb.position = Vector3((start_x + end_x) * 0.5, floor_y - 0.24, 2.88)
	curb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	curb.material_override = dark_stone
	fg.add_child(curb)

	var fg_dark_tint := Color(0.14, 0.17, 0.24)
	var has_px_eave := ResourceLoader.exists(PX_FG_EAVE)
	var has_px_kettle_crate := ResourceLoader.exists(PX_FG_KETTLE_CRATE)
	var has_px_bike := ResourceLoader.exists(PX_FG_BIKE_WHEEL)
	var has_px_rail := ResourceLoader.exists(PX_FG_BALCONY_RAIL)
	var has_px_lantern := ResourceLoader.exists(PX_FG_LANTERN_HOOK)
	var has_pole := ResourceLoader.exists(FG_POLE)
	var has_sign := ResourceLoader.exists(FG_SIGN)
	var has_tarp := ResourceLoader.exists(FG_TARP)
	var has_rafter := ResourceLoader.exists(FG_RAFTER)
	var has_sacks := ResourceLoader.exists(FG_SACKS)
	var has_tires := ResourceLoader.exists(FG_TIRES)
	var has_grate := ResourceLoader.exists(FG_GRATE)
	var has_kettle := ResourceLoader.exists(FG_KETTLE)
	var has_turmeric := ResourceLoader.exists(FG_TURMERIC)

	# Grounded near-DOF Layer 0 framing cadence across all stages (no lens-cutting vertical poles!)
	var spacing := 11.0
	var x := start_x + 3.2
	var idx := 0
	while x < end_x - 2.0:
		var z_layer := 3.18 if (idx % 2 == 0) else 3.04

		# 1. Foreground utility poles omitted from the center lens cone so play_start stays unobstructed

		# 2. Grounded bottom-edge dark silhouettes hugging the lower lens corners (0.85m-1.08m)
		var prop_x := x + 4.8
		var bot_h_k := 0.92
		var bot_h_b := 0.94
		var bot_h_t := 0.88
		var bot_h_s := 0.85
		if prop_x < end_x - 1.2:
			var mod_p := idx % 4
			if has_px_kettle_crate and (theme == "chai_bazaar" or mod_p == 0):
				var k_yaw := 74.0 if (idx % 2 == 0) else -74.0
				GlbAssetLoader.mount_uniform_grounded(
					fg, PX_FG_KETTLE_CRATE, bot_h_k, k_yaw,
					Vector3(prop_x, floor_y - (0.16 if s01_hero else 0.14), 3.12),
					{"name": "FgKettleCrate_%02d" % idx, "roughness": 0.48, "metallic": 0.35, "tint": fg_dark_tint, "cast_shadow": false}
				)
			elif has_px_bike and (theme == "rickshaw_yard" or mod_p == 1):
				var b_yaw := 78.0 if (idx % 2 == 0) else -78.0
				GlbAssetLoader.mount_uniform_grounded(
					fg, PX_FG_BIKE_WHEEL, bot_h_b, b_yaw,
					Vector3(prop_x, floor_y - 0.16, 3.16),
					{"name": "FgBikeScrap_%02d" % idx, "roughness": 0.62, "tint": fg_dark_tint, "cast_shadow": false}
				)
			elif has_tires and (theme == "rickshaw_yard" or mod_p == 2):
				GlbAssetLoader.mount_uniform_grounded(
					fg, FG_TIRES, bot_h_t, float((idx % 3) * 20 - 20),
					Vector3(prop_x, floor_y - 0.16, 3.10),
					{"name": "FgYardTires_%02d" % idx, "roughness": 0.76, "tint": fg_dark_tint, "cast_shadow": false}
				)
			elif has_px_rail and mod_p == 3:
				GlbAssetLoader.mount_uniform_grounded(
					fg, PX_FG_BALCONY_RAIL, 0.84, 0.0,
					Vector3(prop_x, floor_y - 0.18, 3.16),
					{"name": "FgBalconyRail_%02d" % idx, "roughness": 0.72, "tint": fg_dark_tint, "cast_shadow": false}
				)
			elif theme == "chai_bazaar" and has_kettle:
				GlbAssetLoader.mount_uniform_grounded(
					fg, FG_KETTLE, 0.88, float((idx % 4) * 32 - 48),
					Vector3(prop_x, floor_y - 0.14, 3.06),
					{"name": "FgChaiKettle_%02d" % idx, "roughness": 0.42, "metallic": 0.65, "tint": Color(0.18, 0.20, 0.26), "cast_shadow": false}
				)
			elif theme == "halwai_lane" and has_turmeric:
				GlbAssetLoader.mount_uniform_grounded(
					fg, FG_TURMERIC, 0.84, float((idx % 3) * 24 - 24),
					Vector3(prop_x, floor_y - 0.16, 3.04),
					{"name": "FgSpiceSack_%02d" % idx, "roughness": 0.84, "tint": Color(0.24, 0.20, 0.16), "cast_shadow": false}
				)
			elif has_sacks:
				GlbAssetLoader.mount_uniform_grounded(
					fg, FG_SACKS, bot_h_s, 24.0,
					Vector3(prop_x, floor_y - 0.16, 3.06),
					{"name": "FgSacks_%02d" % idx, "roughness": 0.88, "tint": fg_dark_tint, "cast_shadow": false}
				)
			elif has_grate:
				GlbAssetLoader.mount_uniform_grounded(
					fg, FG_GRATE, 0.74, 8.0,
					Vector3(prop_x, floor_y - 0.16, 3.00),
					{"name": "FgGrate_%02d" % idx, "roughness": 0.76, "tint": fg_dark_tint, "cast_shadow": false}
				)

		# 3. Top-of-frame silhouetted dripping corrugated eave & swaying lantern hook!
		# Calibrated cleanly inside the top ~14% of the camera frustum for both Stage 01 hero framing and Stages 02-10
		var top_pivot := Node3D.new()
		top_pivot.name = "FgTopPivot_%02d" % idx
		top_pivot.position = Vector3(x + 1.8, floor_y + (2.36 if s01_hero else 2.95), z_layer)
		fg.add_child(top_pivot)

		if idx % 2 == 0 and has_px_eave:
			var eave_h := 0.78 if s01_hero else 1.08
			var eave_off := -0.58 if s01_hero else -0.78
			GlbAssetLoader.mount_uniform_grounded(
				top_pivot, PX_FG_EAVE, eave_h, 0.0, Vector3(0.0, eave_off, 0.0),
				{"name": "FgCorrugatedEave_%02d" % idx, "roughness": 0.56, "metallic": 0.28, "tint": fg_dark_tint, "cast_shadow": false}
			)
			# Live dripping rainwater droplets falling right off the silhouetted eave edge (Demo 4 signature!)
			add_awning_rain_runoff(fg, "FgEaveDrips_%02d" % idx, Vector3(x + 1.8, floor_y + (1.80 if s01_hero else 2.22), z_layer - 0.28), 1.65)
		elif idx % 2 == 1 and has_px_lantern:
			var l_yaw := 88.0 if ((idx / 2) % 2 == 0) else -88.0
			var l_h := 0.78 if s01_hero else 1.05
			var l_off := -0.66 if s01_hero else -0.98
			GlbAssetLoader.mount_uniform_grounded(
				top_pivot, PX_FG_LANTERN_HOOK, l_h, l_yaw, Vector3(0.0, l_off, 0.0),
				{"name": "FgLanternHook_%02d" % idx, "roughness": 0.58, "tint": Color(0.24, 0.26, 0.34), "cast_shadow": false}
			)
			fg_anim.register_sway(top_pivot, 0.072, 1.18, float(idx) * 1.3, Vector3(0.18, 0.0, 1.0))
		elif has_tarp:
			GlbAssetLoader.mount_uniform_grounded(
				top_pivot, FG_TARP, 1.45, 0.0, Vector3(0.0, -0.92, 0.0),
				{"name": "FgTarpCanopy_%02d" % idx, "roughness": 0.82, "tint": fg_dark_tint, "cast_shadow": false}
			)
			fg_anim.register_sway(top_pivot, 0.036, 1.42, float(idx) * 0.9, Vector3(1.0, 0.0, 0.2))
		elif has_sign:
			GlbAssetLoader.mount_uniform_grounded(
				top_pivot, FG_SIGN, 1.05, 0.0, Vector3(0.0, -0.96, 0.0),
				{"name": "FgSignBracket_%02d" % idx, "roughness": 0.72, "tint": fg_dark_tint, "cast_shadow": false}
			)
			fg_anim.register_sway(top_pivot, 0.048, 1.28, float(idx) * 1.1, Vector3(0.15, 0.0, 1.0))
		elif has_rafter:
			GlbAssetLoader.mount_uniform_grounded(
				top_pivot, FG_RAFTER, 1.05, 0.0, Vector3(0.0, -0.86, 0.0),
				{"name": "FgRafter_%02d" % idx, "roughness": 0.82, "tint": fg_dark_tint, "cast_shadow": false}
			)

		# 4. Pair of crossing wind-swaying foreground power cables slicing right across the upper frame (Demo 4!)
		var wire_base_y := floor_y + (1.84 if s01_hero else 2.40)
		for w_sub in range(2):
			var wire_pivot := Node3D.new()
			wire_pivot.name = "FgWirePivot_%02d_%d" % [idx, w_sub]
			wire_pivot.position = Vector3(
				x + 5.0,
				wire_base_y + float(w_sub) * 0.14 + float(idx % 3) * 0.05,
				3.12 + float(w_sub) * 0.16
			)
			fg.add_child(wire_pivot)
			var wire := MeshInstance3D.new()
			wire.name = "FgParallaxWire_%02d_%d" % [idx, w_sub]
			var wm := CylinderMesh.new()
			wm.top_radius = 0.014 if (w_sub == 0) else 0.010
			wm.bottom_radius = wm.top_radius
			wm.height = spacing + 1.4
			wire.mesh = wm
			var tilt_z := (87.4 if (idx % 2 == 0) else 92.6) if (w_sub == 0) else (91.5 if (idx % 2 == 0) else 88.5)
			wire.rotation_degrees = Vector3(0.0, 0.0, tilt_z)
			wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			wire.material_override = cable_mat
			wire_pivot.add_child(wire)
			fg_anim.register_sway(wire_pivot, 0.022 + float(w_sub) * 0.010, 1.45 + float(w_sub) * 0.3, float(idx) * 0.85 + float(w_sub), Vector3(1.0, 0.0, 0.15))

		x += spacing
		idx += 1

	return fg

static func add_distant_old_delhi_skyline(
	parent: Node3D,
	start_x: float,
	end_x: float,
	floor_y: float = 0.0,
	opts: Dictionary = {}
) -> Node3D:
	## True 5-Layer Old Delhi Cinematic 3D Parallax World matching Demo 1–4:
	## - Wet Specular 3D Midground Courtyard Cobble Street (Z = -2.8..-24.0) catching amber streetlamps & Haveli glow
	## - Soft Alpha-Feathered Depth Mist Curtains at Z = -6.5, -15.5, -26.0 (monsoon_mist_layer.gdshader)
	## - Layer 3 (Z = -6.8..-14.5): Midground Havelis with golden volumetric window god-rays (Demo 1),
	##   bazaar stall rows (Demo 4), rotated ±90° colonial streetlamps with real amber pools (Demo 3),
	##   wind-swaying peepal trees & side-on parked cycle/auto rickshaws
	## - Layer 4 (Z = -20.5..-31.5): Frustum-calibrated crooked 4-story Old Delhi tenements, rooftop kits,
	##   Jama Masjid onion dome & glowing Ghanta Ghar Clocktower (Y=10.2m clockface right in upper vista!)
	## - Layer 4B (Z = -42.5..-45.5): Luminous Monsoon Full Moon + wispy drifting storm clouds right in upper sky!
	const PX_CLOCKTOWER := "res://assets/parallax/px_old_delhi_clocktower_34.glb"
	const PX_HAVELI := "res://assets/parallax/px_haveli_jharokha_facade_34.glb"
	const PX_CYCLE_RICK := "res://assets/parallax/px_old_delhi_cycle_rickshaw_34.glb"
	const PX_ROOFTOP_KIT := "res://assets/parallax/px_old_delhi_rooftop_kit_34.glb"
	const PX_MID_STALLS := "res://assets/parallax/px_mid_bazaar_stall_row_34.glb"
	const PX_MID_PEEPAL := "res://assets/parallax/px_mid_courtyard_peepal_tree_34.glb"
	const PX_MID_LAMP := "res://assets/parallax/px_mid_colonial_streetlamp_34.glb"
	const PX_MID_THELA := "res://assets/parallax/px_mid_handcart_thela_34.glb"
	const PX_MID_BRIDGE := "res://assets/parallax/px_mid_arched_bridge_walkway_34.glb"
	const PX_FAR_JAMA := "res://assets/parallax/px_far_jama_masjid_dome_34.glb"
	const PX_FAR_TANK := "res://assets/parallax/px_far_rooftop_water_tank_tower_34.glb"
	const PX_FAR_TENEMENT := "res://assets/parallax/px_far_tenement_block_cluster_34.glb"
	const PX_FAR_MINARET := "res://assets/parallax/px_far_broken_minaret_ruin_34.glb"
	const PX_FAR_PYLON := "res://assets/parallax/px_far_telegraph_pylon_wire_34.glb"
	const BG_AUTO_RICK := "res://assets/stage02/s02_delhi_auto_rickshaw_34.glb"
	const BG_UPPER_FACADE := "res://assets/stage06/s06_upper_colonial_facade_34.glb"
	const BG_HAVELI_BEACON := "res://assets/stage01/s01_haveli_beacon_window_34.glb"
	const BG_TAILOR_SHOP := "res://assets/stage05/s05_tailor_alcove_shopfront_34.glb"
	const BG_UTILITY_POLE := "res://assets/stage06/s06_delhi_tangled_utility_pole_34.glb"
	const MIST_SHADER_PATH := "res://game/assets/vfx/monsoon_mist_layer.gdshader"

	var sky := Node3D.new()
	sky.name = "DistantOldDelhiSkyline"
	parent.add_child(sky)

	var sky_anim := ParallaxMicroAnimator.new()
	sky_anim.name = "SkylineMicroAnimator"
	sky.add_child(sky_anim)

	var span_x := maxf(end_x - start_x, 30.0)
	var center_x := (start_x + end_x) * 0.5
	var has_mist_shader := ResourceLoader.exists(MIST_SHADER_PATH)
	var mist_shader: Shader = load(MIST_SHADER_PATH) if has_mist_shader else null

	# -------------------------------------------------------------------------
	# TRUE 3D WET SPECULAR MIDGROUND COURTYARD COBBLE STREET (Z = -2.8..-24.0)
	# Grounds every midground Haveli, bazaar stall, rickshaw, lamp & Giant on real wet cobbles!
	# -------------------------------------------------------------------------
	const WET_FLOOR_SHADER_PATH := "res://game/assets/vfx/wet_walkway_water.gdshader"
	var use_wet_courtyard := bool(opts.get("wet_courtyard_shader", false))
	var skip_win_boxes := bool(opts.get("skip_floating_window_boxes", false))

	var yard_floor := MeshInstance3D.new()
	yard_floor.name = "MidgroundWetCourtyardGround"
	var ypm := PlaneMesh.new()
	ypm.size = Vector2(span_x + 48.0, 22.0)
	yard_floor.mesh = ypm
	yard_floor.position = Vector3(center_x, floor_y - 0.05, -13.6)
	yard_floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if use_wet_courtyard and ResourceLoader.exists(WET_FLOOR_SHADER_PATH):
		var wy_mat := ShaderMaterial.new()
		wy_mat.shader = load(WET_FLOOR_SHADER_PATH)
		wy_mat.set_shader_parameter("base_color", Color(0.045, 0.060, 0.088))
		wy_mat.set_shader_parameter("wetness", 0.84)
		wy_mat.set_shader_parameter("puddle_level", 0.56)
		wy_mat.set_shader_parameter("edge_feather", false)
		yard_floor.material_override = wy_mat
	else:
		var yf_mat := StandardMaterial3D.new()
		yf_mat.albedo_color = Color(0.068, 0.086, 0.118)
		yf_mat.roughness = 0.26
		yf_mat.metallic = 0.14
		yard_floor.material_override = yf_mat
	sky.add_child(yard_floor)

	# Continuous distant Old Delhi city block base strip (Z = -18..-34) so top/iso views never show dark void gaps between buildings
	var city_base := MeshInstance3D.new()
	city_base.name = "FarCityGroundStrip"
	var cbm := BoxMesh.new()
	cbm.size = Vector3(span_x + 76.0, 2.4, 22.0)
	city_base.mesh = cbm
	city_base.position = Vector3(center_x, floor_y - 1.15, -26.5)
	city_base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cbmat := StandardMaterial3D.new()
	cbmat.albedo_color = Color(0.036, 0.048, 0.072)
	cbmat.roughness = 0.92
	city_base.material_override = cbmat
	sky.add_child(city_base)

	var stage_seed := int(opts.get("stage_seed", int(absf(start_x) / 95.0) + 1))

	# -------------------------------------------------------------------------
	# SOFT FEATHERED ATMOSPHERIC DEPTH-SEPARATION MIST CURTAINS (Z = -6.5, -15.5, -26.0)
	# Zero rectangular quad edges — smooth wispy monsoon haze separating each 3D parallax layer!
	# -------------------------------------------------------------------------
	var mist_layers := [
		{"name": "DepthMistNear", "z": -6.5, "h": 9.2, "col": Color(0.10, 0.16, 0.27, 0.26), "speed": 0.022},
		{"name": "DepthMistMid", "z": -15.5, "h": 14.5, "col": Color(0.08, 0.14, 0.25, 0.36), "speed": -0.017},
		{"name": "DepthMistFar", "z": -26.0, "h": 20.0, "col": Color(0.06, 0.12, 0.23, 0.44), "speed": 0.013},
	]
	for ml in mist_layers:
		var m_mesh := MeshInstance3D.new()
		m_mesh.name = String(ml["name"])
		var qm := QuadMesh.new()
		qm.size = Vector2(span_x + 56.0, float(ml["h"]))
		m_mesh.mesh = qm
		m_mesh.position = Vector3(center_x, floor_y + float(ml["h"]) * 0.44, float(ml["z"]))
		m_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mist_shader != null:
			var smat := ShaderMaterial.new()
			smat.shader = mist_shader
			smat.set_shader_parameter("mist_color", ml["col"] as Color)
			smat.set_shader_parameter("drift_speed", float(ml["speed"]))
			smat.set_shader_parameter("noise_scale", 2.8)
			smat.set_shader_parameter("cloud_mode", 0.0)
			m_mesh.material_override = smat
		else:
			var mm_mat := StandardMaterial3D.new()
			mm_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mm_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mm_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			mm_mat.albedo_color = ml["col"] as Color
			m_mesh.material_override = mm_mat
		sky.add_child(m_mesh)

	var mid_haveli_mat := StandardMaterial3D.new()
	mid_haveli_mat.albedo_color = Color(0.11, 0.125, 0.165)
	mid_haveli_mat.roughness = 0.90

	var mid_trim_mat := StandardMaterial3D.new()
	mid_trim_mat.albedo_color = Color(0.16, 0.145, 0.17)
	mid_trim_mat.roughness = 0.86

	var mid_mat := StandardMaterial3D.new()
	mid_mat.albedo_color = Color(0.075, 0.095, 0.138)
	mid_mat.roughness = 0.94

	var far_mat := StandardMaterial3D.new()
	far_mat.albedo_color = Color(0.052, 0.072, 0.112)
	far_mat.roughness = 0.96

	var has_px_haveli := ResourceLoader.exists(PX_HAVELI)
	var has_px_clock := ResourceLoader.exists(PX_CLOCKTOWER)
	var has_px_cycle := ResourceLoader.exists(PX_CYCLE_RICK)
	var has_px_roof := ResourceLoader.exists(PX_ROOFTOP_KIT)
	var has_px_stalls := ResourceLoader.exists(PX_MID_STALLS)
	var has_px_peepal := ResourceLoader.exists(PX_MID_PEEPAL)
	var has_px_lamp := ResourceLoader.exists(PX_MID_LAMP)
	var has_px_thela := ResourceLoader.exists(PX_MID_THELA)
	var has_px_bridge := ResourceLoader.exists(PX_MID_BRIDGE)
	var has_px_jama := ResourceLoader.exists(PX_FAR_JAMA)
	var has_px_tank := ResourceLoader.exists(PX_FAR_TANK)
	var has_px_tenement := ResourceLoader.exists(PX_FAR_TENEMENT)
	var has_px_minaret := ResourceLoader.exists(PX_FAR_MINARET)
	var has_px_pylon := ResourceLoader.exists(PX_FAR_PYLON)
	var has_bg_auto := ResourceLoader.exists(BG_AUTO_RICK)
	var has_bg_facade := ResourceLoader.exists(BG_UPPER_FACADE)
	var has_bg_beacon := ResourceLoader.exists(BG_HAVELI_BEACON)
	var has_bg_tailor := ResourceLoader.exists(BG_TAILOR_SHOP)
	var has_bg_pole := ResourceLoader.exists(BG_UTILITY_POLE)
	var has_vol_shader := ResourceLoader.exists("res://game/assets/vfx/volumetric_light_shaft.gdshader")
	var vol_shader: Shader = load("res://game/assets/vfx/volumetric_light_shaft.gdshader") if has_vol_shader else null

	# -------------------------------------------------------------------------
	# LAYER 3: MIDGROUND OLD DELHI COURTYARDS, HAVELIS, BAZAAR STALLS, LAMPS & TREES (Z = -7.0..-14.5)
	# Tightened 14.5m rhythm so EVERY courtyard vista showcases rich overlapping 3D depth!
	# (Stages with hand-crafted Hero Parallax Dioramas can pass skip_generic_midground = true.)
	# -------------------------------------------------------------------------
	var skip_mid := bool(opts.get("skip_generic_midground", false))
	var mx := start_x + 5.5 + float((stage_seed * 3) % 7)
	var midx := 0
	var mid_step := 13.8 + float(stage_seed % 3) * 1.1
	while (not skip_mid) and mx < end_x - 2.0:
		var mz := -10.8 if ((midx + stage_seed) % 2 == 0) else -12.6
		if has_px_haveli and ((midx + stage_seed) % 2 == 0 or not has_px_stalls):
			var hav_yaw := float((((midx + stage_seed) % 3) - 1) * 7)
			var hav_h := 8.6 + float(((midx * 5 + stage_seed * 3) % 4)) * 0.45
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_HAVELI, hav_h, hav_yaw, Vector3(mx, floor_y - 0.12, mz),
				{"name": "MidHaveliGlb_%02d" % midx, "roughness": 0.84, "keep_emissive": true, "emissive_energy": 1.85, "tint": Color(0.72, 0.78, 0.88), "cast_shadow": false}
			)
			# Radiant Demo-1 warm golden window glow + actual amber pool on the wet courtyard cobbles!
			var hav_glow := OmniLight3D.new()
			hav_glow.name = "MidHaveliWarmPool_%02d" % midx
			hav_glow.position = Vector3(mx, floor_y + 4.4, mz + 3.2)
			hav_glow.light_color = Color(1.0, 0.68, 0.28)
			hav_glow.light_energy = 3.2
			hav_glow.omni_range = 12.5
			hav_glow.omni_attenuation = 1.4
			hav_glow.shadow_enabled = false
			sky.add_child(hav_glow)
		elif has_px_stalls and midx % 2 == 1:
			var stall_yaw := float(((midx % 3) - 1) * 5)
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_MID_STALLS, 4.15, stall_yaw, Vector3(mx, floor_y - 0.08, mz + 2.2),
				{"name": "MidBazaarStalls_%02d" % midx, "roughness": 0.80, "keep_emissive": true, "emissive_energy": 1.6, "tint": Color(0.68, 0.74, 0.84), "cast_shadow": false}
			)
		elif has_bg_facade or has_bg_tailor:
			var fb_glb := BG_UPPER_FACADE if (has_bg_facade and (midx % 2 == 0 or not has_bg_tailor)) else BG_TAILOR_SHOP
			var fb_h := 7.4 if fb_glb == BG_UPPER_FACADE else 4.8
			GlbAssetLoader.mount_uniform_grounded(
				sky, fb_glb, fb_h, float(((midx % 3) - 1) * 6), Vector3(mx, floor_y - 0.10, mz),
				{"name": "MidDelhiFacadeGlb_%02d" % midx, "roughness": 0.84, "keep_emissive": true, "emissive_energy": 1.8, "tint": Color(0.62, 0.68, 0.78), "cast_shadow": false}
			)
			if has_bg_beacon and midx % 2 == 0:
				GlbAssetLoader.mount_uniform_grounded(
					sky, BG_HAVELI_BEACON, 3.2, 0.0, Vector3(mx, floor_y + 3.1, mz + 1.35),
					{"name": "MidHaveliBeacon_%02d" % midx, "roughness": 0.76, "keep_emissive": true, "emissive_energy": 2.4, "cast_shadow": false}
				)
		else:
			var hav := Node3D.new()
			hav.name = "MidHaveliJharokha_%02d" % midx
			hav.position = Vector3(mx, floor_y, mz)
			sky.add_child(hav)

			var facade := MeshInstance3D.new()
			var fbm := BoxMesh.new()
			fbm.size = Vector3(8.6, 7.6, 2.4)
			facade.mesh = fbm
			facade.position = Vector3(0.0, 3.8, 0.0)
			facade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			facade.material_override = mid_haveli_mat
			hav.add_child(facade)

			var hav_win_mat := StandardMaterial3D.new()
			hav_win_mat.albedo_color = Color(1.0, 0.74, 0.34)
			hav_win_mat.emission_enabled = true
			hav_win_mat.emission = Color(1.0, 0.68, 0.24)
			hav_win_mat.emission_energy_multiplier = 2.6
			sky_anim.register_window_flicker(hav_win_mat, 2.6, 0.38, 1.8 + fmod(float(midx) * 0.43, 1.2), float(midx) * 1.4)

			for a in range(-1, 2):
				var arch_win := MeshInstance3D.new()
				var awm := BoxMesh.new()
				awm.size = Vector3(1.10, 1.65, 0.14)
				arch_win.mesh = awm
				arch_win.position = Vector3(float(a) * 1.85, 4.45, 1.26)
				arch_win.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				arch_win.material_override = hav_win_mat
				hav.add_child(arch_win)

		# Warm diagonal golden god-ray window light shaft spilling from midground Haveli onto wet cobbles (Demo 1!)
		if vol_shader != null and midx % 2 == 0:
			var ray := MeshInstance3D.new()
			ray.name = "MidHaveliWindowShaft_%02d" % midx
			var rcyl := CylinderMesh.new()
			rcyl.top_radius = 0.72
			rcyl.bottom_radius = 2.85
			rcyl.height = 7.4
			rcyl.radial_segments = 12
			ray.mesh = rcyl
			ray.position = Vector3(mx, floor_y + 2.85, mz + 3.4)
			ray.rotation_degrees = Vector3(44.0, 0.0, 0.0)
			ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var rmat := ShaderMaterial.new()
			rmat.shader = vol_shader
			rmat.set_shader_parameter("shaft_color", Color(1.0, 0.72, 0.30, 1.0))
			rmat.set_shader_parameter("intensity", 0.20)
			rmat.set_shader_parameter("dust_speed", 0.26)
			ray.material_override = rmat
			sky.add_child(ray)

		# Parked side-on Cycle Rickshaw & Auto Rickshaw silhouettes on the wet midground street (Demo 3!)
		if midx % 2 == 0 and has_px_cycle:
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_CYCLE_RICK, 2.05, 86.0 if (midx % 4 == 0) else -94.0,
				Vector3(mx + 3.4, floor_y - 0.06, -7.8),
				{"name": "MidCycleRickshaw_%02d" % midx, "roughness": 0.68, "tint": Color(0.46, 0.52, 0.62), "cast_shadow": false}
			)
		elif midx % 2 == 1 and has_bg_auto:
			GlbAssetLoader.mount_uniform_grounded(
				sky, BG_AUTO_RICK, 2.15, 78.0 if (midx % 4 == 1) else -102.0,
				Vector3(mx - 2.8, floor_y - 0.06, -8.4),
				{"name": "MidCourtyardAuto_%02d" % midx, "roughness": 0.66, "tint": Color(0.42, 0.48, 0.58), "cast_shadow": false}
			)
		elif has_px_thela:
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_MID_THELA, 1.45, 84.0,
				Vector3(mx - 3.2, floor_y - 0.06, -8.2),
				{"name": "MidHandcartThela_%02d" % midx, "roughness": 0.78, "tint": Color(0.42, 0.46, 0.54), "cast_shadow": false}
			)

		# Wind-swaying gnarled courtyard Peepal tree breaking masonry silhouettes between buildings
		if has_px_peepal and midx % 2 == 1:
			var tree_pivot := Node3D.new()
			tree_pivot.name = "MidPeepalPivot_%02d" % midx
			tree_pivot.position = Vector3(mx + 5.8, floor_y - 0.10, -11.4)
			sky.add_child(tree_pivot)
			GlbAssetLoader.mount_uniform_grounded(
				tree_pivot, PX_MID_PEEPAL, 6.4, float((midx % 3) * 32 - 32), Vector3.ZERO,
				{"name": "MidPeepalTree_%02d" % midx, "roughness": 0.84, "tint": Color(0.44, 0.52, 0.56), "cast_shadow": false}
			)
			sky_anim.register_sway(tree_pivot, 0.022, 0.78, float(midx) * 1.5, Vector3(0.15, 0.0, 1.0))

		# Colonial cast-iron streetlamp — MEASURED GLB IS 2.35x DEEPER IN Z THAN X -> yaw ±90° shows scrolled bracket!
		if has_px_lamp:
			var lamp_x := mx - 4.4 if (midx % 2 == 0) else mx + 4.4
			var lamp_z := -8.2 if (midx % 2 == 0) else -9.4
			var lamp_yaw := 90.0 if (midx % 2 == 0) else -90.0
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_MID_LAMP, 4.75, lamp_yaw, Vector3(lamp_x, floor_y - 0.06, lamp_z),
				{"name": "MidColonialLamp_%02d" % midx, "roughness": 0.56, "keep_emissive": true, "emissive_energy": 2.6, "cast_shadow": false}
			)
			# Real glowing amber lamp head + subtle wet cobble reflection pool (Demo 3!)
			var arm_dir := 0.82 if (lamp_yaw > 0.0) else -0.82
			var lamp_light := OmniLight3D.new()
			lamp_light.name = "MidColonialLampLight_%02d" % midx
			lamp_light.position = Vector3(lamp_x + arm_dir, floor_y + 4.15, lamp_z + 0.35)
			lamp_light.light_color = Color(1.0, 0.72, 0.32)
			lamp_light.light_energy = 2.4
			lamp_light.omni_range = 9.5
			lamp_light.omni_attenuation = 1.5
			lamp_light.shadow_enabled = false
			sky.add_child(lamp_light)

		if has_px_bridge and midx % 4 == 2:
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_MID_BRIDGE, 5.4, 0.0, Vector3(mx + 7.5, floor_y + 2.2, -14.2),
				{"name": "MidArchedBridge_%02d" % midx, "roughness": 0.88, "tint": Color(0.36, 0.42, 0.52), "cast_shadow": false}
			)

		mx += mid_step
		midx += 1

	# -------------------------------------------------------------------------
	# LAYER 4: FRUSTUM-CALIBRATED FAR OLD DELHI SKYLINE (Z = -20.5..-31.5)
	# Per-stage deterministic layout (stage_seed) eliminates cloned skylines across Stages 03-06!
	# -------------------------------------------------------------------------
	var x := start_x - 10.0 + float((stage_seed * 2) % 6)
	var idx := 0
	var far_step := 10.6 + float((stage_seed * 3) % 4) * 0.7
	while x < end_x + 16.0:
		var bh := 11.0 + float(((idx * 17 + stage_seed * 11) % 5)) * 0.82
		var bz := -20.8 if ((idx + stage_seed) % 2 == 0) else -25.2
		if has_px_tenement and ((idx + stage_seed) % 2 == 0 or not has_px_roof):
			var ten_h := clampf(bh + 0.6, 11.2, 14.5)
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_FAR_TENEMENT, ten_h, float((((idx + stage_seed) % 3) - 1) * 8), Vector3(x, floor_y - 0.6, bz),
				{"name": "SkylineTenement_%02d" % idx, "roughness": 0.92, "keep_emissive": true, "emissive_energy": 2.0, "tint": Color(0.40, 0.48, 0.64), "cast_shadow": false}
			)
			# Flickering warm amber tenement window slits glowing through the monsoon haze (Demo 3!)
			if not skip_win_boxes:
				var t_win_mat := StandardMaterial3D.new()
				t_win_mat.albedo_color = Color(1.0, 0.76, 0.36)
				t_win_mat.emission_enabled = true
				t_win_mat.emission = Color(1.0, 0.68, 0.24)
				t_win_mat.emission_energy_multiplier = 2.8
				sky_anim.register_window_flicker(t_win_mat, 2.8, 0.45, 1.4 + fmod(float(idx) * 0.37, 1.4), float(idx) * 1.9)
				for w_i in range(2):
					var twin := MeshInstance3D.new()
					twin.name = "TenementLitWin_%02d_%d" % [idx, w_i]
					var twm := BoxMesh.new()
					twm.size = Vector3(0.54, 0.86, 0.14)
					twin.mesh = twm
					twin.position = Vector3(x + (-1.5 + float(w_i) * 3.1), floor_y + ten_h * (0.48 + float(w_i) * 0.18), bz + 3.2)
					twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					twin.material_override = t_win_mat
					sky.add_child(twin)
		elif has_px_roof:
			var roof_h := clampf(bh, 9.0, 11.4)
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_ROOFTOP_KIT, roof_h, float((idx % 2) * 180 + ((idx % 3) - 1) * 8), Vector3(x, floor_y - 0.6, bz),
				{"name": "SkylineRoofKit_%02d" % idx, "roughness": 0.92, "tint": Color(0.38, 0.46, 0.62), "cast_shadow": false}
			)
		elif has_bg_facade:
			var fac_h := clampf(bh + 0.6, 9.6, 12.2)
			GlbAssetLoader.mount_uniform_grounded(
				sky, BG_UPPER_FACADE, fac_h, float(((idx % 3) - 1) * 8), Vector3(x, floor_y - 0.6, bz),
				{"name": "SkylineColonialFacade_%02d" % idx, "roughness": 0.92, "tint": Color(0.34, 0.42, 0.58) if (idx % 2 == 0) else Color(0.28, 0.36, 0.52), "cast_shadow": false}
			)
			# Flickering amber window glow cutting through distant monsoon haze
			if not skip_win_boxes:
				var f_win_mat := StandardMaterial3D.new()
				f_win_mat.albedo_color = Color(1.0, 0.74, 0.34)
				f_win_mat.emission_enabled = true
				f_win_mat.emission = Color(1.0, 0.66, 0.24)
				f_win_mat.emission_energy_multiplier = 2.6
				sky_anim.register_window_flicker(f_win_mat, 2.6, 0.42, 1.3 + fmod(float(idx) * 0.31, 1.2), float(idx) * 1.7)
				for w_i in range(2):
					var fwin := MeshInstance3D.new()
					fwin.name = "SkylineLitWin_%02d_%d" % [idx, w_i]
					var fwm := BoxMesh.new()
					fwm.size = Vector3(0.56, 0.92, 0.14)
					fwin.mesh = fwm
					fwin.position = Vector3(x + (-1.4 + float(w_i) * 2.8), floor_y + fac_h * (0.46 + float(w_i) * 0.18), bz + 2.6)
					fwin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					fwin.material_override = f_win_mat
					sky.add_child(fwin)
		else:
			var bw := 7.8 + float((idx * 17) % 5)
			var bldg := MeshInstance3D.new()
			bldg.name = "SkylineHaveli_%02d" % idx
			var bm := BoxMesh.new()
			bm.size = Vector3(bw, bh, 4.5)
			bldg.mesh = bm
			bldg.position = Vector3(x, floor_y + bh * 0.5 - 0.6, bz)
			bldg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bldg.material_override = mid_mat if (idx % 2 == 0) else far_mat
			sky.add_child(bldg)

		if idx % 4 == 1 and has_px_tank:
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_FAR_TANK, 5.2, 0.0, Vector3(x + 1.5, floor_y + bh - 1.2, bz - 0.8),
				{"name": "SkylineWaterTank_%02d" % idx, "roughness": 0.92, "tint": Color(0.32, 0.40, 0.54), "cast_shadow": false}
			)
		elif idx % 5 == 4 and has_px_pylon:
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_FAR_PYLON, 7.6, 0.0, Vector3(x - 1.2, floor_y + bh - 1.4, bz - 0.8),
				{"name": "SkylineTelegraphPylon_%02d" % idx, "roughness": 0.92, "tint": Color(0.28, 0.36, 0.50), "cast_shadow": false}
			)
		elif idx % 4 == 2 and has_bg_pole:
			GlbAssetLoader.mount_uniform_grounded(
				sky, BG_UTILITY_POLE, 6.2, float((idx % 3) * 18 - 18), Vector3(x + 2.2, floor_y + bh - 2.2, bz + 1.2),
				{"name": "SkylineUtilityMast_%02d" % idx, "roughness": 0.90, "tint": Color(0.26, 0.34, 0.48), "cast_shadow": false}
			)

		x += far_step
		idx += 1

	# Hero Mughal Jama Masjid Dome & Minaret silhouettes framed uniquely per stage (Z = -30.5)
	var default_j0 := start_x + span_x * (0.16 + float((stage_seed * 13) % 24) * 0.01)
	var default_j1 := start_x + span_x * (0.64 + float((stage_seed * 17) % 22) * 0.01)
	if has_px_jama:
		var jama_xs: Array = opts.get("jama_xs", [default_j0, default_j1]) as Array
		for ji in range(jama_xs.size()):
			var jx := float(jama_xs[ji])
			GlbAssetLoader.mount_uniform_grounded(
				sky, PX_FAR_JAMA, 13.8, 0.0, Vector3(jx, floor_y - 0.5, -30.5),
				{"name": "HeroJamaMasjidSkyline_%d" % ji, "roughness": 0.92, "tint": Color(0.38, 0.48, 0.64), "cast_shadow": false}
			)
	if has_px_minaret:
		var min_frac := 0.14 if (stage_seed % 2 == 0) else 0.84
		GlbAssetLoader.mount_uniform_grounded(
			sky, PX_FAR_MINARET, 13.6, 0.0, Vector3(start_x + span_x * min_frac, floor_y - 0.5, -29.8),
			{"name": "HeroBrokenMinaret", "roughness": 0.92, "tint": Color(0.34, 0.42, 0.58), "cast_shadow": false}
		)

	# -------------------------------------------------------------------------
	# HERO LANDMARK: OLD DELHI GHANTA GHAR CLOCKTOWER (Z = -29.5, height = 16.5m)
	# Uniquely positioned per stage so Stages 03-06 never clone the same landmark rhythm!
	# -------------------------------------------------------------------------
	var default_tower_frac := 0.36 + float((stage_seed * 19) % 34) * 0.01
	var tower_x := float(opts.get("clocktower_x", start_x + span_x * default_tower_frac))
	var clock_glow_mat := StandardMaterial3D.new()
	clock_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	clock_glow_mat.disable_fog = true
	clock_glow_mat.albedo_color = Color(1.0, 0.86, 0.52)
	clock_glow_mat.emission_enabled = true
	clock_glow_mat.emission = Color(1.0, 0.76, 0.34)
	clock_glow_mat.emission_energy_multiplier = 3.2

	if has_px_clock:
		GlbAssetLoader.mount_uniform_grounded(
			sky, PX_CLOCKTOWER, 16.5, 0.0, Vector3(tower_x, floor_y - 0.6, -29.5),
			{"name": "GhantaGharClocktowerGlb", "roughness": 0.88, "keep_emissive": true, "emissive_energy": 2.8, "tint": Color(0.52, 0.58, 0.70), "cast_shadow": false}
		)
		# Soft warm golden glowing halo over the clockface so Ghanta Ghar shines luminously through monsoon mist!
		var cf_halo := MeshInstance3D.new()
		cf_halo.name = "GhantaGharClockGlowHalo"
		var cfm := SphereMesh.new()
		cfm.radius = 1.05
		cfm.height = 2.10
		cf_halo.mesh = cfm
		cf_halo.position = Vector3(tower_x, floor_y + 9.85, -27.8)
		cf_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cfh_mat := StandardMaterial3D.new()
		cfh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cfh_mat.disable_fog = true
		cfh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cfh_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		cfh_mat.albedo_color = Color(1.0, 0.78, 0.36, 0.32)
		cf_halo.material_override = cfh_mat
		sky.add_child(cf_halo)
	else:
		var tower := Node3D.new()
		tower.name = "GhantaGharClocktower"
		tower.position = Vector3(tower_x, floor_y - 0.6, -29.5)
		sky.add_child(tower)

		var shaft := MeshInstance3D.new()
		var sbm := BoxMesh.new()
		sbm.size = Vector3(3.4, 11.2, 3.4)
		shaft.mesh = sbm
		shaft.position = Vector3(0.0, 5.6, 0.0)
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shaft.material_override = far_mat
		tower.add_child(shaft)

		var belfry := MeshInstance3D.new()
		var bfm := BoxMesh.new()
		bfm.size = Vector3(3.9, 3.0, 3.9)
		belfry.mesh = bfm
		belfry.position = Vector3(0.0, 10.6, 0.0)
		belfry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		belfry.material_override = mid_mat
		tower.add_child(belfry)

		var clock_face := MeshInstance3D.new()
		clock_face.name = "ClockfaceDisc"
		var cfm2 := CylinderMesh.new()
		cfm2.top_radius = 0.98
		cfm2.bottom_radius = 0.98
		cfm2.height = 0.16
		clock_face.mesh = cfm2
		clock_face.position = Vector3(0.0, 10.6, 2.02)
		clock_face.rotation_degrees.x = 90.0
		clock_face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		clock_face.material_override = clock_glow_mat
		tower.add_child(clock_face)

	# -------------------------------------------------------------------------
	# LAYER 4B: PROCEDURAL MONSOON MOON DISC + SILVER-RIMMED DRIFTING STORM CLOUDS
	# Eliminates the two-sphere bull's-eye target and invisible dark-on-dark clouds!
	# -------------------------------------------------------------------------
	const MOON_SHADER_PATH := "res://game/assets/vfx/moon_disc.gdshader"
	var default_moon_frac := 0.18 + float((stage_seed * 23) % 52) * 0.01
	var moon_x := float(opts.get("moon_x", start_x + span_x * default_moon_frac))
	var moon := MeshInstance3D.new()
	moon.name = "MonsoonFullMoon"
	var mqm := QuadMesh.new()
	mqm.size = Vector2(18.5, 18.5)
	moon.mesh = mqm
	moon.position = Vector3(moon_x, floor_y + 12.2 + float(stage_seed % 3) * 0.9, -45.5)
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if ResourceLoader.exists(MOON_SHADER_PATH):
		var moon_sh := ShaderMaterial.new()
		moon_sh.shader = load(MOON_SHADER_PATH)
		moon_sh.set_shader_parameter("disc_radius", 0.22)
		moon_sh.set_shader_parameter("halo_strength", 0.62)
		moon_sh.set_shader_parameter("haze_veiling", 0.18)
		moon.material_override = moon_sh
	else:
		var moon_mat := StandardMaterial3D.new()
		moon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		moon_mat.disable_fog = true
		moon_mat.albedo_color = Color(0.88, 0.93, 1.0)
		moon.material_override = moon_mat
	sky.add_child(moon)

	# Two depth bands (Z = -38.0 and -43.5) with visible moonlit silver-blue rim highlights
	for ci in range(8):
		var cloud := MeshInstance3D.new()
		cloud.name = "MonsoonStormCloud_%02d" % ci
		var cqm := QuadMesh.new()
		cqm.size = Vector2(24.0 + float(ci % 3) * 8.5, 7.2 + float(ci % 2) * 2.4)
		cloud.mesh = cqm
		var cx_start := start_x + span_x * (0.04 + float(ci) * 0.13) + float((stage_seed * 7) % 11)
		var cz_band := -38.0 if (ci % 2 == 0) else -43.5
		cloud.position = Vector3(cx_start, floor_y + 10.6 + float(ci % 3) * 2.2, cz_band)
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mist_shader != null:
			var cmat := ShaderMaterial.new()
			cmat.shader = mist_shader
			cmat.set_shader_parameter("mist_color", Color(0.24, 0.34, 0.50, 0.72 if (ci % 2 == 0) else 0.60))
			cmat.set_shader_parameter("drift_speed", 0.016 + float(ci % 3) * 0.006)
			cmat.set_shader_parameter("noise_scale", 2.3 + float(ci % 2) * 0.4)
			cmat.set_shader_parameter("cloud_mode", 1.0)
			cloud.material_override = cmat
		else:
			var cloud_mat := StandardMaterial3D.new()
			cloud_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cloud_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			cloud_mat.albedo_color = Color(0.22, 0.32, 0.48, 0.48)
			cloud.material_override = cloud_mat
		sky.add_child(cloud)
		sky_anim.register_cloud_drift(cloud, 0.45 + float(ci % 3) * 0.22, start_x - 24.0, end_x + 28.0)

	return sky

static func add_tutorial_prompt_zone(
	parent: Node3D,
	prompt_id: String,
	pos: Vector3,
	box_size: Vector3,
	key_text: String,
	headline: String,
	detail: String,
	action_name_for_glyph: StringName = &"",
	dismiss_action: StringName = &"",
	key_prefix: String = ""
) -> TutorialPromptZone:
	## Places a first-time contextual AAA button indicator trigger zone along the stage.
	var tz := TutorialPromptZone.new()
	tz.name = "TutorialPrompt_%s" % prompt_id
	tz.position = pos
	tz.prompt_id = prompt_id
	tz.key_text = key_text
	tz.action_name_for_glyph = action_name_for_glyph
	tz.key_prefix = key_prefix
	tz.headline = headline
	tz.detail = detail
	tz.dismiss_action = dismiss_action
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	col.shape = shape
	tz.add_child(col)
	parent.add_child(tz)
	return tz

static func add_story_whisper_zone(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	box_size: Vector3,
	whisper_text: String,
	duration_sec: float = 5.4
) -> StoryWhisperZone:
	## Places a one-shot atmospheric narration beat along the stage.
	var wz := StoryWhisperZone.new()
	wz.name = node_name
	wz.position = pos
	wz.whisper_text = whisper_text
	wz.duration_sec = duration_sec
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	col.shape = shape
	wz.add_child(col)
	parent.add_child(wz)
	return wz
