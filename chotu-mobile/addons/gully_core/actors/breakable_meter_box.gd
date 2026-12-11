class_name BreakableMeterBox
extends Area3D
## Single-direction destructible Delhi Electric Meter Box (Stage 02).
## Cannot be toggled ON/OFF — Chotu must carry or hurl a Heavy Breaker Block to permanently smash it,
## plunging the auto-rickshaw yard into dark monsoon shadow with an electric spark explosion!

@export var glb_model_path: String = "res://assets/stage02/s02_delhi_electric_meter_box_34.glb"
@export var target_height: float = 2.05
@export var target_light_paths: Array[NodePath] = []
@export var spark_vfx_path: NodePath = NodePath("")

var is_smashed: bool = false
var _player_inside: Node3D = null
var _model_root: Node3D
var _arc_light: OmniLight3D
var _explosion_vfx: GPUParticles3D
var _status_led: MeshInstance3D
var _led_mat: StandardMaterial3D

func _ready() -> void:
	add_to_group("breakable_meter_box")
	add_to_group("resettable_prop")
	collision_layer = 1 << 3
	collision_mask = 1 << 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_visuals()

func _build_visuals() -> void:
	if get_node_or_null("CollisionShape3D") == null:
		var col := CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var box := BoxShape3D.new()
		box.size = Vector3(2.4, 2.4, 2.6)
		col.shape = box
		col.position = Vector3(0.0, 0.35, 1.15)
		add_child(col)

	_model_root = Node3D.new()
	_model_root.name = "MeterVisual"
	add_child(_model_root)

	var mounted: Node3D = null
	if GlbAssetLoader.exists_or_fallback(glb_model_path):
		mounted = GlbAssetLoader.mount_uniform_grounded(
			_model_root, glb_model_path, target_height, 0.0, Vector3.ZERO,
			{
				"name": "MeterBoxGlb",
				"roughness": 0.50,
				"metallic": 0.42,
				"enable_rim": true,
			}
		)
	if mounted == null:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.95, 1.45, 0.42)
		mi.mesh = bm
		mi.position = Vector3(0.0, 0.72, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.26, 0.30, 0.34)
		mat.metallic = 0.55
		mat.roughness = 0.45
		mi.material_override = mat
		_model_root.add_child(mi)

	# Live cyan-blue power indicator lamp on the meter cabinet (dies permanently when smashed)
	_status_led = MeshInstance3D.new()
	_status_led.name = "MeterLiveIndicator"
	var sph := SphereMesh.new()
	sph.radius = 0.08
	sph.height = 0.16
	_status_led.mesh = sph
	_status_led.position = Vector3(0.0, 1.18, 0.38)
	_led_mat = StandardMaterial3D.new()
	_led_mat.albedo_color = Color(0.42, 0.84, 1.0)
	_led_mat.emission_enabled = true
	_led_mat.emission = Color(0.36, 0.80, 1.0)
	_led_mat.emission_energy_multiplier = 3.8
	_status_led.material_override = _led_mat
	add_child(_status_led)

	_arc_light = OmniLight3D.new()
	_arc_light.name = "MeterArcFlash"
	_arc_light.position = Vector3(0.0, 1.10, 0.65)
	_arc_light.light_color = Color(0.56, 0.86, 1.0)
	_arc_light.light_energy = 0.0
	_arc_light.omni_range = 10.0
	add_child(_arc_light)

	_explosion_vfx = GPUParticles3D.new()
	_explosion_vfx.name = "VFX_MeterSmashExplosion"
	_explosion_vfx.position = Vector3(0.0, 1.05, 0.42)
	_explosion_vfx.amount = 46
	_explosion_vfx.lifetime = 0.75
	_explosion_vfx.one_shot = true
	_explosion_vfx.explosiveness = 0.94
	_explosion_vfx.emitting = false
	_explosion_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.45, 1.0).normalized()
	pm.spread = 78.0
	pm.initial_velocity_min = 2.6
	pm.initial_velocity_max = 6.8
	pm.gravity = Vector3(0.0, -11.5, 0.0)
	pm.scale_min = 0.60
	pm.scale_max = 1.35
	pm.color = Color(0.74, 0.92, 1.0, 1.0)
	_explosion_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.055, 0.055)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(0.70, 0.90, 1.0))
		sh.set_shader_parameter("opacity", 0.96)
		sh.set_shader_parameter("softness", 1.8)
		sh.set_shader_parameter("hot_core", 0.95)
		qm.material = sh
	_explosion_vfx.draw_pass_1 = qm
	add_child(_explosion_vfx)

