class_name InteractableProp
extends RigidBody3D
## Pushable/Pullable 2.5D puzzle prop (RaddiCrate, BrassThaliStack, AluminumKettle) locked to Z=0.0.

@export var interact_label: String = "Hold to Push / Pull Crate"
@export var min_x_limit: float = -999.0
@export var max_x_limit: float = 999.0

var _initial_transform: Transform3D
var _is_grabbed: bool = false
var _scrape_particles: GPUParticles3D
var _scrape_timer: float = 0.0

func _ready() -> void:
	add_to_group("resettable_prop")
	_initial_transform = global_transform
	collision_layer = 1 << 3 # Layer 4: Interactable
	collision_mask = (1 << 0) | (1 << 1) | (1 << 3)
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true

	var detector := Area3D.new()
	detector.name = "GrabDetector"
	detector.collision_layer = 1 << 4
	detector.collision_mask = 1 << 1
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.05, 1.45, 1.7)
	col.shape = box
	detector.add_child(col)
	add_child(detector)
	detector.body_entered.connect(_on_body_entered)
	detector.body_exited.connect(_on_body_exited)

	_setup_scrape_vfx()

func _setup_scrape_vfx() -> void:
	_scrape_particles = GPUParticles3D.new()
	_scrape_particles.name = "ScrapeDustVfx"
	_scrape_particles.position = Vector3(0.0, -0.48, 0.0)
	_scrape_particles.amount = 14
	_scrape_particles.lifetime = 0.4
	_scrape_particles.emitting = false

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.45, 0.05, 0.35)
	pm.direction = Vector3(0.0, 0.7, 0.0)
	pm.spread = 50.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 1.4
	pm.gravity = Vector3(0.0, -5.5, 0.0)
	pm.scale_min = 0.04
	pm.scale_max = 0.09
	pm.color = Color(0.68, 0.64, 0.58, 0.55)
	_scrape_particles.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.12, 0.12)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = Color(0.75, 0.70, 0.62, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = mat
	_scrape_particles.draw_pass_1 = qm
	add_child(_scrape_particles)

func get_interact_label() -> String:
	return interact_label

func begin_grab(_player: Node) -> void:
	_is_grabbed = true

func end_grab() -> void:
	_is_grabbed = false
	linear_velocity.x = 0.0
	if _scrape_particles:
		_scrape_particles.emitting = false

func apply_push_pull(speed_x: float, delta: float) -> void:
	if not _is_grabbed:
		return
	var prev_x := global_position.x
	var next_x := clampf(prev_x + speed_x * delta, min_x_limit, max_x_limit)
	global_position.x = next_x
	linear_velocity.x = speed_x * 0.5
	var moved := absf(next_x - prev_x) > 0.002
	if _scrape_particles:
		_scrape_particles.emitting = moved
	if moved:
		_scrape_timer += delta
		if _scrape_timer >= 0.42:
			_scrape_timer = 0.0
			GullyEventBus.camera_trauma_requested.emit(0.035, global_position)

func reset_prop() -> void:
	_is_grabbed = false
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = _initial_transform
	if _scrape_particles:
		_scrape_particles.emitting = false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
