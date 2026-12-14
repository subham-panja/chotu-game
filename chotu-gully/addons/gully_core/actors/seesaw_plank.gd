class_name SeesawPlank
extends AnimatableBody3D
## Dynamic physics-driven wooden seesaw plank resting on a crate fulcrum (Stage 03 — demo_4 set-piece).
## Tilts smoothly under Chotu's weight as he walks up to the elevated kettle shelf,
## and violently slams & rebounds when the heavy Aluminum Chai Kettle crashes onto it!

@export var plank_length: float = 4.6
@export var plank_width: float = 1.55
@export var plank_thickness: float = 0.14
@export var max_tilt_deg: float = 17.0
@export var rest_tilt_deg: float = 15.5 # Positive Z rot puts left end (-X) DOWN on deck and right end (+X) UP to kettle shelf!
@export var player_torque_gain: float = 1.45
@export var spring_stiffness: float = 1.85
@export var angular_damping: float = 3.10
@export var inertia: float = 1.35

var _angle_rad: float = 0.0
var _ang_vel: float = 0.0
var _kettle_weight_torque: float = 0.0
var _hit_stop_cooldown: float = 0.0
var _creak_cooldown: float = 0.0
var _player_on_plank: bool = false
var _player_node: Node3D = null
var _impact_dust: GPUParticles3D = null

func _ready() -> void:
	add_to_group("resettable_prop")
	add_to_group("seesaw_plank")
	sync_to_physics = true
	collision_layer = 1
	collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	_angle_rad = deg_to_rad(rest_tilt_deg)
	rotation.z = _angle_rad
	_build_visual_and_collider()

func _build_visual_and_collider() -> void:
	var col := CollisionShape3D.new()
	col.name = "PlankCollider"
	var box := BoxShape3D.new()
	box.size = Vector3(plank_length, plank_thickness, plank_width)
	col.shape = box
	add_child(col)

	# Weathered Old Delhi teak wooden planks (3 parallel timber boards + iron end cleats)
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.36, 0.24, 0.15)
	wood_mat.roughness = 0.78
	wood_mat.metallic = 0.04
	wood_mat.rim_enabled = true
	wood_mat.rim = 0.28

	var dark_wood_mat := StandardMaterial3D.new()
	dark_wood_mat.albedo_color = Color(0.28, 0.18, 0.11)
	dark_wood_mat.roughness = 0.84

	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.20, 0.22, 0.24)
	iron_mat.roughness = 0.48
	iron_mat.metallic = 0.68

	var board_count := 3
	var board_z := (plank_width - 0.06) / float(board_count)
	for i in range(board_count):
		var board := MeshInstance3D.new()
		board.name = "TimberBoard_%d" % i
		var bm := BoxMesh.new()
		bm.size = Vector3(plank_length, plank_thickness, board_z - 0.025)
		board.mesh = bm
		board.position = Vector3(0.0, 0.0, -plank_width * 0.5 + board_z * (float(i) + 0.5) + 0.03)
		board.material_override = wood_mat if (i % 2 == 0) else dark_wood_mat
		add_child(board)

	# Cross cleats underneath & iron bolt straps at both ends + center pivot axle
	for sx in [-0.44, 0.0, 0.44]:
		var cleat := MeshInstance3D.new()
		cleat.name = "CrossCleat_%d" % int(round(sx * 10.0))
		var cm := BoxMesh.new()
		cm.size = Vector3(0.22, 0.07, plank_width + 0.04)
		cleat.mesh = cm
		cleat.position = Vector3(sx * plank_length, -plank_thickness * 0.5 - 0.02, 0.0)
		cleat.material_override = iron_mat if sx == 0.0 else dark_wood_mat
		add_child(cleat)

	# Dust burst emitted when the giant aluminum kettle crashes onto the seesaw
	_impact_dust = GPUParticles3D.new()
	_impact_dust.name = "VFX_SeesawImpactDust"
	_impact_dust.one_shot = true
	_impact_dust.explosiveness = 0.94
	_impact_dust.amount = 28
	_impact_dust.lifetime = 0.65
	_impact_dust.emitting = false
	_impact_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.55, 0.08, 0.45)
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 68.0
	pm.initial_velocity_min = 1.4
	pm.initial_velocity_max = 3.4
	pm.gravity = Vector3(0.0, -5.5, 0.0)
	pm.scale_min = 0.35
	pm.scale_max = 0.95
	pm.color = Color(0.86, 0.78, 0.66, 0.68)
	_impact_dust.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.32, 0.32)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(0.84, 0.76, 0.66))
		sh.set_shader_parameter("softness", 2.0)
		qm.material = sh
	_impact_dust.draw_pass_1 = qm
	add_child(_impact_dust)

