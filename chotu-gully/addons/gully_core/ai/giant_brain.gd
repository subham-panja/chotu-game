class_name GiantBrain
extends Node3D
## Colossal Midground Environmental Stalker matching Demo 1–4 (`demo_1.mp4`–`demo_4.mp4`).
## Looms visibly in the misty midground courtyard behind an open low parapet, slowly patrolling back and forth
## while sweeping a dramatic golden-amber volumetric lantern searchlight across Chotu's 2.5D alley lane.
## Periodically pauses to peer and listen (`PAUSE_PEER`), investigates thrown decoys or loud noise
## (`INVESTIGATE_SOUND`), and strictly respects stealth cover (`HidingSpot`, `CrawlspaceZone`, occluded crouch) —
## if Chotu hides, the Giant sweeps right over him and moves on without cheating!

enum GiantState { PATROL_SEARCH, PAUSE_PEER, INVESTIGATE_SOUND, SPOT_LOCK, GRAB_AND_EAT }

@export var sweep_span_x: float = 12.5
@export var sweep_speed: float = 0.56
@export var beam_half_width: float = 2.05
@export var exposure_kill_sec: float = 1.35
@export var stomp_interval_sec: float = 2.4
@export var glb_model_path: String = "res://assets/enemies/giant_colossus_front.glb"
@export var giant_height: float = 3.30
@export var ambient_sighting_only: bool = false
@export var patrol_walk_span_x: float = 12.0
@export var patrol_walk_speed: float = 1.25
@export var hunt_trigger_radius: float = 22.0
@export var alley_lurk_offset_z: float = 0.0
@export var breakable_wall_path: NodePath = NodePath("") # Retained for scene property compatibility (wall-breaking removed)

var state: GiantState = GiantState.PATROL_SEARCH
var _anchor_pos: Vector3 = Vector3.ZERO
var _time: float = 0.0
var _stomp_timer: float = 0.0
var _state_timer: float = 0.0
var _peer_cooldown: float = 5.4
var _patrol_dir: float = 1.0
var _caught_timer: float = 0.0
var _distract_timer: float = 0.0
var _distract_x: float = 0.0
var _beam_x: float = 0.0
var _current_presence: float = 0.0
var _horn_played: bool = false
var _beam_node: Node3D
var _beam_cone_mat: ShaderMaterial
var _beam_ground_light: OmniLight3D
var _stomp_vfx: GPUParticles3D
var _visual_root: Node3D
var _grab_hand: Node3D = null
var _grab_target_player: ChotuController25D = null
var _grab_start_pos: Vector3 = Vector3.ZERO
var _grab_bite_played: bool = false
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("giant_boss")
	_anchor_pos = global_position
	_beam_x = _anchor_pos.x
	global_position = _anchor_pos
	_beam_node = get_node_or_null("SearchlightBeam")
	_visual_root = get_node_or_null("VisualRoot")
	_mount_glb()
	_setup_giant_vfx()
	if _beam_node:
		_beam_node.visible = true
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)

