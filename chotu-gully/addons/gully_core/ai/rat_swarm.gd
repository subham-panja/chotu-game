class_name RatSwarm
extends Area3D
## Grounded Hunting Rat Swarm (Stages 01, 06, 08, 09) + ambient scurrying alley rats mode (`ambient_scurry_only`).
## Feet stay strictly planted on the wet cobblestones (y = 0.0, ZERO hovering or gliding!).
## For ambush encounters (`require_timed_hide`), rats lurk hidden inside the dark Rat Drain Archway (`Z = -3.65`)
## until Chotu enters the ambush stretch, then visibly pour out during a clear right-edge heartbeat countdown
## and unleash a fast, tight 14-rat river right past the hiding crate. Hiding in the box lets the pack rush
## harmlessly past and clears the ambush permanently until checkpoint reset!

enum SwarmState { IDLE_PACK, TELEGRAPH_HISS, CHARGE_WAVE, RETREAT_DRAIN, COOLDOWN_SAFE }

@export var surge_warn_distance: float = 12.5
@export var charge_trigger_range: float = 13.5
@export var charge_run_span: float = 16.5
@export var charge_speed: float = 6.2
@export var retreat_z_offset: float = -3.65
@export var rat_count: int = 14
@export var ambient_scurry_only: bool = false
@export var require_timed_hide: bool = false
@export var hide_countdown_sec: float = 4.2
@export var ambush_trigger_x: float = 60.5
@export var ambush_charge_dir_x: float = -1.0
@export var glb_model_path: String = "res://assets/enemies/rat_swarm_front.glb"

var _scurry_loop_key: String = ""
var _scurry_loop_active: bool = false

var is_flushed: bool = false
var state: SwarmState = SwarmState.IDLE_PACK
var _origin_pos: Vector3 = Vector3.ZERO
var _state_timer: float = 0.0
var _hiss_cooldown: float = 0.0
var _scurry_time: float = 0.0
var _was_cleared: bool = false
var _cleared_once: bool = false
var _retreat_blend: float = 0.0
var _scatter_blend: float = 0.0
var _decoy_scatter_timer: float = 0.0
var _charge_dir_x: float = -1.0
var _charge_offset_x: float = 0.0
var _charge_target_x: float = -16.5
var _countdown_broadcasting: bool = false
var _heartbeat_timer: float = 0.0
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
	# Timed-hide swarms lurk hidden deep inside the dark Rat Drain Archway until Chotu triggers the ambush
	if require_timed_hide and not ambient_scurry_only:
		_retreat_blend = 1.0
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)
	_scurry_loop_key = "rat_swarm_%d" % get_instance_id()
	_build_scurry_visuals()

