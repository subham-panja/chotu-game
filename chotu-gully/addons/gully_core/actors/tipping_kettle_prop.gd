class_name TippingKettleProp
extends Area3D
## Elevated Giant Aluminum Chai Kettle set-piece (Stage 03 — demo_4 00:06-00:09).
## Perched on a high wooden crate shelf beside SeesawPlank. When Chotu walks up the seesaw
## and presses [E] to heave/tip it, the kettle rocks over the ledge, falls under real gravity
## onto the seesaw plank, slams down with a booming metallic clang + overhead brass pipe steam burst,
## and distracts the Chai Stall Giant so Chotu can race safely past!

enum KettlePhase { PERCHED, TIPPING, FALLING, CRASHED }

@export var kettle_glb_path: String = "res://assets/stage03/s03_aluminum_chai_kettle_34.glb"
@export var kettle_height: float = 1.18
@export var tip_dir_x: float = -1.0 # Tips left (-X) off the high right shelf down onto the seesaw plank!
@export var seesaw_path: NodePath = NodePath("")
@export var overhead_steam_pos: Vector3 = Vector3(315.8, 6.2, -0.65)

var phase: KettlePhase = KettlePhase.PERCHED
var _initial_pos: Vector3 = Vector3.ZERO
var _phase_timer: float = 0.0
var _fall_vel: Vector3 = Vector3.ZERO
var _visual_pivot: Node3D = null
var _solid_body: StaticBody3D = null
var _steam_burst_vfx: GPUParticles3D = null
var _seesaw_ref: SeesawPlank = null
var _impact_fired: bool = false

func _ready() -> void:
	add_to_group("resettable_prop")
	add_to_group("tipping_kettle")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	_initial_pos = global_position
	_build_kettle_rig()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _build_kettle_rig() -> void:
	# Trigger volume around the high crate shelf edge so Chotu can grab & tip from the shelf or top of seesaw
	var trig := CollisionShape3D.new()
	trig.name = "TipTriggerShape"
	var tbox := BoxShape3D.new()
	tbox.size = Vector3(2.35, 1.85, 2.20)
	trig.shape = tbox
	trig.position = Vector3(tip_dir_x * 0.45, 0.55, 0.0)
	add_child(trig)

	# Visual pivot placed at the bottom tipping edge so rocking/tipping looks physically grounded!
	_visual_pivot = Node3D.new()
	_visual_pivot.name = "KettleTipPivot"
	add_child(_visual_pivot)

	var mount := Node3D.new()
	mount.name = "ModelMount"
	_visual_pivot.add_child(mount)

	var mounted: Node3D = null
	if ResourceLoader.exists(kettle_glb_path):
		mounted = GlbAssetLoader.mount_uniform_grounded(
			mount, kettle_glb_path, kettle_height, 0.0, Vector3.ZERO,
			{"name": "KettleGlb", "roughness": 0.30, "metallic": 0.74, "enable_rim": true}
		)
	if mounted == null:
		var fb := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.34
		cyl.bottom_radius = 0.44
		cyl.height = kettle_height
		fb.mesh = cyl
		fb.position = Vector3(0.0, kettle_height * 0.5, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.68, 0.72, 0.76)
		mat.metallic = 0.76
		mat.roughness = 0.32
		fb.material_override = mat
		mount.add_child(fb)

	# Solid body collider while perched so Chotu cannot ghost walk through the kettle
	_solid_body = StaticBody3D.new()
	_solid_body.name = "KettleSolidBody"
	_solid_body.collision_layer = 1
	_solid_body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	var scol := CollisionShape3D.new()
	var sbox := BoxShape3D.new()
	sbox.size = Vector3(0.86, kettle_height * 0.88, 0.86)
	scol.shape = sbox
	scol.position = Vector3(0.0, kettle_height * 0.44, 0.0)
	_solid_body.add_child(scol)
	_visual_pivot.add_child(_solid_body)

	# Dramatic downward boiling steam burst triggered on crash (matching demo_4 00:09!)
	_steam_burst_vfx = GPUParticles3D.new()
	_steam_burst_vfx.name = "VFX_KettleCrashSteamBurst"
	_steam_burst_vfx.top_level = true
	_steam_burst_vfx.global_position = overhead_steam_pos
	_steam_burst_vfx.one_shot = true
	_steam_burst_vfx.explosiveness = 0.86
	_steam_burst_vfx.amount = 64
	_steam_burst_vfx.lifetime = 1.45
	_steam_burst_vfx.emitting = false
	_steam_burst_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.45, 0.14, 0.35)
	pm.direction = Vector3(0.0, -1.0, 0.15).normalized()
	pm.spread = 38.0
	pm.initial_velocity_min = 3.2
	pm.initial_velocity_max = 6.4
	pm.gravity = Vector3(0.0, 0.85, 0.0)
	pm.scale_min = 0.75
	pm.scale_max = 2.05
	pm.color = Color(0.94, 0.96, 1.0, 0.72)
	_steam_burst_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(1.15, 1.15)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(0.92, 0.96, 1.0))
		sh.set_shader_parameter("softness", 1.75)
		qm.material = sh
	_steam_burst_vfx.draw_pass_1 = qm
	add_child(_steam_burst_vfx)