func _mount_glb() -> void:
	if _visual_root == null or not ResourceLoader.exists(glb_model_path):
		return
	var mount := _visual_root.get_node_or_null("ModelMount") as Node3D
	if mount == null:
		mount = Node3D.new()
		mount.name = "ModelMount"
		_visual_root.add_child(mount)
	var model := GlbAssetLoader.mount_uniform_grounded(
		mount, glb_model_path, giant_height, 0.0, Vector3.ZERO,
		{
			"name": "GiantGlb",
			"roughness": 0.64,
			"enable_rim": true,
			"tint": Color(0.90, 0.89, 0.94),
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
			_play_anim("walk", 0.15, 0.55)

	# Grounded contact shadow scaled proportionally to giant_height
	var sh := MeshInstance3D.new()
	sh.name = "GiantContactShadow"
	var cyl := CylinderMesh.new()
	cyl.top_radius = maxf(giant_height * 0.22, 0.72)
	cyl.bottom_radius = maxf(giant_height * 0.28, 0.92)
	cyl.height = 0.02
	cyl.radial_segments = 20
	sh.mesh = cyl
	sh.position = Vector3(0.0, 0.02, 0.0)
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.01, 0.01, 0.02, 0.66)
	smat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sh.material_override = smat
	_visual_root.add_child(sh)

func _setup_giant_vfx() -> void:
	if _visual_root:
		var rim_light := OmniLight3D.new()
		rim_light.name = "GiantMoonRimLight"
		rim_light.position = Vector3(0.0, giant_height * 0.68, -maxf(giant_height * 0.42, 1.4))
		rim_light.light_color = Color(0.56, 0.72, 0.96)
		rim_light.light_energy = 3.8
		rim_light.omni_range = maxf(giant_height * 2.4, 9.5)
		rim_light.omni_attenuation = 1.20
		_visual_root.add_child(rim_light)

		var front_fill := OmniLight3D.new()
		front_fill.name = "GiantLanternKeyLight"
		front_fill.position = Vector3(0.0, giant_height * 0.56, maxf(giant_height * 0.45, 1.5))
		front_fill.light_color = Color(1.0, 0.72, 0.36)
		front_fill.light_energy = 3.4
		front_fill.omni_range = maxf(giant_height * 2.2, 8.8)
		front_fill.omni_attenuation = 1.25
		_visual_root.add_child(front_fill)

		var eye_mat := StandardMaterial3D.new()
		eye_mat.albedo_color = Color(1.0, 0.74, 0.36)
		eye_mat.emission_enabled = true
		eye_mat.emission = Color(1.0, 0.52, 0.18)
		eye_mat.emission_energy_multiplier = 4.2
		var eye_sep := giant_height * 0.030
		var eye_rad := maxf(giant_height * 0.011, 0.042)
		var eye_z := giant_height * 0.115
		for sx in [-eye_sep, eye_sep]:
			var eye := MeshInstance3D.new()
			eye.name = "GiantEye_%s" % ("L" if sx < 0.0 else "R")
			var sph := SphereMesh.new()
			sph.radius = eye_rad
			sph.height = eye_rad * 2.0
			eye.mesh = sph
			eye.position = Vector3(sx, giant_height * 0.85, eye_z)
			eye.material_override = eye_mat
			_visual_root.add_child(eye)

		# Colossal reaching hand for Grab-and-Devour if Chotu is caught exposed in the lantern beam
		_grab_hand = Node3D.new()
		_grab_hand.name = "GiantGrabHand"
		_grab_hand.visible = false
		var skin_mat := StandardMaterial3D.new()
		skin_mat.albedo_color = Color(0.24, 0.20, 0.19)
		skin_mat.roughness = 0.72
		skin_mat.rim_enabled = true
		skin_mat.rim = 0.35
		var sleeve_mat := StandardMaterial3D.new()
		sleeve_mat.albedo_color = Color(0.08, 0.09, 0.12)
		sleeve_mat.roughness = 0.88
		var palm := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(0.58, 0.24, 0.64)
		palm.mesh = pbm
		palm.position = Vector3(0.0, 0.28, -0.10)
		palm.material_override = skin_mat
		_grab_hand.add_child(palm)
		var arm := MeshInstance3D.new()
		var abm := CylinderMesh.new()
		abm.top_radius = 0.34
		abm.bottom_radius = 0.24
		abm.height = 3.2
		arm.mesh = abm
		arm.position = Vector3(0.0, 1.45, -1.25)
		arm.rotation_degrees = Vector3(-42.0, 0.0, 0.0)
		arm.material_override = sleeve_mat
		_grab_hand.add_child(arm)
		for f_idx in range(4):
			var finger := MeshInstance3D.new()
			var fbm := CapsuleMesh.new()
			fbm.radius = 0.068
			fbm.height = 0.44
			finger.mesh = fbm
			var fx := lerpf(-0.22, 0.22, float(f_idx) / 3.0)
			finger.position = Vector3(fx, 0.06, 0.22)
			finger.rotation_degrees = Vector3(26.0, 0.0, fx * -18.0)
			finger.material_override = skin_mat
			_grab_hand.add_child(finger)
		var thumb := MeshInstance3D.new()
		var tbm := CapsuleMesh.new()
		tbm.radius = 0.075
		tbm.height = 0.38
		thumb.mesh = tbm
		thumb.position = Vector3(-0.30, 0.08, -0.06)
		thumb.rotation_degrees = Vector3(12.0, 0.0, -38.0)
		thumb.material_override = skin_mat
		_grab_hand.add_child(thumb)
		add_child(_grab_hand)

	if _beam_node:
		# Align lantern searchlight beam cleanly to giant_height & alley lane (Z=0.0)
		var beam_h := maxf(giant_height * 0.74, 2.85)
		_beam_node.position = Vector3(0.0, beam_h, absf(_anchor_pos.z))
		if ResourceLoader.exists("res://game/assets/vfx/volumetric_light_shaft.gdshader"):
			var cone := MeshInstance3D.new()
			cone.name = "VolumetricSearchlightCone"
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.34
			cyl.bottom_radius = beam_half_width * 1.12
			cyl.height = beam_h + 1.25
			cyl.radial_segments = 18
			cone.mesh = cyl
			cone.position = Vector3(0.0, -cyl.height * 0.5 + 0.35, 0.0)
			cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_beam_cone_mat = ShaderMaterial.new()
			_beam_cone_mat.shader = load("res://game/assets/vfx/volumetric_light_shaft.gdshader")
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, 0.80, 0.42, 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", 0.24 if ambient_sighting_only else 0.34)
			_beam_cone_mat.set_shader_parameter("dust_speed", 0.42)
			cone.material_override = _beam_cone_mat
			_beam_node.add_child(cone)

		_beam_ground_light = OmniLight3D.new()
		_beam_ground_light.name = "SearchlightGroundPool"
		_beam_ground_light.position = Vector3(0.0, -beam_h + 0.65, 0.0)
		_beam_ground_light.light_color = Color(1.0, 0.78, 0.36)
		_beam_ground_light.light_energy = 3.0 if ambient_sighting_only else 4.6
		_beam_ground_light.omni_range = 6.2
		_beam_node.add_child(_beam_ground_light)

	_stomp_vfx = GPUParticles3D.new()
	_stomp_vfx.name = "VFX_GiantStompRing"
	_stomp_vfx.position = Vector3(0.0, 0.14, 1.4)
	_stomp_vfx.amount = 28
	_stomp_vfx.lifetime = 0.68
	_stomp_vfx.one_shot = true
	_stomp_vfx.explosiveness = 0.92
	_stomp_vfx.emitting = false
	_stomp_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_height = 0.08
	pm.emission_ring_radius = 1.7
	pm.emission_ring_inner_radius = 1.1
	pm.direction = Vector3(0.0, 0.55, 0.0)
	pm.spread = 80.0
	pm.initial_velocity_min = 1.8
	pm.initial_velocity_max = 3.8
	pm.gravity = Vector3(0.0, -6.5, 0.0)
	pm.scale_min = 0.16
	pm.scale_max = 0.34
	pm.color = Color(0.76, 0.80, 0.86, 0.50)
	_stomp_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.36, 0.36)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sm.set_shader_parameter("steam_color", Color(0.72, 0.78, 0.84, 0.48))
		qm.material = sm
	_stomp_vfx.draw_pass_1 = qm
	add_child(_stomp_vfx)

