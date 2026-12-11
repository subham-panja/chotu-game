class_name HidingSpot
extends Area3D
## Dedicated Press-and-Hold Hiding Alcove / Shadowed Shutter Nook / Hollow Crate.
## Player holds [H] (or [E] when closest) to tuck inside shadow cover, making Chotu 100%
## invisible & safe from charging Rat Swarms, prowling Dogs, hunting Giants, Cats, and Bandars.
## Holding [H] again slips Chotu back out onto the alley lane.

@export var spot_label: String = "Shadowed Alcove"
@export var hide_anchor_offset: Vector3 = Vector3(0.0, 0.0, -0.52)
@export var exit_offset: Vector3 = Vector3(0.0, 0.0, 0.42)
@export var hold_enter_duration: float = 0.48
@export var hold_exit_duration: float = 0.40

var is_occupied: bool = false
var _hint_beacon: MeshInstance3D = null
var _pulse_time: float = 0.0

func _ready() -> void:
	add_to_group("hiding_spot")
	add_to_group("resettable_prop")
	collision_layer = 1 << 4 # TriggerZone
	collision_mask = 1 << 1  # Player
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_diegetic_shadow_cue()

func _build_diegetic_shadow_cue() -> void:
	# Subtle warm-amber ground chevron/notch marker so hiding alcoves read clearly in dark monsoon alleys
	_hint_beacon = MeshInstance3D.new()
	_hint_beacon.name = "HideCueRing"
	_hint_beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tm := TorusMesh.new()
	tm.inner_radius = 0.34
	tm.outer_radius = 0.39
	tm.rings = 16
	tm.ring_segments = 6
	_hint_beacon.mesh = tm
	_hint_beacon.position = Vector3(0.0, 0.03, 0.16)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.76, 0.62, 0.36, 0.34)
	mat.emission_enabled = true
	mat.emission = Color(0.86, 0.64, 0.30)
	mat.emission_energy_multiplier = 0.65
	_hint_beacon.material_override = mat
	add_child(_hint_beacon)

func _process(delta: float) -> void:
	_pulse_time += delta
	if _hint_beacon and _hint_beacon.material_override is StandardMaterial3D:
		var mat := _hint_beacon.material_override as StandardMaterial3D
		if is_occupied:
			mat.albedo_color.a = 0.08
		else:
			mat.albedo_color.a = 0.24 + 0.14 * sin(_pulse_time * 2.8)

func get_hide_world_position() -> Vector3:
	return global_position + hide_anchor_offset

func get_exit_world_position() -> Vector3:
	return global_position + exit_offset

func get_interact_label() -> String:
	return "Unhide" if is_occupied else ("Hide — " + spot_label)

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
