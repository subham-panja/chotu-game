class_name CrowSentry
extends Node3D
## Aerial Alarm Sentinel perched on overhead wires/eaves (Stage 06 + ambient watch across Old Delhi).
## Mounts res://assets/enemies/crow_sentry_front.glb with embedded takeoff, fly, glide, idle, walk clips.
## Fixes gliding crow movement so the crow actually patrols with its volumetric gaze cone and sheds feathers on alarm.

@export var sweep_range_x: float = 5.5
@export var sweep_speed: float = 1.15
@export var detect_half_width: float = 1.8
@export var flare_duration: float = 0.8
@export var ambient_perch_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/crow_sentry_front.glb"

var _time: float = 0.0
var _spot_timer: float = 0.0
var _alarm_cooldown: float = 0.0
var _startle_timer: float = 0.0
var _beam_node: Node3D
var _beam_light: SpotLight3D
var _beam_cone_mat: ShaderMaterial
var _visual_root: Node3D
var _feather_vfx: GPUParticles3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	if not ambient_perch_only:
		add_to_group("enemy")
	_beam_node = get_node_or_null("GazeBeam")
	if _beam_node:
		_beam_light = _beam_node.get_node_or_null("SpotLight3D") as SpotLight3D
		if ambient_perch_only:
			_beam_node.visible = false
		else:
			_setup_volumetric_gaze_cone()
	_visual_root = get_node_or_null("VisualRoot")
	_mount_glb()
	_setup_feather_vfx()

func _mount_glb() -> void:
	if _visual_root == null or not ResourceLoader.exists(glb_model_path):
		return
	var mount := _visual_root.get_node_or_null("ModelMount") as Node3D
	if mount == null:
		mount = Node3D.new()
		mount.name = "ModelMount"
		_visual_root.add_child(mount)
	var model := GlbAssetLoader.mount_uniform_grounded(
		mount, glb_model_path, 0.72, 0.0, Vector3.ZERO,
		{"name": "CrowGlb", "roughness": 0.42, "metallic": 0.15, "enable_rim": true}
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
			_play_anim("idle" if ambient_perch_only else "glide", 0.1, 1.0)

func _setup_volumetric_gaze_cone() -> void:
	if _beam_node == null or not ResourceLoader.exists("res://game/assets/vfx/volumetric_light_shaft.gdshader"):
		return
	var cone := MeshInstance3D.new()
	cone.name = "VolumetricGazeCone"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = detect_half_width * 1.15
	cyl.height = 6.2
	cyl.radial_segments = 16
	cone.mesh = cyl
	cone.position = Vector3(0.0, -3.1, 0.0)
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beam_cone_mat = ShaderMaterial.new()
	_beam_cone_mat.shader = load("res://game/assets/vfx/volumetric_light_shaft.gdshader")
	_beam_cone_mat.set_shader_parameter("shaft_color", Color(0.74, 0.88, 1.0, 1.0))
	_beam_cone_mat.set_shader_parameter("intensity", 0.14)
	_beam_cone_mat.set_shader_parameter("dust_speed", 0.28)
	cone.material_override = _beam_cone_mat
	_beam_node.add_child(cone)

func _setup_feather_vfx() -> void:
	if _visual_root == null:
		return
	_feather_vfx = GPUParticles3D.new()
	_feather_vfx.name = "VFX_CrowFeathers"
	_feather_vfx.position = Vector3(0.0, 0.28, 0.0)
	_feather_vfx.amount = 14
	_feather_vfx.lifetime = 1.15
	_feather_vfx.one_shot = true
	_feather_vfx.explosiveness = 0.82
	_feather_vfx.emitting = false
	_feather_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.4, 0.0)
	pm.spread = 80.0
	pm.initial_velocity_min = 0.8
	pm.initial_velocity_max = 2.4
	pm.gravity = Vector3(0.25, -1.8, 0.0)
	pm.scale_min = 0.06
	pm.scale_max = 0.13
	pm.color = Color(0.12, 0.13, 0.18, 0.92)
	_feather_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.14, 0.06)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = Color(0.10, 0.11, 0.16, 0.92)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = mat
	_feather_vfx.draw_pass_1 = qm
	_visual_root.add_child(_feather_vfx)

