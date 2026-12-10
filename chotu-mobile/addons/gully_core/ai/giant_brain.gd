class_name GiantBrain
extends Node3D
## Colossal Environmental Boss (ChaiStallGiant Stage 03, GiantSweeper Stage 09, GiantColossus Stage 10).
## Mounts its specific rigged giant GLB facing +Z toward Chotu and drives looming walk/idle/crouch_walk/sprint clips,
## plus a dramatic volumetric searchlight shaft and ground stomp shockwave burst VFX.

@export var sweep_span_x: float = 12.0
@export var sweep_speed: float = 0.75
@export var beam_half_width: float = 2.4
@export var exposure_kill_sec: float = 0.70
@export var stomp_interval_sec: float = 3.2
@export var glb_model_path: String = "res://assets/enemies/giant_colossus_front.glb"
@export var giant_height: float = 10.4
@export var ambient_sighting_only: bool = false
@export var patrol_walk_span_x: float = 0.0
@export var patrol_walk_speed: float = 0.28

var _anchor_x: float = 0.0
var _time: float = 0.0
var _stomp_timer: float = 0.0
var _caught_timer: float = 0.0
var _distract_timer: float = 0.0
var _distract_x: float = 0.0
var _beam_node: Node3D
var _beam_cone_mat: ShaderMaterial
var _beam_ground_light: OmniLight3D
var _stomp_vfx: GPUParticles3D
var _visual_root: Node3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("giant_boss")
	_anchor_x = global_position.x
	_beam_node = get_node_or_null("SearchlightBeam")
	_visual_root = get_node_or_null("VisualRoot")
	_mount_glb()
	_setup_giant_vfx()
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)

func _mount_glb() -> void:
	if _visual_root == null or not ResourceLoader.exists(glb_model_path):
		return
	var mount := _visual_root.get_node_or_null("ModelMount") as Node3D
	if mount == null:
		mount = Node3D.new()
		mount.name = "ModelMount"
		_visual_root.add_child(mount)
	# Giant GLBs face +Z — standing beyond the low courtyard parapet looking straight toward Chotu at Z = 0.0!
	var model := GlbAssetLoader.mount_uniform_grounded(
		mount, glb_model_path, giant_height, 0.0, Vector3.ZERO,
		{
			"name": "GiantGlb",
			"roughness": 0.64,
			"enable_rim": true,
			"tint": Color(0.95, 0.96, 1.0),
		}
	)
	if model:
		var gray := _visual_root.get_node_or_null("GrayboxVisuals") as Node3D
		if gray:
			gray.visible = false
		_anim_player = _find_anim(model)
		if _anim_player:
			for raw_name in _anim_player.get_animation_list():
				var lower := String(raw_name).to_lower()
				var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
				_anim_lookup[short_name] = String(raw_name)
				var a_res := _anim_player.get_animation(raw_name)
				if a_res:
					a_res.loop_mode = Animation.LOOP_LINEAR
			_play_anim("walk" if patrol_walk_span_x > 0.5 else "idle", 0.15, 0.55)

