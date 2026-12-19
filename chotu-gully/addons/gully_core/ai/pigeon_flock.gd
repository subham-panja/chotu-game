class_name PigeonFlock
extends Area3D
## Acoustic Alarm Roost Flock (Stage 05 Tailor's Cloth Gully + ambient roosts across Old Delhi).
## Instances multiple rigged pigeon_flock_front.glb birds pecking/walking on perch, bursting into takeoff/fly + feather burst when startled!

@export var pigeon_count: int = 5
@export var roost_y: float = 1.48
@export var roost_span_x: float = 3.2
@export var ambient_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/pigeon_flock_front.glb"

var _flushed: bool = false
var _time: float = 0.0
var _birds: Array[Dictionary] = []
var _feather_vfx: GPUParticles3D

func _ready() -> void:
	add_to_group("resettable_prop")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)
	_spawn_pigeons()
	_setup_feather_vfx()

func _spawn_pigeons() -> void:
	if not ResourceLoader.exists(glb_model_path):
		return
	for i in range(pigeon_count):
		var bird := Node3D.new()
		bird.name = "PigeonUnit_%02d" % i
		var lx := lerpf(-roost_span_x * 0.5, roost_span_x * 0.5, float(i) / maxf(float(pigeon_count - 1), 1.0))
		var lz := -0.18 + fmod(float(i) * 0.13, 0.32)
		var base_pos := Vector3(lx, roost_y, lz)
		bird.position = base_pos
		var yaw := -35.0 + fmod(float(i) * 37.0, 70.0)
		var model := GlbAssetLoader.mount_uniform_grounded(
			bird, glb_model_path, 0.26, yaw, Vector3.ZERO,
			{"name": "PigeonGlb", "roughness": 0.58, "enable_rim": true}
		)
		var ap: AnimationPlayer = null
		var anims: Dictionary = {}
		if model:
			ap = _find_anim(model)
			if ap:
				for raw_name in ap.get_animation_list():
					var lower := String(raw_name).to_lower()
					var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
					anims[short_name] = String(raw_name)
					var a_res := ap.get_animation(raw_name)
					if a_res:
						a_res.loop_mode = Animation.LOOP_LINEAR
				if anims.has("idle"):
					ap.play(String(anims["idle"]))
					ap.seek(fmod(float(i) * 0.41, 1.2), true)
		add_child(bird)
		_birds.append({
			"node": bird,
			"base_pos": base_pos,
			"base_yaw": deg_to_rad(yaw),
			"phase": float(i) * 1.37,
			"ap": ap,
			"anims": anims,
			"cur_clip": "idle",
		})

func _setup_feather_vfx() -> void:
	_feather_vfx = GPUParticles3D.new()
	_feather_vfx.name = "VFX_PigeonFeathers"
	_feather_vfx.position = Vector3(0.0, roost_y + 0.25, 0.0)
	_feather_vfx.amount = 18
	_feather_vfx.lifetime = 1.65
	_feather_vfx.one_shot = true
	_feather_vfx.explosiveness = 0.78
	_feather_vfx.emitting = false
	_feather_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(roost_span_x * 0.40, 0.20, 0.20)
	pm.direction = Vector3(-0.18, 0.85, 0.0)
	pm.spread = 58.0
	pm.initial_velocity_min = 0.65
	pm.initial_velocity_max = 1.85
	pm.gravity = Vector3(-0.22, -0.78, 0.0)
	pm.damping_min = 0.9
	pm.damping_max = 1.8
	pm.angular_velocity_min = -110.0
	pm.angular_velocity_max = 110.0
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.scale_min = 0.55
	pm.scale_max = 1.10
	pm.color = Color(0.84, 0.87, 0.92, 0.92)
	_feather_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.075, 0.036)
	if ResourceLoader.exists("res://game/assets/vfx/pigeon_feather_particle.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/pigeon_feather_particle.gdshader")
		sm.set_shader_parameter("opacity", 0.88)
		qm.material = sm
	elif ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sm_fb := ShaderMaterial.new()
		sm_fb.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sm_fb.set_shader_parameter("opacity", 0.65)
		qm.material = sm_fb
	_feather_vfx.draw_pass_1 = qm
	add_child(_feather_vfx)

