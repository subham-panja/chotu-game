class_name HidingSpot
extends Area3D
## Dedicated Press-and-Hold 3D GLB Hiding Shelter (Overturned Veg Crate / Brass Trunk / Jute Sacks).
## Uses ONLY our real 3D GLB assets with solid perimeter collision and a dedicated front entrance opening
## so Chotu walks up to the opening, checks inside, and crawls cleanly through the opening (ZERO wall ghosting!).

const CRATE_GLB := "res://assets/stage02/s02_overturned_veg_crate_34.glb"
const TRUNK_GLB := "res://assets/stage05/s05_brass_trunk_box_34.glb"
const SACKS_GLB := "res://assets/stage01/s01_jute_sacks_34.glb"

@export var spot_label: String = "Wooden Crate"
@export var box_style: String = "crate" # "crate" | "trunk" | "alcove"
@export var hide_anchor_offset: Vector3 = Vector3(0.0, 0.0, -0.46)
@export var exit_offset: Vector3 = Vector3(0.0, 0.0, 0.56)
@export var hold_enter_duration: float = 0.28
@export var hold_exit_duration: float = 0.24

var is_occupied: bool = false
var _visual_root: Node3D = null
var _glb_model: Node3D = null
var _solid_body: StaticBody3D = null
var _solid_col: CollisionShape3D = null
var _cue_light: OmniLight3D = null
var _base_cue_energy: float = 0.34
var _pulse_time: float = 0.0
var _front_opening_z: float = 0.42

func _ready() -> void:
	collision_layer = 1 << 4 # Layer 5: TriggerZone
	collision_mask = 1 << 1  # Layer 2: Player
	add_to_group("hiding_spot")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_glb_shelter()

func _build_glb_shelter() -> void:
	if _visual_root != null:
		return
	_visual_root = Node3D.new()
	_visual_root.name = "HidingGlbShelter"
	_visual_root.position = Vector3(hide_anchor_offset.x, 0.0, hide_anchor_offset.z - 0.14)
	add_child(_visual_root)

	# Choose authentic GLB asset for the hiding spot style (NEVER drawn procedural BoxMesh planks!)
	var chosen_glb := CRATE_GLB
	var target_h := 1.08
	var yaw_deg := 0.0
	var roughness := 0.78
	var metallic := 0.08
	if box_style == "trunk":
		chosen_glb = TRUNK_GLB
		target_h = 1.04
		yaw_deg = 4.0
		roughness = 0.46
		metallic = 0.52
	elif box_style == "alcove":
		chosen_glb = SACKS_GLB if ResourceLoader.exists(SACKS_GLB) else CRATE_GLB
		target_h = 1.16
		yaw_deg = -10.0
		roughness = 0.86
		metallic = 0.04
	else:
		chosen_glb = CRATE_GLB
		target_h = 1.08
		yaw_deg = 0.0
		roughness = 0.78
		metallic = 0.06

	if not ResourceLoader.exists(chosen_glb):
		chosen_glb = CRATE_GLB if ResourceLoader.exists(CRATE_GLB) else SACKS_GLB

	var mount := Node3D.new()
	mount.name = "ModelMount"
	_visual_root.add_child(mount)

	if ResourceLoader.exists(chosen_glb):
		_glb_model = GlbAssetLoader.mount_uniform_grounded(
			mount,
			chosen_glb,
			target_h,
			yaw_deg,
			Vector3.ZERO,
			{
				"name": "HidingBoxGlb",
				"roughness": roughness,
				"metallic": metallic,
				"enable_rim": true,
				"cast_shadow": true,
			}
		)

	# Solid StaticBody3D matching the GLB footprint so Chotu NEVER ghost-walks through hiding crates/trunks!
	# Only disabled while Chotu is crawling cleanly through the front opening / tucked inside.
	_solid_body = StaticBody3D.new()
	_solid_body.name = "HidingBoxSolidCollider"
	_solid_body.collision_layer = 1
	_solid_body.collision_mask = (1 << 1) | (1 << 2) | (1 << 3)
	_solid_col = CollisionShape3D.new()
	var sbox := BoxShape3D.new()
	if _glb_model != null:
		var aabb := GlbAssetLoader.compute_local_aabb(mount)
		sbox.size = Vector3(
			clampf(aabb.size.x * 0.90, 0.72, 1.65),
			clampf(aabb.size.y * 0.94, 0.65, 1.35),
			clampf(aabb.size.z * 0.86, 0.56, 1.35)
		)
		_solid_col.position = aabb.get_center()
		_front_opening_z = aabb.end.z + 0.24
	else:
		sbox.size = Vector3(1.12, 0.96, 0.84)
		_solid_col.position = Vector3(0.0, 0.48, 0.0)
		_front_opening_z = 0.64
	_solid_col.shape = sbox
	_solid_body.add_child(_solid_col)
	_visual_root.add_child(_solid_body)

	# Dark recessed crawl-opening shadow panel flush on the +Z front entrance so the shelter opening reads unmistakably!
	var recess := MeshInstance3D.new()
	recess.name = "OpeningShadowRecess"
	recess.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rm := BoxMesh.new()
	rm.size = Vector3(clampf(sbox.size.x * 0.52, 0.44, 0.72), clampf(sbox.size.y * 0.56, 0.44, 0.64), 0.04)
	recess.mesh = rm
	recess.position = Vector3(0.0, rm.size.y * 0.5 + 0.02, _front_opening_z - 0.26)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.02, 0.02, 0.03)
	rmat.roughness = 1.0
	recess.material_override = rmat
	_visual_root.add_child(recess)

	# Soft, understated warm shadow cue right at the front opening
	_cue_light = OmniLight3D.new()
	_cue_light.name = "ShelterCueLight"
	_cue_light.position = Vector3(0.0, 0.38, _front_opening_z + 0.14)
	_cue_light.light_color = Color(1.0, 0.72, 0.34)
	_cue_light.light_energy = _base_cue_energy
	_cue_light.omni_range = 1.75
	_cue_light.omni_attenuation = 1.8
	_cue_light.shadow_enabled = false
	_visual_root.add_child(_cue_light)