func _setup_giant_vfx() -> void:
	# Dedicated dramatic silhouette lighting so the towering Giant Colossus is UNMISTAKABLY visible in monsoon darkness!
	if _visual_root:
		var rim_light := OmniLight3D.new()
		rim_light.name = "GiantMoonRimLight"
		rim_light.position = Vector3(0.0, giant_height * 0.68, -2.4)
		rim_light.light_color = Color(0.54, 0.74, 1.0)
		rim_light.light_energy = 6.2
		rim_light.omni_range = 18.0
		rim_light.omni_attenuation = 1.15
		_visual_root.add_child(rim_light)

		var front_fill := OmniLight3D.new()
		front_fill.name = "GiantLanternKeyLight"
		front_fill.position = Vector3(0.0, giant_height * 0.52, 2.8)
		front_fill.light_color = Color(1.0, 0.72, 0.36)
		front_fill.light_energy = 4.8
		front_fill.omni_range = 16.0
		front_fill.omni_attenuation = 1.25
		_visual_root.add_child(front_fill)

		var eye_mat := StandardMaterial3D.new()
		eye_mat.albedo_color = Color(1.0, 0.82, 0.38)
		eye_mat.emission_enabled = true
		eye_mat.emission = Color(1.0, 0.72, 0.24)
		eye_mat.emission_energy_multiplier = 4.6
		for sx in [-0.26, 0.26]:
			var eye := MeshInstance3D.new()
			eye.name = "GiantEye_%s" % ("L" if sx < 0.0 else "R")
			var sph := SphereMesh.new()
			sph.radius = 0.11
			sph.height = 0.22
			eye.mesh = sph
			eye.position = Vector3(sx, giant_height * 0.84, 0.85)
			eye.material_override = eye_mat
			_visual_root.add_child(eye)

	if _beam_node:
		if ResourceLoader.exists("res://game/assets/vfx/volumetric_light_shaft.gdshader"):
			var cone := MeshInstance3D.new()
			cone.name = "VolumetricSearchlightCone"
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.50
			cyl.bottom_radius = beam_half_width * 1.32
			cyl.height = 11.2
			cyl.radial_segments = 18
			cone.mesh = cyl
			cone.position = Vector3(0.0, -5.5, 0.0)
			cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_beam_cone_mat = ShaderMaterial.new()
			_beam_cone_mat.shader = load("res://game/assets/vfx/volumetric_light_shaft.gdshader")
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, 0.84, 0.46, 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", 0.26 if ambient_sighting_only else 0.32)
			_beam_cone_mat.set_shader_parameter("dust_speed", 0.42)
			cone.material_override = _beam_cone_mat
			_beam_node.add_child(cone)

		_beam_ground_light = OmniLight3D.new()
		_beam_ground_light.name = "SearchlightGroundPool"
		_beam_ground_light.position = Vector3(0.0, -9.2, 0.2)
		_beam_ground_light.light_color = Color(1.0, 0.82, 0.42)
		_beam_ground_light.light_energy = 3.2 if ambient_sighting_only else 4.5
		_beam_ground_light.omni_range = 6.5
		_beam_node.add_child(_beam_ground_light)

	_stomp_vfx = GPUParticles3D.new()
	_stomp_vfx.name = "VFX_GiantStompRing"
	_stomp_vfx.position = Vector3(0.0, 0.16, 1.8)
	_stomp_vfx.amount = 36
	_stomp_vfx.lifetime = 0.72
	_stomp_vfx.one_shot = true
	_stomp_vfx.explosiveness = 0.92
	_stomp_vfx.emitting = false
	_stomp_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_height = 0.1
	pm.emission_ring_radius = 1.8
	pm.emission_ring_inner_radius = 1.2
	pm.direction = Vector3(0.0, 0.55, 0.0)
	pm.spread = 80.0
	pm.initial_velocity_min = 2.0
	pm.initial_velocity_max = 4.6
	pm.gravity = Vector3(0.0, -6.5, 0.0)
	pm.scale_min = 0.16
	pm.scale_max = 0.36
	pm.color = Color(0.76, 0.82, 0.90, 0.56)
	_stomp_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.38, 0.38)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sm.set_shader_parameter("steam_color", Color(0.74, 0.82, 0.90, 0.52))
		qm.material = sm
	_stomp_vfx.draw_pass_1 = qm
	add_child(_stomp_vfx)

