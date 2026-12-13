class_name DrainFlushController
extends Node3D
## Stage 01 7.0-second storm-water flush cycle (Beat 1.3 RatDrainArchway X=68.0).
## Phase 0 (0-4s): Swarm blocks track. Phase 1 (4-5s): Trickle & rumble telegraph. Phase 2 (5-7s): Torrent washes rats up.

@export var rat_swarm_path: NodePath
@export var cycle_block_sec: float = 4.0
@export var cycle_telegraph_sec: float = 1.0
@export var cycle_flush_sec: float = 2.0

var _elapsed: float = 0.0
var _last_phase: int = -1
var _flush_sheet: MeshInstance3D
var _spray_particles: GPUParticles3D
var _flush_light: OmniLight3D
var _sheet_target_y: float = -0.35

func _ready() -> void:
	_flush_sheet = get_node_or_null("FlushWaterSheet")
	if _flush_sheet == null:
		_flush_sheet = MeshInstance3D.new()
		_flush_sheet.name = "FlushWaterSheet"
		var bm := BoxMesh.new()
		bm.size = Vector3(4.6, 0.36, 2.2)
		_flush_sheet.mesh = bm
		if ResourceLoader.exists("res://game/assets/vfx/gutter_torrent_water.gdshader"):
			var smat := ShaderMaterial.new()
			smat.shader = load("res://game/assets/vfx/gutter_torrent_water.gdshader")
			_flush_sheet.material_override = smat
		else:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.18, 0.34, 0.48, 0.78)
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.roughness = 0.08
			_flush_sheet.material_override = mat
		_flush_sheet.position = Vector3(0.0, -0.35, 0.0)
		_flush_sheet.visible = false
		add_child(_flush_sheet)

	_setup_spray_vfx()

func _setup_spray_vfx() -> void:
	_spray_particles = GPUParticles3D.new()
	_spray_particles.name = "FlushSprayParticles"
	_spray_particles.position = Vector3(0.0, 0.25, -0.95)
	_spray_particles.amount = 36
	_spray_particles.lifetime = 0.65
	_spray_particles.emitting = false
	_spray_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(1.8, 0.2, 0.3)
	pm.direction = Vector3(0.0, 0.65, 1.0)
	pm.spread = 32.0
	pm.initial_velocity_min = 2.4
	pm.initial_velocity_max = 5.2
	pm.gravity = Vector3(0.0, -11.0, 0.0)
	pm.scale_min = 0.65
	pm.scale_max = 1.25
	pm.color = Color(0.72, 0.84, 0.94, 0.64)
	_spray_particles.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.075, 0.075)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(0.74, 0.85, 0.95))
		sh.set_shader_parameter("opacity", 0.62)
		sh.set_shader_parameter("softness", 2.8)
		sh.set_shader_parameter("hot_core", 0.18)
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.78, 0.89, 0.98, 0.68)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_spray_particles.draw_pass_1 = qm
	add_child(_spray_particles)

	_flush_light = OmniLight3D.new()
	_flush_light.name = "FlushCausticLight"
	_flush_light.position = Vector3(0.0, 0.8, 0.2)
	_flush_light.light_color = Color(0.45, 0.75, 0.95)
	_flush_light.light_energy = 0.0
	_flush_light.omni_range = 5.0
	add_child(_flush_light)

func _physics_process(delta: float) -> void:
	var total := cycle_block_sec + cycle_telegraph_sec + cycle_flush_sec
	_elapsed = fmod(_elapsed + delta, total)
	var phase := 0
	if _elapsed >= cycle_block_sec + cycle_telegraph_sec:
		phase = 2 # Flush active
	elif _elapsed >= cycle_block_sec:
		phase = 1 # Telegraph trickle

	if phase != _last_phase:
		_last_phase = phase
		var swarm := get_node_or_null(rat_swarm_path)
		if phase == 2:
			_sheet_target_y = 0.12
			if _flush_sheet:
				_flush_sheet.visible = true
			if _spray_particles:
				_spray_particles.emitting = true
				_spray_particles.amount_ratio = 1.0
			if swarm and swarm.has_method("set_flushed"):
				swarm.set_flushed(true)
			GullyAudioManager.play_sfx("sfx_rat_swarm_scatter_oneshot", global_position, true, 16.0)
			if _is_player_near(14.0):
				GullyEventBus.camera_trauma_requested.emit(0.22, global_position)
		elif phase == 1:
			_sheet_target_y = -0.08
			if _flush_sheet:
				_flush_sheet.visible = true
			if _spray_particles:
				_spray_particles.emitting = true
				_spray_particles.amount_ratio = 0.35
			if _is_player_near(12.0):
				GullyEventBus.camera_trauma_requested.emit(0.07, global_position)
		else:
			_sheet_target_y = -0.35
			if _spray_particles:
				_spray_particles.emitting = false
			if swarm and swarm.has_method("set_flushed"):
				swarm.set_flushed(false)

	if _flush_sheet:
		_flush_sheet.position.y = lerpf(_flush_sheet.position.y, _sheet_target_y, clampf(delta * 9.0, 0.0, 1.0))
		if _last_phase == 0 and _flush_sheet.position.y < -0.28:
			_flush_sheet.visible = false

	if _flush_light:
		var target_e := 0.0
		if _last_phase == 2:
			target_e = 1.35 + sin(_elapsed * 22.0) * 0.25
		elif _last_phase == 1:
			target_e = 0.45 + sin(_elapsed * 14.0) * 0.15
		_flush_light.light_energy = lerpf(_flush_light.light_energy, target_e, clampf(delta * 10.0, 0.0, 1.0))

func _is_player_near(radius: float) -> bool:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return false
	return global_position.distance_to((players[0] as Node3D).global_position) <= radius
