class_name CarryableProp
extends RigidBody3D
## Pickable, Carryable & Throwable Old Delhi prop:
## - "kulhad": clay chai cup (shatters loudly as decoy)
## - "lota": brass vessel (bounces & clangs loudly)
## - "brick": Lakhori clay brick (heavy stone thud)
## - "diya": extinguished clay lamp
## - "heavy_block": heavy concrete/iron breaker block used to permanently smash Electric Meter Boxes!

@export var prop_label: String = "Clay Kulhad"
@export var prop_kind: String = "kulhad" # "kulhad" | "lota" | "brick" | "diya" | "heavy_block"
@export var hold_offset_local: Vector3 = Vector3(0.24, 0.34, 0.0)
@export var drop_sfx_id: String = "sfx_s2_kulhad_clink_oneshot"
@export var drop_noise_intensity: float = 0.92
@export var drop_noise_radius: float = 24.0
@export var drop_noise_tag: StringName = &"decoy_shatter"

var is_carried: bool = false
var _carrier: Node3D = null
var _initial_transform: Transform3D
var _is_thrown: bool = false
var _has_impacted: bool = false
var _shattered: bool = false
var _flight_timer: float = 0.0

var _impact_dust: GPUParticles3D
var _flight_trail: GPUParticles3D
var _accent_light: OmniLight3D
var _pickup_detector: Area3D
var _intact_visual: Node3D

func _ready() -> void:
	add_to_group("resettable_prop")
	add_to_group("carryable_prop")
	_initial_transform = global_transform
	collision_layer = 1 << 3 # Layer 4: Interactable
	collision_mask = (1 << 0) | (1 << 3)
	mass = 4.6 if is_heavy_object() else (2.4 if prop_kind == "brick" else 1.4)
	linear_damp = 0.35
	angular_damp = 1.2
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 4
	var pmat := PhysicsMaterial.new()
	pmat.friction = 0.84 if is_heavy_object() else 0.78
	pmat.bounce = 0.34 if prop_kind == "lota" else (0.12 if prop_kind == "heavy_tin" else (0.08 if prop_kind == "heavy_block" else 0.14))
	physics_material_override = pmat
	body_entered.connect(_on_rigid_body_impact)

	_intact_visual = get_node_or_null("IntactVisual") as Node3D

	_pickup_detector = Area3D.new()
	_pickup_detector.name = "PickupDetector"
	_pickup_detector.collision_layer = 1 << 4
	_pickup_detector.collision_mask = 1 << 1
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.18 if is_heavy_object() else 0.95
	col.shape = sph
	_pickup_detector.add_child(col)
	add_child(_pickup_detector)
	_pickup_detector.body_entered.connect(_on_pickup_body_entered)
	_pickup_detector.body_exited.connect(_on_pickup_body_exited)

	_setup_vfx()

func is_heavy_object() -> bool:
	return prop_kind == "heavy_block" or prop_kind == "heavy_tin"

func get_throw_speed_multiplier() -> float:
	if prop_kind == "heavy_tin":
		return 0.54
	if prop_kind == "heavy_block":
		return 0.58
	if prop_kind == "brick":
		return 0.88
	return 1.0