func _physics_process(delta: float) -> void:
	if _flushed:
		return
	_time += delta
	# Natural perched roosting: stay strictly on clean "idle" with gentle organic head-turns & peck dips
	# (avoids the leg-crossing artifact caused by sliding laterally during the GLB walk cycle!)
	for b in _birds:
		var bird := b["node"] as Node3D
		if bird == null:
			continue
		var ph := float(b["phase"])
		var cycle := fmod(_time + ph, 5.2)
		var base_p := b["base_pos"] as Vector3
		var ap := b["ap"] as AnimationPlayer
		var anims: Dictionary = b["anims"]
		bird.position.x = base_p.x
		bird.position.y = base_p.y
		if ap and anims.has("idle") and String(b["cur_clip"]) != "idle":
			ap.play(String(anims["idle"]), 0.18)
			ap.speed_scale = 0.85
			b["cur_clip"] = "idle"
		if cycle > 3.85:
			# Subtle peck-down & look-around on roost
			var peck_u := sin(((cycle - 3.85) / 1.35) * PI)
			bird.rotation.x = peck_u * 0.24
			bird.rotation.y = float(b["base_yaw"]) + sin((cycle - 3.85) * 2.2) * 0.28
		else:
			bird.rotation.x = lerpf(bird.rotation.x, 0.0, clampf(delta * 5.0, 0.0, 1.0))
			bird.rotation.y = lerp_angle(bird.rotation.y, float(b["base_yaw"]) + sin(_time * 0.7 + ph) * 0.14, clampf(delta * 3.0, 0.0, 1.0))

	# Also startle if Chotu sprints closely past the roost
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty() and players[0] is ChotuController25D:
		var chotu := players[0] as ChotuController25D
		if chotu.is_sprinting and global_position.distance_to(chotu.global_position) < 3.6:
			_trigger_flush()

func _on_body_entered(body: Node3D) -> void:
	if _flushed or not body.is_in_group("player"):
		return
	if body is ChotuController25D and (body as ChotuController25D).is_crouching:
		return
	_trigger_flush()

func _on_noise_emitted(world_pos: Vector3, _intensity: float, _radius: float, tag: StringName) -> void:
	if _flushed:
		return
	if (tag == &"decoy_shatter" or tag == &"decoy_clang" or tag == &"decoy_brick") and global_position.distance_to(world_pos) < 7.5:
		_trigger_flush()

func _trigger_flush() -> void:
	if _flushed:
		return
	_flushed = true
	GullyAudioManager.play_sfx("sfx_pigeon_flock_wing_burst", global_position, true, 18.0)
	if _feather_vfx:
		_feather_vfx.restart()
		_feather_vfx.emitting = true
	if not ambient_only:
		GullyEventBus.noise_emitted.emit(global_position, 0.90, 20.0, &"pigeon_alarm")
		GullyChaosDirector.bump_tension(0.75)
	_animate_takeoff()

func _animate_takeoff() -> void:
	for i in range(_birds.size()):
		var b: Dictionary = _birds[i]
		var bird := b["node"] as Node3D
		var ap := b["ap"] as AnimationPlayer
		var anims: Dictionary = b["anims"]
		if ap:
			var clip := "fly" if anims.has("fly") else ("takeoff" if anims.has("takeoff") else "")
			if not clip.is_empty():
				ap.play(String(anims[clip]), 0.08)
				ap.speed_scale = 1.45
		if bird:
			var dir_x := -1.0 if (i % 2 == 0) else 1.0
			var target := (b["base_pos"] as Vector3) + Vector3(dir_x * (4.5 + float(i) * 0.9), 5.8 + float(i) * 0.4, -2.5)
			var tw := create_tween()
			tw.tween_interval(float(i) * 0.05)
			tw.tween_property(bird, "position", target, 1.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_callback(func() -> void: bird.visible = false)

func reset_prop() -> void:
	_flushed = false
	for b in _birds:
		var bird := b["node"] as Node3D
		var ap := b["ap"] as AnimationPlayer
		var anims: Dictionary = b["anims"]
		if bird:
			bird.visible = true
			bird.position = b["base_pos"] as Vector3
		if ap and anims.has("idle"):
			ap.play(String(anims["idle"]), 0.1)
			ap.speed_scale = 1.0
			b["cur_clip"] = "idle"

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_anim(c)
		if found:
			return found
	return null
