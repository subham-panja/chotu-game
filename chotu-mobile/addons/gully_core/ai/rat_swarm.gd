class_name RatSwarm
extends Area3D
## Living ground hazard (Stages 01, 06, 08, 09). Countered via timed storm-water flush, steam bursts, or high ledges.
## Instances multiple rigged units of rat_swarm_front.glb (or drain_swarm_front.glb in Stage 08) with embedded run/sniff/walk/jump/idle clips!

@export var surge_warn_distance: float = 2.6
@export var flushed_y_offset: float = 2.35
@export var rat_count: int = 7
@export var glb_model_path: String = "res://assets/enemies/rat_swarm_front.glb"

var is_flushed: bool = false
var _origin_y: float = 0.0
var _hiss_cooldown: float = 0.0
var _scurry_time: float = 0.0
var _was_flushed: bool = false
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

	var use_glb := ResourceLoader.exists(glb_model_path)

	for i in range(rat_count):
		var rat := Node3D.new()
		rat.name = "RatUnit_%02d" % i
		var phase := float(i) * 1.13
		var base_x := lerpf(-1.28, 1.28, float(i) / maxf(float(rat_count - 1), 1.0))
		var base_z := sin(phase * 1.9) * 0.42
		var speed := 2.9 + fmod(float(i) * 0.67, 1.9)
		var amp := 0.36 + fmod(float(i) * 0.29, 0.30)
		var unit_height := 0.28 + fmod(float(i) * 0.05, 0.09)
		var ap: AnimationPlayer = null
		var anim_map: Dictionary = {}

		if use_glb:
			# rat_swarm_front.glb / drain_swarm_front.glb face +Z; +90 deg Y points along +X
			var model := GlbAssetLoader.mount_uniform_grounded(
				rat, glb_model_path, unit_height, 90.0, Vector3.ZERO,
				{
					"name": "RatGlb",
					"roughness": 0.64,
					"enable_rim": true,
					"tint": Color(0.88, 0.84, 0.82),
				}
			)
			if model:
				ap = _find_anim(model)
				if ap:
					for raw_name in ap.get_animation_list():
						var lower := String(raw_name).to_lower()
						var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
						anim_map[short_name] = String(raw_name)
						var a_res := ap.get_animation(raw_name)
						if a_res:
							a_res.loop_mode = Animation.LOOP_LINEAR
					if anim_map.has("run"):
						ap.play(String(anim_map["run"]))
						ap.seek(fmod(phase, 0.7), true)
						ap.speed_scale = 1.15 + fmod(float(i) * 0.17, 0.4)
		else:
			var fallback := MeshInstance3D.new()
			var cap := CapsuleMesh.new()
			cap.radius = 0.08
			cap.height = 0.30
			fallback.mesh = cap
			fallback.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			fallback.position = Vector3(0.0, 0.09, 0.0)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.14, 0.11, 0.10)
			fallback.material_override = mat
			rat.add_child(fallback)

		rat.position = Vector3(base_x, 0.0, base_z)
		cluster.add_child(rat)
		_rats.append({
			"node": rat,
			"ap": ap,
			"anims": anim_map,
			"base_x": base_x,
			"base_z": base_z,
			"phase": phase,
			"speed": speed,
			"amp": amp,
		})

	# Subtle dark-crimson swarm threat glint so rats read unmistakably in rain shadows
	var glint := OmniLight3D.new()
	glint.name = "SwarmThreatGlint"
	glint.position = Vector3(0.0, 0.35, 0.25)
	glint.light_color = Color(0.95, 0.26, 0.16)
	glint.light_energy = 0.42
	glint.omni_range = 2.8
	visual_root.add_child(glint)

func _physics_process(delta: float) -> void:
	_hiss_cooldown = maxf(0.0, _hiss_cooldown - delta)
	_scurry_time += delta * (1.7 if is_flushed else 1.0)
	var target_y := _origin_y + (flushed_y_offset if is_flushed else 0.0)
	global_position.y = lerpf(global_position.y, target_y, clampf(delta * 8.0, 0.0, 1.0))
	monitoring = not is_flushed

	var flush_changed := (is_flushed != _was_flushed)
	_was_flushed = is_flushed

	for info in _rats:
		var rat := info["node"] as Node3D
		if rat == null:
			continue
		var t := _scurry_time * float(info["speed"]) + float(info["phase"])
		var dx := sin(t) * float(info["amp"])
		var vx := cos(t)
		rat.position.x = float(info["base_x"]) + dx
		rat.position.y = absf(sin(t * 2.4)) * (0.16 if is_flushed else 0.03)
		rat.position.z = float(info["base_z"]) + cos(t * 0.7) * 0.14
		var desired_yaw := 0.0 if vx >= 0.0 else PI
		rat.rotation.y = lerp_angle(rat.rotation.y, desired_yaw, clampf(delta * 12.0, 0.0, 1.0))

		if flush_changed:
			var ap := info["ap"] as AnimationPlayer
			var anims: Dictionary = info["anims"]
			if ap:
				var clip := "jump" if (is_flushed and anims.has("jump")) else ("run" if anims.has("run") else "walk")
				if anims.has(clip):
					ap.play(String(anims[clip]), 0.12)
					ap.speed_scale = 1.65 if is_flushed else 1.25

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

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_anim(c)
		if found:
			return found
	return null
