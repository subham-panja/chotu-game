class_name InspectableClueProp
extends Area3D
## Interactive environmental storytelling / utility prop:
## - Hinged Electric Meter Cabinet (animated door open -> snip live copper wire + spark arc -> door close)
## - Clay Diya clues, Shuttered Paan Stall knock checks, Auto-Rickshaw checks.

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
@export var stand_y_offset: float = 0.0
@export var stand_z_offset: float = 0.62

var _activated: bool = false
var _cooldown: float = 0.0
var _accent_light: OmniLight3D
var _meter_door_pivot: Node3D = null
var _wire_intact_node: Node3D = null
var _wire_snipped_node: Node3D = null
var _switch_led_mat: StandardMaterial3D = null
var _arc_flash_light: OmniLight3D = null
var _switch_built: bool = false
var _base_pos: Vector3 = Vector3.ZERO
var _light_base_energies: Dictionary = {}
var _door_open_amount: float = 0.0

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
		return "Cut Meter Wire" if not _activated else "Reconnect Wire"
	if _activated and not inspected_label.is_empty():
		return inspected_label
	return interact_label

func get_meter_stand_world_pos() -> Vector3:
	return global_position + Vector3(0.0, stand_y_offset, stand_z_offset)

func set_meter_door_open(open_t: float) -> void:
	_ensure_switch_visual()
	_door_open_amount = clampf(open_t, 0.0, 1.0)
	if _meter_door_pivot != null and is_instance_valid(_meter_door_pivot):
		# Swing left-hinged sheet-metal door outward (-116 deg around Y) smoothly in lockstep with Chotu's hand!
		_meter_door_pivot.rotation_degrees.y = lerpf(0.0, -116.0, _door_open_amount)

func play_meter_door_sfx(opening: bool) -> void:
	GullyAudioManager.play_sfx(
		"sfx_s1_shutter_creak_oneshot" if opening else "sfx_s2_valve_wheel_turn_oneshot",
		global_position,
		true,
		10.0
	)