func _physics_process(delta: float) -> void:
	_time += delta
	var prev_pos := global_position

	var players := get_tree().get_nodes_in_group("player")
	var player: ChotuController25D = (players[0] as ChotuController25D) if not players.is_empty() and players[0] is ChotuController25D else null
	var player_hidden := (player != null and (player.is_hidden_in_spot or player.is_in_crawlspace))
	var dist_x_to_anchor := absf(player.global_position.x - _anchor_pos.x) if player != null else 999.0
	var dist_x_to_giant := absf(player.global_position.x - global_position.x) if player != null else 999.0

	var move_spd := clampf(patrol_walk_speed, 0.95, 1.55)
	var half_span := maxf(patrol_walk_span_x * 0.5, 3.8)
	var min_x := _anchor_pos.x - half_span
	var max_x := _anchor_pos.x + half_span

	# Low atmospheric distant horn once when Chotu first enters the Giant's courtyard vista
	if not _horn_played and player != null and dist_x_to_anchor <= hunt_trigger_radius:
		_horn_played = true
		GullyAudioManager.play_sfx("sfx_giant_emerge_horror_horn", global_position, true, 42.0)
		GullyEventBus.camera_trauma_requested.emit(0.24, global_position)

	match state:
		GiantState.PATROL_SEARCH:
			if _beam_node:
				_beam_node.visible = true
			if _visual_root:
				_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.0, clampf(delta * 4.0, 0.0, 1.0))
			if _distract_timer > 0.0:
				state = GiantState.INVESTIGATE_SOUND
			else:
				var next_x := global_position.x + _patrol_dir * move_spd * delta
				if next_x >= max_x:
					next_x = max_x
					_patrol_dir = -1.0
					state = GiantState.PAUSE_PEER
					_state_timer = 2.1
				elif next_x <= min_x:
					next_x = min_x
					_patrol_dir = 1.0
					state = GiantState.PAUSE_PEER
					_state_timer = 2.1
				else:
					_peer_cooldown -= delta
					if _peer_cooldown <= 0.0:
						_peer_cooldown = 5.6
						state = GiantState.PAUSE_PEER
						_state_timer = 2.2
				global_position.x = next_x
				global_position.z = lerpf(global_position.z, _anchor_pos.z, clampf(delta * 3.0, 0.0, 1.0))

		GiantState.PAUSE_PEER:
			if _beam_node:
				_beam_node.visible = true
			_state_timer -= delta
			# Subtle attentive forward lean while peering slowly across the misty alley
			if _visual_root:
				_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.095, clampf(delta * 3.5, 0.0, 1.0))
			if _distract_timer > 0.0:
				state = GiantState.INVESTIGATE_SOUND
			elif _state_timer <= 0.0:
				state = GiantState.PATROL_SEARCH

		GiantState.INVESTIGATE_SOUND:
			if _beam_node:
				_beam_node.visible = true
			_distract_timer = maxf(0.0, _distract_timer - delta)
			var target_x := clampf(_distract_x, min_x - 2.0, max_x + 2.0)
			global_position.x = move_toward(global_position.x, target_x, move_spd * 1.18 * delta)
			if _visual_root:
				var near_sound := absf(global_position.x - target_x) < 0.6
				_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.12 if near_sound else 0.04, clampf(delta * 3.6, 0.0, 1.0))
			if _distract_timer <= 0.0:
				state = GiantState.PATROL_SEARCH

		GiantState.SPOT_LOCK:
			if _beam_node:
				_beam_node.visible = true
			if player == null or player_hidden or _is_player_occluded_by_cover(player):
				state = GiantState.PAUSE_PEER
				_state_timer = 1.6
			else:
				var lock_x := clampf(player.global_position.x, min_x - 1.5, max_x + 1.5)
				global_position.x = move_toward(global_position.x, lock_x, move_spd * 1.10 * delta)
				if _visual_root:
					_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.16, clampf(delta * 5.0, 0.0, 1.0))

		GiantState.GRAB_AND_EAT:
			_state_timer += delta
			if _beam_node:
				_beam_node.visible = false
			if _grab_target_player == null or not is_instance_valid(_grab_target_player):
				state = GiantState.PATROL_SEARCH
				if _grab_hand:
					_grab_hand.visible = false
			else:
				var mouth_world := global_position + Vector3(0.0, giant_height * 0.78, 0.58)
				if _visual_root:
					_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
					var lean_t := clampf(_state_timer / 1.35, 0.0, 1.0)
					_visual_root.rotation.x = lerpf(0.0, 0.26, sin(lean_t * PI * 0.85))
				if _grab_hand:
					_grab_hand.visible = true
				if _state_timer < 0.42:
					var swoop_t := clampf(_state_timer / 0.42, 0.0, 1.0)
					var hand_start := _grab_start_pos + Vector3(0.0, maxf(giant_height * 0.65, 2.4), -1.6)
					var hand_pos := hand_start.lerp(_grab_start_pos + Vector3(0.0, 0.24, 0.0), swoop_t * swoop_t)
					if _grab_hand:
						_grab_hand.global_position = hand_pos
					_grab_target_player.global_position = _grab_start_pos
				elif _state_timer < 1.38:
					var lift_t := clampf((_state_timer - 0.42) / 0.96, 0.0, 1.0)
					var eased := lift_t * lift_t * (3.0 - 2.0 * lift_t)
					var held_pos := (_grab_start_pos + Vector3(0.0, 0.24, 0.0)).lerp(mouth_world, eased)
					held_pos.x += sin(_state_timer * 24.0) * 0.06 * (1.0 - lift_t)
					if _grab_hand:
						_grab_hand.global_position = held_pos
					_grab_target_player.global_position = held_pos - Vector3(0.0, 0.24, 0.0)
				else:
					if not _grab_bite_played:
						_grab_bite_played = true
						_grab_target_player.visible = false
						GullyAudioManager.play_sfx("sfx_player_caught_hurt_oneshot", mouth_world, false, 40.0)
						GullyEventBus.camera_trauma_requested.emit(0.95, mouth_world)
						GullyEventBus.player_died.emit(&"giant_devour", global_position)
					if _grab_hand:
						_grab_hand.global_position = mouth_world + Vector3(0.0, -0.35, -0.25)
			GullyEventBus.giant_presence_changed.emit(1.0, global_position)
			GullyChaosDirector.register_predator_pressure(get_instance_id(), 1.0)
			return

	# Strictly grounded in the misty midground courtyard — NEVER float!
	global_position.y = _anchor_pos.y
	if _visual_root:
		_visual_root.position.y = 0.0

	var step_delta := Vector2(global_position.x - prev_pos.x, global_position.z - prev_pos.z)
	var actual_speed := step_delta.length() / maxf(delta, 0.001)

	# Heavy muffled footsteps synced 1:1 to patrol stride
	if actual_speed > 0.22:
		_stomp_timer += delta * clampf(actual_speed / 1.25, 0.65, 1.35)
		if _stomp_timer >= stomp_interval_sec:
			_stomp_timer = 0.0
			if dist_x_to_giant < 34.0:
				var proximity_scale := clampf(1.0 - (dist_x_to_giant / 34.0), 0.16, 1.0)
				GullyAudioManager.play_sfx("sfx_giant_heavy_footstep", global_position, true, 34.0)
				GullyEventBus.camera_trauma_requested.emit(0.24 * proximity_scale, global_position)
				GullyEventBus.foot_ripple_requested.emit(Vector3(global_position.x, 0.0, 0.0), 1.45 * proximity_scale)
				var settings_mgr := get_node_or_null("/root/GameSettingsManager")
				if settings_mgr and settings_mgr.has_method("rumble"):
					settings_mgr.rumble(0.22 * proximity_scale, 0.48 * proximity_scale, 0.20)
			if _stomp_vfx:
				_stomp_vfx.restart()
				_stomp_vfx.emitting = true

	# Volumetric golden-amber lantern sweep across the 2.5D alley lane (Z = 0.0)
	var sweep_target_x := global_position.x + sin(_time * sweep_speed) * (sweep_span_x * 0.44)
	if state == GiantState.INVESTIGATE_SOUND:
		sweep_target_x = _distract_x + sin(_time * 1.4) * 1.15
	elif state == GiantState.PAUSE_PEER:
		sweep_target_x = global_position.x + sin(_time * 1.1) * 3.8
	elif state == GiantState.SPOT_LOCK and player != null:
		sweep_target_x = player.global_position.x
	_beam_x = lerpf(_beam_x, sweep_target_x, clampf(delta * (3.8 if state == GiantState.SPOT_LOCK else 2.2), 0.0, 1.0))
	if _beam_node:
		_beam_node.global_position.x = _beam_x

	# Smooth upper-body facing toward the searchlight cone (zero robotic snapping!)
	if _visual_root:
		var look_yaw := clampf((_beam_x - global_position.x) * 0.055, -0.56, 0.56)
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, look_yaw, clampf(delta * 3.2, 0.0, 1.0))

	# Atmospheric dread presence curve as Chotu moves through the Giant's vista
	var target_presence := 0.0
	if player != null and dist_x_to_anchor <= hunt_trigger_radius + 6.0:
		target_presence = clampf(1.0 - (dist_x_to_giant / (hunt_trigger_radius + 2.0)), 0.0, 0.85)
		if state == GiantState.SPOT_LOCK:
			target_presence = 1.0
	if absf(target_presence - _current_presence) > 0.015:
		_current_presence = lerpf(_current_presence, target_presence, clampf(delta * 2.4, 0.0, 1.0))
		GullyEventBus.giant_presence_changed.emit(_current_presence, global_position)

	if player == null:
		return

	if ambient_sighting_only:
		GullyChaosDirector.register_predator_pressure(get_instance_id(), _current_presence * 0.45)
		if actual_speed > 0.18:
			_play_anim("walk", 0.22, clampf(actual_speed / 1.9, 0.42, 0.95))
		else:
			_play_anim("idle", 0.28, 0.55)
		return

	# True stealth fairness: hiding in a crate, crawlspace, or occluded cover makes Chotu 100% invisible to the beam!
	var dist_x := absf(player.global_position.x - _beam_x)
	var beam_active := (_beam_node != null and _beam_node.visible)
	var shielded_by_cover := player_hidden or _is_player_occluded_by_cover(player)
	var in_beam := beam_active and dist_x <= beam_half_width and not shielded_by_cover and dist_x_to_anchor <= hunt_trigger_radius
	var proximity_p := maxf(_current_presence * 0.80, clampf(1.0 - (dist_x_to_giant / 26.0), 0.0, 0.80))
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 1.0 if in_beam else proximity_p)

	if in_beam:
		state = GiantState.SPOT_LOCK
		_caught_timer += delta
		_play_anim("crouch_walk" if _anim_lookup.has("crouch_walk") else "walk", 0.14, 0.78)
		if _beam_cone_mat:
			var t := clampf(_caught_timer / exposure_kill_sec, 0.0, 1.0)
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, lerpf(0.66, 0.16, t), lerpf(0.30, 0.10, t), 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", lerpf(0.34, 0.62, t))
		if _beam_ground_light:
			var t2 := clampf(_caught_timer / exposure_kill_sec, 0.0, 1.0)
			_beam_ground_light.light_color = Color(1.0, lerpf(0.72, 0.20, t2), lerpf(0.34, 0.12, t2))
		if _caught_timer >= exposure_kill_sec:
			_caught_timer = 0.0
			_begin_grab_and_eat(player)
	else:
		_caught_timer = maxf(0.0, _caught_timer - delta * 2.2)
		if state == GiantState.SPOT_LOCK and _caught_timer <= 0.01:
			state = GiantState.PAUSE_PEER
			_state_timer = 1.8
		if actual_speed > 0.18:
			_play_anim("walk", 0.22, clampf(actual_speed / 1.95, 0.42, 1.02))
		else:
			_play_anim("idle", 0.28, 0.55)
		if _beam_cone_mat:
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, 0.80, 0.42, 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", 0.32)
		if _beam_ground_light:
			_beam_ground_light.light_color = Color(1.0, 0.78, 0.36)

