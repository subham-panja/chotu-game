class_name RatSwarm
extends Area3D
## Living ground hazard (Stages 01, 06, 08, 09) + ambient scurrying alley rats mode (`ambient_scurry_only`).
## Instances a realistic, tightly choreographed pack of rat_swarm_front.glb (or drain_swarm_front.glb in Stage 08)
## with varied sizes, velocity-aligned elliptical foraging/swarming loops, and grounded drain-tunnel retreats on flush.

@export var surge_warn_distance: float = 2.8
@export var retreat_z_offset: float = -2.35
@export var rat_count: int = 9
@export var ambient_scurry_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/rat_swarm_front.glb"

var is_flushed: bool = false
var _origin_pos: Vector3 = Vector3.ZERO
var _hiss_cooldown: float = 0.0
var _scurry_time: float = 0.0
var _was_flushed: bool = false
var _retreat_blend: float = 0.0
var _scatter_blend: float = 0.0
var _decoy_scatter_timer: float = 0.0
var _rats: Array[Dictionary] = []
var _flush_splash_vfx: GPUParticles3D
var _scurry_mist_vfx: GPUParticles3D
var _threat_glint: OmniLight3D

func _ready() -> void:
	if not ambient_scurry_only:
		add_to_group("enemy")
	_origin_pos = global_position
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
	var count := mini(rat_count, 5) if ambient_scurry_only else maxi(rat_count, 8)
	var fur_tints: Array[Color] = [
		Color(0.76, 0.72, 0.70),
		Color(0.64, 0.60, 0.58),
		Color(0.84, 0.78, 0.74),
		Color(0.58, 0.54, 0.53),
	]

	for i in range(count):
		var rat := Node3D.new()
		rat.name = "RatUnit_%02d" % i
		var frac := float(i) / maxf(float(count - 1), 1.0)
		var phase := float(i) * 1.47 + 0.35
		# Staggered multi-row pack spread cleanly across the wet drain apron so units never fuse into a blob
		var row := i % 3
		var base_x := lerpf(-1.35, 1.35, frac) + sin(phase * 2.1) * 0.14
		var base_z := lerpf(-0.56, 0.56, float(row) / 2.0) + cos(phase * 1.7) * 0.12
		# Realistic Little Nightmares proportions: 0.24..0.32m tall (~0.48..0.64m long) — huge to tiny Chotu without bloating!
		var unit_height := (0.21 + fmod(float(i) * 0.028, 0.07)) if ambient_scurry_only else (0.24 + fmod(float(i) * 0.031, 0.085))
		var rx := (0.34 + fmod(float(i) * 0.19, 0.28)) if ambient_scurry_only else (0.44 + fmod(float(i) * 0.23, 0.36))
		var rz := 0.20 + fmod(float(i) * 0.13, 0.22)
		var omega := 2.0 + fmod(float(i) * 0.53, 1.35)
		var dir_sign := 1.0 if (i % 2 == 0) else -1.0
		var tint := fur_tints[i % fur_tints.size()]

		var ap: AnimationPlayer = null
		var anim_map: Dictionary = {}

		if use_glb:
			# rat_swarm_front.glb / drain_swarm_front.glb face +Z; +90 deg Y aligns nose with +X
			var model := GlbAssetLoader.mount_uniform_grounded(
				rat, glb_model_path, unit_height, 90.0, Vector3.ZERO,
				{
					"name": "RatGlb",
					"roughness": 0.54,
					"metallic": 0.05,
					"enable_rim": true,
					"tint": tint,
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
					var start_clip := "walk" if (ambient_scurry_only or i % 3 == 0) else "run"
					if not anim_map.has(start_clip):
						start_clip = "run" if anim_map.has("run") else "idle"
					if anim_map.has(start_clip):
						ap.play(String(anim_map[start_clip]))
						ap.seek(fmod(phase, 0.65), true)
						ap.speed_scale = 1.15 + fmod(float(i) * 0.19, 0.45)
		else:
			var fallback := MeshInstance3D.new()
			var cap := CapsuleMesh.new()
			cap.radius = 0.06
			cap.height = 0.24
			fallback.mesh = cap
			fallback.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			fallback.position = Vector3(0.0, 0.07, 0.0)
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
			"rx": rx,
			"rz": rz,
			"phase": phase,
			"omega": omega,
			"dir_sign": dir_sign,
			"drain_slot_x": lerpf(-0.95, 0.95, frac),
			"current_clip": "",
		})

	if not ambient_scurry_only:
		# Subtle low cool-amber wet sheen over the scurrying pack (no harsh red square particle blobs!)
		_threat_glint = OmniLight3D.new()
		_threat_glint.name = "SwarmWetSheen"
		_threat_glint.position = Vector3(0.0, 0.45, 0.45)
		_threat_glint.light_color = Color(0.76, 0.56, 0.44)
		_threat_glint.light_energy = 0.28
		_threat_glint.omni_range = 2.6
		visual_root.add_child(_threat_glint)

		# Delicate continuous wet paw spray kicking up off the flooded cobbles as the pack churns
		_scurry_mist_vfx = GPUParticles3D.new()
		_scurry_mist_vfx.name = "VFX_RatPawRipples"
		_scurry_mist_vfx.position = Vector3(0.0, 0.05, 0.0)
		_scurry_mist_vfx.amount = 14
		_scurry_mist_vfx.lifetime = 0.36
		_scurry_mist_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sm_pm := ParticleProcessMaterial.new()
		sm_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		sm_pm.emission_box_extents = Vector3(1.35, 0.03, 0.52)
		sm_pm.direction = Vector3(0.0, 1.0, 0.0)
		sm_pm.spread = 48.0
		sm_pm.initial_velocity_min = 0.35
		sm_pm.initial_velocity_max = 0.95
		sm_pm.gravity = Vector3(0.0, -7.2, 0.0)
		sm_pm.scale_min = 0.45
		sm_pm.scale_max = 0.85
		sm_pm.color = Color(0.68, 0.80, 0.92, 0.44)
		_scurry_mist_vfx.process_material = sm_pm
		var sm_qm := QuadMesh.new()
		sm_qm.size = Vector2(0.034, 0.034)
		if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
			var sm_sh := ShaderMaterial.new()
			sm_sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
			sm_sh.set_shader_parameter("tint_color", Vector3(0.70, 0.82, 0.94))
			sm_sh.set_shader_parameter("opacity", 0.46)
			sm_sh.set_shader_parameter("softness", 2.8)
			sm_sh.set_shader_parameter("hot_core", 0.14)
			sm_qm.material = sm_sh
		_scurry_mist_vfx.draw_pass_1 = sm_qm
		visual_root.add_child(_scurry_mist_vfx)

	# Water splash burst when rats bolt back into the drain archway on storm flush or decoy throw
	_flush_splash_vfx = GPUParticles3D.new()
	_flush_splash_vfx.name = "VFX_RatWaterSplash"
	_flush_splash_vfx.position = Vector3(0.0, 0.08, 0.0)
	_flush_splash_vfx.amount = 22
	_flush_splash_vfx.lifetime = 0.44
	_flush_splash_vfx.one_shot = true
	_flush_splash_vfx.explosiveness = 0.88
	_flush_splash_vfx.emitting = false
	_flush_splash_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var w_pm := ParticleProcessMaterial.new()
	w_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	w_pm.emission_box_extents = Vector3(1.25, 0.05, 0.42)
	w_pm.direction = Vector3(0.0, 1.0, -0.35).normalized()
	w_pm.spread = 54.0
	w_pm.initial_velocity_min = 1.2
	w_pm.initial_velocity_max = 2.6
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
		w_sh.set_shader_parameter("hot_core", 0.20)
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
	_scurry_time += delta * (1.55 if is_flushed else 1.0)

	var players := get_tree().get_nodes_in_group("player")
	var player: Node3D = players[0] as Node3D if not players.is_empty() else null
	var d := global_position.distance_to(player.global_position) if player else 999.0

	if ambient_scurry_only:
		var scatter_target := 1.0 if d < 3.6 else 0.0
		if scatter_target > 0.5 and _scatter_blend < 0.2 and _flush_splash_vfx:
			_flush_splash_vfx.restart()
			_flush_splash_vfx.emitting = true
		_scatter_blend = lerpf(_scatter_blend, scatter_target, clampf(delta * 5.2, 0.0, 1.0))
		for info in _rats:
			_update_single_rat(info, delta, _scatter_blend, -1.35, false)
		return

	_decoy_scatter_timer = maxf(0.0, _decoy_scatter_timer - delta)
	var effectively_cleared := is_flushed or (_decoy_scatter_timer > 0.0)
	var target_retreat := 1.0 if effectively_cleared else 0.0
	_retreat_blend = lerpf(_retreat_blend, target_retreat, clampf(delta * (6.5 if effectively_cleared else 4.2), 0.0, 1.0))

	# Keep the entire swarm grounded on the wet cobbles (never levitate in midair!)
	global_position.y = _origin_pos.y
	monitoring = _retreat_blend < 0.45
	if _scurry_mist_vfx:
		_scurry_mist_vfx.emitting = _retreat_blend < 0.65
	if _threat_glint:
		_threat_glint.light_energy = lerpf(0.28, 0.04, _retreat_blend)

	var flush_changed := (effectively_cleared != _was_flushed)
	_was_flushed = effectively_cleared
	if flush_changed and effectively_cleared and _flush_splash_vfx:
		_flush_splash_vfx.restart()
		_flush_splash_vfx.emitting = true

	for info in _rats:
		_update_single_rat(info, delta, _retreat_blend, retreat_z_offset, flush_changed)

	if player == null:
		return
	var p := clampf(1.0 - (d / 10.0), 0.0, 0.85) if not effectively_cleared else 0.08
	GullyChaosDirector.register_predator_pressure(get_instance_id(), p)
	if not effectively_cleared and d < surge_warn_distance and _hiss_cooldown <= 0.0:
		_hiss_cooldown = 2.2
		GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 14.0)

