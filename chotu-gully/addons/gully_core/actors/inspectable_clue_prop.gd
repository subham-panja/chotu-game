class_name InspectableClueProp
extends Area3D
## Interactive environmental storytelling / utility prop:
## - Electric Meter Box (uses ONLY the real GLB asset + a flush GLB-textured hinged front door +
##   weathered Wooden Ladder mounted beneath so Chotu climbs the ladder, opens the GLB door,
##   cuts the live wire with sparks, closes the door, and climbs cleanly back down!)
## - Clay Diya clues, Shuttered Paan Stall knock checks, Brass Scale clues.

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
@export var floor_y: float = 0.0
@export var stand_y_offset: float = 0.0
@export var stand_z_offset: float = 0.56

var _activated: bool = false
var _cooldown: float = 0.0
var _accent_light: OmniLight3D
var _meter_door_pivot: Node3D = null
var _interior_bay: Node3D = null
var _wire_intact_node: Node3D = null
var _wire_snipped_node: Node3D = null
var _arc_flash_light: OmniLight3D = null
var _ladder_rig: Node3D = null
var _switch_built: bool = false
var _base_pos: Vector3 = Vector3.ZERO
var _light_base_energies: Dictionary = {}
var _door_open_amount: float = 0.0
var _glb_door_center_y: float = 0.72
var _glb_front_z: float = 0.24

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
	return low.contains("stall") or low.contains("check") or low.contains("knock")

func get_interact_label() -> String:
	if is_wall_switch():
		if _activated and not inspected_label.is_empty():
			return inspected_label
		return "Climb & Cut Wire" if not _activated else "Climb & Reconnect"
	if _activated and not inspected_label.is_empty():
		return inspected_label
	return interact_label

func needs_climb_for_player(player_y: float) -> bool:
	if not is_wall_switch():
		return false
	return (global_position.y + _glb_door_center_y - player_y) > 0.72

func get_ladder_base_pos(player_y: float) -> Vector3:
	return Vector3(global_position.x, player_y, global_position.z + _glb_front_z + 0.34)

func get_ladder_top_pos() -> Vector3:
	# Position Chotu's shoulders cleanly aligned with the real GLB meter box door!
	var climb_y := maxf(floor_y + 0.14, global_position.y + _glb_door_center_y - 0.50)
	return Vector3(global_position.x, climb_y, global_position.z + _glb_front_z + 0.28)

func get_meter_stand_world_pos() -> Vector3:
	return get_ladder_top_pos()

# Exact verified GLB-local door bounds & right hinge of s02_delhi_electric_meter_box_34.glb
const METER_GLB_DOOR_MIN := Vector3(-0.22, -0.46, 0.092)
const METER_GLB_DOOR_MAX := Vector3(0.42, 0.52, 0.40)
const METER_GLB_HINGE_LOCAL := Vector3(0.366, 0.036, 0.113)
const METER_GLB_REST_OPEN_DEG := 17.3  # GLB door is sculpted 17.3 deg ajar; -17.3 deg closes it flush!
const METER_GLB_SWING_OPEN_DEG := 88.0 # Swings 105.3 deg wide open from closed (-17.3 -> +88.0)

func set_meter_door_open(open_t: float) -> void:
	_ensure_switch_visual()
	_door_open_amount = clampf(open_t, 0.0, 1.0)
	if _meter_door_pivot != null and is_instance_valid(_meter_door_pivot):
		# Swing the REAL split GLB front door smoothly on its authentic right-edge hinges:
		# closed (-17.3 deg flush against real cabinet) -> wide open (+88.0 deg revealing real GLB interior!)
		_meter_door_pivot.rotation_degrees.y = lerpf(-METER_GLB_REST_OPEN_DEG, METER_GLB_SWING_OPEN_DEG, _door_open_amount)
	if _interior_bay != null and is_instance_valid(_interior_bay):
		# Reveal cuttable live copper wire inside the real GLB recessed meter cavity as door swings open!
		_interior_bay.visible = _door_open_amount > 0.06

