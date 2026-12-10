class_name RatSwarm
extends Area3D
## Living ground hazard (Stages 01, 06, 08, 09) + ambient scurrying alley rats mode (`ambient_scurry_only`).
## Instances multiple rigged units of rat_swarm_front.glb (or drain_swarm_front.glb in Stage 08) with embedded run/sniff/walk/jump/idle clips!

@export var surge_warn_distance: float = 2.6
@export var flushed_y_offset: float = 2.35
@export var rat_count: int = 7
@export var ambient_scurry_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/rat_swarm_front.glb"

var is_flushed: bool = false
var _origin_y: float = 0.0
var _hiss_cooldown: float = 0.0
var _scurry_time: float = 0.0
var _was_flushed: bool = false
var _scatter_blend: float = 0.0
var _decoy_scatter_timer: float = 0.0
var _rats: Array[Dictionary] = []
var _eye_glints_vfx: GPUParticles3D
var _flush_splash_vfx: GPUParticles3D

func _ready() -> void:
	if not ambient_scurry_only:
		add_to_group("enemy")
	_origin_y = global_position.y
	collision_layer = 1 << 2
	collision_mask = 1 << 1
	if ambient_scurry_only:
		monitoring = false
	else:
		body_entered.connect(_on_body_entered)
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)
	_build_scurry_visuals()

