class_name AlleyCat
extends Node3D
## Elevated Shelf & Wall Stalker (Stage 04 Halwai & Spice Lane + ambient rooftop/wall prowlers across Old Delhi).
## Patrols ledges using rigged alley_cat_front.glb with amber feline eye glint and pounce dust VFX.

@export var patrol_span_x: float = 8.0
@export var patrol_speed: float = 2.6
@export var detect_radius_x: float = 2.5
@export var ambient_prowl_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/alley_cat_front.glb"

var _origin_x: float = 0.0
var _origin_y: float = 0.0
var _time: float = 0.0
var _pounce_timer: float = 0.0
var _pause_timer: float = 0.0
var _visual: Node3D
var _eye_light: OmniLight3D
var _pounce_dust: GPUParticles3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	if not ambient_prowl_only:
		add_to_group("enemy")
	_origin_x = global_position.x
	_origin_y = global_position.y
	_mount_glb()
	_setup_cat_vfx()

func _mount_glb() -> void:
	var old_vis := get_node_or_null("CatVisual") as Node3D
	_visual = Node3D.new()
	_visual.name = "CatGlbRoot"
	add_child(_visual)

	var model: Node3D = null
	if ResourceLoader.exists(glb_model_path):
		model = GlbAssetLoader.mount_uniform_grounded(
			_visual, glb_model_path, 0.78, 90.0, Vector3.ZERO,
			{"name": "AlleyCatGlb", "roughness": 0.58, "enable_rim": true}
		)
	if model:
		if old_vis:
			old_vis.visible = false
		_anim_player = _find_anim(model)
		if _anim_player:
			for raw_name in _anim_player.get_animation_list():
				var lower := String(raw_name).to_lower()
				var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
				_anim_lookup[short_name] = String(raw_name)
				var a_res := _anim_player.get_animation(raw_name)
				if a_res and short_name != "attack":
					a_res.loop_mode = Animation.LOOP_LINEAR
			_play_anim("sneak", 0.1, 1.0)
	elif old_vis == null:
		# Graceful fallback silhouette if GLB not found
		var body := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.16
		cap.height = 0.68
		body.mesh = cap
		body.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		body.position = Vector3(0.0, 0.24, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.15, 0.14, 0.16)
		body.material_override = mat
		_visual.add_child(body)

func _setup_cat_vfx() -> void:
	if _visual == null:
		return
	_eye_light = OmniLight3D.new()
	_eye_light.name = "CatEyeGlint"
	_eye_light.position = Vector3(0.42, 0.44, 0.0)
	_eye_light.light_color = Color(0.84, 0.92, 0.44)
	_eye_light.light_energy = 0.18
	_eye_light.omni_range = 1.35
	_visual.add_child(_eye_light)

	_pounce_dust = GPUParticles3D.new()
	_pounce_dust.name = "VFX_CatPounceDust"
	_pounce_dust.position = Vector3(0.0, 0.06, 0.0)
	_pounce_dust.amount = 14
	_pounce_dust.lifetime = 0.42
	_pounce_dust.one_shot = true
	_pounce_dust.explosiveness = 0.88
	_pounce_dust.emitting = false
	_pounce_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.7, 0.0)
	pm.spread = 65.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 2.4
	pm.gravity = Vector3(0.0, -5.0, 0.0)
	pm.scale_min = 0.06
	pm.scale_max = 0.14
	pm.color = Color(0.78, 0.72, 0.62, 0.55)
	_pounce_dust.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.16, 0.16)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sm.set_shader_parameter("steam_color", Color(0.78, 0.74, 0.66, 0.50))
		qm.material = sm
	_pounce_dust.draw_pass_1 = qm
	add_child(_pounce_dust)

func _physics_process(delta: float) -> void:
	var freq := maxf(0.25, patrol_speed / maxf(patrol_span_x, 1.5))
	var players := get_tree().get_nodes_in_group("player")
	var player: ChotuController25D = players[0] as ChotuController25D if not players.is_empty() and players[0] is ChotuController25D else null

	if ambient_prowl_only:
		_process_ambient_prowl(player, freq, delta)
		return

	_time += delta
	global_position.x = _origin_x + sin(_time * freq) * patrol_span_x
	var vel_x := cos(_time * freq)
	if _visual:
		var yaw := 0.0 if vel_x >= 0.0 else PI
		_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 8.0, 0.0, 1.0))

	if player == null:
		return
	var beneath := absf(player.global_position.x - global_position.x) < detect_radius_x
	var exposed := not player.is_in_crawlspace and not player.is_crouching
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.85 if beneath else 0.15)
	if beneath and exposed:
		_pounce_timer += delta
		_play_anim("attack", 0.08, 1.25)
		if _eye_light:
			_eye_light.light_color = Color(1.0, 0.46, 0.18)
			_eye_light.light_energy = 0.58
		if _visual:
			_visual.position.y = lerpf(_visual.position.y, -0.14, clampf(delta * 10.0, 0.0, 1.0))
		if _pounce_timer >= 0.55:
			_pounce_timer = 0.0
			if _pounce_dust:
				_pounce_dust.restart()
				_pounce_dust.emitting = true
			GullyEventBus.player_died.emit(&"alley_cat", global_position)
	else:
		_pounce_timer = maxf(0.0, _pounce_timer - delta * 2.0)
		_play_anim("sneak", 0.16, 1.05)
		if _eye_light:
			_eye_light.light_color = Color(0.84, 0.92, 0.44)
			_eye_light.light_energy = 0.22
		if _visual:
			_visual.position.y = lerpf(_visual.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))

func _process_ambient_prowl(player: ChotuController25D, freq: float, delta: float) -> void:
	if _pause_timer > 0.0:
		_pause_timer -= delta
		_play_anim("idle", 0.18, 0.9)
		if player and _visual:
			var look_yaw := 0.0 if player.global_position.x >= global_position.x else PI
			_visual.rotation.y = lerp_angle(_visual.rotation.y, look_yaw, clampf(delta * 6.0, 0.0, 1.0))
		return

	var prev_sin := sin(_time * freq)
	var boost := 1.8 if (player and player.is_sprinting and global_position.distance_to(player.global_position) < 6.0) else 1.0
	_time += delta * boost
	var cur_sin := sin(_time * freq)
	global_position.x = _origin_x + cur_sin * patrol_span_x
	if absf(cur_sin) > 0.98 and absf(prev_sin) <= 0.98:
		_pause_timer = 1.4
		if _pounce_dust:
			_pounce_dust.restart()
			_pounce_dust.emitting = true
	var vel_x := cos(_time * freq)
	if _visual:
		var yaw := 0.0 if vel_x >= 0.0 else PI
		_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 8.0, 0.0, 1.0))
	_play_anim("run" if boost > 1.2 else "walk", 0.15, 1.15 if boost > 1.2 else 0.95)
	if _eye_light:
		_eye_light.light_energy = 0.18 + sin(_time * 3.1) * 0.05

func reset_to_anchor() -> void:
	_pounce_timer = 0.0
	_pause_timer = 0.0
	global_position.y = _origin_y
	if _visual:
		_visual.position.y = 0.0
	_play_anim("sneak", 0.1, 1.0)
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
