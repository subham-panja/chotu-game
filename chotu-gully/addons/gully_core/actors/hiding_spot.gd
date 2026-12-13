class_name HidingSpot
extends Area3D
## Dedicated Press-and-Hold Physical 3D Hiding Box / Wooden Crate / Brass Trunk / Shutter Alcove.
## Automatically builds a real, solid-looking Old Delhi hiding shelter (never empty thin air!)
## with open front entry, deep dark shadow interior, warm beckoning rim light, and diegetic
## floating [HOLD E / H] HIDE prompt when Chotu approaches.

@export var spot_label: String = "Wooden Hiding Crate"
@export var box_style: String = "crate" # "crate", "trunk", "alcove"
@export var hide_anchor_offset: Vector3 = Vector3(0.0, 0.0, -0.44)
@export var exit_offset: Vector3 = Vector3(0.0, 0.0, 0.56)
@export var hold_enter_duration: float = 0.42
@export var hold_exit_duration: float = 0.36

const CRATE_GLB := "res://assets/stage02/s02_overturned_veg_crate_34.glb"
const TRUNK_GLB := "res://assets/stage05/s05_brass_trunk_box_34.glb"

var is_occupied: bool = false
var _hint_beacon: MeshInstance3D = null
var _box_root: Node3D = null
var _interior_light: OmniLight3D = null
var _prompt_label_3d: Label3D = null
var _front_flap: Node3D = null
var _pulse_time: float = 0.0

func _ready() -> void:
	add_to_group("hiding_spot")
	add_to_group("resettable_prop")
	collision_layer = 1 << 4 # TriggerZone
	collision_mask = 1 << 1  # Player
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_physical_hiding_box()
	_build_diegetic_shadow_cue()

func _build_physical_hiding_box() -> void:
	_box_root = Node3D.new()
	_box_root.name = "PhysicalHidingShelter"
	_box_root.position = Vector3(0.0, 0.0, hide_anchor_offset.z)
	add_child(_box_root)

	# Build a sturdy, unmistakable Old Delhi hollow wooden crate / trunk shelter
	# that Chotu visibly crawls/ducks INSIDE (back + left + right + roof + open front slats).
	var is_trunk := (box_style == "trunk")
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.24, 0.16, 0.10) if not is_trunk else Color(0.22, 0.17, 0.11)
	wood_mat.roughness = 0.78 if not is_trunk else 0.56
	wood_mat.metallic = 0.05 if not is_trunk else 0.38
	wood_mat.rim_enabled = true
	wood_mat.rim = 0.35

	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color(0.62, 0.44, 0.18) if is_trunk else Color(0.16, 0.11, 0.07)
	trim_mat.roughness = 0.44 if is_trunk else 0.85
	trim_mat.metallic = 0.65 if is_trunk else 0.15

	var dark_void_mat := StandardMaterial3D.new()
	dark_void_mat.albedo_color = Color(0.025, 0.028, 0.040)
	dark_void_mat.roughness = 0.96

	var w := 1.28
	var h := 1.12
	var d := 0.96
	var t := 0.07

	# Back wall
	_add_box_part(_box_root, "BackPanel", Vector3(w, h, t), Vector3(0.0, h * 0.5, -d * 0.5), wood_mat)
	# Dark interior shadow liner so opening reads as a deep hollow hiding space
	_add_box_part(_box_root, "InteriorShadow", Vector3(w - 0.14, h - 0.12, 0.04), Vector3(0.0, h * 0.5, -d * 0.5 + 0.06), dark_void_mat)
	# Left & right walls
	_add_box_part(_box_root, "LeftWall", Vector3(t, h, d), Vector3(-w * 0.5 + t * 0.5, h * 0.5, 0.0), wood_mat)
	_add_box_part(_box_root, "RightWall", Vector3(t, h, d), Vector3(w * 0.5 - t * 0.5, h * 0.5, 0.0), wood_mat)
	# Top lid / roof with slight overhang
	_add_box_part(_box_root, "TopRoof", Vector3(w + 0.10, 0.09, d + 0.12), Vector3(0.0, h + 0.03, 0.02), wood_mat)
	# Floor slat
	_add_box_part(_box_root, "FloorSlat", Vector3(w - 0.04, 0.05, d - 0.04), Vector3(0.0, 0.025, 0.0), wood_mat)

	# Decorative corner battens / brass straps for AAA silhouette fidelity
	for sx in [-1.0, 1.0]:
		_add_box_part(_box_root, "CornerPost", Vector3(0.09, h + 0.04, 0.09), Vector3(sx * (w * 0.5 - 0.02), h * 0.5, d * 0.5 - 0.02), trim_mat)
	_add_box_part(_box_root, "TopFrontTrim", Vector3(w + 0.06, 0.08, 0.08), Vector3(0.0, h - 0.02, d * 0.5 - 0.02), trim_mat)

	# Hinged burlap/slat front flap that partially lowers when Chotu tucks inside!
	_front_flap = Node3D.new()
	_front_flap.name = "FrontHideFlap"
	_front_flap.position = Vector3(0.0, h - 0.06, d * 0.5)
	_box_root.add_child(_front_flap)
	var flap_mat := StandardMaterial3D.new()
	flap_mat.albedo_color = Color(0.28, 0.22, 0.15)
	flap_mat.roughness = 0.92
	_add_box_part(_front_flap, "FlapPlank", Vector3(w - 0.16, 0.34, 0.04), Vector3(0.0, -0.17, 0.0), flap_mat)
	_front_flap.rotation_degrees.x = -58.0 # Open inviting entry when unoccupied

	# Subtle GLB prop accent tucked right beside the crate so it blends seamlessly with Old Delhi art
	var accent_path := TRUNK_GLB if is_trunk else CRATE_GLB
	if ResourceLoader.exists(accent_path):
		GlbAssetLoader.mount_uniform_grounded(
			_box_root, accent_path, 0.72, 18.0 if not is_trunk else -12.0,
			Vector3(w * 0.5 + 0.42, 0.0, -0.10),
			{"name": "ShelterAccentGlb", "roughness": 0.72, "enable_rim": true}
		)

	# Warm low amber interior glow so players IMMEDIATELY spot hiding crates in dark rain
	_interior_light = OmniLight3D.new()
	_interior_light.name = "HidingBoxBeaconLight"
	_interior_light.position = Vector3(0.0, 0.45, 0.18)
	_interior_light.light_color = Color(0.95, 0.72, 0.34)
	_interior_light.light_energy = 0.55
	_interior_light.omni_range = 2.6
	_box_root.add_child(_interior_light)