func _is_player_occluded_by_cover(player: ChotuController25D) -> bool:
	if player == null or not player.is_crouching:
		return false
	var world := get_world_3d()
	if world == null or world.direct_space_state == null:
		return false
	var lamp_pos := global_position + Vector3(0.0, giant_height * 0.62, 1.2)
	var chotu_pos := player.global_position + Vector3(0.0, 0.24, 0.0)
	var q := PhysicsRayQueryParameters3D.create(lamp_pos, chotu_pos, (1 << 0) | (1 << 3))
	var hit := world.direct_space_state.intersect_ray(q)
	return not hit.is_empty()

func _begin_grab_and_eat(player: ChotuController25D) -> void:
	if player == null or player.is_dead:
		return
	state = GiantState.GRAB_AND_EAT
	_state_timer = 0.0
	_grab_bite_played = false
	_grab_target_player = player
	_grab_start_pos = player.global_position
	player.enter_giant_grab()
	GullyAudioManager.play_sfx("sfx_giant_roar_hunt", player.global_position, true, 36.0)
	GullyEventBus.camera_trauma_requested.emit(0.55, player.global_position)
	var settings_mgr := get_node_or_null("/root/GameSettingsManager")
	if settings_mgr and settings_mgr.has_method("rumble"):
		settings_mgr.rumble(0.70, 0.90, 0.45)

