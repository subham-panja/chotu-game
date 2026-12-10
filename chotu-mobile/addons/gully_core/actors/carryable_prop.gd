class_name CarryableProp
extends RigidBody3D
## Pickable & Carryable Old Delhi prop (clay kulhad, lakhori brick, brass lota, wooden box).
## Chotu bends down to pick it up, lifts it, holds it in both hands while walking, and sets it
## back down (or drops it with a clatter to distract nearby animals/giants).

@export var prop_label: String = "Pick Up Clay Kulhad"
@export var hold_offset_local: Vector3 = Vector3(0.32, 0.56, 0.0)
@export var drop_sfx_id: String = "sfx_s2_kulhad_clink_oneshot"
@export var drop_noise_intensity: float = 0.78
@export var drop_noise_radius: float = 18.0
@export var drop_noise_tag: StringName = &"decoy_clang"

var is_carried: bool = false
var _carrier: Node3D = null
var _initial_transform: Transform3D
var _impact_dust: GPUParticles3D
var _accent_light: OmniLight3D

func _ready() -> void:
	add_to_group("resettable_prop")
	_initial_transform = global_transform
	collision_layer = 1 << 3 # Layer 4: Interactable
	collision_mask = (1 << 0) | (1 << 3)
	mass = 2.2
	linear_damp = 4.5
	angular_damp = 6.0

	var detector := Area3D.new()
	detector.name = "PickupDetector"
	detector.collision_layer = 1 << 4
	detector.collision_mask = 1 << 1
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.15
	col.shape = sph
	detector.add_child(col)
	add_child(detector)
	detector.body_entered.connect(_on_body_entered)
	detector.body_exited.connect(_on_body_exited)

	_setup_vfx()

func _setup_vfx() -> void:
	_impact_dust = GPUParticles3D.new()
	_impact_dust.name = "CarryDustBurst"
	_impact_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_impact_dust.one_shot = true
	_impact_dust.explosiveness = 0.92
	_impact_dust.amount = 12
	_impact_dust.lifetime = 0.36
	_impact_dust.emitting = false

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 65.0
	pm.initial_velocity_min = 0.6
	pm.initial_velocity_max = 1.6
	pm.gravity = Vector3(0.0, -7.5, 0.0)
	pm.scale_min = 0.03
	pm.scale_max = 0.07
	pm.color = Color(0.84, 0.72, 0.56, 0.68)
	_impact_dust.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.09, 0.09)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = Color(0.86, 0.76, 0.62, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = mat
	_impact_dust.draw_pass_1 = qm
	add_child(_impact_dust)

	_accent_light = OmniLight3D.new()
	_accent_light.name = "PickupHintGlow"
	_accent_light.position = Vector3(0.0, 0.28, 0.15)
	_accent_light.light_color = Color(1.0, 0.72, 0.34)
	_accent_light.light_energy = 0.48
	_accent_light.omni_range = 2.0
	add_child(_accent_light)

func get_interact_label() -> String:
	return "Put Down" if is_carried else prop_label

func begin_carry(carrier: Node3D) -> void:
	is_carried = true
	_carrier = carrier
	freeze = true
	collision_layer = 0
	collision_mask = 0
	if _accent_light:
		_accent_light.light_energy = 0.18
	_trigger_dust()

func update_carry_pose(anchor_pos: Vector3, yaw_rad: float) -> void:
	if not is_carried:
		return
	var forward := Vector3(cos(yaw_rad), 0.0, -sin(yaw_rad))
	global_position = anchor_pos + forward * hold_offset_local.x + Vector3(0.0, hold_offset_local.y, 0.0)
	rotation = Vector3(0.0, yaw_rad, 0.0)

func release_carry(drop_pos: Vector3, throw_impulse: Vector3 = Vector3.ZERO) -> void:
	is_carried = false
	_carrier = null
	global_position = drop_pos
	collision_layer = 1 << 3
	collision_mask = (1 << 0) | (1 << 3)
	freeze = false
	linear_velocity = throw_impulse
	angular_velocity = Vector3.ZERO
	if _accent_light:
		_accent_light.light_energy = 0.48
	_trigger_dust()
	if not drop_sfx_id.is_empty():
		GullyAudioManager.play_sfx(drop_sfx_id, global_position, true, 16.0)
	if throw_impulse.length() > 1.2:
		GullyEventBus.noise_emitted.emit(global_position, drop_noise_intensity, drop_noise_radius, drop_noise_tag)
		GullyEventBus.camera_trauma_requested.emit(0.08, global_position)
	else:
		GullyEventBus.noise_emitted.emit(global_position, 0.24, 7.0, &"prop_put_down")

func _trigger_dust() -> void:
	if _impact_dust:
		_impact_dust.restart()
		_impact_dust.emitting = true

func reset_prop() -> void:
	is_carried = false
	_carrier = null
	freeze = false
	collision_layer = 1 << 3
	collision_mask = (1 << 0) | (1 << 3)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = _initial_transform
	if _accent_light:
		_accent_light.light_energy = 0.48

func _on_body_entered(body: Node3D) -> void:
	if not is_carried and body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