func play_meter_door_sfx(opening: bool) -> void:
	GullyAudioManager.play_sfx(
		"sfx_s1_shutter_creak_oneshot" if opening else "sfx_s2_valve_wheel_turn_oneshot",
		global_position,
		true,
		10.0
	)

func _find_first_mesh_instance(root: Node) -> MeshInstance3D:
	if root is MeshInstance3D and (root as MeshInstance3D).mesh != null:
		return root as MeshInstance3D
	for c in root.get_children():
		var found := _find_first_mesh_instance(c)
		if found != null:
			return found
	return null

func _ensure_switch_visual() -> void:
	if _switch_built or not is_wall_switch():
		return
	_switch_built = true
	_base_pos = position

	# Split the REAL mounted s02_delhi_electric_meter_box_34.glb mesh directly into:
	# 1) Stationary GLB cabinet (with conduits + real recessed interior dials at Z <= 0.092)
	# 2) Hinged REAL GLB front door (3,071 original UV-mapped GLB triangles with yellow warning triangle!)
	# ZERO coded BoxMesh door panels!
	var mount := get_node_or_null("ModelMount") as Node3D
	var aabb := AABB(Vector3(-0.28, 0.0, -0.24), Vector3(0.56, 1.42, 0.48))
	var glb_mi: MeshInstance3D = null
	if mount != null:
		var measured := GlbAssetLoader.compute_local_aabb(mount)
		if measured.size.y > 0.20:
			aabb = measured
		glb_mi = _find_first_mesh_instance(mount)

	_glb_door_center_y = aabb.position.y + aabb.size.y * 0.52
	_glb_front_z = aabb.end.z

	var door_h := clampf(aabb.size.y * 0.44, 0.42, 0.72)
	var wire_z := _glb_front_z * 0.34

	if glb_mi != null:
		var split := GlbAssetLoader.split_mesh_by_bounds(
			glb_mi,
			METER_GLB_DOOR_MIN,
			METER_GLB_DOOR_MAX,
			METER_GLB_HINGE_LOCAL
		)
		var body_mesh: ArrayMesh = split["body_mesh"]
		var part_mesh: ArrayMesh = split["part_mesh"]
		var shared_mat: Material = split["material"]
		if body_mesh != null and part_mesh != null and int(split["part_tris"]) > 50:
			# Replace original static GLB mesh with the stationary cabinet body mesh
			glb_mi.mesh = body_mesh
			if shared_mat != null:
				glb_mi.set_surface_override_material(0, shared_mat)

			# Mount the REAL split GLB door mesh on its exact right hinge in glb_mi's local space!
			_meter_door_pivot = Node3D.new()
			_meter_door_pivot.name = "GlbMeterDoorPivot"
			_meter_door_pivot.position = METER_GLB_HINGE_LOCAL
			_meter_door_pivot.rotation_degrees.y = -METER_GLB_REST_OPEN_DEG # Start cleanly closed!
			glb_mi.add_child(_meter_door_pivot)

			var door_mi := MeshInstance3D.new()
			door_mi.name = "GlbMeterDoorMesh"
			door_mi.mesh = part_mesh
			if shared_mat != null:
				door_mi.set_surface_override_material(0, shared_mat)
			_meter_door_pivot.add_child(door_mi)

			# Align wire cavity & door height directly with the scaled GLB interior plane (Z = +0.088 in GLB local)
			var to_self := global_transform.affine_inverse() * glb_mi.global_transform
			var interior_local := to_self * Vector3(0.02, 0.04, 0.086)
			_glb_door_center_y = interior_local.y
			wire_z = interior_local.z

	# 2. Live cuttable copper + red wires mounted INSIDE the real GLB recessed cabinet cavity
	_interior_bay = Node3D.new()
	_interior_bay.name = "GlbMeterInteriorBay"
	_interior_bay.position = Vector3(0.0, _glb_door_center_y, wire_z)
	_interior_bay.visible = false
	add_child(_interior_bay)

	var copper_mat := StandardMaterial3D.new()
	copper_mat.albedo_color = Color(0.95, 0.52, 0.22)
	copper_mat.metallic = 0.82
	copper_mat.roughness = 0.28
	copper_mat.emission_enabled = true
	copper_mat.emission = Color(1.0, 0.56, 0.18)
	copper_mat.emission_energy_multiplier = 0.95

	var red_wire_mat := StandardMaterial3D.new()
	red_wire_mat.albedo_color = Color(0.84, 0.16, 0.14)
	red_wire_mat.roughness = 0.44

	_wire_intact_node = Node3D.new()
	_wire_intact_node.name = "LiveWireIntact"
	var w_main := MeshInstance3D.new()
	w_main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wcyl := CylinderMesh.new()
	wcyl.top_radius = 0.011
	wcyl.bottom_radius = 0.011
	wcyl.height = door_h * 0.56
	w_main.mesh = wcyl
	w_main.position = Vector3(-0.02, 0.0, 0.014)
	w_main.material_override = copper_mat
	_wire_intact_node.add_child(w_main)

	var w_red := MeshInstance3D.new()
	w_red.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rcyl := CylinderMesh.new()
	rcyl.top_radius = 0.009
	rcyl.bottom_radius = 0.009
	rcyl.height = door_h * 0.52
	w_red.mesh = rcyl
	w_red.position = Vector3(0.04, 0.0, 0.012)
	w_red.rotation_degrees = Vector3(0.0, 0.0, 6.0)
	w_red.material_override = red_wire_mat
	_wire_intact_node.add_child(w_red)
	_interior_bay.add_child(_wire_intact_node)

	_wire_snipped_node = Node3D.new()
	_wire_snipped_node.name = "LiveWireSnipped"
	_wire_snipped_node.visible = false
	for side_y in [-1.0, 1.0]:
		var stub := MeshInstance3D.new()
		stub.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var scyl := CylinderMesh.new()
		scyl.top_radius = 0.010
		scyl.bottom_radius = 0.010
		scyl.height = door_h * 0.20
		stub.mesh = scyl
		stub.position = Vector3(-0.01, side_y * door_h * 0.20, 0.020)
		stub.rotation_degrees = Vector3(side_y * 20.0, 0.0, -side_y * 24.0)
		stub.material_override = copper_mat
		_wire_snipped_node.add_child(stub)
	_interior_bay.add_child(_wire_snipped_node)

	# Electrical arc flash OmniLight (fires ONLY on wire cut burst!)
	_arc_flash_light = OmniLight3D.new()
	_arc_flash_light.name = "ArcFlashLight"
	_arc_flash_light.position = Vector3(0.0, _glb_door_center_y, _glb_front_z + 0.24)
	_arc_flash_light.light_color = Color(0.58, 0.86, 1.0)
	_arc_flash_light.light_energy = 0.0
	_arc_flash_light.omni_range = 7.5
	_arc_flash_light.shadow_enabled = false
	add_child(_arc_flash_light)

	# 3. Weathered Wooden Ladder anchored beneath the meter box down to floor_y (like the steam valve rungs!)
	_build_wooden_ladder()