func _on_noise_emitted(world_pos: Vector3, intensity: float, _radius: float, tag: StringName) -> void:
	var is_decoy := (tag == &"decoy_clang" or tag == &"decoy_shatter" or tag == &"decoy_brick" or tag == &"decoy_heavy_tin" or tag == &"decoy_heavy_block")
	var is_loud_player := (intensity >= 0.72 and absf(world_pos.x - _anchor_pos.x) <= hunt_trigger_radius)
	if is_decoy or is_loud_player:
		if absf(world_pos.x - _anchor_pos.x) <= hunt_trigger_radius + 18.0:
			_distract_x = world_pos.x
			_distract_timer = 6.5 if is_decoy else 4.2
			if is_decoy:
				_caught_timer = 0.0
			if state != GiantState.GRAB_AND_EAT:
				state = GiantState.INVESTIGATE_SOUND

func reset_to_anchor() -> void:
	state = GiantState.PATROL_SEARCH
	global_position = _anchor_pos
	_caught_timer = 0.0
	_distract_timer = 0.0
	_peer_cooldown = 5.4
	_patrol_dir = 1.0
	_horn_played = false
	_grab_bite_played = false
	if _grab_target_player != null and is_instance_valid(_grab_target_player):
		_grab_target_player.visible = true
	_grab_target_player = null
	if _grab_hand:
		_grab_hand.visible = false
	if _visual_root:
		_visual_root.rotation.x = 0.0
	_current_presence = 0.0
	_beam_x = _anchor_pos.x
	if _beam_node:
		_beam_node.visible = true
	_play_anim("walk", 0.15, 0.55)
	GullyEventBus.giant_presence_changed.emit(0.0, global_position)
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
