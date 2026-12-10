class_name SteamHazard
extends Area3D
## Lethal scalding steam jet (continuous or rhythmic cycle) shut off by a linked SteamValve.

@export var is_continuous: bool = true
@export var cycle_on_sec: float = 2.6
@export var cycle_off_sec: float = 2.4
@export var disabled: bool = false

var _timer: float = 0.0
var _jet_active: bool = true
var _visual_mesh: MeshInstance3D
var _particles: GPUParticles3D
var _steam_light: OmniLight3D

func _ready() -> void:
	collision_layer = 1 << 2
	collision_mask = 1 << 1
	_visual_mesh = get_node_or_null("SteamVisual")
	if _visual_mesh and _visual_mesh.material_override is StandardMaterial3D:
		var sm := (_visual_mesh.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		sm.albedo_color = Color(0.88, 0.93, 0.98, 0.22)
		sm.emission_enabled = true
		sm.emission = Color(0.75, 0.86, 0.95)
		sm.emission_energy_multiplier = 0.35
		_visual_mesh.material_override = sm
	_setup_steam_particles()
	body_entered.connect(_on_body_entered)

func _setup_steam_particles() -> void:
	_particles = GPUParticles3D.new()
	_particles.name = "SteamPlumeParticles"
	_particles.position = Vector3(0.0, -1.15, 0.0)
	_particles.amount = 34
	_particles.lifetime = 1.05
	_particles.emitting = true

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.32, 0.08, 0.22)
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 16.0
	pm.initial_velocity_min = 2.6
	pm.initial_velocity_max = 4.2
	pm.gravity = Vector3(0.0, 0.35, 0.0)
	pm.scale_min = 0.45
	pm.scale_max = 1.15
	pm.color = Color(0.90, 0.94, 0.98, 0.48)
	_particles.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.9, 0.9)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(0.88, 0.93, 0.98))
		sh.set_shader_parameter("softness", 2.0)
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.88, 0.93, 0.98, 0.42)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_particles.draw_pass_1 = qm
	add_child(_particles)

	_steam_light = OmniLight3D.new()
	_steam_light.name = "SteamHazardLight"
	_steam_light.position = Vector3(0.0, -0.3, 0.35)
	_steam_light.light_color = Color(0.95, 0.78, 0.62)
	_steam_light.light_energy = 0.75
	_steam_light.omni_range = 4.2
	add_child(_steam_light)

func _physics_process(delta: float) -> void:
	if disabled:
		_set_active(false)
		return
	if is_continuous:
		_set_active(true)
	else:
		_timer += delta
		var total := cycle_on_sec + cycle_off_sec
		var phase := fmod(_timer, total)
		_set_active(phase < cycle_on_sec)

func shut_off() -> void:
	disabled = true
	_set_active(false)

func _set_active(active: bool) -> void:
	_jet_active = active
	monitoring = active
	if _visual_mesh:
		_visual_mesh.visible = active
	if _particles:
		_particles.emitting = active
	if _steam_light:
		_steam_light.light_energy = 0.75 if active else 0.0

func _on_body_entered(body: Node3D) -> void:
	if _jet_active and body.is_in_group("player"):
		GullyEventBus.player_died.emit(&"steam_scald", global_position)
