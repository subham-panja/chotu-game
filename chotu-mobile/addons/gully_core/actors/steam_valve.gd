class_name SteamValve
extends Area3D
## Interactive red shutoff wheel turned by Chotu's bare hands to disable a linked SteamHazard.

@export var target_hazard_path: NodePath
@export var hold_duration: float = 1.2
@export var closed_whisper: String = "The brass valve locks shut — the scalding steam clears."

var _progress: float = 0.0
var _is_closed: bool = false
var _wheel_node: Node3D
var _beacon_light: OmniLight3D
var _hiss_burst: GPUParticles3D
var _pulse_time: float = 0.0

func _ready() -> void:
	add_to_group("resettable_prop")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	_wheel_node = get_node_or_null("WheelVisual")
	_beacon_light = OmniLight3D.new()
	_beacon_light.name = "ValveBeaconLight"
	_beacon_light.position = Vector3(0.0, 0.0, 0.35)
	_beacon_light.light_color = Color(1.0, 0.36, 0.22)
	_beacon_light.light_energy = 0.78
	_beacon_light.omni_range = 2.8
	add_child(_beacon_light)

	_hiss_burst = GPUParticles3D.new()
	_hiss_burst.name = "ValveSteamPuff"
	_hiss_burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hiss_burst.one_shot = true
	_hiss_burst.explosiveness = 0.85
	_hiss_burst.amount = 14
	_hiss_burst.lifetime = 0.55
	_hiss_burst.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.4, 1.0)
	pm.spread = 55.0
	pm.initial_velocity_min = 0.8
	pm.initial_velocity_max = 2.2
	pm.gravity = Vector3(0.0, 0.4, 0.0)
	pm.scale_min = 0.16
	pm.scale_max = 0.42
	pm.color = Color(0.92, 0.96, 1.0, 0.55)
	_hiss_burst.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.35, 0.35)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		qm.material = sh
	_hiss_burst.draw_pass_1 = qm
	add_child(_hiss_burst)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if _beacon_light:
		if _is_closed:
			_beacon_light.light_energy = lerpf(_beacon_light.light_energy, 0.0, clampf(delta * 6.0, 0.0, 1.0))
		else:
			_pulse_time += delta * 3.4
			_beacon_light.light_energy = 0.58 + sin(_pulse_time) * 0.25

func get_interact_label() -> String:
	if _is_closed:
		return "Closed"
	var pct := int(clampf((_progress / maxf(hold_duration, 0.01)) * 100.0, 0.0, 99.0))
	return "Hold to Turn Valve (%d%%)" % pct if pct > 0 else "Hold to Turn Valve"

func interact_hold(_player: Node, delta: float) -> void:
	if _is_closed:
		return
	if _progress == 0.0:
		GullyAudioManager.play_sfx("sfx_s2_valve_wheel_turn_oneshot", global_position, true, 12.0)
		if _hiss_burst:
			_hiss_burst.restart()
			_hiss_burst.emitting = true
	_progress += delta
	if _wheel_node:
		_wheel_node.rotate_z(delta * 4.8)
	if _progress >= hold_duration:
		_is_closed = true
		if _hiss_burst:
			_hiss_burst.restart()
			_hiss_burst.emitting = true
		var hazard := get_node_or_null(target_hazard_path)
		if hazard and hazard.has_method("shut_off"):
			hazard.shut_off()
		GullyEventBus.camera_trauma_requested.emit(0.22, global_position)
		if not closed_whisper.is_empty():
			GullyEventBus.story_whisper_requested.emit(closed_whisper, 3.6)

func reset_prop() -> void:
	_progress = 0.0
	_is_closed = false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
