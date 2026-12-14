class_name GiantBrain
extends Node3D
## Colossal Environmental Stalker (ChaiStallGiant Stage 03, GiantSweeper Stage 09, GiantColossus Stage 01/02/10).
## Emerges from dark side alleyways hunting Chotu (`LURK_ALLEY -> EMERGE_APPROACH -> WALL_SMASH -> HUNT_SWEEP -> RETREAT_ALLEY`),
## smashes through linked BreakableWalls, broadcasts horrific crimson-storm dread via GullyEventBus.giant_presence_changed,
## and respects HidingSpots & crawlspaces so stealth concealment genuinely saves Chotu.

enum GiantState { LURK_ALLEY, EMERGE_APPROACH, WALL_SMASH, HUNT_SWEEP, GRAB_AND_EAT, RETREAT_ALLEY }

@export var sweep_span_x: float = 11.0
@export var sweep_speed: float = 0.52
@export var beam_half_width: float = 2.15
@export var exposure_kill_sec: float = 1.65
@export var stomp_interval_sec: float = 2.6
@export var glb_model_path: String = "res://assets/enemies/giant_colossus_front.glb"
@export var giant_height: float = 10.4
@export var ambient_sighting_only: bool = false
@export var patrol_walk_span_x: float = 8.0
@export var patrol_walk_speed: float = 1.65
@export var hunt_trigger_radius: float = 15.0
@export var alley_lurk_offset_z: float = -5.4
@export var breakable_wall_path: NodePath = NodePath("")

var state: GiantState = GiantState.LURK_ALLEY
var _anchor_pos: Vector3 = Vector3.ZERO
var _lurk_pos: Vector3 = Vector3.ZERO
var _time: float = 0.0
var _stomp_timer: float = 0.0
var _state_timer: float = 0.0
var _caught_timer: float = 0.0
var _hidden_search_timer: float = 0.0
var _distract_timer: float = 0.0
var _distract_x: float = 0.0
var _last_seen_x: float = 0.0
var _beam_x: float = 0.0
var _current_presence: float = 0.0
var _emerge_horn_played: bool = false
var _wall_smashed: bool = false
var _target_wall: BreakableWall = null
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
	_lurk_pos = _anchor_pos + Vector3(0.0, 0.0, alley_lurk_offset_z)
	_last_seen_x = _anchor_pos.x
	_beam_x = _anchor_pos.x
	global_position = _lurk_pos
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
	var model := GlbAssetLoader.mount_uniform_grounded(
		mount, glb_model_path, giant_height, 0.0, Vector3.ZERO,
		{
			"name": "GiantGlb",
			"roughness": 0.64,
			"enable_rim": true,
			"tint": Color(0.92, 0.90, 0.94),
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
			_play_anim("idle", 0.15, 0.45)

	# Huge dark grounded contact shadow beneath Giant's boots
	var sh := MeshInstance3D.new()
	sh.name = "GiantContactShadow"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 2.2
	cyl.bottom_radius = 2.6
	cyl.height = 0.02
	cyl.radial_segments = 20
	sh.mesh = cyl
	sh.position = Vector3(0.0, 0.02, 0.0)
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.01, 0.01, 0.02, 0.68)
	smat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sh.material_override = smat
	_visual_root.add_child(sh)

func _setup_giant_vfx() -> void:
	if _visual_root:
		var rim_light := OmniLight3D.new()
		rim_light.name = "GiantMoonRimLight"
		rim_light.position = Vector3(0.0, giant_height * 0.68, -2.4)
		rim_light.light_color = Color(0.76, 0.36, 0.32)
		rim_light.light_energy = 5.4
		rim_light.omni_range = 18.0
		rim_light.omni_attenuation = 1.18
		_visual_root.add_child(rim_light)

		var front_fill := OmniLight3D.new()
		front_fill.name = "GiantLanternKeyLight"
		front_fill.position = Vector3(0.0, giant_height * 0.52, 2.8)
		front_fill.light_color = Color(1.0, 0.64, 0.32)
		front_fill.light_energy = 4.0
		front_fill.omni_range = 15.0
		front_fill.omni_attenuation = 1.25
		_visual_root.add_child(front_fill)

		var eye_mat := StandardMaterial3D.new()
		eye_mat.albedo_color = Color(1.0, 0.62, 0.28)
		eye_mat.emission_enabled = true
		eye_mat.emission = Color(1.0, 0.38, 0.16)
		eye_mat.emission_energy_multiplier = 4.8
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

		# Sculpted colossal grabbing hand + dark sleeve for visceral Grab-and-Devour sequence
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
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, 0.80, 0.44, 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", 0.24 if ambient_sighting_only else 0.32)
			_beam_cone_mat.set_shader_parameter("dust_speed", 0.40)
			cone.material_override = _beam_cone_mat
			_beam_node.add_child(cone)

		_beam_ground_light = OmniLight3D.new()
		_beam_ground_light.name = "SearchlightGroundPool"
		_beam_ground_light.position = Vector3(0.0, -9.2, 0.2)
		_beam_ground_light.light_color = Color(1.0, 0.78, 0.38)
		_beam_ground_light.light_energy = 2.8 if ambient_sighting_only else 4.2
		_beam_ground_light.omni_range = 6.5
		_beam_node.add_child(_beam_ground_light)

	_stomp_vfx = GPUParticles3D.new()
	_stomp_vfx.name = "VFX_GiantStompRing"
	_stomp_vfx.position = Vector3(0.0, 0.14, 1.4)
	_stomp_vfx.amount = 34
	_stomp_vfx.lifetime = 0.70
	_stomp_vfx.one_shot = true
	_stomp_vfx.explosiveness = 0.92
	_stomp_vfx.emitting = false
	_stomp_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_height = 0.08
	pm.emission_ring_radius = 1.8
	pm.emission_ring_inner_radius = 1.2
	pm.direction = Vector3(0.0, 0.55, 0.0)
	pm.spread = 80.0
	pm.initial_velocity_min = 2.0
	pm.initial_velocity_max = 4.4
	pm.gravity = Vector3(0.0, -6.5, 0.0)
	pm.scale_min = 0.16
	pm.scale_max = 0.36
	pm.color = Color(0.76, 0.80, 0.86, 0.54)
	_stomp_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.36, 0.36)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sm.set_shader_parameter("steam_color", Color(0.72, 0.78, 0.84, 0.50))
		qm.material = sm
	_stomp_vfx.draw_pass_1 = qm
	add_child(_stomp_vfx)