func _physics_process(delta: float) -> void:
	_hit_stop_cooldown = maxf(0.0, _hit_stop_cooldown - delta)
	_creak_cooldown = maxf(0.0, _creak_cooldown - delta)

	if _player_node == null or not is_instance_valid(_player_node):
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty() and players[0] is Node3D:
			_player_node = players[0] as Node3D

	var player_torque := 0.0
	_player_on_plank = false
	if _player_node != null and is_instance_valid(_player_node):
		var lp := to_local(_player_node.global_position)
		var half_len := plank_length * 0.5 + 0.16
		var half_w := plank_width * 0.5 + 0.22
		if absf(lp.x) <= half_len and absf(lp.z) <= half_w and lp.y >= -0.15 and lp.y <= 0.42:
			_player_on_plank = true
			# Negative Z rotation raises +X end and lowers -X end:
			# Standing on +X applies negative torque (lowering +X -> negative rotation.z? Wait:
			# Right-hand rule around +Z: +X rotated by +theta moves UP (+Y)!
			# So weight pushing DOWN (-Y) at +X produces NEGATIVE rotation.z torque!
			# Weight pushing DOWN (-Y) at -X produces POSITIVE rotation.z torque!
			player_torque = -lp.x * player_torque_gain

	# Wait: verify sign convention!
	# Right-hand rule around +Z: point (+L, 0, 0) rotated by angle `theta` -> (L cos(theta), L sin(theta), 0).
	# So positive `theta` (+15 deg) puts LEFT end (-L) DOWN (-L sin(theta) < 0) and RIGHT end (+L) UP (+L sin(theta) > 0)!
	var target_rest_rad := deg_to_rad(absf(rest_tilt_deg)) # Left end DOWN, right end UP toward high kettle shelf!
	var spring_torque := (target_rest_rad - _angle_rad) * spring_stiffness
	var total_torque := player_torque + _kettle_weight_torque + spring_torque - _ang_vel * angular_damping
	var alpha := total_torque / maxf(inertia, 0.25)

	_ang_vel += alpha * delta
	_angle_rad += _ang_vel * delta

	var max_rad := deg_to_rad(max_tilt_deg)
	if _angle_rad > max_rad:
		if absf(_ang_vel) > 0.65 and _hit_stop_cooldown <= 0.0:
			_on_plank_end_thud(absf(_ang_vel))
		_angle_rad = max_rad
		_ang_vel = -_ang_vel * 0.22
	elif _angle_rad < -max_rad:
		if absf(_ang_vel) > 0.65 and _hit_stop_cooldown <= 0.0:
			_on_plank_end_thud(absf(_ang_vel))
		_angle_rad = -max_rad
		_ang_vel = -_ang_vel * 0.22

	if _player_on_plank and absf(_ang_vel) > 0.28 and _creak_cooldown <= 0.0:
		_creak_cooldown = 0.85
		GullyAudioManager.play_sfx("sfx_s2_rickshaw_frame_creak_oneshot", global_position, true, 12.0)

	rotation.z = _angle_rad

func apply_kettle_impact(world_impact_pos: Vector3, impulse_strength: float = 5.4) -> void:
	## Called when the giant Aluminum Chai Kettle falls off the high crate shelf and slams onto the plank!
	var lp := to_local(world_impact_pos)
	var lever_x := clampf(lp.x, -plank_length * 0.46, plank_length * 0.46)
	if absf(lever_x) < 0.35:
		lever_x = plank_length * 0.36
	# Downward kettle impact at +X drives negative rotation.z (slams right end down!)
	_ang_vel += (-signf(lever_x) * impulse_strength) / maxf(inertia, 0.25)
	_kettle_weight_torque = -lever_x * 2.85
	if _impact_dust != null:
		_impact_dust.position = Vector3(lever_x, plank_thickness * 0.6, 0.0)
		_impact_dust.restart()
		_impact_dust.emitting = true
	GullyAudioManager.play_sfx("sfx_s2_rickshaw_frame_creak_oneshot", world_impact_pos, true, 22.0)
	GullyEventBus.camera_trauma_requested.emit(0.42, world_impact_pos)

func get_tilt_degrees() -> float:
	return rad_to_deg(_angle_rad)

func get_surface_y_at_world_x(world_x: float) -> float:
	var dx := clampf(world_x - global_position.x, -plank_length * 0.5, plank_length * 0.5)
	return global_position.y + dx * sin(_angle_rad) + plank_thickness * 0.5

func _on_plank_end_thud(speed: float) -> void:
	_hit_stop_cooldown = 0.35
	GullyAudioManager.play_sfx("sfx_chotu_land_wet_stone", global_position, true, 14.0)
	if speed > 1.2:
		GullyEventBus.camera_trauma_requested.emit(clampf(speed * 0.08, 0.06, 0.28), global_position)

func reset_prop() -> void:
	_angle_rad = deg_to_rad(absf(rest_tilt_deg))
	_ang_vel = 0.0
	_kettle_weight_torque = 0.0
	rotation.z = _angle_rad