func _exit_tree() -> void:
	if _scurry_loop_active and has_node("/root/GullyAudioManager"):
		GullyAudioManager.stop_spatial_loop(_scurry_loop_key)
		_scurry_loop_active = false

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
	var count := mini(rat_count, 5) if ambient_scurry_only else maxi(rat_count, 12)
	var fur_tints: Array[Color] = [
		Color(0.74, 0.70, 0.68),
		Color(0.60, 0.56, 0.54),
		Color(0.82, 0.76, 0.72),
		Color(0.54, 0.50, 0.49),
	]

	var shadow_mat := StandardMaterial3D.new()
	shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_mat.albedo_color = Color(0.02, 0.03, 0.05, 0.56)
	shadow_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED

	var eye_mat := StandardMaterial3D.new()
	eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye_mat.albedo_color = Color(1.0, 0.36, 0.14)

	for i in range(count):
		var rat := Node3D.new()
		rat.name = "RatUnit_%02d" % i
		var frac := float(i) / maxf(float(count - 1), 1.0)
		var phase := float(i) * 1.47 + 0.35
		var row := i % 4
		var base_x := lerpf(-1.05, 1.05, frac) + sin(phase * 2.1) * 0.12
		var base_z := lerpf(-0.52, 0.52, float(row) / 3.0) + cos(phase * 1.7) * 0.08
		var unit_height := (0.13 + fmod(float(i) * 0.012, 0.025)) if ambient_scurry_only else (0.14 + fmod(float(i) * 0.014, 0.04))
		var rx := 0.24 + fmod(float(i) * 0.14, 0.20)
		var rz := 0.14 + fmod(float(i) * 0.10, 0.15)
		var omega := 1.65 + fmod(float(i) * 0.41, 0.95)
		var dir_sign := 1.0 if (i % 2 == 0) else -1.0
		var tint := fur_tints[i % fur_tints.size()]

		var ap: AnimationPlayer = null
		var anim_map: Dictionary = {}

		if use_glb:
			var model := GlbAssetLoader.mount_uniform_grounded(
				rat, glb_model_path, unit_height, 90.0, Vector3.ZERO,
				{
					"name": "RatGlb",
					"roughness": 0.52,
					"metallic": 0.06,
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
					var start_clip := "run" if anim_map.has("run") else ("walk" if anim_map.has("walk") else "idle")
					if anim_map.has(start_clip):
						ap.play(String(anim_map[start_clip]))
						ap.seek(fmod(phase, 0.65), true)
						ap.speed_scale = 0.95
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

		# Subtle amber-red eye glints on leading ambush rats so they read terrifyingly in the dark drain
		if not ambient_scurry_only and i < 6:
			for ez in [-0.028, 0.028]:
				var eye := MeshInstance3D.new()
				var sph := SphereMesh.new()
				sph.radius = 0.011
				sph.height = 0.022
				eye.mesh = sph
				eye.position = Vector3(0.13, unit_height * 0.58, ez)
				eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				eye.material_override = eye_mat
				rat.add_child(eye)

		# Grounded contact shadow disc pinned to cobblestones beneath each rat
		var sh := MeshInstance3D.new()
		sh.name = "ContactShadow"
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.18
		cyl.bottom_radius = 0.22
		cyl.height = 0.008
		cyl.radial_segments = 12
		sh.mesh = cyl
		sh.position = Vector3(0.0, 0.006, 0.0)
		sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sh.material_override = shadow_mat
		rat.add_child(sh)

		var start_z := retreat_z_offset if (require_timed_hide and not ambient_scurry_only) else base_z
		rat.position = Vector3(base_x, 0.0, start_z)
		rat.visible = not (require_timed_hide and not ambient_scurry_only)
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
			"drain_slot_x": lerpf(-0.72, 0.72, frac),
			"charge_lead": lerpf(-1.25, 1.25, frac),
			"charge_lane_z": lerpf(-0.54, 0.54, float(row) / 3.0),
			"pour_delay": frac * 0.42,
			"current_clip": "",
		})

	if not ambient_scurry_only:
		_threat_glint = OmniLight3D.new()
		_threat_glint.name = "SwarmWetSheen"
		_threat_glint.position = Vector3(0.0, 0.44, 0.25)
		_threat_glint.light_color = Color(0.92, 0.34, 0.20)
		_threat_glint.light_energy = 0.04 if require_timed_hide else 0.24
		_threat_glint.omni_range = 3.2
		visual_root.add_child(_threat_glint)

		_scurry_mist_vfx = GPUParticles3D.new()
		_scurry_mist_vfx.name = "VFX_RatPawRipples"
		_scurry_mist_vfx.position = Vector3(0.0, 0.04, 0.0)
		_scurry_mist_vfx.amount = 24
		_scurry_mist_vfx.lifetime = 0.34
		_scurry_mist_vfx.emitting = false
		_scurry_mist_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sm_pm := ParticleProcessMaterial.new()
		sm_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		sm_pm.emission_box_extents = Vector3(1.45, 0.02, 0.56)
		sm_pm.direction = Vector3(0.0, 1.0, 0.0)
		sm_pm.spread = 46.0
		sm_pm.initial_velocity_min = 0.45
		sm_pm.initial_velocity_max = 1.15
		sm_pm.gravity = Vector3(0.0, -7.2, 0.0)
		sm_pm.scale_min = 0.45
		sm_pm.scale_max = 0.90
		sm_pm.color = Color(0.68, 0.80, 0.92, 0.48)
		_scurry_mist_vfx.process_material = sm_pm
		var sm_qm := QuadMesh.new()
		sm_qm.size = Vector2(0.034, 0.034)
		if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
			var sm_sh := ShaderMaterial.new()
			sm_sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
			sm_sh.set_shader_parameter("tint_color", Vector3(0.70, 0.82, 0.94))
			sm_sh.set_shader_parameter("opacity", 0.50)
			sm_sh.set_shader_parameter("softness", 2.8)
			sm_sh.set_shader_parameter("hot_core", 0.16)
			sm_qm.material = sm_sh
		_scurry_mist_vfx.draw_pass_1 = sm_qm
		visual_root.add_child(_scurry_mist_vfx)

	_flush_splash_vfx = GPUParticles3D.new()
	_flush_splash_vfx.name = "VFX_RatWaterSplash"
	_flush_splash_vfx.position = Vector3(0.0, 0.06, 0.0)
	_flush_splash_vfx.amount = 28
	_flush_splash_vfx.lifetime = 0.45
	_flush_splash_vfx.one_shot = true
	_flush_splash_vfx.explosiveness = 0.88
	_flush_splash_vfx.emitting = false
	_flush_splash_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var w_pm := ParticleProcessMaterial.new()
	w_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	w_pm.emission_box_extents = Vector3(1.35, 0.04, 0.48)
	w_pm.direction = Vector3(0.0, 1.0, 0.25).normalized()
	w_pm.spread = 54.0
	w_pm.initial_velocity_min = 1.4
	w_pm.initial_velocity_max = 2.9
	w_pm.gravity = Vector3(0.0, -9.8, 0.0)
	w_pm.scale_min = 0.55
	w_pm.scale_max = 1.12
	_flush_splash_vfx.process_material = w_pm
	var w_qm := QuadMesh.new()
	w_qm.size = Vector2(0.044, 0.044)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var w_sh := ShaderMaterial.new()
		w_sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		w_sh.set_shader_parameter("tint_color", Vector3(0.74, 0.86, 0.96))
		w_sh.set_shader_parameter("opacity", 0.72)
		w_sh.set_shader_parameter("softness", 2.6)
		w_sh.set_shader_parameter("hot_core", 0.22)
		w_qm.material = w_sh
	_flush_splash_vfx.draw_pass_1 = w_qm
	visual_root.add_child(_flush_splash_vfx)

