class_name GrayboxStageFactory
extends Node
## Programmatic Graybox World Builder for all 10 Act I Stages + Mechanics Gym.
## Every static prop, obstacle, platform, and landmark creates a `ModelMount` child tagged with
## `metadata/glb_slot` so future .glb models attach cleanly without altering collision geometry.

static func setup_monsoon_environment(root: Node3D) -> DirectionalLight3D:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.051, 0.086, 0.145)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.118, 0.169, 0.259)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.12
	env.fog_enabled = true
	env.fog_light_color = Color(0.055, 0.086, 0.141)
	env.fog_density = 0.014
	env.glow_enabled = true
	env.glow_intensity = 0.65
	env.glow_bloom = 0.18

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	root.add_child(world_env)

	var moon := DirectionalLight3D.new()
	moon.name = "Moonlight"
	moon.light_color = Color(0.29, 0.396, 0.58)
	moon.light_energy = 0.65
	moon.shadow_enabled = true
	moon.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
	root.add_child(moon)

	var storm := ThunderstormController.new()
	storm.name = "ThunderstormController"
	root.add_child(storm)
	storm.moonlight_path = storm.get_path_to(moon)
	return moon

static func add_solid_box(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size: Vector3,
	color: Color,
	glb_slot: String = "",
	use_wet_shader: bool = false
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 2
	body.position = pos

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)

	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "GrayboxMesh"
	var bm := BoxMesh.new()
	bm.size = size
	mesh_inst.mesh = bm
	if use_wet_shader and ResourceLoader.exists("res://game/assets/vfx/wet_walkway_water.gdshader"):
		var smat := ShaderMaterial.new()
		smat.shader = load("res://game/assets/vfx/wet_walkway_water.gdshader")
		smat.set_shader_parameter("base_color", color)
		mesh_inst.material_override = smat
	else:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.72
		mesh_inst.material_override = mat
	body.add_child(mesh_inst)

	if not glb_slot.is_empty():
		var mount := Node3D.new()
		mount.name = "ModelMount"
		mount.set_meta("glb_slot", glb_slot)
		body.add_child(mount)

	parent.add_child(body)
	return body

static func add_decor_box(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	size: Vector3,
	color: Color,
	glb_slot: String = "",
	emissive: bool = false
) -> Node3D:
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = pos

	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "GrayboxMesh"
	var bm := BoxMesh.new()
	bm.size = size
	mesh_inst.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.68
	if emissive:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 2.4
	mesh_inst.material_override = mat
	holder.add_child(mesh_inst)

	if not glb_slot.is_empty():
		var mount := Node3D.new()
		mount.name = "ModelMount"
		mount.set_meta("glb_slot", glb_slot)
		holder.add_child(mount)

	parent.add_child(holder)
	return holder

static func add_crawlspace(
	parent: Node3D,
	node_name: String,
	center_x: float,
	floor_y: float,
	width_x: float,
	clearance_y: float,
	roof_h: float,
	color: Color,
	glb_slot: String,
	entry_sfx: String = ""
) -> void:
	# Upper solid obstacle blocking standing capsule (1.0u) while admitting crouch (0.55u)
	add_solid_box(
		parent,
		node_name + "_Roof",
		Vector3(center_x, floor_y + clearance_y + roof_h * 0.5, 0.0),
		Vector3(width_x, roof_h, 2.2),
		color,
		glb_slot
	)
	var zone := CrawlspaceZone.new()
	zone.name = node_name + "_Zone"
	zone.entry_sfx_id = entry_sfx
	zone.position = Vector3(center_x, floor_y + clearance_y * 0.5, 0.0)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width_x, clearance_y, 2.0)
	col.shape = box
	zone.add_child(col)
	parent.add_child(zone)

static func add_puddle(parent: Node3D, node_name: String, center_x: float, floor_y: float, width_x: float) -> void:
	var zone := PuddleZone.new()
	zone.name = node_name
	zone.position = Vector3(center_x, floor_y + 0.08, 0.0)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width_x, 0.22, 1.8)
	col.shape = box
	zone.add_child(col)

	var mesh := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(width_x, 0.03, 1.5)
	mesh.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.16, 0.26, 0.72)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.06
	mesh.material_override = mat
	zone.add_child(mesh)
	parent.add_child(zone)

static func add_checkpoint(parent: Node3D, cp_id: String, stage_id: int, pos: Vector3) -> void:
	var cp := CheckpointZone.new()
	cp.name = cp_id
	cp.checkpoint_id = cp_id
	cp.stage_id = stage_id
	cp.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.5, 3.0, 2.4)
	col.shape = box
	cp.add_child(col)
	parent.add_child(cp)