func _physics_process(delta: float) -> void:
	_time += delta

	# Towering stalk across the open courtyard vista
	if patrol_walk_span_x > 0.25:
		var target_x := _anchor_x + sin(_time * patrol_walk_speed) * patrol_walk_span_x
		global_position.x = lerpf(global_position.x, target_x, clampf(delta * 2.2, 0.0, 1.0))

	var players := get_tree().get_nodes_in_group("player")
	var player: ChotuController25D = (players[0] as ChotuController25D) if not players.is_empty() else null
	var dist_to_player := absf(player.global_position.x - global_position.x) if player != null else 999.0

	_stomp_timer += delta
	if _stomp_timer >= stomp_interval_sec:
		_stomp_timer = 0.0
		if dist_to_player < 38.0:
			var proximity_scale := clampf(1.0 - (dist_to_player / 38.0), 0.15, 1.0)
			GullyEventBus.camera_trauma_requested.emit(0.28 * proximity_scale, global_position)
			GullyEventBus.foot_ripple_requested.emit(Vector3(global_position.x, 0.0, 0.0), 1.65 * proximity_scale)
			var settings_mgr := get_node_or_null("/root/GameSettingsManager")
			if settings_mgr and settings_mgr.has_method("rumble"):
				settings_mgr.rumble(0.25 * proximity_scale, 0.55 * proximity_scale, 0.22)
		if _stomp_vfx:
			_stomp_vfx.restart()
			_stomp_vfx.emitting = true

	var beam_x := global_position.x + sin(_time * sweep_speed) * sweep_span_x
	if _distract_timer > 0.0:
		_distract_timer -= delta
		beam_x = lerpf(beam_x, _distract_x, 0.85)
	if _beam_node:
		_beam_node.global_position.x = beam_x
	if _visual_root:
		var walk_dir := cos(_time * patrol_walk_speed) * patrol_walk_span_x
		var look_yaw := clampf((beam_x - global_position.x) * 0.032 + clampf(walk_dir * 0.04, -0.22, 0.22), -0.55, 0.55)
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, look_yaw, clampf(delta * 3.0, 0.0, 1.0))
		# Heavy towering stride bob when stalking
		var stride_bob := absf(sin(_time * (2.1 if patrol_walk_span_x > 0.25 else 0.9))) * (0.20 if patrol_walk_span_x > 0.25 else 0.07)
		_visual_root.position.y = stride_bob

	if player == null:
		return

	if ambient_sighting_only:
		var awe_pressure := clampf(1.0 - (dist_to_player / 24.0), 0.0, 0.42)
		GullyChaosDirector.register_predator_pressure(get_instance_id(), awe_pressure)
		_play_anim("walk" if patrol_walk_span_x > 0.25 else "idle", 0.25, 0.48)
		return

	var dist_x := absf(player.global_position.x - beam_x)
	var in_beam := dist_x <= beam_half_width and not player.is_in_crawlspace
	var proximity_p := clampf(1.0 - (dist_to_player / 30.0), 0.0, 0.9)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 1.0 if in_beam else proximity_p)

	if in_beam:
		_caught_timer += delta
		_play_anim("crouch_walk", 0.12, 0.95)
		if _beam_cone_mat:
			var t := clampf(_caught_timer / exposure_kill_sec, 0.0, 1.0)
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, lerpf(0.75, 0.20, t), lerpf(0.36, 0.12, t), 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", lerpf(0.32, 0.54, t))
		if _caught_timer >= exposure_kill_sec:
			_caught_timer = 0.0
			GullyEventBus.player_died.emit(&"giant_searchlight", global_position)
	else:
		_caught_timer = maxf(0.0, _caught_timer - delta * 2.0)
		_play_anim("walk" if (patrol_walk_span_x > 0.25 or absf(cos(_time * sweep_speed)) > 0.35) else "idle", 0.25, 0.52)
		if _beam_cone_mat:
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, 0.84, 0.46, 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", 0.30)

func _on_noise_emitted(world_pos: Vector3, _intensity: float, _radius: float, tag: StringName) -> void:
	if tag == &"decoy_clang" or tag == &"decoy_shatter" or tag == &"decoy_brick":
		_distract_x = world_pos.x
		_distract_timer = 5.2

func reset_to_anchor() -> void:
	global_position.x = _anchor_x
	_caught_timer = 0.0
	_distract_timer = 0.0
	_play_anim("walk" if patrol_walk_span_x > 0.25 else "idle", 0.15, 0.55)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _play_anim(clip: String, blend: float = 0.15, speed: float = 0.6) -> void:
	if _anim_player == null or not _anim_lookup.has(clip):
		return
	var resolved := String(_anim_lookup[clip])
	if _current_clip != clip or _anim_player.current_animation != resolved:
		_anim_player.play(resolved, blend)
		_current_clip = clip
	_anim_player.speed_scale = speed

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_anim(c)
		if found:
			return found
	return null