func _physics_process(delta: float) -> void:
	_hiss_cooldown = maxf(0.0, _hiss_cooldown - delta)
	_scurry_time += delta * (1.85 if state == SwarmState.CHARGE_WAVE else 1.15)

	var players := get_tree().get_nodes_in_group("player")
	var player: Node3D = players[0] as Node3D if not players.is_empty() else null
	var chotu: ChotuController25D = player as ChotuController25D if player is ChotuController25D else null
	var d := global_position.distance_to(player.global_position) if player else 999.0

	if ambient_scurry_only:
		var scatter_target := 1.0 if d < 3.6 else 0.0
		if scatter_target > 0.5 and _scatter_blend < 0.2 and _flush_splash_vfx:
			_flush_splash_vfx.restart()
			_flush_splash_vfx.emitting = true
		_scatter_blend = lerpf(_scatter_blend, scatter_target, clampf(delta * 4.5, 0.0, 1.0))
		for info in _rats:
			_update_single_rat(info, delta, _scatter_blend, -1.35, false, Vector3.ZERO, 0.0)
		return

	_decoy_scatter_timer = maxf(0.0, _decoy_scatter_timer - delta)
	var forced_cleared := is_flushed or (_decoy_scatter_timer > 0.0)
	var player_hidden := (chotu != null and (chotu.is_hidden_in_spot or chotu.is_in_crawlspace))

	# Keep swarm strictly planted on the wet cobblestones — NEVER levitate!
	global_position.y = _origin_pos.y

	var telegraph_progress := 0.0
	if forced_cleared:
		state = SwarmState.RETREAT_DRAIN
		_retreat_blend = lerpf(_retreat_blend, 1.0, clampf(delta * 5.2, 0.0, 1.0))
		_charge_offset_x = lerpf(_charge_offset_x, 0.0, clampf(delta * 3.5, 0.0, 1.0))
		global_position.x = _origin_pos.x + _charge_offset_x
		if _countdown_broadcasting:
			_countdown_broadcasting = false
			GullyEventBus.survival_countdown_changed.emit(false, 0.0, hide_countdown_sec, 0.0, "")
	else:
		match state:
			SwarmState.IDLE_PACK:
				# Timed-hide ambush packs stay hidden inside the dark drain archway until triggered!
				var idle_retreat := 1.0 if (require_timed_hide or _cleared_once) else 0.0
				_retreat_blend = lerpf(_retreat_blend, idle_retreat, clampf(delta * 4.2, 0.0, 1.0))
				_charge_offset_x = lerpf(_charge_offset_x, 0.0, clampf(delta * 2.8, 0.0, 1.0))
				global_position.x = _origin_pos.x + _charge_offset_x
				if _countdown_broadcasting:
					_countdown_broadcasting = false
					GullyEventBus.survival_countdown_changed.emit(false, 0.0, hide_countdown_sec, 0.0, "")
				if player != null and not _cleared_once:
					var dx := player.global_position.x - _origin_pos.x
					var player_escaped_past := require_timed_hide and (player.global_position.x > _origin_pos.x + 2.0)
					var player_elevated := (player.global_position.y > _origin_pos.y + 0.45)
					var triggered := false
					if not player_escaped_past and not player_elevated:
						if require_timed_hide:
							triggered = (player.global_position.x >= ambush_trigger_x and player.global_position.x <= _origin_pos.x - 1.0 and not player_hidden)
						else:
							triggered = (absf(dx) <= charge_trigger_range and absf(dx) > 1.2 and not player_hidden)
					if triggered:
						_charge_dir_x = ambush_charge_dir_x if require_timed_hide else (1.0 if dx >= 0.0 else -1.0)
						_charge_target_x = _charge_dir_x * maxf(absf(dx) + 6.4, charge_run_span)
						state = SwarmState.TELEGRAPH_HISS
						_state_timer = maxf(hide_countdown_sec, 3.8) if require_timed_hide else 1.85
						_heartbeat_timer = 0.0
						if _flush_splash_vfx:
							_flush_splash_vfx.restart()
							_flush_splash_vfx.emitting = true
						GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 26.0)
						GullyEventBus.camera_trauma_requested.emit(0.26, global_position)

			SwarmState.TELEGRAPH_HISS:
				var total_tele := maxf(hide_countdown_sec, 3.8) if require_timed_hide else 1.85
				_state_timer -= delta
				telegraph_progress = clampf(1.0 - (_state_timer / maxf(total_tele, 0.1)), 0.0, 1.0)
				# Rats visibly pour out of the dark drain archway onto the wet cobble lane during countdown!
				var pour_t := clampf(telegraph_progress * 1.45, 0.0, 1.0)
				_retreat_blend = lerpf(1.0, 0.0, pour_t)
				var threat_edge := -_charge_dir_x # Swarm rushing left (-1) comes from the RIGHT edge (+1)!
				if _threat_glint:
					_threat_glint.light_color = Color(1.0, 0.22, 0.12)
					_threat_glint.light_energy = 0.85 + 0.35 * sin(_scurry_time * 10.0)
				_heartbeat_timer -= delta
				if _heartbeat_timer <= 0.0:
					_heartbeat_timer = lerpf(0.68, 0.30, telegraph_progress)
					GullyEventBus.camera_trauma_requested.emit(0.08 + telegraph_progress * 0.12, global_position)
				if require_timed_hide:
					_countdown_broadcasting = true
					var prompt_txt := "STAY HIDDEN IN BOX — RAT SWARM POURING OUT!" if player_hidden else "HIDE IN BOX NOW — RAT SWARM INCOMING!"
					GullyEventBus.survival_countdown_changed.emit(true, maxf(_state_timer, 0.0), total_tele, threat_edge, prompt_txt)
				if _state_timer <= 0.0:
					state = SwarmState.CHARGE_WAVE
					_retreat_blend = 0.0
					if _flush_splash_vfx:
						_flush_splash_vfx.restart()
						_flush_splash_vfx.emitting = true
					GullyAudioManager.play_sfx("sfx_rat_swarm_stampede_pass", global_position, true, 26.0)
					GullyEventBus.camera_trauma_requested.emit(0.36, global_position)

			SwarmState.CHARGE_WAVE:
				_retreat_blend = 0.0
				_charge_offset_x = move_toward(_charge_offset_x, _charge_target_x, charge_speed * delta)
				global_position.x = _origin_pos.x + _charge_offset_x
				if require_timed_hide:
					_countdown_broadcasting = true
					var threat_edge := -_charge_dir_x
					var wave_prompt := "STAY HIDDEN — SWARM RUSHING PAST..." if player_hidden else "RAT SWARM STAMPEDE!"
					GullyEventBus.survival_countdown_changed.emit(true, 0.0, hide_countdown_sec, threat_edge, wave_prompt)
				if absf(_charge_offset_x - _charge_target_x) < 0.25:
					# Swarm finishes its sweep past the crate and dives into the far storm grate — ambush cleanly survived!
					if require_timed_hide:
						_cleared_once = true
					state = SwarmState.RETREAT_DRAIN
					_state_timer = 1.4
					if _countdown_broadcasting:
						_countdown_broadcasting = false
						GullyEventBus.survival_countdown_changed.emit(false, 0.0, hide_countdown_sec, 0.0, "")
					if _flush_splash_vfx:
						_flush_splash_vfx.restart()
						_flush_splash_vfx.emitting = true

			SwarmState.RETREAT_DRAIN:
				# Rats dive off the lane into the shadowed side drain and vanish cleanly
				_retreat_blend = lerpf(_retreat_blend, 1.0, clampf(delta * 5.2, 0.0, 1.0))
				if _retreat_blend > 0.90:
					_charge_offset_x = 0.0
					global_position.x = _origin_pos.x
					state = SwarmState.COOLDOWN_SAFE
					_state_timer = 999.0 if _cleared_once else 12.0

			SwarmState.COOLDOWN_SAFE:
				_retreat_blend = 1.0
				if not _cleared_once:
					_state_timer -= delta
					if _state_timer <= 0.0:
						state = SwarmState.IDLE_PACK

	var effectively_cleared := forced_cleared or state == SwarmState.RETREAT_DRAIN or state == SwarmState.COOLDOWN_SAFE or (state == SwarmState.IDLE_PACK and _retreat_blend > 0.85)
	# ONLY enable lethal monitoring during the actual CHARGE_WAVE — NEVER kill while telegraphing or hidden!
	monitoring = (state == SwarmState.CHARGE_WAVE) and (not effectively_cleared) and (_retreat_blend < 0.30)
	if _scurry_mist_vfx:
		_scurry_mist_vfx.emitting = (state == SwarmState.CHARGE_WAVE or state == SwarmState.TELEGRAPH_HISS) and (_retreat_blend < 0.65)
	if _threat_glint and state != SwarmState.TELEGRAPH_HISS:
		_threat_glint.light_color = Color(0.86, 0.38, 0.24)
		_threat_glint.light_energy = lerpf(0.32, 0.0, _retreat_blend)

	# 3D spatial rat scurry audio loop while swarm is pouring out or stampeding
	var wants_scurry := (state == SwarmState.TELEGRAPH_HISS or state == SwarmState.CHARGE_WAVE) and (d < 22.0)
	if wants_scurry and not _scurry_loop_active:
		GullyAudioManager.start_spatial_loop("sfx_rat_swarm_scurry_loop", _scurry_loop_key, global_position, 18.0, -3.5)
		_scurry_loop_active = true
	elif not wants_scurry and _scurry_loop_active:
		GullyAudioManager.stop_spatial_loop(_scurry_loop_key)
		_scurry_loop_active = false
	elif _scurry_loop_active:
		GullyAudioManager.update_spatial_loop_position(_scurry_loop_key, global_position)

	var cleared_changed := (effectively_cleared != _was_cleared)
	_was_cleared = effectively_cleared
	if cleared_changed and effectively_cleared and _flush_splash_vfx:
		_flush_splash_vfx.restart()
		_flush_splash_vfx.emitting = true
		GullyAudioManager.play_sfx("sfx_rat_swarm_scatter_oneshot", global_position, true, 16.0)

	var pack_vel := Vector3(_charge_dir_x * charge_speed, 0.0, 0.0) if state == SwarmState.CHARGE_WAVE else Vector3.ZERO
	for info in _rats:
		_update_single_rat(info, delta, _retreat_blend, retreat_z_offset, state == SwarmState.CHARGE_WAVE, pack_vel, telegraph_progress)

	if player == null:
		return

	# Strict FOOT-LEVEL overlap kill check ONLY during active CHARGE_WAVE (rats NEVER grab Chotu in midair!)
	if state == SwarmState.CHARGE_WAVE and monitoring and not player_hidden:
		var dx_hit := absf(player.global_position.x - global_position.x)
		var dz_hit := absf(player.global_position.z - global_position.z)
		var dy_feet := player.global_position.y - _origin_pos.y
		if dx_hit < 1.05 and dz_hit < 0.82 and dy_feet >= -0.25 and dy_feet < 0.28:
			if _countdown_broadcasting:
				_countdown_broadcasting = false
				GullyEventBus.survival_countdown_changed.emit(false, 0.0, hide_countdown_sec, 0.0, "")
			GullyEventBus.player_died.emit(&"rat_swarm", global_position)
			return

	var p := clampf(1.0 - (d / 14.0), 0.0, 0.92) if not effectively_cleared else 0.0
	if state == SwarmState.CHARGE_WAVE and not player_hidden:
		p = maxf(p, 0.92)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), p)
	if (state == SwarmState.TELEGRAPH_HISS or state == SwarmState.CHARGE_WAVE) and d < surge_warn_distance and _hiss_cooldown <= 0.0:
		_hiss_cooldown = 2.4
		GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 18.0)