func _build_scurry_visuals() -> void:
	var visual_root := get_node_or_null("VisualRoot") as Node3D
	if visual_root == null:
		visual_root = Node3D.new()
		visual_root.name = "VisualRoot"
		add_child(visual_root)
	var gray := visual_root.get_node_or_null("GrayboxVisuals") as Node3D
	if gray:
		gray.visible = false

	var cluster := Node3D.new()
	cluster.name = "SwarmCluster"
	visual_root.add_child(cluster)

	var use_glb := ResourceLoader.exists(glb_model_path)

	for i in range(rat_count):
		var rat := Node3D.new()
		rat.name = "RatUnit_%02d" % i
		var phase := float(i) * 1.13
		var base_x := lerpf(-1.28, 1.28, float(i) / maxf(float(rat_count - 1), 1.0))
		var base_z := sin(phase * 1.9) * 0.42
		var speed := 2.9 + fmod(float(i) * 0.67, 1.9)
		var amp := 0.36 + fmod(float(i) * 0.29, 0.30)
		var unit_height := 0.42 + fmod(float(i) * 0.055, 0.12)
		var ap: AnimationPlayer = null
		var anim_map: Dictionary = {}

		if use_glb:
			# rat_swarm_front.glb / drain_swarm_front.glb face +Z; +90 deg Y points along +X
			var model := GlbAssetLoader.mount_uniform_grounded(
				rat, glb_model_path, unit_height, 90.0, Vector3.ZERO,
				{
					"name": "RatGlb",
					"roughness": 0.64,
					"enable_rim": true,
					"tint": Color(0.88, 0.84, 0.82),
				}
			)
			if model:
				ap = _find_anim(model)
				if ap:
					for raw_name in ap.get_animation_list():
						var lower := String(raw_name).to_lower()
						var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
						anim_map[short_name] = String(raw_name)
						var a_res := ap.get_animation(raw_name)
						if a_res:
							a_res.loop_mode = Animation.LOOP_LINEAR
					var start_clip := "walk" if (ambient_scurry_only and anim_map.has("walk")) else ("run" if anim_map.has("run") else "idle")
					if anim_map.has(start_clip):
						ap.play(String(anim_map[start_clip]))
						ap.seek(fmod(phase, 0.7), true)
						ap.speed_scale = 1.15 + fmod(float(i) * 0.17, 0.4)
		else:
			var fallback := MeshInstance3D.new()
			var cap := CapsuleMesh.new()
			cap.radius = 0.08
			cap.height = 0.30
			fallback.mesh = cap
			fallback.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			fallback.position = Vector3(0.0, 0.09, 0.0)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.14, 0.11, 0.10)
			fallback.material_override = mat
			rat.add_child(fallback)

		rat.position = Vector3(base_x, 0.0, base_z)
		cluster.add_child(rat)
		_rats.append({
			"node": rat,
			"ap": ap,
			"anims": anim_map,
			"base_x": base_x,
			"base_z": base_z,
			"phase": phase,
			"speed": speed,
			"amp": amp,
		})

	if not ambient_scurry_only:
		# Subtle dark-crimson swarm threat glint + tiny glistening eye specks in rain shadows
		var glint := OmniLight3D.new()
		glint.name = "SwarmThreatGlint"
		glint.position = Vector3(0.0, 0.28, 0.22)
		glint.light_color = Color(0.92, 0.28, 0.16)
		glint.light_energy = 0.18
		glint.omni_range = 2.0
		visual_root.add_child(glint)

		_eye_glints_vfx = GPUParticles3D.new()
		_eye_glints_vfx.name = "VFX_RatEyeGlints"
		_eye_glints_vfx.position = Vector3(0.0, 0.18, 0.12)
		_eye_glints_vfx.amount = 10
		_eye_glints_vfx.lifetime = 0.55
		_eye_glints_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var e_pm := ParticleProcessMaterial.new()
		e_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		e_pm.emission_box_extents = Vector3(1.25, 0.10, 0.40)
		e_pm.gravity = Vector3.ZERO
		e_pm.initial_velocity_min = 0.04
		e_pm.initial_velocity_max = 0.14
		e_pm.scale_min = 0.55
		e_pm.scale_max = 0.95
		e_pm.color = Color(1.0, 0.36, 0.18, 0.85)
		_eye_glints_vfx.process_material = e_pm
		var e_qm := QuadMesh.new()
		e_qm.size = Vector2(0.026, 0.026)
		if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
			var e_sh := ShaderMaterial.new()
			e_sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
			e_sh.set_shader_parameter("tint_color", Vector3(1.0, 0.34, 0.16))
			e_sh.set_shader_parameter("opacity", 0.78)
			e_sh.set_shader_parameter("softness", 2.2)
			e_sh.set_shader_parameter("hot_core", 0.65)
			e_qm.material = e_sh
		else:
			var e_mat := StandardMaterial3D.new()
			e_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			e_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			e_mat.albedo_color = Color(1.0, 0.34, 0.16, 0.78)
			e_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			e_qm.material = e_mat
		_eye_glints_vfx.draw_pass_1 = e_qm
		visual_root.add_child(_eye_glints_vfx)

	# Water splash burst when rats get flushed or scatter
	_flush_splash_vfx = GPUParticles3D.new()
	_flush_splash_vfx.name = "VFX_RatWaterSplash"
	_flush_splash_vfx.position = Vector3(0.0, 0.10, 0.0)
	_flush_splash_vfx.amount = 18
	_flush_splash_vfx.lifetime = 0.42
	_flush_splash_vfx.one_shot = true
	_flush_splash_vfx.explosiveness = 0.85
	_flush_splash_vfx.emitting = false
	_flush_splash_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var w_pm := ParticleProcessMaterial.new()
	w_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	w_pm.emission_box_extents = Vector3(1.15, 0.06, 0.32)
	w_pm.direction = Vector3(0.0, 1.0, 0.0)
	w_pm.spread = 58.0
	w_pm.initial_velocity_min = 1.3
	w_pm.initial_velocity_max = 2.8
	w_pm.gravity = Vector3(0.0, -9.8, 0.0)
	w_pm.scale_min = 0.55
	w_pm.scale_max = 1.05
	_flush_splash_vfx.process_material = w_pm
	var w_qm := QuadMesh.new()
	w_qm.size = Vector2(0.044, 0.044)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var w_sh := ShaderMaterial.new()
		w_sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		w_sh.set_shader_parameter("tint_color", Vector3(0.74, 0.86, 0.96))
		w_sh.set_shader_parameter("opacity", 0.68)
		w_sh.set_shader_parameter("softness", 2.6)
		w_sh.set_shader_parameter("hot_core", 0.22)
		w_qm.material = w_sh
	else:
		var w_mat := StandardMaterial3D.new()
		w_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		w_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		w_mat.albedo_color = Color(0.76, 0.88, 0.98, 0.68)
		w_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		w_qm.material = w_mat
	_flush_splash_vfx.draw_pass_1 = w_qm
	visual_root.add_child(_flush_splash_vfx)