func _ensure_switch_visual() -> void:
	if _switch_built or not is_wall_switch():
		return
	_switch_built = true
	_base_pos = position

	# Detailed recessed sheet-metal electric meter cabinet + interior live copper wires + animated hinged door!
	var cabinet := Node3D.new()
	cabinet.name = "MeterCabinetRig"
	cabinet.position = Vector3(0.0, 0.64, 0.30)
	add_child(cabinet)

	var dark_steel := StandardMaterial3D.new()
	dark_steel.albedo_color = Color(0.11, 0.13, 0.15)
	dark_steel.roughness = 0.56
	dark_steel.metallic = 0.62

	var door_steel := StandardMaterial3D.new()
	door_steel.albedo_color = Color(0.24, 0.28, 0.30)
	door_steel.roughness = 0.48
	door_steel.metallic = 0.58

	var copper_mat := StandardMaterial3D.new()
	copper_mat.albedo_color = Color(0.95, 0.52, 0.22)
	copper_mat.metallic = 0.82
	copper_mat.roughness = 0.26
	copper_mat.emission_enabled = true
	copper_mat.emission = Color(1.0, 0.56, 0.18)
	copper_mat.emission_energy_multiplier = 0.95

	var insulation_mat := StandardMaterial3D.new()
	insulation_mat.albedo_color = Color(0.84, 0.16, 0.14)
	insulation_mat.roughness = 0.42

	var ceramic_mat := StandardMaterial3D.new()
	ceramic_mat.albedo_color = Color(0.84, 0.80, 0.72)
	ceramic_mat.roughness = 0.36

	# Recessed backplate inside the meter box
	var backplate := MeshInstance3D.new()
	backplate.name = "MeterInteriorBack"
	backplate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bp_box := BoxMesh.new()
	bp_box.size = Vector3(0.42, 0.54, 0.04)
	backplate.mesh = bp_box
	backplate.position = Vector3(0.0, 0.0, 0.0)
	backplate.material_override = dark_steel
	cabinet.add_child(backplate)

	# Side frame walls creating real recessed box depth
	for sx in [-0.20, 0.20]:
		var side := MeshInstance3D.new()
		side.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sb := BoxMesh.new()
		sb.size = Vector3(0.03, 0.54, 0.12)
		side.mesh = sb
		side.position = Vector3(sx, 0.0, 0.05)
		side.material_override = dark_steel
		cabinet.add_child(side)
	for sy in [-0.26, 0.26]:
		var cap := MeshInstance3D.new()
		cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cb := BoxMesh.new()
		cb.size = Vector3(0.42, 0.03, 0.12)
		cap.mesh = cb
		cap.position = Vector3(0.0, sy, 0.05)
		cap.material_override = dark_steel
		cabinet.add_child(cap)

	# Two porcelain fuse blocks inside the open bay
	for fy in [-0.14, 0.14]:
		var fuse := MeshInstance3D.new()
		fuse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fbox := BoxMesh.new()
		fbox.size = Vector3(0.16, 0.075, 0.065)
		fuse.mesh = fbox
		fuse.position = Vector3(0.02, fy, 0.045)
		fuse.material_override = ceramic_mat
		cabinet.add_child(fuse)

	# Status pilot lamp visible inside & through small peephole on door
	var led := MeshInstance3D.new()
	led.name = "SwitchStatusLed"
	led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var led_sph := SphereMesh.new()
	led_sph.radius = 0.030
	led_sph.height = 0.060
	led.mesh = led_sph
	led.position = Vector3(-0.11, 0.17, 0.05)
	_switch_led_mat = StandardMaterial3D.new()
	_switch_led_mat.albedo_color = Color(0.45, 1.0, 0.55)
	_switch_led_mat.emission_enabled = true
	_switch_led_mat.emission = Color(0.38, 1.0, 0.52)
	_switch_led_mat.emission_energy_multiplier = 2.6
	led.material_override = _switch_led_mat
	cabinet.add_child(led)

	# INTACT LIVE COPPER POWER WIRE connecting top & bottom porcelain fuse terminals!
	_wire_intact_node = Node3D.new()
	_wire_intact_node.name = "LiveWireIntact"
	var w_main := MeshInstance3D.new()
	w_main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wcyl := CylinderMesh.new()
	wcyl.top_radius = 0.015
	wcyl.bottom_radius = 0.015
	wcyl.height = 0.28
	w_main.mesh = wcyl
	w_main.position = Vector3(0.02, 0.0, 0.075)
	w_main.material_override = copper_mat
	_wire_intact_node.add_child(w_main)

	var w_red := MeshInstance3D.new()
	w_red.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rcyl := CylinderMesh.new()
	rcyl.top_radius = 0.013
	rcyl.bottom_radius = 0.013
	rcyl.height = 0.26
	w_red.mesh = rcyl
	w_red.position = Vector3(0.075, 0.0, 0.065)
	w_red.rotation_degrees = Vector3(0.0, 0.0, 7.0)
	w_red.material_override = insulation_mat
	_wire_intact_node.add_child(w_red)
	cabinet.add_child(_wire_intact_node)

	# SNIPPED WIRE STUBS (revealed the exact frame Chotu cuts/yanks the live wire!)
	_wire_snipped_node = Node3D.new()
	_wire_snipped_node.name = "LiveWireSnipped"
	_wire_snipped_node.visible = false
	var stub_top := MeshInstance3D.new()
	stub_top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var st_cyl := CylinderMesh.new()
	st_cyl.top_radius = 0.014
	st_cyl.bottom_radius = 0.012
	st_cyl.height = 0.09
	stub_top.mesh = st_cyl
	stub_top.position = Vector3(0.04, 0.09, 0.085)
	stub_top.rotation_degrees = Vector3(18.0, 0.0, -26.0)
	stub_top.material_override = copper_mat
	_wire_snipped_node.add_child(stub_top)

	var stub_bot := MeshInstance3D.new()
	stub_bot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sb_cyl := CylinderMesh.new()
	sb_cyl.top_radius = 0.012
	sb_cyl.bottom_radius = 0.014
	sb_cyl.height = 0.09
	stub_bot.mesh = sb_cyl
	stub_bot.position = Vector3(0.00, -0.09, 0.088)
	stub_bot.rotation_degrees = Vector3(-22.0, 0.0, 22.0)
	stub_bot.material_override = copper_mat
	_wire_snipped_node.add_child(stub_bot)
	cabinet.add_child(_wire_snipped_node)

	# REAL LEFT-HINGED SHEET-METAL DOOR PIVOT (swings open -116 deg -> closed 0 deg!)
	_meter_door_pivot = Node3D.new()
	_meter_door_pivot.name = "MeterDoorPivot"
	_meter_door_pivot.position = Vector3(-0.20, 0.0, 0.11)
	cabinet.add_child(_meter_door_pivot)

	var door_panel := MeshInstance3D.new()
	door_panel.name = "MeterDoorPanel"
	door_panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dp_box := BoxMesh.new()
	dp_box.size = Vector3(0.41, 0.52, 0.024)
	door_panel.mesh = dp_box
	door_panel.position = Vector3(0.20, 0.0, 0.012)
	door_panel.material_override = door_steel
	_meter_door_pivot.add_child(door_panel)

	# Warning amber stripe on exterior door face
	var stripe := MeshInstance3D.new()
	stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var st_box := BoxMesh.new()
	st_box.size = Vector3(0.22, 0.06, 0.008)
	stripe.mesh = st_box
	stripe.position = Vector3(0.20, 0.14, 0.026)
	var st_mat := StandardMaterial3D.new()
	st_mat.albedo_color = Color(0.92, 0.64, 0.14)
	st_mat.roughness = 0.45
	stripe.material_override = st_mat
	_meter_door_pivot.add_child(stripe)

	# Tactile brass/iron door latch handle on right edge of hinged door
	var latch := MeshInstance3D.new()
	latch.name = "MeterDoorHandle"
	latch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lh_box := BoxMesh.new()
	lh_box.size = Vector3(0.032, 0.12, 0.045)
	latch.mesh = lh_box
	latch.position = Vector3(0.36, -0.02, 0.036)
	var lh_mat := StandardMaterial3D.new()
	lh_mat.albedo_color = Color(0.78, 0.20, 0.14)
	lh_mat.roughness = 0.36
	lh_mat.metallic = 0.45
	latch.material_override = lh_mat
	_meter_door_pivot.add_child(latch)

	# Electric arc flash OmniLight (fires intensely on wire cut)
	_arc_flash_light = OmniLight3D.new()
	_arc_flash_light.name = "ArcFlashLight"
	_arc_flash_light.position = Vector3(0.02, 0.02, 0.24)
	_arc_flash_light.light_color = Color(0.58, 0.86, 1.0)
	_arc_flash_light.light_energy = 0.0
	_arc_flash_light.omni_range = 8.0
	_arc_flash_light.shadow_enabled = false
	cabinet.add_child(_arc_flash_light)