func _update_single_rat(info: Dictionary, delta: float, retreat_blend: float, retreat_z: float, charging: bool, pack_vel: Vector3, tele_prog: float) -> void:
	var rat := info["node"] as Node3D
	if rat == null:
		return
	var omega := float(info["omega"]) * float(info["dir_sign"])
	var t := _scurry_time * omega + float(info["phase"])
	var rx := float(info["rx"])
	var rz := float(info["rz"])

	var local_retreat := retreat_blend
	var target_x: float
	var target_z: float
	if charging:
		# Tight, aggressive stampede river rushing straight down Z = 0.0 past Chotu's crate
		target_x = float(info["charge_lead"]) + sin(t * 2.6) * 0.14
		target_z = float(info["charge_lane_z"]) + sin(t * 2.2) * 0.10
		local_retreat = 0.0
	elif state == SwarmState.TELEGRAPH_HISS:
		# Staggered emergence pouring out of the dark Rat Drain Archway (-Z -> 0.0) and turning toward Chotu!
		var delay := float(info.get("pour_delay", 0.0))
		var indiv_t := clampf((tele_prog - delay) / maxf(0.55, 1.0 - delay), 0.0, 1.0)
		local_retreat = 1.0 - indiv_t
		var drain_x := float(info["drain_slot_x"]) * 0.65
		var gather_x := float(info["charge_lead"]) * 0.72 + sin(t * 1.8) * 0.10
		var gather_z := float(info["charge_lane_z"]) * 0.85
		target_x = lerpf(drain_x, gather_x, indiv_t)
		target_z = lerpf(retreat_z, gather_z, indiv_t)
	else:
		var loop_x := float(info["base_x"]) + cos(t) * rx
		var loop_z := float(info["base_z"]) + sin(t * 2.0) * rz * 0.55
		var drain_x := float(info["drain_slot_x"])
		var drain_z := retreat_z - absf(float(info["base_z"])) * 0.25
		target_x = lerpf(loop_x, drain_x, local_retreat)
		target_z = lerpf(loop_z, drain_z, local_retreat)

	var prev_pos := rat.position
	var follow_rate := 12.5 if charging else 8.2
	rat.position.x = lerpf(prev_pos.x, target_x, clampf(delta * follow_rate, 0.0, 1.0))
	rat.position.z = lerpf(prev_pos.z, target_z, clampf(delta * follow_rate, 0.0, 1.0))
	# STRICTLY GROUNDED — ZERO floating/hovering vertical offset!
	rat.position.y = 0.0

	var hide_scale := lerpf(1.0, 0.36, clampf((local_retreat - 0.55) / 0.45, 0.0, 1.0))
	rat.scale = Vector3.ONE * hide_scale
	rat.visible = hide_scale > 0.40

	var step_vx := (rat.position.x - prev_pos.x) / maxf(delta, 0.001) + pack_vel.x
	var step_vz := (rat.position.z - prev_pos.z) / maxf(delta, 0.001) + pack_vel.z
	var ground_speed := Vector2(step_vx, step_vz).length()

	if state == SwarmState.TELEGRAPH_HISS and local_retreat < 0.22:
		var look_yaw := 0.0 if _charge_dir_x >= 0.0 else PI
		rat.rotation.y = lerp_angle(rat.rotation.y, look_yaw, clampf(delta * 10.0, 0.0, 1.0))
	elif ground_speed > 0.08:
		var desired_yaw := atan2(-step_vz, step_vx)
		rat.rotation.y = lerp_angle(rat.rotation.y, desired_yaw, clampf(delta * 12.0, 0.0, 1.0))

	# Velocity-matched animation clip & speed_scale (ZERO gliding!)
	var ap := info["ap"] as AnimationPlayer
	var anims: Dictionary = info["anims"]
	if ap:
		var want_clip := "idle"
		var spd_scale := 0.9
		if ground_speed > 1.35:
			want_clip = "run" if anims.has("run") else "walk"
			spd_scale = clampf(ground_speed / 2.2, 0.85, 2.35)
		elif ground_speed > 0.14:
			want_clip = "walk" if anims.has("walk") else "run"
			spd_scale = clampf(ground_speed / 0.95, 0.48, 1.55)
		else:
			want_clip = "idle" if anims.has("idle") else "walk"
			spd_scale = 1.25 if state == SwarmState.TELEGRAPH_HISS else 0.75

		if anims.has(want_clip):
			if String(info["current_clip"]) != want_clip:
				ap.play(String(anims[want_clip]), 0.10)
				info["current_clip"] = want_clip
			ap.speed_scale = spd_scale