func _process(delta: float) -> void:
	_pulse_time += delta
	if _cue_light != null:
		if is_occupied:
			_cue_light.light_energy = lerpf(_cue_light.light_energy, 0.08, clampf(delta * 6.0, 0.0, 1.0))
		else:
			var target_e := _base_cue_energy + sin(_pulse_time * 2.2) * 0.08
			_cue_light.light_energy = lerpf(_cue_light.light_energy, target_e, clampf(delta * 5.0, 0.0, 1.0))

func get_entry_front_world_position() -> Vector3:
	# Exact grounded stance directly outside the crate's open +Z front mouth (no clipping through sides!)
	if _visual_root != null:
		return _visual_root.global_position + Vector3(0.0, 0.0, _front_opening_z + 0.18)
	return global_position + Vector3(hide_anchor_offset.x, 0.0, exit_offset.z)

func get_hide_world_position() -> Vector3:
	if _visual_root != null:
		return _visual_root.global_position + Vector3(0.0, 0.0, 0.04)
	return global_position + hide_anchor_offset

func get_exit_world_position() -> Vector3:
	return global_position + exit_offset

func set_occupied(occupied: bool) -> void:
	is_occupied = occupied
	if _solid_col != null:
		_solid_col.set_deferred("disabled", occupied)
	# Subtle tactile settle/rock on the real GLB crate when Chotu crawls inside or climbs out!
	if _glb_model != null:
		var tw := create_tween()
		if occupied:
			tw.tween_property(_glb_model, "rotation_degrees:z", 2.8, 0.10).set_trans(Tween.TRANS_SINE)
			tw.tween_property(_glb_model, "rotation_degrees:z", -1.4, 0.10).set_trans(Tween.TRANS_SINE)
			tw.tween_property(_glb_model, "rotation_degrees:z", 0.0, 0.14).set_trans(Tween.TRANS_SINE)
		else:
			tw.tween_property(_glb_model, "rotation_degrees:z", -2.2, 0.10).set_trans(Tween.TRANS_SINE)
			tw.tween_property(_glb_model, "rotation_degrees:z", 0.0, 0.16).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_hiding_spot"):
		body.register_hiding_spot(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_hiding_spot"):
		body.unregister_hiding_spot(self)