static func add_kill_pit(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, cause: StringName) -> void:
	var pit := KillPitZone.new()
	pit.name = node_name
	pit.cause_tag = cause
	pit.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	pit.add_child(col)

	var water := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(size.x, 0.15, size.z)
	water.mesh = bm
	if ResourceLoader.exists("res://game/assets/vfx/gutter_torrent_water.gdshader"):
		var smat := ShaderMaterial.new()
		smat.shader = load("res://game/assets/vfx/gutter_torrent_water.gdshader")
		water.material_override = smat
	pit.add_child(water)
	parent.add_child(pit)

static func add_push_crate(parent: Node3D, node_name: String, pos: Vector3, min_x: float, max_x: float) -> InteractableProp:
	var crate := InteractableProp.new()
	crate.name = node_name
	crate.position = pos
	crate.min_x_limit = min_x
	crate.max_x_limit = max_x
	crate.mass = 12.0

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.1, 1.1, 1.1)
	col.shape = box
	crate.add_child(col)

	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.1, 1.1, 1.1)
	mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.31, 0.19)
	mesh.material_override = mat
	crate.add_child(mesh)

	var mount := Node3D.new()
	mount.name = "ModelMount"
	mount.set_meta("glb_slot", "res://game/assets/models/act1/stage2/push_crate.glb")
	crate.add_child(mount)

	parent.add_child(crate)
	return crate

static func add_steam_and_valve(parent: Node3D, steam_pos: Vector3, valve_pos: Vector3, continuous: bool) -> void:
	var hazard := SteamHazard.new()
	hazard.name = "SteamHazard"
	hazard.is_continuous = continuous
	hazard.position = steam_pos
	var hcol := CollisionShape3D.new()
	var hbox := BoxShape3D.new()
	hbox.size = Vector3(1.8, 2.6, 1.8)
	hcol.shape = hbox
	hazard.add_child(hcol)

	var sv := MeshInstance3D.new()
	sv.name = "SteamVisual"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.72
	cyl.height = 2.6
	sv.mesh = cyl
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.86, 0.91, 0.96, 0.55)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sv.material_override = smat
	hazard.add_child(sv)
	parent.add_child(hazard)

	var valve := SteamValve.new()
	valve.name = "SteamValve"
	valve.position = valve_pos
	var vcol := CollisionShape3D.new()
	var vbox := BoxShape3D.new()
	vbox.size = Vector3(1.5, 1.6, 1.6)
	vcol.shape = vbox
	valve.add_child(vcol)

	var wheel := MeshInstance3D.new()
	wheel.name = "WheelVisual"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.14
	torus.outer_radius = 0.28
	wheel.mesh = torus
	wheel.rotation_degrees = Vector3(90, 0, 0)
	var vmat := StandardMaterial3D.new()
	vmat.albedo_color = Color(0.76, 0.2, 0.16)
	wheel.material_override = vmat
	valve.add_child(wheel)
	parent.add_child(valve)
	valve.target_hazard_path = valve.get_path_to(hazard)

static func add_climbable(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, label: String, glb_slot: String) -> void:
	var cable := ClimbableCable.new()
	cable.name = node_name
	cable.label = label
	cable.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	cable.add_child(col)

	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(minf(size.x, 0.3), size.y, 0.3)
	mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.28, 0.32, 0.36)
	mesh.material_override = mat
	cable.add_child(mesh)

	var mount := Node3D.new()
	mount.name = "ModelMount"
	mount.set_meta("glb_slot", glb_slot)
	cable.add_child(mount)
	parent.add_child(cable)

static func add_exit_portal(parent: Node3D, stage_id: int, pos: Vector3) -> void:
	var portal := StageExitZone.new()
	portal.name = "StageExitPortal"
	portal.completed_stage_id = stage_id
	portal.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.2, 4.0, 2.4)
	col.shape = box
	portal.add_child(col)

	var glow := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.35, 3.2, 1.8)
	glow.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.68, 0.26, 0.45)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.62, 0.18)
	mat.emission_energy_multiplier = 1.6
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.material_override = mat
	portal.add_child(glow)
	parent.add_child(portal)

static func add_backdrop_walls(parent: Node3D, start_x: float, end_x: float, base_y: float, tint: Color) -> void:
	var x := start_x
	var idx := 0
	while x < end_x:
		add_decor_box(
			parent,
			"LakhoriWall_%02d" % idx,
			Vector3(x + 6.0, base_y + 4.5, -2.6),
			Vector3(11.6, 10.0, 0.8),
			tint,
			"res://game/assets/models/act1/stage1/lakhori_wall_brick.glb"
		)
		x += 12.0
		idx += 1
	# Distant Golden Haveli Beacon North Star
	add_decor_box(
		parent,
		"HaveliBeaconWindow",
		Vector3(end_x - 10.0, base_y + 22.0, -38.0),
		Vector3(3.4, 5.0, 1.2),
		Color(1.0, 0.67, 0.27),
		"res://game/assets/models/act1/stage1/haveli_beacon.glb",
		true
	)