func _resolve_target_wall() -> BreakableWall:
	if _target_wall != null and is_instance_valid(_target_wall):
		return _target_wall
	if breakable_wall_path != NodePath(""):
		var n := get_node_or_null(breakable_wall_path)
		if n is BreakableWall:
			_target_wall = n as BreakableWall
			return _target_wall
	var best: BreakableWall = null
	var best_d := 8.5
	for w in get_tree().get_nodes_in_group("breakable_wall"):
		if w is BreakableWall and not (w as BreakableWall).is_broken:
			var d := Vector2((w as Node3D).global_position.x - _anchor_pos.x, (w as Node3D).global_position.z - _anchor_pos.z).length()
			if d < best_d:
				best_d = d
				best = w as BreakableWall
	_target_wall = best
	return _target_wall

func _physics_process(delta: float) -> void:
	_time += delta
	var prev_pos := global_position

	var players := get_tree().get_nodes_in_group("player")
	var player: ChotuController25D = (players[0] as ChotuController25D) if not players.is_empty() and players[0] is ChotuController25D else null
	var player_hidden := (player != null and (player.is_hidden_in_spot or player.is_in_crawlspace))
	var dist_x_to_anchor := absf(player.global_position.x - _anchor_pos.x) if player != null else 999.0
	var dist_x_to_giant := absf(player.global_position.x - global_position.x) if player != null else 999.0

	var move_spd := maxf(patrol_walk_speed, 1.35)
	var span := maxf(patrol_walk_span_x, 6.5)

	match state:
		GiantState.LURK_ALLEY:
			global_position = global_position.move_toward(_lurk_pos, move_spd * delta)
			if _beam_node:
				_beam_node.visible = false
			if player != null and dist_x_to_anchor <= hunt_trigger_radius:
				state = GiantState.EMERGE_APPROACH
				_last_seen_x = clampf(player.global_position.x, _anchor_pos.x - span, _anchor_pos.x + span)
				if not _emerge_horn_played:
					_emerge_horn_played = true
					GullyAudioManager.play_sfx("sfx_giant_emerge_horror_horn", global_position, true, 42.0)
					GullyEventBus.camera_trauma_requested.emit(0.36, global_position)

		GiantState.EMERGE_APPROACH:
			var emerge_target := Vector3(
				clampf(_last_seen_x, _anchor_pos.x - span * 0.65, _anchor_pos.x + span * 0.65),
				_anchor_pos.y,
				_anchor_pos.z
			)
			if player != null and not player_hidden:
				_last_seen_x = clampf(player.global_position.x, _anchor_pos.x - span, _anchor_pos.x + span)
			global_position = global_position.move_toward(emerge_target, move_spd * 1.15 * delta)
			if _beam_node:
				_beam_node.visible = true

			var wall := _resolve_target_wall()
			if wall != null and not wall.is_broken and absf(global_position.z - wall.global_position.z) < 1.55:
				state = GiantState.WALL_SMASH
				_state_timer = 1.95
				_wall_smashed = false
				GullyAudioManager.play_sfx("sfx_giant_roar_hunt", global_position, true, 42.0)
				GullyEventBus.camera_trauma_requested.emit(0.45, global_position)
			elif absf(global_position.z - _anchor_pos.z) < 0.25:
				state = GiantState.HUNT_SWEEP
				_hidden_search_timer = 0.0

		GiantState.WALL_SMASH:
			_state_timer -= delta
			var wall := _resolve_target_wall()
			if _visual_root:
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, 0.0, clampf(delta * 7.0, 0.0, 1.0))
			if _state_timer > 0.85:
				# Beat 1 (1.1s): Dramatic coiled windup — Giant leans back, brick wall shudders & sheds dust!
				var wind_t := clampf((1.95 - _state_timer) / 1.10, 0.0, 1.0)
				if _visual_root:
					_visual_root.rotation.x = lerpf(0.0, -0.22, wind_t)
				if wall != null and not wall.is_broken and wall.has_method("shake_pre_impact"):
					wall.shake_pre_impact(wind_t)
				_play_anim("crouch_walk" if _anim_lookup.has("crouch_walk") else "walk", 0.12, 0.72)
			elif not _wall_smashed:
				# Beat 2: VIOLENT IMPACT — Giant lunges forward and explodes the Lakhori brick wall!
				_wall_smashed = true
				if _visual_root:
					_visual_root.rotation.x = 0.26
				if wall != null and not wall.is_broken:
					wall.smash_wall(Vector3(0.0, 0.0, 1.0))
				if _stomp_vfx:
					_stomp_vfx.restart()
					_stomp_vfx.emitting = true
				GullyAudioManager.play_sfx("sfx_giant_roar_hunt", global_position, true, 44.0)
			else:
				# Beat 3 (0.85s): Giant steps through the shattered gap and stabilizes before sweeping searchlight
				if _visual_root:
					_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.0, clampf(delta * 3.8, 0.0, 1.0))
				global_position = global_position.move_toward(Vector3(global_position.x, _anchor_pos.y, _anchor_pos.z), move_spd * 0.9 * delta)
				_play_anim("walk", 0.15, 0.82)
			if _state_timer <= 0.0:
				if _visual_root:
					_visual_root.rotation.x = 0.0
				state = GiantState.HUNT_SWEEP
				_hidden_search_timer = 0.0

		GiantState.HUNT_SWEEP:
			if _beam_node:
				_beam_node.visible = true
			if player == null or dist_x_to_anchor > hunt_trigger_radius + 10.0:
				state = GiantState.RETREAT_ALLEY
			else:
				var desired_x := _last_seen_x
				if _distract_timer > 0.0:
					_distract_timer -= delta
					desired_x = clampf(_distract_x, _anchor_pos.x - span, _anchor_pos.x + span)
				elif not player_hidden:
					_last_seen_x = clampf(player.global_position.x, _anchor_pos.x - span, _anchor_pos.x + span)
					desired_x = _last_seen_x
					_hidden_search_timer = 0.0
				else:
					# Player is hidden — Giant suspiciously scans near last seen X, then retreats to side alley
					_hidden_search_timer += delta
					desired_x = clampf(_last_seen_x + sin(_hidden_search_timer * 1.1) * 3.4, _anchor_pos.x - span, _anchor_pos.x + span)
					if _hidden_search_timer >= 5.2:
						state = GiantState.RETREAT_ALLEY
						_hidden_search_timer = 0.0

				var hunt_pos := Vector3(desired_x, _anchor_pos.y, _anchor_pos.z)
				global_position = global_position.move_toward(hunt_pos, move_spd * delta)

		GiantState.GRAB_AND_EAT:
			_state_timer += delta
			if _beam_node:
				_beam_node.visible = false
			if _grab_target_player == null or not is_instance_valid(_grab_target_player):
				state = GiantState.RETREAT_ALLEY
				if _grab_hand:
					_grab_hand.visible = false
			else:
				var mouth_world := global_position + Vector3(0.0, giant_height * 0.72, 1.05)
				if _visual_root:
					_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
					# Giant hunches forward hungrily as it pulls Chotu to its jaws
					var lean_t := clampf(_state_timer / 1.35, 0.0, 1.0)
					_visual_root.rotation.x = lerpf(0.0, 0.26, sin(lean_t * PI * 0.85))
				if _grab_hand:
					_grab_hand.visible = true
				if _state_timer < 0.42:
					# Phase 1: Hand swoops down to snatch Chotu off the wet cobblestones
					var swoop_t := clampf(_state_timer / 0.42, 0.0, 1.0)
					var hand_start := _grab_start_pos + Vector3(0.0, 3.6, -1.8)
					var hand_pos := hand_start.lerp(_grab_start_pos + Vector3(0.0, 0.24, 0.0), swoop_t * swoop_t)
					if _grab_hand:
						_grab_hand.global_position = hand_pos
					_grab_target_player.global_position = _grab_start_pos
				elif _state_timer < 1.38:
					# Phase 2: Hand hoists flailing Chotu high into the air toward the Giant's glowing-eyed jaws!
					var lift_t := clampf((_state_timer - 0.42) / 0.96, 0.0, 1.0)
					var eased := lift_t * lift_t * (3.0 - 2.0 * lift_t)
					var held_pos := (_grab_start_pos + Vector3(0.0, 0.24, 0.0)).lerp(mouth_world, eased)
					held_pos.x += sin(_state_timer * 24.0) * 0.06 * (1.0 - lift_t)
					if _grab_hand:
						_grab_hand.global_position = held_pos
					_grab_target_player.global_position = held_pos - Vector3(0.0, 0.24, 0.0)
				else:
					# Phase 3: Devour bite — violent trauma crunch & emit giant_devour death!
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

		GiantState.RETREAT_ALLEY:
			if _visual_root:
				_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.0, clampf(delta * 5.0, 0.0, 1.0))
			global_position = global_position.move_toward(_lurk_pos, move_spd * 0.95 * delta)
			if _beam_node:
				_beam_node.visible = absf(global_position.z - _lurk_pos.z) > 1.8
			if global_position.distance_to(_lurk_pos) < 0.3:
				state = GiantState.LURK_ALLEY
				_emerge_horn_played = false

	# Strictly grounded — NEVER float or bob vertically!
	global_position.y = _anchor_pos.y
	if _visual_root:
		_visual_root.position.y = 0.0

	var step_delta := Vector2(global_position.x - prev_pos.x, global_position.z - prev_pos.z)
	var actual_speed := step_delta.length() / maxf(delta, 0.001)

	# Heavy ground stomps strictly synced to actual walking movement
	if actual_speed > 0.25:
		_stomp_timer += delta * clampf(actual_speed / 1.5, 0.65, 1.4)
		if _stomp_timer >= stomp_interval_sec:
			_stomp_timer = 0.0
			if dist_x_to_giant < 36.0:
				var proximity_scale := clampf(1.0 - (dist_x_to_giant / 36.0), 0.18, 1.0)
				GullyAudioManager.play_sfx("sfx_giant_heavy_footstep", global_position, true, 36.0)
				GullyEventBus.camera_trauma_requested.emit(0.32 * proximity_scale, global_position)
				GullyEventBus.foot_ripple_requested.emit(Vector3(global_position.x, 0.0, 0.0), 1.85 * proximity_scale)
				var settings_mgr := get_node_or_null("/root/GameSettingsManager")
				if settings_mgr and settings_mgr.has_method("rumble"):
					settings_mgr.rumble(0.28 * proximity_scale, 0.62 * proximity_scale, 0.24)
			if _stomp_vfx:
				_stomp_vfx.restart()
				_stomp_vfx.emitting = true

	# Searchlight sweeps smoothly with fair readable cadence (gives Chotu clear time to duck into hiding box!)
	var sweep_target_x := global_position.x + sin(_time * sweep_speed) * (sweep_span_x * 0.48)
	if _distract_timer > 0.0:
		sweep_target_x = _distract_x
	elif state == GiantState.HUNT_SWEEP and player != null and not player_hidden:
		sweep_target_x = lerpf(sweep_target_x, player.global_position.x, 0.24)
	_beam_x = lerpf(_beam_x, sweep_target_x, clampf(delta * 1.9, 0.0, 1.0))
	if _beam_node:
		_beam_node.global_position.x = _beam_x

	# Facing yaw smoothly tracks movement / hunt direction (no awkward snapping)
	if _visual_root and state != GiantState.WALL_SMASH:
		var look_yaw := clampf((_beam_x - global_position.x) * 0.045, -0.58, 0.58)
		if state == GiantState.RETREAT_ALLEY:
			look_yaw = PI
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, look_yaw, clampf(delta * 3.4, 0.0, 1.0))

	# Broadcast horrific Giant presence intensity for stage crimson-storm atmosphere & lens shader!
	var target_presence := 0.0
	if player != null and state != GiantState.LURK_ALLEY:
		target_presence = clampf(1.0 - (dist_x_to_giant / (hunt_trigger_radius + 4.0)), 0.0, 1.0)
		if state == GiantState.WALL_SMASH:
			target_presence = maxf(target_presence, 0.92)
		elif state == GiantState.RETREAT_ALLEY:
			target_presence *= 0.45
	if absf(target_presence - _current_presence) > 0.015:
		_current_presence = lerpf(_current_presence, target_presence, clampf(delta * 2.8, 0.0, 1.0))
		GullyEventBus.giant_presence_changed.emit(_current_presence, global_position)

	if player == null:
		return

	if ambient_sighting_only:
		GullyChaosDirector.register_predator_pressure(get_instance_id(), _current_presence * 0.55)
		if state != GiantState.WALL_SMASH:
			if actual_speed > 0.20:
				_play_anim("walk", 0.22, clampf(actual_speed / 2.2, 0.38, 1.05))
			else:
				_play_anim("idle", 0.28, 0.55)
		return

	var dist_x := absf(player.global_position.x - _beam_x)
	var beam_active := (state == GiantState.HUNT_SWEEP and _beam_node != null and _beam_node.visible)
	var shielded_by_cover := player_hidden or _is_player_occluded_by_cover(player)
	var in_beam := beam_active and dist_x <= beam_half_width and not shielded_by_cover
	var close_snatch := (state == GiantState.HUNT_SWEEP and dist_x_to_giant <= 1.85 and not shielded_by_cover)
	var proximity_p := maxf(_current_presence * 0.85, clampf(1.0 - (dist_x_to_giant / 28.0), 0.0, 0.85))
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 1.0 if (in_beam or close_snatch) else proximity_p)

	if in_beam or close_snatch:
		_caught_timer += delta * (1.65 if close_snatch else 1.0)
		_play_anim("crouch_walk", 0.14, 0.88)
		if _beam_cone_mat:
			var t := clampf(_caught_timer / exposure_kill_sec, 0.0, 1.0)
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, lerpf(0.68, 0.16, t), lerpf(0.32, 0.10, t), 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", lerpf(0.32, 0.58, t))
		if _caught_timer >= exposure_kill_sec:
			_caught_timer = 0.0
			_begin_grab_and_eat(player)
	else:
		_caught_timer = maxf(0.0, _caught_timer - delta * 2.0)
		if state != GiantState.WALL_SMASH:
			if actual_speed > 0.20:
				_play_anim("walk", 0.20, clampf(actual_speed / 2.15, 0.38, 1.15))
			else:
				_play_anim("idle", 0.26, 0.55)
		if _beam_cone_mat:
			_beam_cone_mat.set_shader_parameter("shaft_color", Color(1.0, 0.80, 0.44, 1.0))
			_beam_cone_mat.set_shader_parameter("intensity", 0.30)

func _is_player_occluded_by_cover(player: ChotuController25D) -> bool:
	# Physical 3D shadow occlusion (demo_4 00:02-00:04): ducking behind Cracked Kulhad,
	# Stacked Steel Tumblers, or heavy counter props physically blocks the Giant's searchlight!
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
	if tag == &"decoy_clang" or tag == &"decoy_shatter" or tag == &"decoy_brick" or tag == &"decoy_heavy_tin" or tag == &"decoy_heavy_block":
		if absf(world_pos.x - _anchor_pos.x) <= hunt_trigger_radius + 26.0:
			_distract_x = world_pos.x
			_distract_timer = 8.2 if intensity >= 0.95 else 5.6
			_caught_timer = 0.0

func reset_to_anchor() -> void:
	state = GiantState.LURK_ALLEY
	global_position = _lurk_pos
	_caught_timer = 0.0
	_distract_timer = 0.0
	_hidden_search_timer = 0.0
	_emerge_horn_played = false
	_wall_smashed = false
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
		_beam_node.visible = false
	_play_anim("idle", 0.15, 0.5)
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