func interact_hold(_player: Node, _delta: float) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 1.65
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
		_animate_wire_cut_flash(_activated)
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

func _animate_wire_cut_flash(power_off: bool) -> void:
	# 1. Swap live copper wire visually to snipped separated ends (or reconnected)
	if _wire_intact_node != null and is_instance_valid(_wire_intact_node):
		_wire_intact_node.visible = not power_off
	if _wire_snipped_node != null and is_instance_valid(_wire_snipped_node):
		_wire_snipped_node.visible = power_off

	# 2. Switch status pilot LED between live green and dead crimson
	if _switch_led_mat != null:
		if power_off:
			_switch_led_mat.albedo_color = Color(0.55, 0.10, 0.08)
			_switch_led_mat.emission = Color(0.45, 0.05, 0.04)
			_switch_led_mat.emission_energy_multiplier = 0.35
		else:
			_switch_led_mat.albedo_color = Color(0.45, 1.0, 0.55)
			_switch_led_mat.emission = Color(0.38, 1.0, 0.52)
			_switch_led_mat.emission_energy_multiplier = 2.6

	# 3. Sharp physical chassis rattle on the meter box when wire snaps
	var rtw := create_tween()
	rtw.tween_property(self, "position", _base_pos + Vector3(0.028, -0.015, 0.020), 0.04)
	rtw.tween_property(self, "position", _base_pos + Vector3(-0.020, 0.010, -0.010), 0.045)
	rtw.tween_property(self, "position", _base_pos, 0.05)

	# 4. Blinding blue-white electrical arc flash bursting across Chotu & the brick wall
	if _arc_flash_light != null and is_instance_valid(_arc_flash_light):
		var ftw := create_tween()
		ftw.tween_property(_arc_flash_light, "light_energy", 6.4, 0.03)
		ftw.tween_property(_arc_flash_light, "light_energy", 1.2, 0.05)
		ftw.tween_property(_arc_flash_light, "light_energy", 4.8, 0.04)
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
	burst.amount = 28 if is_sw else 14
	burst.lifetime = 0.68 if is_sw else 0.55
	burst.position = Vector3(0.0, 0.64 if is_sw else 0.16, 0.42 if is_sw else 0.18)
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