func _setup_vfx() -> void:
	var burst_col := Color(0.84, 0.48, 0.28, 0.85)
	if prop_kind == "lota":
		burst_col = Color(1.0, 0.84, 0.38, 0.95)
	elif prop_kind == "brick":
		burst_col = Color(0.74, 0.42, 0.30, 0.82)
	elif prop_kind == "heavy_tin":
		burst_col = Color(0.78, 0.56, 0.28, 0.90)
	elif prop_kind == "heavy_block":
		burst_col = Color(0.70, 0.74, 0.78, 0.92)
	elif prop_kind == "diya":
		burst_col = Color(0.92, 0.60, 0.32, 0.86)

	_impact_dust = GPUParticles3D.new()
	_impact_dust.name = "CarryImpactBurst"
	_impact_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_impact_dust.one_shot = true
	_impact_dust.explosiveness = 0.95
	_impact_dust.amount = 28 if is_heavy_object() else 22
	_impact_dust.lifetime = 0.56
	_impact_dust.emitting = false

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 80.0
	pm.initial_velocity_min = 1.2
	pm.initial_velocity_max = 4.2 if prop_kind == "heavy_block" else 3.5
	pm.gravity = Vector3(0.0, -9.8, 0.0)
	pm.scale_min = 0.65
	pm.scale_max = 1.45 if prop_kind == "heavy_block" else 1.25
	pm.color = burst_col
	_impact_dust.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.055, 0.055)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(burst_col.r, burst_col.g, burst_col.b))
		sh.set_shader_parameter("opacity", 0.86)
		sh.set_shader_parameter("softness", 2.0)
		sh.set_shader_parameter("hot_core", 0.60 if prop_kind == "lota" else 0.25)
		qm.material = sh
	_impact_dust.draw_pass_1 = qm
	add_child(_impact_dust)

	_flight_trail = GPUParticles3D.new()
	_flight_trail.name = "ThrowFlightTrail"
	_flight_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flight_trail.amount = 14
	_flight_trail.lifetime = 0.28
	_flight_trail.emitting = false
	var tpm := ParticleProcessMaterial.new()
	tpm.direction = Vector3(0.0, 0.2, 0.0)
	tpm.spread = 22.0
	tpm.initial_velocity_min = 0.1
	tpm.initial_velocity_max = 0.35
	tpm.gravity = Vector3(0.0, -1.8, 0.0)
	tpm.scale_min = 0.55
	tpm.scale_max = 1.0
	tpm.color = Color(0.86, 0.88, 0.94, 0.42)
	_flight_trail.process_material = tpm
	var tqm := QuadMesh.new()
	tqm.size = Vector2(0.042, 0.042)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var tsh := ShaderMaterial.new()
		tsh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		tsh.set_shader_parameter("tint_color", Vector3(0.84, 0.88, 0.94))
		tsh.set_shader_parameter("opacity", 0.45)
		tsh.set_shader_parameter("softness", 2.6)
		tsh.set_shader_parameter("hot_core", 0.15)
		tqm.material = tsh
	_flight_trail.draw_pass_1 = tqm
	add_child(_flight_trail)

	# Very subtle diegetic shimmer only on heavy puzzle blocks/diyas so world stays dark & haunted
	_accent_light = OmniLight3D.new()
	_accent_light.name = "PickupHintGlow"
	_accent_light.position = Vector3(0.0, 0.24, 0.14)
	_accent_light.light_color = Color(0.95, 0.68, 0.32) if prop_kind != "heavy_block" else Color(0.86, 0.58, 0.28)
	_accent_light.light_energy = 0.24 if prop_kind == "heavy_block" else 0.16
	_accent_light.omni_range = 1.35
	add_child(_accent_light)

func _physics_process(delta: float) -> void:
	if _is_thrown and not _has_impacted:
		_flight_timer += delta
		# Check proximity smash against any BreakableMeterBox mid-flight!
		if _check_meter_box_hit(global_position):
			_trigger_impact(global_position)
			return
		if _flight_timer >= 0.22 and linear_velocity.length() < 0.75:
			_trigger_impact(global_position)
		elif _flight_timer >= 3.2:
			_trigger_impact(global_position)

func _check_meter_box_hit(pos: Vector3) -> bool:
	if not is_heavy_object() and prop_kind != "brick":
		return false
	var meters := get_tree().get_nodes_in_group("breakable_meter_box")
	for m in meters:
		if m is Node3D and is_instance_valid(m) and m.has_method("try_smash_with_prop"):
			if pos.distance_to((m as Node3D).global_position) <= 1.25:
				if bool(m.try_smash_with_prop(self)):
					return true
	return false

func get_interact_label() -> String:
	if is_carried:
		return "Place"
	return "Pick Up " + prop_label

func can_be_picked_up() -> bool:
	return not is_carried and not _shattered

func begin_carry(carrier: Node3D) -> void:
	is_carried = true
	_is_thrown = false
	_has_impacted = false
	_carrier = carrier
	freeze = true
	collision_layer = 0
	collision_mask = 0
	if _flight_trail:
		_flight_trail.emitting = false
	if _accent_light:
		_accent_light.light_energy = 0.08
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
	sleeping = false
	linear_velocity = throw_impulse

	if throw_impulse.length() > 1.2:
		_is_thrown = true
		_has_impacted = false
		_flight_timer = 0.0
		var spin_dir := -1.0 if throw_impulse.x >= 0.0 else 1.0
		var spin_rate := 5.5 if prop_kind == "heavy_block" else 10.5
		angular_velocity = Vector3(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0), spin_dir * spin_rate)
		if _flight_trail:
			_flight_trail.emitting = true
		if _accent_light:
			_accent_light.light_energy = 0.35
		GullyAudioManager.play_sfx("sfx_chotu_throw_release_whoosh", global_position, true, 10.0)
	else:
		_is_thrown = false
		_has_impacted = true
		angular_velocity = Vector3.ZERO
		if _accent_light:
			_accent_light.light_energy = 0.24 if prop_kind == "heavy_block" else 0.16
		_trigger_dust()
		GullyEventBus.noise_emitted.emit(global_position, 0.22, 6.5, &"prop_put_down")