func set_flushed(flushed: bool) -> void:
	is_flushed = flushed

func _on_noise_emitted(world_pos: Vector3, _intensity: float, _radius: float, tag: StringName) -> void:
	if tag == &"decoy_shatter" or tag == &"decoy_brick" or tag == &"decoy_clang" or tag == &"decoy_heavy_tin" or tag == &"decoy_heavy_block":
		if global_position.distance_to(world_pos) <= 8.5:
			_decoy_scatter_timer = 7.0
			if _flush_splash_vfx:
				_flush_splash_vfx.restart()
				_flush_splash_vfx.emitting = true
			GullyAudioManager.play_sfx("sfx_rat_swarm_scatter_oneshot", global_position, true, 16.0)

func reset_to_anchor() -> void:
	is_flushed = false
	_cleared_once = false
	state = SwarmState.IDLE_PACK
	_state_timer = 0.0
	_retreat_blend = 1.0 if (require_timed_hide and not ambient_scurry_only) else 0.0
	_scatter_blend = 0.0
	_decoy_scatter_timer = 0.0
	_charge_offset_x = 0.0
	if _countdown_broadcasting:
		_countdown_broadcasting = false
		GullyEventBus.survival_countdown_changed.emit(false, 0.0, hide_countdown_sec, 0.0, "")
	global_position = _origin_pos
	for info in _rats:
		var rat := info["node"] as Node3D
		if rat:
			var rz := retreat_z_offset if (require_timed_hide and not ambient_scurry_only) else float(info["base_z"])
			rat.position = Vector3(float(info["base_x"]), 0.0, rz)
			rat.visible = not (require_timed_hide and not ambient_scurry_only)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _on_body_entered(body: Node3D) -> void:
	if ambient_scurry_only or state != SwarmState.CHARGE_WAVE or not monitoring or not body.is_in_group("player"):
		return
	# Strictly ground/foot level only — jumping over or standing on a box/bench must NEVER get air-grabbed!
	var dy_feet := body.global_position.y - _origin_pos.y
	if dy_feet >= 0.28 or dy_feet < -0.30:
		return
	if body is ChotuController25D:
		var ch := body as ChotuController25D
		if ch.is_hidden_in_spot or ch.is_in_crawlspace:
			return
	if _countdown_broadcasting:
		_countdown_broadcasting = false
		GullyEventBus.survival_countdown_changed.emit(false, 0.0, hide_countdown_sec, 0.0, "")
	GullyEventBus.player_died.emit(&"rat_swarm", global_position)

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_anim(c)
		if found:
			return found
	return null
