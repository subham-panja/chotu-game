class_name RatSwarm
extends Area3D
## Living ground hazard (Stages 01, 06, 08, 09). Countered via timed storm-water flush, steam bursts, or high ledges.

@export var surge_warn_distance: float = 2.6
@export var flushed_y_offset: float = 2.35
@export var rat_count: int = 11

var is_flushed: bool = false
var _origin_y: float = 0.0
var _hiss_cooldown: float = 0.0
var _scurry_time: float = 0.0
var _rats: Array[Dictionary] = []

func _ready() -> void:
	add_to_group("enemy")
	_origin_y = global_position.y
	collision_layer = 1 << 2
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	_build_scurry_visuals()

func _build_scurry_visuals() -> void:
	var visual_root := get_node_or_null("VisualRoot") as Node3D
	if visual_root == null:
		return
	var gray := visual_root.get_node_or_null("GrayboxVisuals") as Node3D
	if gray:
		gray.visible = false

	var cluster := Node3D.new()
	cluster.name = "SwarmCluster"
	visual_root.add_child(cluster)

	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.11, 0.09, 0.09)
	body_mat.roughness = 0.72
	body_mat.rim_enabled = true
	body_mat.rim = 0.35

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.95, 0.22, 0.14)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(0.95, 0.18, 0.10)
	eye_mat.emission_energy_multiplier = 2.2

	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.075
	body_mesh.height = 0.30
	var tail_mesh := CylinderMesh.new()
	tail_mesh.top_radius = 0.008
	tail_mesh.bottom_radius = 0.02
	tail_mesh.height = 0.22
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.018
	eye_mesh.height = 0.036

	for i in range(rat_count):
		var rat := Node3D.new()
		rat.name = "Rat_%02d" % i

		var b := MeshInstance3D.new()
		b.mesh = body_mesh
		b.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		b.position = Vector3(0.0, 0.09, 0.0)
		b.material_override = body_mat
		rat.add_child(b)

		var t := MeshInstance3D.new()
		t.mesh = tail_mesh
		t.rotation_degrees = Vector3(0.0, 0.0, 78.0)
		t.position = Vector3(-0.22, 0.08, 0.0)
		t.material_override = body_mat
		rat.add_child(t)

		var eye_l := MeshInstance3D.new()
		eye_l.mesh = eye_mesh
		eye_l.position = Vector3(0.13, 0.12, 0.035)
		eye_l.material_override = eye_mat
		rat.add_child(eye_l)

		var eye_r := MeshInstance3D.new()
		eye_r.mesh = eye_mesh
		eye_r.position = Vector3(0.13, 0.12, -0.035)
		eye_r.material_override = eye_mat
		rat.add_child(eye_r)

		var phase := float(i) * 0.91
		var base_x := lerpf(-1.25, 1.25, float(i) / maxf(float(rat_count - 1), 1.0))
		var base_z := sin(phase * 1.7) * 0.38
		var speed := 3.4 + fmod(float(i) * 0.73, 2.2)
		var amp := 0.34 + fmod(float(i) * 0.31, 0.28)
		rat.position = Vector3(base_x, 0.0, base_z)
		cluster.add_child(rat)
		_rats.append({
			"node": rat,
			"base_x": base_x,
			"base_z": base_z,
			"phase": phase,
			"speed": speed,
			"amp": amp,
		})

func _physics_process(delta: float) -> void:
	_hiss_cooldown = maxf(0.0, _hiss_cooldown - delta)
	_scurry_time += delta * (1.8 if is_flushed else 1.0)
	var target_y := _origin_y + (flushed_y_offset if is_flushed else 0.0)
	global_position.y = lerpf(global_position.y, target_y, clampf(delta * 8.0, 0.0, 1.0))
	monitoring = not is_flushed

	for info in _rats:
		var rat := info["node"] as Node3D
		if rat == null:
			continue
		var t := _scurry_time * float(info["speed"]) + float(info["phase"])
		var dx := sin(t) * float(info["amp"])
		var vx := cos(t)
		var hop := absf(sin(t * 2.2)) * (0.14 if is_flushed else 0.05)
		rat.position.x = float(info["base_x"]) + dx
		rat.position.y = hop
		rat.position.z = float(info["base_z"]) + cos(t * 0.7) * 0.12
		rat.rotation.y = 0.0 if vx >= 0.0 else PI

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var d := global_position.distance_to((players[0] as Node3D).global_position)
	var p := clampf(1.0 - (d / 10.0), 0.0, 0.85) if not is_flushed else 0.1
	GullyChaosDirector.register_predator_pressure(get_instance_id(), p)
	if not is_flushed and d < surge_warn_distance and _hiss_cooldown <= 0.0:
		_hiss_cooldown = 2.2
		GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 14.0)

func set_flushed(flushed: bool) -> void:
	is_flushed = flushed

func reset_to_anchor() -> void:
	is_flushed = false
	global_position.y = _origin_y
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _on_body_entered(body: Node3D) -> void:
	if not is_flushed and body.is_in_group("player"):
		GullyEventBus.player_died.emit(&"rat_swarm", global_position)
