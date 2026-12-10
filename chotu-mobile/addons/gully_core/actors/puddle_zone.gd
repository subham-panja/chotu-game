class_name PuddleZone
extends Area3D
## Shallow rainwater puddle amplifying footsteps unless Chotu crouch-creeps.

var _splash_vfx: GPUParticles3D

func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_setup_splash_vfx()

func _setup_splash_vfx() -> void:
	_splash_vfx = GPUParticles3D.new()
	_splash_vfx.name = "PuddleEntrySplash"
	_splash_vfx.amount = 14
	_splash_vfx.lifetime = 0.4
	_splash_vfx.one_shot = true
	_splash_vfx.explosiveness = 0.85
	_splash_vfx.emitting = false
	_splash_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 58.0
	pm.initial_velocity_min = 1.6
	pm.initial_velocity_max = 3.2
	pm.gravity = Vector3(0.0, -10.5, 0.0)
	pm.scale_min = 0.60
	pm.scale_max = 1.15
	pm.color = Color(0.76, 0.88, 0.98, 0.70)
	_splash_vfx.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.045, 0.045)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(0.74, 0.86, 0.96))
		sh.set_shader_parameter("opacity", 0.68)
		sh.set_shader_parameter("softness", 2.6)
		sh.set_shader_parameter("hot_core", 0.25)
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.78, 0.90, 1.0, 0.68)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_splash_vfx.draw_pass_1 = qm
	add_child(_splash_vfx)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("enter_puddle"):
		body.enter_puddle()
		GullyEventBus.foot_ripple_requested.emit(body.global_position, 1.15)
		if _splash_vfx and (not (body is ChotuController25D) or not (body as ChotuController25D).is_crouching):
			_splash_vfx.global_position = Vector3(body.global_position.x, global_position.y + 0.04, body.global_position.z)
			_splash_vfx.restart()
			_splash_vfx.emitting = true

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("exit_puddle"):
		body.exit_puddle()