func _add_box_part(parent: Node3D, part_name: String, sz: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)

func _build_diegetic_shadow_cue() -> void:
	_hint_beacon = MeshInstance3D.new()
	_hint_beacon.name = "HideCueRing"
	_hint_beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tm := TorusMesh.new()
	tm.inner_radius = 0.34
	tm.outer_radius = 0.40
	tm.rings = 16
	tm.ring_segments = 6
	_hint_beacon.mesh = tm
	_hint_beacon.position = Vector3(0.0, 0.03, 0.24)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.92, 0.72, 0.34, 0.46)
	mat.emission_enabled = true
	mat.emission = Color(0.98, 0.72, 0.30)
	mat.emission_energy_multiplier = 0.85
	_hint_beacon.material_override = mat
	add_child(_hint_beacon)

	# Crisp diegetic 3D world callout right above the hiding crate when Chotu nears it
	_prompt_label_3d = Label3D.new()
	_prompt_label_3d.name = "HideWorldPrompt"
	_prompt_label_3d.text = "[HOLD E / H]  HIDE"
	_prompt_label_3d.position = Vector3(0.0, 1.48, hide_anchor_offset.z + 0.35)
	_prompt_label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt_label_3d.no_depth_test = true
	_prompt_label_3d.font_size = 28
	_prompt_label_3d.pixel_size = 0.0055
	_prompt_label_3d.outline_size = 8
	_prompt_label_3d.modulate = Color(0.98, 0.86, 0.56, 0.0)
	_prompt_label_3d.outline_modulate = Color(0.04, 0.05, 0.08, 0.0)
	add_child(_prompt_label_3d)

func _process(delta: float) -> void:
	_pulse_time += delta
	if _hint_beacon and _hint_beacon.material_override is StandardMaterial3D:
		var mat := _hint_beacon.material_override as StandardMaterial3D
		if is_occupied:
			mat.albedo_color.a = 0.08
		else:
			mat.albedo_color.a = 0.30 + 0.16 * sin(_pulse_time * 3.0)

	if _front_flap:
		var target_flap_deg := -8.0 if is_occupied else -58.0
		_front_flap.rotation_degrees.x = lerpf(_front_flap.rotation_degrees.x, target_flap_deg, clampf(delta * 7.5, 0.0, 1.0))

	if _interior_light:
		var target_e := 0.18 if is_occupied else (0.52 + 0.12 * sin(_pulse_time * 2.4))
		_interior_light.light_energy = lerpf(_interior_light.light_energy, target_e, clampf(delta * 5.0, 0.0, 1.0))

	if _prompt_label_3d:
		var players := get_tree().get_nodes_in_group("player")
		var target_a := 0.0
		if not players.is_empty() and players[0] is Node3D:
			var d := global_position.distance_to((players[0] as Node3D).global_position)
			if is_occupied:
				_prompt_label_3d.text = "[HOLD E / H]  EXIT BOX"
				target_a = 0.88
			elif d < 5.0:
				_prompt_label_3d.text = "[HOLD E / H]  HIDE IN BOX"
				target_a = clampf(1.0 - ((d - 2.2) / 2.8), 0.0, 0.96)
		var cur_a := lerpf(_prompt_label_3d.modulate.a, target_a, clampf(delta * 6.5, 0.0, 1.0))
		_prompt_label_3d.modulate.a = cur_a
		_prompt_label_3d.outline_modulate.a = cur_a * 0.92
		_prompt_label_3d.position.y = 1.46 + sin(_pulse_time * 2.8) * 0.04

func get_hide_world_position() -> Vector3:
	return global_position + hide_anchor_offset

func get_exit_world_position() -> Vector3:
	return global_position + exit_offset

func get_interact_label() -> String:
	return "Hold to Exit Box" if is_occupied else ("Hold to Hide — " + spot_label)

func set_occupied(occupied: bool) -> void:
	is_occupied = occupied

func reset_prop() -> void:
	is_occupied = false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_hiding_spot"):
		body.register_hiding_spot(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_hiding_spot"):
		body.unregister_hiding_spot(self)