func _build_wooden_ladder() -> void:
	if _ladder_rig != null:
		return
	var top_local_y := _glb_door_center_y - 0.14
	var bot_local_y := floor_y - global_position.y
	var ladder_h := maxf(top_local_y - bot_local_y, 0.95)

	_ladder_rig = Node3D.new()
	_ladder_rig.name = "WoodenMeterLadder"
	_ladder_rig.position = Vector3(0.0, bot_local_y, _glb_front_z + 0.14)
	add_child(_ladder_rig)

	var wood_rail_mat := StandardMaterial3D.new()
	wood_rail_mat.albedo_color = Color(0.32, 0.21, 0.13)
	wood_rail_mat.roughness = 0.86
	wood_rail_mat.metallic = 0.04

	var wood_rung_mat := StandardMaterial3D.new()
	wood_rung_mat.albedo_color = Color(0.38, 0.26, 0.16)
	wood_rung_mat.roughness = 0.82
	wood_rung_mat.metallic = 0.04

	var rail_spacing := 0.24
	var lean_rad := deg_to_rad(-8.0) # Bottom leans slightly out toward +Z on the wet cobbles

	# Left & Right weathered timber ladder side rails
	for sx in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		rail.name = "LadderRail_%s" % ("L" if sx < 0.0 else "R")
		var rbox := BoxMesh.new()
		rbox.size = Vector3(0.052, ladder_h, 0.068)
		rail.mesh = rbox
		rail.position = Vector3(sx * rail_spacing, ladder_h * 0.5, 0.06)
		rail.rotation.x = lean_rad
		rail.material_override = wood_rail_mat
		_ladder_rig.add_child(rail)

	# Horizontal wooden climbing rungs spaced every 0.26m
	var rung_step := 0.26
	var rung_count := maxi(3, int(floor((ladder_h - 0.18) / rung_step)))
	for i in range(rung_count):
		var ry := 0.22 + float(i) * rung_step
		var frac := clampf(ry / maxf(ladder_h, 0.01), 0.0, 1.0)
		var rz := lerpf(0.14, -0.02, frac)
		var rung := MeshInstance3D.new()
		rung.name = "LadderRung_%02d" % i
		var rcyl := CylinderMesh.new()
		rcyl.top_radius = 0.024
		rcyl.bottom_radius = 0.024
		rcyl.height = rail_spacing * 2.0 + 0.04
		rung.mesh = rcyl
		rung.position = Vector3(0.0, ry, rz)
		rung.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		rung.material_override = wood_rung_mat
		_ladder_rig.add_child(rung)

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
		GullyEventBus.camera_trauma_requested.emit(minf(trauma_amount, 0.08), global_position)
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
		tw.tween_property(_accent_light, "light_energy", base_energy + 2.2, 0.22)
		tw.tween_property(_accent_light, "light_energy", maxf(base_energy, 0.55), 1.35)

