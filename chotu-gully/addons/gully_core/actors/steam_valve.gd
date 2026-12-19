class_name SteamValve
extends Area3D
## Hold-Interact brass/iron steam valve with physical ratcheted crank-beat synchronization.
## Wheel rotation advances strictly during Chotu's active heave phase (grip -> heave-turn -> regrip)
## so Chotu's hands stay locked onto the physical rim spokes instead of turning randomly!

@export var target_hazard_path: NodePath
@export var turn_duration: float = 2.15
@export var floor_y: float = 0.0

const CRANK_BEAT_SEC := 0.78
const CRANK_STEP_RAD := 1.45 # ~83 deg stiff turn per heave beat

var _progress: float = 0.0
var _closed: bool = false
var _wheel_node: Node3D
var _hazard: SteamHazard
var _squeak_timer: float = 0.0
var _crank_cycle: float = 0.0     # 0.0..1.0 within current hand crank beat
var _wheel_angle: float = 0.0     # cumulative wheel rotation (rad)
var _hand_crank_angle: float = 0.0 # exact hand rim angle (rad) synced 1:1 with wheel heave!
var _is_heaving: bool = false

func _ready() -> void:
	collision_layer = 1 << 4 # TriggerZone
	collision_mask = 1 << 1  # Player
	_wheel_node = get_node_or_null("WheelVisual")
	if not target_hazard_path.is_empty():
		_hazard = get_node_or_null(target_hazard_path) as SteamHazard
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func get_interact_label() -> String:
	if _closed:
		return "Valve Closed"
	if _progress > 0.02:
		return "Turning Valve (%d%%)" % int(clampf(get_progress_ratio() * 100.0, 0.0, 100.0))
	return "Climb & Turn Valve" if needs_climb_for_player(floor_y) else "Turn Valve"

func is_closed() -> bool:
	return _closed

func get_progress_ratio() -> float:
	return clampf(_progress / maxf(turn_duration, 0.01), 0.0, 1.0)

func get_crank_angle() -> float:
	return _hand_crank_angle

func get_crank_phase() -> float:
	return _crank_cycle

func is_crank_heaving() -> bool:
	return _is_heaving

func needs_climb_for_player(player_y: float) -> bool:
	# Chotu is 0.66m tall; any valve higher than 0.62m above his feet requires climbing the vertical pipe rungs!
	return (global_position.y - player_y) > 0.62

func get_climb_base_pos(player_y: float) -> Vector3:
	return Vector3(global_position.x, player_y, global_position.z + 0.34)

func get_climb_top_pos() -> Vector3:
	# Position Chotu's shoulders directly level with the proportional front valve wheel hub so palms lock onto the rim!
	return Vector3(global_position.x, maxf(floor_y + 0.08, global_position.y - 0.28), global_position.z + 0.34)

func reset_crank_cycle() -> void:
	_crank_cycle = 0.0
	_hand_crank_angle = -0.55
	_is_heaving = false

func interact_hold(_player: Node, delta: float) -> void:
	if _closed:
		return

	# Ratcheted physical crank beat:
	#   0.00..0.16: Grip rim tightly (hands settle on top/left spokes, wheel stationary)
	#   0.16..0.72: Active Heave-Turn (wheel & hands rotate TOGETHER by exact matching radians!)
	#   0.72..1.00: Release & Regrip (wheel holds new locked angle while Chotu resets his hands!)
	var prev_cycle := _crank_cycle
	_crank_cycle = fmod(_crank_cycle + delta / CRANK_BEAT_SEC, 1.0)

	var heave_start := 0.16
	var heave_end := 0.72
	var heave_span := heave_end - heave_start

	if _crank_cycle >= heave_start and _crank_cycle <= heave_end:
		_is_heaving = true
		var prev_u := clampf((prev_cycle - heave_start) / heave_span, 0.0, 1.0)
		var cur_u := clampf((_crank_cycle - heave_start) / heave_span, 0.0, 1.0)
		# Heavy iron valve inertia: stubborn breakaway resistance (pow 2.2) before momentum carries through!
		var prev_ease := pow(prev_u, 2.2) * (1.0 - 0.28 * pow(prev_u, 3.0)) / 0.72
		var cur_ease := pow(cur_u, 2.2) * (1.0 - 0.28 * pow(cur_u, 3.0)) / 0.72
		var d_ease := maxf(0.0, cur_ease - prev_ease)
		var d_angle := d_ease * CRANK_STEP_RAD
		_wheel_angle += d_angle
		_hand_crank_angle = lerpf(-0.58, 0.87, cur_ease)

		if _wheel_node != null:
			_wheel_node.rotation.z = -_wheel_angle

		# Advance closing progress strictly while the heavy wheel physically turns
		_progress += (delta / heave_span) * 0.60

		_squeak_timer -= delta
		if _squeak_timer <= 0.0:
			_squeak_timer = 0.36
			GullyAudioManager.play_sfx("sfx_s2_valve_wheel_turn_oneshot", global_position, true, 12.0)
			GullyEventBus.camera_trauma_requested.emit(0.032, global_position)
			_spawn_valve_steam_puff()
	elif _crank_cycle < heave_start:
		_is_heaving = false
		_hand_crank_angle = -0.58
		_progress += delta * 0.10
	else:
		# Release & Regrip phase: wheel settles back slightly with pressure kickback while Chotu resets grip
		_is_heaving = false
		var regrip_u := clampf((_crank_cycle - heave_end) / (1.0 - heave_end), 0.0, 1.0)
		var regrip_ease := regrip_u * regrip_u * (3.0 - 2.0 * regrip_u)
		_hand_crank_angle = lerpf(0.87, -0.58, regrip_ease)
		if _wheel_node != null:
			var recoil := sin(regrip_u * PI) * 0.055
			_wheel_node.rotation.z = -(_wheel_angle - recoil)
		_progress += delta * 0.08

	if _progress >= turn_duration:
		_closed = true
		_is_heaving = false
		GullyAudioManager.play_sfx("sfx_s2_valve_wheel_turn_oneshot", global_position, true, 14.0)
		if _hazard != null:
			_hazard.shut_off()
		GullyEventBus.camera_trauma_requested.emit(0.11, global_position)
		GullyEventBus.story_whisper_requested.emit("The scalding steam pipe hisses quiet — the passage ahead is clear!", 3.2)

func _spawn_valve_steam_puff() -> void:
	var puff := GPUParticles3D.new()
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	puff.one_shot = true
	puff.explosiveness = 0.88
	puff.amount = 10
	puff.lifetime = 0.45
	puff.position = Vector3(0.0, 0.05, 0.08)
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.6, 0.8).normalized()
	pm.spread = 52.0
	pm.initial_velocity_min = 0.55
	pm.initial_velocity_max = 1.45
	pm.gravity = Vector3(0.0, 0.55, 0.0)
	pm.scale_min = 0.14
	pm.scale_max = 0.34
	pm.color = Color(0.88, 0.93, 0.98, 0.55)
	puff.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.18, 0.18)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(0.90, 0.94, 0.99))
		sh.set_shader_parameter("softness", 2.0)
		qm.material = sh
	puff.draw_pass_1 = qm
	add_child(puff)
	puff.emitting = true
	get_tree().create_timer(0.65).timeout.connect(func() -> void:
		if is_instance_valid(puff):
			puff.queue_free()
	)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