func _physics_process(delta: float) -> void:
	_hiss_cooldown = maxf(0.0, _hiss_cooldown - delta)
	_scurry_time += delta * (1.7 if is_flushed else 1.0)

	var players := get_tree().get_nodes_in_group("player")
	var player: Node3D = players[0] as Node3D if not players.is_empty() else null
	var d := global_position.distance_to(player.global_position) if player else 999.0

	if ambient_scurry_only:
		var scatter_target := 1.0 if d < 3.4 else 0.0
		if scatter_target > 0.5 and _scatter_blend < 0.2 and _flush_splash_vfx:
			_flush_splash_vfx.restart()
			_flush_splash_vfx.emitting = true
		_scatter_blend = lerpf(_scatter_blend, scatter_target, clampf(delta * 5.0, 0.0, 1.0))
		for info in _rats:
			var rat := info["node"] as Node3D
			if rat == null:
				continue
			var t := _scurry_time * float(info["speed"]) * (1.6 if _scatter_blend > 0.3 else 0.85) + float(info["phase"])
			var dx := sin(t) * float(info["amp"])
			var vx := cos(t)
			var vz := -sin(t * 0.7) * 0.14
			rat.position.x = float(info["base_x"]) + dx
			rat.position.y = absf(sin(t * 2.2)) * 0.03
			rat.position.z = float(info["base_z"]) + cos(t * 0.7) * 0.14 - _scatter_blend * 1.35
			var desired_yaw := atan2(-vz, vx) if _scatter_blend < 0.35 else (PI * 0.5)
			rat.rotation.y = lerp_angle(rat.rotation.y, desired_yaw, clampf(delta * 10.0, 0.0, 1.0))
		return

	_decoy_scatter_timer = maxf(0.0, _decoy_scatter_timer - delta)
	var effectively_cleared := is_flushed or (_decoy_scatter_timer > 0.0)
	var target_y := _origin_y + (flushed_y_offset if is_flushed else 0.0)
	global_position.y = lerpf(global_position.y, target_y, clampf(delta * 8.0, 0.0, 1.0))
	monitoring = not effectively_cleared
	if _eye_glints_vfx:
		_eye_glints_vfx.emitting = not effectively_cleared

	var flush_changed := (effectively_cleared != _was_flushed)
	_was_flushed = effectively_cleared
	if flush_changed and effectively_cleared and _flush_splash_vfx:
		_flush_splash_vfx.restart()
		_flush_splash_vfx.emitting = true

	var decoy_retreat_z := -1.85 if (_decoy_scatter_timer > 0.0 and not is_flushed) else 0.0
	for info in _rats:
		var rat := info["node"] as Node3D
		if rat == null:
			continue
		var t := _scurry_time * float(info["speed"]) + float(info["phase"])
		var dx := sin(t) * float(info["amp"])
		var vx := cos(t)
		var vz := -sin(t * 0.7) * 0.14
		rat.position.x = float(info["base_x"]) + dx
		rat.position.y = absf(sin(t * 2.4)) * (0.16 if effectively_cleared else 0.03)
		rat.position.z = lerpf(rat.position.z, float(info["base_z"]) + cos(t * 0.7) * 0.14 + decoy_retreat_z, clampf(delta * 7.5, 0.0, 1.0))
		var desired_yaw := atan2(-vz, vx)
		rat.rotation.y = lerp_angle(rat.rotation.y, desired_yaw, clampf(delta * 12.0, 0.0, 1.0))

		if flush_changed:
			var ap := info["ap"] as AnimationPlayer
			var anims: Dictionary = info["anims"]
			if ap:
				var clip := "jump" if (effectively_cleared and anims.has("jump")) else ("run" if anims.has("run") else "walk")
				if anims.has(clip):
					ap.play(String(anims[clip]), 0.12)
					ap.speed_scale = 1.65 if effectively_cleared else 1.25

	if player == null:
		return
	var p := clampf(1.0 - (d / 10.0), 0.0, 0.85) if not is_flushed else 0.1
	GullyChaosDirector.register_predator_pressure(get_instance_id(), p)
	if not is_flushed and d < surge_warn_distance and _hiss_cooldown <= 0.0:
		_hiss_cooldown = 2.2
		GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 14.0)

func set_flushed(flushed: bool) -> void:
	is_flushed = flushed

func _on_noise_emitted(world_pos: Vector3, _intensity: float, _radius: float, tag: StringName) -> void:
	if tag == &"decoy_shatter" or tag == &"decoy_brick" or tag == &"decoy_clang":
		if global_position.distance_to(world_pos) <= 5.5:
			_decoy_scatter_timer = 3.4
			if _flush_splash_vfx:
				_flush_splash_vfx.restart()
				_flush_splash_vfx.emitting = true
			GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 14.0)

func reset_to_anchor() -> void:
	is_flushed = false
	_scatter_blend = 0.0
	_decoy_scatter_timer = 0.0
	global_position.y = _origin_y
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _on_body_entered(body: Node3D) -> void:
	if not ambient_scurry_only and not is_flushed and _decoy_scatter_timer <= 0.0 and body.is_in_group("player"):
		GullyEventBus.player_died.emit(&"rat_swarm", global_position)

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_anim(c)
		if found:
			return found
	return null