func _update_single_rat(info: Dictionary, delta: float, retreat_blend: float, retreat_z: float, force_clip_refresh: bool) -> void:
	var rat := info["node"] as Node3D
	if rat == null:
		return
	var omega := float(info["omega"]) * float(info["dir_sign"])
	var t := _scurry_time * omega + float(info["phase"])
	var rx := float(info["rx"])
	var rz := float(info["rz"])

	# Smooth organic figure-8 / elliptical foraging path (continuous velocity, zero robotic 180-snap!)
	var loop_x := float(info["base_x"]) + cos(t) * rx
	var loop_z := float(info["base_z"]) + sin(t * 2.0) * rz * 0.65
	var loop_vx := -sin(t) * rx * omega
	var loop_vz := cos(t * 2.0) * 2.0 * rz * 0.65 * omega

	# When flushed or startled by decoy, rats bolt smoothly BACK into the dark drain archway while staying on the floor
	var drain_x := float(info["drain_slot_x"]) + sin(t * 0.6) * 0.18
	var drain_z := retreat_z - absf(float(info["base_z"])) * 0.35
	var target_x := lerpf(loop_x, drain_x, retreat_blend)
	var target_z := lerpf(loop_z, drain_z, retreat_blend)

	var prev_pos := rat.position
	rat.position.x = lerpf(prev_pos.x, target_x, clampf(delta * 9.5, 0.0, 1.0))
	rat.position.z = lerpf(prev_pos.z, target_z, clampf(delta * 9.5, 0.0, 1.0))
	# Grounded tiny paw gallop bob (never floats high off the floor)
	var hop_amp := 0.025 if retreat_blend > 0.25 else 0.012
	rat.position.y = absf(sin(t * 3.0)) * hop_amp

	# Tuck slightly down into the dark drain shadow as they retreat deep inside the archway
	var hide_scale := lerpf(1.0, 0.42, clampf((retreat_blend - 0.45) / 0.55, 0.0, 1.0))
	rat.scale = Vector3.ONE * hide_scale
	rat.visible = hide_scale > 0.44

	# Velocity-aligned heading so every rat steers naturally nose-first!
	var step_vx := (rat.position.x - prev_pos.x) / maxf(delta, 0.001)
	var step_vz := (rat.position.z - prev_pos.z) / maxf(delta, 0.001)
	var use_vx := step_vx if retreat_blend > 0.12 else loop_vx
	var use_vz := step_vz if retreat_blend > 0.12 else loop_vz
	if (use_vx * use_vx + use_vz * use_vz) > 0.01:
		var desired_yaw := atan2(-use_vz, use_vx)
		rat.rotation.y = lerp_angle(rat.rotation.y, desired_yaw, clampf(delta * 11.0, 0.0, 1.0))

	if force_clip_refresh:
		var ap := info["ap"] as AnimationPlayer
		var anims: Dictionary = info["anims"]
		if ap:
			var want := "run" if retreat_blend > 0.1 else ("walk" if ambient_scurry_only else "run")
			if anims.has(want):
				ap.play(String(anims[want]), 0.12)
				ap.speed_scale = 1.85 if retreat_blend > 0.1 else 1.25

func set_flushed(flushed: bool) -> void:
	is_flushed = flushed

func _on_noise_emitted(world_pos: Vector3, _intensity: float, _radius: float, tag: StringName) -> void:
	if tag == &"decoy_shatter" or tag == &"decoy_brick" or tag == &"decoy_clang":
		if global_position.distance_to(world_pos) <= 6.2:
			_decoy_scatter_timer = 4.2
			if _flush_splash_vfx:
				_flush_splash_vfx.restart()
				_flush_splash_vfx.emitting = true
			GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 14.0)

func reset_to_anchor() -> void:
	is_flushed = false
	_retreat_blend = 0.0
	_scatter_blend = 0.0
	_decoy_scatter_timer = 0.0
	global_position = _origin_pos
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _on_body_entered(body: Node3D) -> void:
	if not ambient_scurry_only and _retreat_blend < 0.45 and body.is_in_group("player"):
		GullyEventBus.player_died.emit(&"rat_swarm", global_position)

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_anim(c)
		if found:
			return found
	return null
