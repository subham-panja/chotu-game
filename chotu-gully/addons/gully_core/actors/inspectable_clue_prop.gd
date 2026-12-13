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
var _switch_lever_pivot: Node3D = null
var _switch_led_mat: StandardMaterial3D = null
var _arc_flash_light: OmniLight3D = null
var _switch_built: bool = false
var _base_pos: Vector3 = Vector3.ZERO
var _light_base_energies: Dictionary = {}

func _ready() -> void:
	collision_layer = 1 << 4 # Layer 5: TriggerZone
	collision_mask = 1 << 1  # Layer 2: Player
	_base_pos = position
	_accent_light = get_node_or_null("AccentLight")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	call_deferred("_ensure_switch_visual")

func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)

func can_interact() -> bool:
	return _cooldown <= 0.0

func is_wall_switch() -> bool:
	return not toggle_light_path.is_empty() or not toggle_light_paths.is_empty()

func is_knock_prop() -> bool:
	if is_wall_switch():
		return false
	var low := interact_label.to_lower()
	return low.contains("stall") or low.contains("rickshaw") or low.contains("check") or low.contains("knock")

func get_interact_label() -> String:
	if is_wall_switch():
		if _activated and not inspected_label.is_empty():
			return inspected_label
		return "Cut Power" if not _activated else "Restore Power"
	if _activated and not inspected_label.is_empty():
		return inspected_label
	return interact_label

func _ensure_switch_visual() -> void:
	if _switch_built or not is_wall_switch():
		return
	_switch_built = true
	_base_pos = position

	# Physical cast-iron industrial breaker plate + pivoting knife-switch lever mounted on front face (+Z)
	var panel := Node3D.new()
	panel.name = "BreakerSwitchRig"
	panel.position = Vector3(0.0, 0.56, 0.34)
	add_child(panel)

	var plate := MeshInstance3D.new()
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var plate_box := BoxMesh.new()
	plate_box.size = Vector3(0.32, 0.42, 0.05)
	plate.mesh = plate_box
	var plate_mat := StandardMaterial3D.new()
	plate_mat.albedo_color = Color(0.14, 0.16, 0.18)
	plate_mat.roughness = 0.52
	plate_mat.metallic = 0.65
	plate.material_override = plate_mat
	panel.add_child(plate)

	# Glowing power status pilot lamp at top of breaker plate (bright amber-green ON, dim crimson OFF)
	var led := MeshInstance3D.new()
	led.name = "SwitchStatusLed"
	led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var led_sph := SphereMesh.new()
	led_sph.radius = 0.036
	led_sph.height = 0.072
	led.mesh = led_sph
	led.position = Vector3(0.0, 0.14, 0.035)
	_switch_led_mat = StandardMaterial3D.new()
	_switch_led_mat.albedo_color = Color(0.45, 1.0, 0.55)
	_switch_led_mat.emission_enabled = true
	_switch_led_mat.emission = Color(0.38, 1.0, 0.52)
	_switch_led_mat.emission_energy_multiplier = 2.6
	led.material_override = _switch_led_mat
	panel.add_child(led)

	# Pivoting knife-switch breaker arm (starts UP at -52 deg, slams DOWN to +56 deg when Chotu yanks it!)
	_switch_lever_pivot = Node3D.new()
	_switch_lever_pivot.name = "SwitchLeverPivot"
	_switch_lever_pivot.position = Vector3(0.0, -0.02, 0.035)
	_switch_lever_pivot.rotation_degrees = Vector3(-52.0, 0.0, 0.0)
	panel.add_child(_switch_lever_pivot)

	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color(0.62, 0.66, 0.70)
	steel_mat.metallic = 0.85
	steel_mat.roughness = 0.30

	for side_x in [-0.055, 0.055]:
		var arm := MeshInstance3D.new()
		arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var arm_box := BoxMesh.new()
		arm_box.size = Vector3(0.022, 0.022, 0.19)
		arm.mesh = arm_box
		arm.position = Vector3(side_x, 0.0, 0.095)
		arm.material_override = steel_mat
		_switch_lever_pivot.add_child(arm)

	# Crimson Bakelite T-bar grab handle so the player clearly sees the breaker throw!
	var grip := MeshInstance3D.new()
	grip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var grip_cyl := CylinderMesh.new()
	grip_cyl.top_radius = 0.026
	grip_cyl.bottom_radius = 0.026
	grip_cyl.height = 0.18
	grip.mesh = grip_cyl
	grip.position = Vector3(0.0, 0.0, 0.195)
	grip.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	var grip_mat := StandardMaterial3D.new()
	grip_mat.albedo_color = Color(0.86, 0.16, 0.12)
	grip_mat.roughness = 0.34
	grip_mat.emission_enabled = true
	grip_mat.emission = Color(0.55, 0.08, 0.05)
	grip_mat.emission_energy_multiplier = 0.65
	grip.material_override = grip_mat
	_switch_lever_pivot.add_child(grip)

	# Electric arc flash OmniLight (fires intensely on throw)
	_arc_flash_light = OmniLight3D.new()
	_arc_flash_light.name = "ArcFlashLight"
	_arc_flash_light.position = Vector3(0.0, 0.02, 0.28)
	_arc_flash_light.light_color = Color(0.58, 0.84, 1.0)
	_arc_flash_light.light_energy = 0.0
	_arc_flash_light.omni_range = 7.5
	_arc_flash_light.shadow_enabled = false
	panel.add_child(_arc_flash_light)