func _physics_process(delta: float) -> void:
	_time += delta
	var players := get_tree().get_nodes_in_group("player")
	var player: ChotuController25D = players[0] as ChotuController25D if not players.is_empty() and players[0] is ChotuController25D else null

	if ambient_perch_only:
		_process_ambient_perch(player, delta)
		return

	_alarm_cooldown = maxf(0.0, _alarm_cooldown - delta)
	var offset_x := sin(_time * sweep_speed) * sweep_range_x
	var scan_x := global_position.x + offset_x
	var sweep_vel := cos(_time * sweep_speed)
	if _beam_node:
		_beam_node.global_position.x = scan_x
	if _visual_root:
		# Move crow visually along its overhead glide patrol and bank smoothly into turns
		_visual_root.position.x = offset_x
		_visual_root.position.y = sin(_time * 2.6) * 0.14
		var target_yaw := (PI * 0.5) if sweep_vel >= 0.0 else (-PI * 0.5)
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, clampf(delta * 6.0, 0.0, 1.0))
		_visual_root.rotation.z = lerpf(_visual_root.rotation.z, clampf(-sweep_vel * 0.18, -0.22, 0.22), clampf(delta * 5.0, 0.0, 1.0))

	if player == null:
		return

	var in_beam := absf(player.global_position.x - scan_x) <= detect_half_width
	var exposed := not player.is_in_crawlspace and (not player.is_crouching or absf(player.velocity.x) > 0.25 or GullyChaosDirector.lightning_timer > 0.0)

	if in_beam and exposed:
		_spot_timer += delta
		_play_anim("fly", 0.08, 1.55)
		if _beam_light:
			_beam_light.light_color = Color(1.0, 0.34, 0.22)
		if _beam_cone_mat:
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, 0.32, 0.20, 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", 0.28)
		GullyChaosDirector.register_predator_pressure(get_instance_id(), clampf(_spot_timer / flare_duration, 0.35, 1.0))
		if _spot_timer >= flare_duration and _alarm_cooldown <= 0.0:
			_alarm_cooldown = 4.0
			_spot_timer = 0.0
			_play_anim("takeoff", 0.06, 1.35)
			if _feather_vfx:
				_feather_vfx.restart()
				_feather_vfx.emitting = true
			GullyEventBus.crow_alarm_triggered.emit(player.global_position)
			GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 24.0)
	else:
		_spot_timer = maxf(0.0, _spot_timer - delta * 2.0)
		_play_anim("glide", 0.2, 1.0)
		if _beam_light:
			_beam_light.light_color = Color(0.82, 0.90, 1.0)
		if _beam_cone_mat:
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(0.74, 0.88, 1.0, 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", 0.14)
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _process_ambient_perch(player: ChotuController25D, delta: float) -> void:
	if _visual_root == null:
		return
	_startle_timer = maxf(0.0, _startle_timer - delta)
	if player and player.is_sprinting and global_position.distance_to(player.global_position) < 5.2 and _startle_timer <= 0.0:
		_startle_timer = 1.2
		_play_anim("takeoff", 0.08, 1.2)
		if _feather_vfx:
			_feather_vfx.restart()
			_feather_vfx.emitting = true
	if _startle_timer > 0.0:
		_visual_root.position.y = sin(_startle_timer * 14.0) * 0.14
	else:
		_visual_root.position.y = lerpf(_visual_root.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		var hop_phase := fmod(_time, 5.2)
		if hop_phase > 4.2:
			_play_anim("walk", 0.15, 0.9)
			_visual_root.position.x = sin((hop_phase - 4.2) * PI) * 0.26
		else:
			_play_anim("idle", 0.2, 0.95)
			_visual_root.position.x = lerpf(_visual_root.position.x, 0.0, clampf(delta * 5.0, 0.0, 1.0))
		if player and global_position.distance_to(player.global_position) < 9.0:
			var dx := player.global_position.x - global_position.x
			var look_yaw := clampf(dx * 0.12, -0.85, 0.85)
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, look_yaw, clampf(delta * 4.5, 0.0, 1.0))
		else:
			_visual_root.rotation.y = sin(_time * 0.72) * 0.55

func reset_to_anchor() -> void:
	_spot_timer = 0.0
	_alarm_cooldown = 0.0
	_startle_timer = 0.0
	if _visual_root:
		_visual_root.position = Vector3.ZERO
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _play_anim(clip: String, blend: float = 0.12, speed: float = 1.0) -> void:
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
