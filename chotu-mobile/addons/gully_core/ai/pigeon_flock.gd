class_name PigeonFlock
extends Area3D
## Acoustic Alarm Roost Flock (Stage 05 Tailor's Cloth Gully + ambient roost in Stage 02).
## Instances multiple rigged pigeon_flock_front.glb birds playing idle/walk on perch, bursting into takeoff/fly when startled!

@export var pigeon_count: int = 5
@export var roost_y: float = 1.48
@export var roost_span_x: float = 3.2
@export var ambient_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/pigeon_flock_front.glb"

var _flushed: bool = false
var _birds: Array[Dictionary] = []

func _ready() -> void:
	add_to_group("resettable_prop")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	_spawn_pigeons()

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
			bird, glb_model_path, 0.44, yaw, Vector3.ZERO,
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
		_birds.append({"node": bird, "base_pos": base_pos, "ap": ap, "anims": anims})

func _on_body_entered(body: Node3D) -> void:
	if _flushed or not body.is_in_group("player"):
		return
	if body is ChotuController25D and (body as ChotuController25D).is_crouching:
		return
	_flushed = true
	GullyAudioManager.play_sfx("sfx_chotu_raincoat_rustle", global_position, true, 18.0)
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

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_anim(c)
		if found:
			return found
	return null