func _on_rigid_body_impact(body: Node) -> void:
	if not _is_thrown or _has_impacted:
		return
	if body != null and body.is_in_group("player"):
		return
	_check_meter_box_hit(global_position)
	_trigger_impact(global_position)

func _trigger_impact(impact_pos: Vector3) -> void:
	_has_impacted = true
	_is_thrown = false
	if _flight_trail:
		_flight_trail.emitting = false
	_trigger_dust()
	_check_meter_box_hit(impact_pos)

	var tag := drop_noise_tag
	var trauma := 0.12
	var ring_col := Color(0.95, 0.72, 0.38, 0.72)
	if prop_kind == "kulhad":
		tag = &"decoy_shatter"
		trauma = 0.13
		ring_col = Color(0.92, 0.54, 0.32, 0.78)
		_shatter_kulhad(impact_pos)
	elif prop_kind == "lota":
		tag = &"decoy_clang"
		trauma = 0.15
		ring_col = Color(1.0, 0.84, 0.36, 0.84)
		linear_velocity = Vector3(linear_velocity.x * 0.45, 2.2, linear_velocity.z * 0.45)
		angular_velocity = Vector3(7.0, 9.0, -8.0)
	elif prop_kind == "heavy_tin":
		tag = &"decoy_heavy_tin"
		trauma = 0.24
		ring_col = Color(0.94, 0.74, 0.42, 0.86)
		linear_velocity = Vector3(linear_velocity.x * 0.28, 0.95, linear_velocity.z * 0.28)
		angular_velocity = Vector3(2.8, 3.2, -3.5)
	elif prop_kind == "heavy_block":
		tag = &"decoy_heavy_block"
		trauma = 0.26
		ring_col = Color(0.86, 0.72, 0.48, 0.82)
	else:
		tag = &"decoy_brick"
		trauma = 0.16
		ring_col = Color(0.82, 0.50, 0.36, 0.74)

	_spawn_impact_shock_ring(impact_pos, ring_col)
	if not drop_sfx_id.is_empty():
		GullyAudioManager.play_sfx(drop_sfx_id, impact_pos, true, 24.0)
	GullyEventBus.noise_emitted.emit(impact_pos, drop_noise_intensity, drop_noise_radius, tag)
	GullyEventBus.foot_ripple_requested.emit(impact_pos, 1.0)
	GullyEventBus.camera_trauma_requested.emit(trauma, impact_pos)