func try_smash_with_prop(prop: CarryableProp = null) -> bool:
	if is_smashed:
		return false
	if prop != null and prop.prop_kind != "heavy_block" and prop.prop_kind != "brick":
		GullyEventBus.story_whisper_requested.emit("Too light! Pick up a Heavy Breaker Block to smash the electric meter.", 3.6)
		return false

	is_smashed = true
	if _model_root:
		# Physically dent & skew the charred cabinet so destruction reads unmistakably
		_model_root.rotation_degrees = Vector3(11.0, -7.0, -13.0)
		_model_root.scale = Vector3(1.0, 0.90, 0.92)
		GlbAssetLoader.fix_pbr_materials(_model_root, 0.92, 0.15, false, 0.0, false, Color(0.24, 0.24, 0.26))
	if _status_led:
		_status_led.visible = false

	# Permanently shut down the harsh yard floodlight & continuous spark lights (single-direction!)
	for p in target_light_paths:
		var node := get_node_or_null(p)
		if node is Light3D:
			(node as Light3D).visible = false
		elif node is Node3D:
			(node as Node3D).visible = false
	if spark_vfx_path != NodePath(""):
		var sp := get_node_or_null(spark_vfx_path)
		if sp is GPUParticles3D:
			(sp as GPUParticles3D).emitting = false

	# Blinding electric arc flash + spark explosion
	if _explosion_vfx:
		_explosion_vfx.restart()
		_explosion_vfx.emitting = true
	if _arc_light:
		_arc_light.light_energy = 11.5
		var tw := create_tween()
		tw.tween_property(_arc_light, "light_energy", 2.0, 0.08)
		tw.tween_property(_arc_light, "light_energy", 8.5, 0.07)
		tw.tween_property(_arc_light, "light_energy", 0.0, 0.32)

	GullyAudioManager.play_sfx("sfx_s2_meter_box_smash_explosion", global_position, true, 28.0)
	GullyEventBus.camera_trauma_requested.emit(0.58, global_position)
	GullyEventBus.noise_emitted.emit(global_position, 0.72, 16.0, &"meter_smash")
	GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
	GullyEventBus.story_whisper_requested.emit("The electric meter shattered in sparks! Darkness covers the rickshaw yard — slip past the hound.", 5.2)

	var settings_mgr := get_node_or_null("/root/GameSettingsManager")
	if settings_mgr and settings_mgr.has_method("rumble"):
		settings_mgr.rumble(0.65, 0.85, 0.35)
	return true

func is_broken() -> bool:
	return is_smashed

func get_interact_label() -> String:
	return "" if is_smashed else "Need Heavy Block to Smash"

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_inside = body
		if body.has_method("register_interactable"):
			body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body == _player_inside:
		_player_inside = null
		if body.has_method("unregister_interactable"):
			body.unregister_interactable(self)

func reset_prop() -> void:
	is_smashed = false
	_player_inside = null
	if _model_root:
		_model_root.rotation_degrees = Vector3.ZERO
		_model_root.scale = Vector3.ONE
		GlbAssetLoader.fix_pbr_materials(_model_root, 0.50, 0.42, false, 0.0, true, Color.WHITE)
	if _status_led:
		_status_led.visible = true
	if _arc_light:
		_arc_light.light_energy = 0.0
	for p in target_light_paths:
		var node := get_node_or_null(p)
		if node is Node3D:
			(node as Node3D).visible = true
	if spark_vfx_path != NodePath(""):
		var sp := get_node_or_null(spark_vfx_path)
		if sp is GPUParticles3D:
			(sp as GPUParticles3D).emitting = true