func can_interact() -> bool:
	return phase == KettlePhase.PERCHED

func get_interact_label() -> String:
	return "Tip Giant Kettle" if phase == KettlePhase.PERCHED else ""

func is_tipping_kettle() -> bool:
	return true

func interact_hold(_player: Node, _delta: float) -> void:
	if phase != KettlePhase.PERCHED:
		return
	phase = KettlePhase.TIPPING
	_phase_timer = 0.0
	_impact_fired = false
	GullyAudioManager.play_sfx("sfx_s2_valve_wheel_turn_oneshot", global_position, true, 14.0)
	GullyEventBus.story_whisper_requested.emit("The heavy chai kettle tips over the ledge!", 2.8)

func _resolve_seesaw() -> SeesawPlank:
	if _seesaw_ref != null and is_instance_valid(_seesaw_ref):
		return _seesaw_ref
	if not seesaw_path.is_empty():
		var n := get_node_or_null(seesaw_path)
		if n is SeesawPlank:
			_seesaw_ref = n as SeesawPlank
			return _seesaw_ref
	var list := get_tree().get_nodes_in_group("seesaw_plank")
	if not list.is_empty() and list[0] is SeesawPlank:
		_seesaw_ref = list[0] as SeesawPlank
	return _seesaw_ref

func _physics_process(delta: float) -> void:
	match phase:
		KettlePhase.PERCHED:
			pass
		KettlePhase.TIPPING:
			_phase_timer += delta
			var dur := 0.72
			var t := clampf(_phase_timer / dur, 0.0, 1.0)
			# Two-beat heave rock -> break over the edge!
			var rock := sin(t * PI * 2.5) * 0.08 * (1.0 - t)
			var tip_deg := lerpf(0.0, 48.0, t * t) + rad_to_deg(rock)
			if _visual_pivot:
				# Positive rotation.z tips top toward -X (tip_dir_x = -1.0)
				_visual_pivot.rotation_degrees.z = -tip_dir_x * tip_deg
				_visual_pivot.position.x = tip_dir_x * lerpf(0.0, 0.42, t * t)
			if t >= 1.0:
				if _visual_pivot:
					global_position.x += _visual_pivot.position.x
					_visual_pivot.position.x = 0.0
				phase = KettlePhase.FALLING
				_phase_timer = 0.0
				_fall_vel = Vector3(tip_dir_x * 3.40, 1.85, 0.0)
				if _solid_body:
					_solid_body.collision_layer = 0
		KettlePhase.FALLING:
			_phase_timer += delta
			_fall_vel.y -= 18.5 * delta
			global_position += _fall_vel * delta
			if _visual_pivot:
				_visual_pivot.rotation_degrees.z += -tip_dir_x * 165.0 * delta
			var seesaw := _resolve_seesaw()
			var target_y := _initial_pos.y - 1.15
			if seesaw != null:
				target_y = seesaw.get_surface_y_at_world_x(global_position.x)
			if global_position.y <= target_y:
				global_position.y = target_y
				_on_kettle_crash(seesaw)
		KettlePhase.CRASHED:
			# Rest naturally with subtle bounce settling on the tilted seesaw plank
			var seesaw := _resolve_seesaw()
			if seesaw != null:
				var sy := seesaw.get_surface_y_at_world_x(global_position.x)
				global_position.y = lerpf(global_position.y, sy, clampf(delta * 16.0, 0.0, 1.0))

func _on_kettle_crash(seesaw: SeesawPlank) -> void:
	if _impact_fired:
		return
	_impact_fired = true
	phase = KettlePhase.CRASHED
	if _visual_pivot:
		_visual_pivot.rotation_degrees.z = -tip_dir_x * 84.0
		_visual_pivot.position = Vector3.ZERO
	if seesaw != null:
		seesaw.apply_kettle_impact(global_position, 6.2)
	if _steam_burst_vfx != null:
		_steam_burst_vfx.global_position = overhead_steam_pos
		_steam_burst_vfx.restart()
		_steam_burst_vfx.emitting = true
	GullyAudioManager.play_sfx("sfx_s2_tin_can_clatter_oneshot", global_position, true, 32.0)
	GullyAudioManager.play_sfx("sfx_giant_heavy_footstep", global_position, true, 28.0)
	GullyEventBus.camera_trauma_requested.emit(0.58, global_position)
	GullyEventBus.noise_emitted.emit(global_position, 1.0, 30.0, &"decoy_clang")
	GullyEventBus.story_whisper_requested.emit("CLANG! Steam erupts from the pipe — the Giant turns toward the crash!", 3.8)

func reset_prop() -> void:
	phase = KettlePhase.PERCHED
	_phase_timer = 0.0
	_fall_vel = Vector3.ZERO
	_impact_fired = false
	global_position = _initial_pos
	if _visual_pivot:
		_visual_pivot.position = Vector3.ZERO
		_visual_pivot.rotation = Vector3.ZERO
	if _solid_body:
		_solid_body.collision_layer = 1

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
