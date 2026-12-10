class_name InspectableClueProp
extends Area3D
## Interactive environmental storytelling / utility prop (Clay Diya clue, Paan Stall check,
## Sparking Electric Meter Box toggle, Auto-Rickshaw headlight flicker).

@export var clue_id: String = ""
@export var interact_label: String = "Examine"
@export var inspected_label: String = ""
@export var whisper_text: String = ""
@export var whisper_duration: float = 4.2
@export var interact_sfx_id: String = "sfx_ui_menu_select_oneshot"
@export var noise_on_interact: float = 0.0
@export var noise_radius: float = 8.0
@export var trauma_amount: float = 0.08
@export var one_shot_pulse_light: bool = true
@export var toggle_light_path: NodePath
@export var toggle_light_paths: Array[NodePath] = []
@export var highlight_color: Color = Color(1.0, 0.68, 0.28)
@export var highlight_energy: float = 0.9

var _activated: bool = false
var _cooldown: float = 0.0
var _accent_light: OmniLight3D

func _ready() -> void:
	collision_layer = 1 << 4 # Layer 5: TriggerZone
	collision_mask = 1 << 1  # Layer 2: Player
	_accent_light = get_node_or_null("AccentLight")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)

func is_wall_switch() -> bool:
	return not toggle_light_path.is_empty() or not toggle_light_paths.is_empty()

func get_interact_label() -> String:
	if is_wall_switch():
		if _activated and not inspected_label.is_empty():
			return inspected_label
		return "Cut Power" if not _activated else "Restore Power"
	if _activated and not inspected_label.is_empty():
		return inspected_label
	return interact_label

func interact_hold(_player: Node, _delta: float) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 1.1
	_activated = not _activated

	if not interact_sfx_id.is_empty():
		GullyAudioManager.play_sfx(interact_sfx_id, global_position, true, 14.0)
	if noise_on_interact > 0.01:
		GullyEventBus.noise_emitted.emit(global_position, noise_on_interact, noise_radius, &"clue_interact")
	if trauma_amount > 0.0:
		GullyEventBus.camera_trauma_requested.emit(trauma_amount, global_position)
	if not clue_id.is_empty():
		GullyEventBus.story_clue_discovered.emit(clue_id)
	if not whisper_text.is_empty():
		GullyEventBus.story_whisper_requested.emit(whisper_text, whisper_duration)

	_spawn_interact_burst()

	var toggled_any := false
	if not toggle_light_path.is_empty():
		var target := get_node_or_null(toggle_light_path)
		if target is Light3D:
			(target as Light3D).visible = not _activated
			toggled_any = true
	for path in toggle_light_paths:
		if not path.is_empty():
			var target := get_node_or_null(path)
			if target is Light3D:
				(target as Light3D).visible = not _activated
				toggled_any = true
	if not toggled_any and one_shot_pulse_light and _accent_light != null:
		var base_energy := _accent_light.light_energy
		var tw := create_tween()
		tw.tween_property(_accent_light, "light_energy", base_energy + 2.4, 0.24)
		tw.tween_property(_accent_light, "light_energy", maxf(base_energy, 0.55), 1.4)

func _spawn_interact_burst() -> void:
	var burst := GPUParticles3D.new()
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	burst.one_shot = true
	burst.explosiveness = 0.92
	burst.amount = 16
	burst.lifetime = 0.55
	burst.position = Vector3(0.0, 0.45 if is_wall_switch() else 0.16, 0.18)
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.7, 0.6).normalized()
	pm.spread = 68.0
	pm.initial_velocity_min = 1.1 if is_wall_switch() else 0.45
	pm.initial_velocity_max = 3.2 if is_wall_switch() else 1.25
	pm.gravity = Vector3(0.0, -7.5 if is_wall_switch() else 0.35, 0.0)
	pm.scale_min = 0.65
	pm.scale_max = 1.25
	pm.color = highlight_color
	burst.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.04, 0.04)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(highlight_color.r, highlight_color.g, highlight_color.b))
		sh.set_shader_parameter("opacity", 0.92)
		sh.set_shader_parameter("softness", 2.1)
		sh.set_shader_parameter("hot_core", 0.80)
		qm.material = sh
	burst.draw_pass_1 = qm
	add_child(burst)
	burst.emitting = true
	get_tree().create_timer(0.85).timeout.connect(func() -> void:
		if is_instance_valid(burst):
			burst.queue_free()
	)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