func _shatter_kulhad(impact_pos: Vector3) -> void:
	## Authentic delicate terracotta clay pottery shatter: thin wafer-like triangular/curved shards
	## (NEVER chunky bricks!) plus a soft terracotta clay-powder puff scattering across wet cobblestones.
	_shattered = true
	freeze = true
	collision_layer = 0
	collision_mask = 0
	if _intact_visual:
		_intact_visual.visible = false
	if _accent_light:
		_accent_light.visible = false
	if _pickup_detector:
		_pickup_detector.monitoring = false

	var host := get_parent()
	if host == null:
		return

	# Fine warm terracotta clay dust puff right at shatter point
	var dust := GPUParticles3D.new()
	dust.name = "KulhadClayDust"
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust.one_shot = true
	dust.explosiveness = 0.94
	dust.amount = 26
	dust.lifetime = 0.62
	var dpm := ParticleProcessMaterial.new()
	dpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	dpm.emission_sphere_radius = 0.10
	dpm.direction = Vector3(0.0, 0.75, 0.0)
	dpm.spread = 85.0
	dpm.initial_velocity_min = 0.45
	dpm.initial_velocity_max = 1.65
	dpm.gravity = Vector3(0.0, -2.6, 0.0)
	dpm.scale_min = 0.45
	dpm.scale_max = 1.15
	dpm.color = Color(0.76, 0.43, 0.25, 0.65)
	dust.process_material = dpm
	var dqm := QuadMesh.new()
	dqm.size = Vector2(0.06, 0.06)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var dsh := ShaderMaterial.new()
		dsh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		dsh.set_shader_parameter("tint_color", Vector3(0.76, 0.43, 0.25))
		dsh.set_shader_parameter("opacity", 0.58)
		dsh.set_shader_parameter("softness", 2.6)
		dsh.set_shader_parameter("hot_core", 0.08)
		dqm.material = dsh
	dust.draw_pass_1 = dqm
	host.add_child(dust)
	dust.global_position = impact_pos + Vector3(0.0, 0.05, 0.0)
	dust.emitting = true
	get_tree().create_timer(0.85).timeout.connect(func() -> void:
		if is_instance_valid(dust):
			dust.queue_free()
	)

	# 11 thin triangular terracotta pottery shards (wafer-thin wall thickness 0.009..0.014m!)
	var shard_count := 11
	for i in range(shard_count):
		var shard := MeshInstance3D.new()
		shard.name = "KulhadPotteryShard_%d" % i
		var pm := PrismMesh.new()
		pm.left_to_right = randf_range(0.18, 0.82)
		var shard_w := randf_range(0.036, 0.082)
		var shard_h := randf_range(0.030, 0.068)
		var wall_thick := randf_range(0.008, 0.013)
		pm.size = Vector3(shard_w, shard_h, wall_thick)
		shard.mesh = pm

		var mat := StandardMaterial3D.new()
		var tone := randf_range(-0.06, 0.06)
		mat.albedo_color = Color(clampf(0.74 + tone, 0.55, 0.88), clampf(0.38 + tone * 0.6, 0.26, 0.52), clampf(0.22 + tone * 0.4, 0.14, 0.34))
		mat.roughness = 0.86
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shard.material_override = mat
		shard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.add_child(shard)
		shard.global_position = impact_pos + Vector3(randf_range(-0.04, 0.04), 0.06, randf_range(-0.04, 0.04))
		shard.rotation_degrees = Vector3(randf_range(0, 360), randf_range(0, 360), randf_range(0, 360))

		var ang := (TAU / float(shard_count)) * float(i) + randf_range(-0.28, 0.28)
		var dist := randf_range(0.32, 1.12)
		var hop_y := randf_range(0.18, 0.46)
		var mid_pos := impact_pos + Vector3(cos(ang) * dist * 0.48, hop_y, sin(ang) * dist * 0.48)
		var skitter_pos := impact_pos + Vector3(cos(ang) * dist * 0.84, 0.018, sin(ang) * dist * 0.84)
		var end_pos := impact_pos + Vector3(cos(ang) * dist, 0.009, sin(ang) * dist)
		var final_rot := Vector3(90.0 + randf_range(-10.0, 10.0), randf_range(0.0, 360.0), randf_range(-12.0, 12.0))

		var tw := shard.create_tween()
		tw.tween_property(shard, "global_position", mid_pos, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(shard, "rotation_degrees", Vector3(randf_range(140, 340), randf_range(90, 310), randf_range(80, 290)), 0.34)
		tw.tween_property(shard, "global_position", skitter_pos, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(shard, "global_position", end_pos, 0.11).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(shard, "rotation_degrees", final_rot, 0.11)
		tw.tween_interval(1.6)
		tw.tween_property(mat, "albedo_color:a", 0.0, 0.65)
		tw.tween_callback(shard.queue_free)

func _spawn_impact_shock_ring(impact_pos: Vector3, ring_color: Color) -> void:
	var host := get_parent()
	if host == null:
		return
	var ring := MeshInstance3D.new()
	ring.name = "ImpactAcousticRing"
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tm := TorusMesh.new()
	tm.inner_radius = 0.84
	tm.outer_radius = 0.96
	tm.rings = 18
	tm.ring_segments = 8
	ring.mesh = tm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = ring_color
	mat.emission_enabled = true
	mat.emission = Color(ring_color.r, ring_color.g, ring_color.b)
	mat.emission_energy_multiplier = 1.6
	ring.material_override = mat
	host.add_child(ring)
	ring.global_position = Vector3(impact_pos.x, maxf(impact_pos.y, 0.04), impact_pos.z)
	ring.scale = Vector3(0.18, 0.08, 0.18)

	var tw := ring.create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(2.8, 0.06, 2.8), 0.46).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.46).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(ring.queue_free)

func _trigger_dust() -> void:
	if _impact_dust:
		_impact_dust.restart()
		_impact_dust.emitting = true

func reset_prop() -> void:
	is_carried = false
	_is_thrown = false
	_has_impacted = false
	_shattered = false
	_flight_timer = 0.0
	_carrier = null
	freeze = false
	collision_layer = 1 << 3
	collision_mask = (1 << 0) | (1 << 3)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = _initial_transform
	if _intact_visual:
		_intact_visual.visible = true
	if _pickup_detector:
		_pickup_detector.monitoring = true
	if _flight_trail:
		_flight_trail.emitting = false
	if _accent_light:
		_accent_light.visible = true
		_accent_light.light_energy = 0.24 if prop_kind == "heavy_block" else 0.16

func _on_pickup_body_entered(body: Node3D) -> void:
	if can_be_picked_up() and body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_pickup_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
