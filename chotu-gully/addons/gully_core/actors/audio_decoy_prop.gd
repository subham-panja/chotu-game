class_name AudioDecoyProp
extends Area3D
## Interactive brass lota / tin decoy (Stage 09) pushed off ledges to distract GiantSweeper or DogStalker.
## Animates a visible tumble arc onto the wet alley below with golden sparks, water ripple, and loud clang.

var _used: bool = false
var _initial_transform: Transform3D
var _tumble_tween: Tween = null

func _ready() -> void:
	add_to_group("resettable_prop")
	_initial_transform = global_transform
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func get_interact_label() -> String:
	return "" if _used else "Push Decoy"

func can_interact() -> bool:
	return not _used

func is_wall_switch() -> bool:
	return true

func interact_hold(_player: Node, _delta: float) -> void:
	if _used:
		return
	_used = true
	var start_pos := global_position
	var peak_pos := start_pos + Vector3(1.4, 0.55, 0.0)
	var land_pos := Vector3(start_pos.x + 3.1, 0.14, start_pos.z)

	GullyAudioManager.play_sfx("sfx_chotu_raincoat_rustle", start_pos, true, 10.0)
	if _tumble_tween and _tumble_tween.is_running():
		_tumble_tween.kill()
	_tumble_tween = create_tween()
	_tumble_tween.tween_property(self, "global_position", peak_pos, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tumble_tween.parallel().tween_property(self, "rotation_degrees:z", -140.0, 0.18)
	_tumble_tween.tween_property(self, "global_position", land_pos, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tumble_tween.parallel().tween_property(self, "rotation_degrees:z", -340.0, 0.28)
	_tumble_tween.tween_callback(_on_decoy_landed.bind(land_pos))

func _on_decoy_landed(land_pos: Vector3) -> void:
	GullyAudioManager.play_sfx("sfx_s2_tin_can_clatter_oneshot", land_pos, true, 24.0)
	GullyEventBus.noise_emitted.emit(land_pos, 0.94, 24.0, &"decoy_clang")
	GullyEventBus.foot_ripple_requested.emit(land_pos, 1.0)
	GullyEventBus.camera_trauma_requested.emit(0.14, land_pos)

	var host := get_parent()
	if host == null:
		return
	var ring := MeshInstance3D.new()
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tm := TorusMesh.new()
	tm.inner_radius = 0.82
	tm.outer_radius = 0.95
	ring.mesh = tm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.82, 0.36, 0.82)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.78, 0.30)
	mat.emission_energy_multiplier = 1.6
	ring.material_override = mat
	host.add_child(ring)
	ring.global_position = Vector3(land_pos.x, maxf(land_pos.y, 0.05), land_pos.z)
	ring.scale = Vector3(0.2, 0.06, 0.2)
	var tw := ring.create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(3.0, 0.05, 3.0), 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.48)
	tw.chain().tween_callback(ring.queue_free)

func reset_prop() -> void:
	if _tumble_tween and _tumble_tween.is_running():
		_tumble_tween.kill()
	_used = false
	global_transform = _initial_transform

func _on_body_entered(body: Node3D) -> void:
	if not _used and body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