func _animate_wire_cut_flash(power_off: bool) -> void:
	if _wire_intact_node != null and is_instance_valid(_wire_intact_node):
		_wire_intact_node.visible = not power_off
	if _wire_snipped_node != null and is_instance_valid(_wire_snipped_node):
		_wire_snipped_node.visible = power_off

	var rtw := create_tween()
	rtw.tween_property(self, "position", _base_pos + Vector3(0.022, -0.012, 0.016), 0.04)
	rtw.tween_property(self, "position", _base_pos + Vector3(-0.016, 0.008, -0.008), 0.045)
	rtw.tween_property(self, "position", _base_pos, 0.05)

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
	if not is_sw:
		return # Sparks ONLY burst when actually cutting a live electric meter wire (zero stray particles!)
	var burst := GPUParticles3D.new()
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	burst.one_shot = true
	burst.explosiveness = 0.94
	burst.amount = 26
	burst.lifetime = 0.65
	burst.position = Vector3(0.0, _glb_door_center_y, _glb_front_z + 0.14)
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.55, 0.85).normalized()
	pm.spread = 70.0
	pm.initial_velocity_min = 1.6
	pm.initial_velocity_max = 4.2
	pm.gravity = Vector3(0.0, -9.2, 0.0)
	pm.scale_min = 0.65
	pm.scale_max = 1.30
	pm.color = Color(0.68, 0.88, 1.0)
	burst.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.045, 0.045)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(0.72, 0.92, 1.0))
		sh.set_shader_parameter("opacity", 0.96)
		sh.set_shader_parameter("softness", 2.0)
		sh.set_shader_parameter("hot_core", 0.92)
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