func interact_hold(_player: Node, _delta: float) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 1.25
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

	if is_wall_switch():
		_ensure_switch_visual()
		_animate_breaker_throw(_activated)
	elif is_knock_prop():
		_animate_knock_shudder()

	var toggled_any := false
	var all_lights: Array[Light3D] = []
	if not toggle_light_path.is_empty():
		var target := get_node_or_null(toggle_light_path)
		if target is Light3D:
			all_lights.append(target as Light3D)
	for path in toggle_light_paths:
		if not path.is_empty():
			var target := get_node_or_null(path)
			if target is Light3D and not all_lights.has(target):
				all_lights.append(target as Light3D)

	for light in all_lights:
		toggled_any = true
		_animate_floodlight_power_state(light, not _activated)

	if not toggled_any and one_shot_pulse_light and _accent_light != null:
		var base_energy := _accent_light.light_energy
		var tw := create_tween()
		tw.tween_property(_accent_light, "light_energy", base_energy + 2.6, 0.22)
		tw.tween_property(_accent_light, "light_energy", maxf(base_energy, 0.55), 1.35)

func _animate_breaker_throw(power_off: bool) -> void:
	# 1. Physically slam the red-handled breaker lever down (+56 deg) or snap it back up (-52 deg)
	if _switch_lever_pivot != null and is_instance_valid(_switch_lever_pivot):
		var target_deg := 56.0 if power_off else -52.0
		var ltw := create_tween()
		ltw.tween_property(_switch_lever_pivot, "rotation_degrees:x", target_deg, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# 2. Switch status pilot LED between live green-amber and dark fault crimson
	if _switch_led_mat != null:
		if power_off:
			_switch_led_mat.albedo_color = Color(0.55, 0.10, 0.08)
			_switch_led_mat.emission = Color(0.45, 0.05, 0.04)
			_switch_led_mat.emission_energy_multiplier = 0.45
		else:
			_switch_led_mat.albedo_color = Color(0.45, 1.0, 0.55)
			_switch_led_mat.emission = Color(0.38, 1.0, 0.52)
			_switch_led_mat.emission_energy_multiplier = 2.6

	# 3. Sharp physical chassis rattle on the meter box
	var rtw := create_tween()
	rtw.tween_property(self, "position", _base_pos + Vector3(0.032, -0.018, 0.025), 0.04)
	rtw.tween_property(self, "position", _base_pos + Vector3(-0.024, 0.010, -0.012), 0.045)
	rtw.tween_property(self, "position", _base_pos + Vector3(0.012, -0.006, 0.008), 0.045)
	rtw.tween_property(self, "position", _base_pos, 0.05)

	# 4. Blinding blue-white electrical arc flash bursting across Chotu & the brick wall
	if _arc_flash_light != null and is_instance_valid(_arc_flash_light):
		var ftw := create_tween()
		ftw.tween_property(_arc_flash_light, "light_energy", 6.2, 0.03)
		ftw.tween_property(_arc_flash_light, "light_energy", 1.1, 0.05)
		ftw.tween_property(_arc_flash_light, "light_energy", 4.6, 0.04)
		ftw.tween_property(_arc_flash_light, "light_energy", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _animate_floodlight_power_state(light: Light3D, turn_on: bool) -> void:
	var key := light.get_instance_id()
	if not _light_base_energies.has(key):
		_light_base_energies[key] = maxf(light.light_energy, 1.0)
	var base_e: float = float(_light_base_energies[key])

	var parent_node := light.get_parent()
	var cone_node: Node3D = parent_node.get_node_or_null("VolumetricLanternCone") as Node3D if parent_node else null
	var bulb_node: MeshInstance3D = parent_node.get_node_or_null("BulbVisual") as MeshInstance3D if parent_node else null

	var tw := light.create_tween()
	if not turn_on:
		# Realistic 3-sputter dying tungsten/sodium floodlight sequence before total blackout!
		tw.tween_property(light, "light_energy", base_e * 0.14, 0.06)
		tw.tween_property(light, "light_energy", base_e * 1.15, 0.05)
		tw.tween_property(light, "light_energy", base_e * 0.08, 0.08)
		tw.tween_property(light, "light_energy", base_e * 0.65, 0.05)
		tw.tween_property(light, "light_energy", 0.0, 0.16)
		tw.tween_callback(func() -> void:
			if is_instance_valid(light):
				light.visible = false
				light.light_energy = base_e
			if cone_node != null and is_instance_valid(cone_node):
				cone_node.visible = false
			if bulb_node != null and is_instance_valid(bulb_node) and bulb_node.material_override is StandardMaterial3D:
				(bulb_node.material_override as StandardMaterial3D).emission_energy_multiplier = 0.05
		)
	else:
		light.visible = true
		light.light_energy = 0.0
		if cone_node != null and is_instance_valid(cone_node):
			cone_node.visible = true
		if bulb_node != null and is_instance_valid(bulb_node) and bulb_node.material_override is StandardMaterial3D:
			(bulb_node.material_override as StandardMaterial3D).emission_energy_multiplier = 3.2
		tw.tween_property(light, "light_energy", base_e * 0.72, 0.06)
		tw.tween_property(light, "light_energy", base_e * 0.18, 0.05)
		tw.tween_property(light, "light_energy", base_e, 0.16)

func _animate_knock_shudder() -> void:
	var tw := create_tween()
	tw.tween_property(self, "position", _base_pos + Vector3(0.0, 0.0, -0.025), 0.05)
	tw.tween_property(self, "position", _base_pos + Vector3(0.014, 0.0, 0.015), 0.06)
	tw.tween_property(self, "position", _base_pos, 0.08)

func _spawn_interact_burst() -> void:
	var is_sw := is_wall_switch()
	var burst := GPUParticles3D.new()
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	burst.one_shot = true
	burst.explosiveness = 0.94
	burst.amount = 28 if is_sw else 16
	burst.lifetime = 0.68 if is_sw else 0.55
	burst.position = Vector3(0.0, 0.56 if is_sw else 0.16, 0.40 if is_sw else 0.18)
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.55, 0.85).normalized()
	pm.spread = 72.0 if is_sw else 64.0
	pm.initial_velocity_min = 1.6 if is_sw else 0.45
	pm.initial_velocity_max = 4.4 if is_sw else 1.25
	pm.gravity = Vector3(0.0, -9.2 if is_sw else 0.35, 0.0)
	pm.scale_min = 0.65
	pm.scale_max = 1.35
	pm.color = Color(0.68, 0.88, 1.0) if is_sw else highlight_color
	burst.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.048, 0.048) if is_sw else Vector2(0.04, 0.04)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		var c := Color(0.72, 0.92, 1.0) if is_sw else highlight_color
		sh.set_shader_parameter("tint_color", Vector3(c.r, c.g, c.b))
		sh.set_shader_parameter("opacity", 0.96)
		sh.set_shader_parameter("softness", 2.0)
		sh.set_shader_parameter("hot_core", 0.92 if is_sw else 0.80)
		qm.material = sh
	burst.draw_pass_1 = qm
	add_child(burst)
	burst.emitting = true
	get_tree().create_timer(0.95).timeout.connect(func() -> void:
		if is_instance_valid(burst):
			burst.queue_free()
	)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
