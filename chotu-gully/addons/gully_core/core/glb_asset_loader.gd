class_name GlbAssetLoader
extends Object
## Runtime GLB loader, AABB auto-grounder, and AI-GLB unlit-emissive -> lit PBR material converter
## for Chotu: Gully of Shadows (Godot 4.8 Forward+ + Jolt Physics).

static var _scene_cache: Dictionary = {}
static var _clipped_mesh_cache: Dictionary = {}

## Cross-stage real GLB mapping: whenever a Stage 03-10 GLB is not yet present on disk,
## seamlessly substitute the closest architectural/prop GLB from the verified Stage 01/02 library
## so ZERO graybox placeholder cubes appear anywhere in the game!
const CROSS_STAGE_FALLBACKS := {
	"res://assets/stage03/s03_chai_stall_counter_34.glb": "res://assets/stage02/s02_retaining_wall_ledge_34.glb",
	"res://assets/stage03/s03_brass_samovar_boiler_34.glb": "res://assets/stage01/s01_shuttered_paan_stall_34.glb",
	"res://assets/stage03/s03_charcoal_angithi_brazier_34.glb": "res://assets/stage01/s01_extinguished_clay_diya_clue_34.glb",
	"res://assets/stage03/s03_cracked_giant_kulhad_alcove_34.glb": "res://assets/stage02/s02_overturned_veg_crate_34.glb",
	"res://assets/stage03/s03_stacked_steel_tumblers_34.glb": "res://assets/stage02/s02_scrap_tire_stack_34.glb",
	"res://assets/stage03/s03_aluminum_chai_kettle_34.glb": "res://assets/stage02/s02_raddi_push_crate_34.glb",
	"res://assets/stage03/s03_kulhad_step_platforms_34.glb": "res://assets/stage01/s01_mossy_stone_steps_34.glb",
	"res://assets/stage03/s03_parle_biscuit_jar_row_34.glb": "res://assets/stage01/s01_jute_sacks_34.glb",
	"res://assets/stage03/s03_red_steam_valve_34.glb": "res://assets/stage02/s02_delhi_electric_meter_box_34.glb",
	"res://assets/stage03/s03_tilted_metal_tea_tray_34.glb": "res://assets/stage01/s01_fallen_teal_shutter_34.glb",
	"res://assets/stage04/s04_halwai_marble_slab_34.glb": "res://assets/stage01/s01_wet_cobble_gutter_slab_34.glb",
	"res://assets/stage04/s04_hanging_spice_sacks_34.glb": "res://assets/stage01/s01_jute_sacks_34.glb",
	"res://assets/stage04/s04_halwai_iron_kadhai_34.glb": "res://assets/stage02/s02_scrap_tire_stack_34.glb",
	"res://assets/stage04/s04_copper_milk_cauldron_34.glb": "res://assets/stage02/s02_raddi_push_crate_34.glb",
	"res://assets/stage04/s04_glass_candy_jars_34.glb": "res://assets/stage02/s02_overturned_veg_crate_34.glb",
	"res://assets/stage04/s04_spice_shelf_unit_34.glb": "res://assets/stage01/s01_shuttered_paan_stall_34.glb",
	"res://assets/stage04/s04_open_turmeric_sack_34.glb": "res://assets/stage01/s01_jute_sacks_34.glb",
	"res://assets/stage04/s04_brass_weighing_scale_34.glb": "res://assets/stage01/s01_extinguished_clay_diya_clue_34.glb",
	"res://assets/stage04/s04_painted_halwai_signboard_34.glb": "res://assets/stage01/s01_fallen_teal_shutter_34.glb",
	"res://assets/stage04/s04_brass_thali_stack_34.glb": "res://assets/stage02/s02_raddi_push_crate_34.glb",
}

static func resolve_glb_path(res_path: String) -> String:
	if res_path.is_empty():
		return ""
	if ResourceLoader.exists(res_path):
		return res_path
	if CROSS_STAGE_FALLBACKS.has(res_path):
		var fb := String(CROSS_STAGE_FALLBACKS[res_path])
		if ResourceLoader.exists(fb):
			return fb
	return ""

static func exists_or_fallback(res_path: String) -> bool:
	return not resolve_glb_path(res_path).is_empty()

static func load_scene(res_path: String) -> PackedScene:
	var resolved := resolve_glb_path(res_path)
	if resolved.is_empty():
		return null
	if _scene_cache.has(resolved):
		return _scene_cache[resolved] as PackedScene
	var res := ResourceLoader.load(resolved)
	if res is PackedScene:
		_scene_cache[resolved] = res
		return res as PackedScene
	return null

static func instantiate_glb(res_path: String) -> Node3D:
	var packed := load_scene(res_path)
	if packed == null:
		return null
	var inst := packed.instantiate()
	if inst is Node3D:
		strip_embedded_physics(inst)
		return inst as Node3D
	inst.queue_free()
	return null

static func strip_embedded_physics(root: Node) -> void:
	## Removes any accidental physics bodies/shapes exported inside raw AI/Blender GLB files
	## so calibrated game colliders never fight phantom embedded collision shapes.
	var to_strip: Array[Node] = []
	for child in root.get_children():
		if child is CollisionShape3D or child is CollisionPolygon3D:
			to_strip.append(child)
		elif child is PhysicsBody3D:
			# Reparent any visual meshes inside an embedded StaticBody3D before stripping the body
			for sub in child.get_children():
				if not (sub is CollisionShape3D or sub is CollisionPolygon3D):
					child.remove_child(sub)
					root.add_child(sub)
					strip_embedded_physics(sub)
			to_strip.append(child)
		else:
			strip_embedded_physics(child)
	for n in to_strip:
		if n.get_parent() == root:
			root.remove_child(n)
		n.queue_free()

static func compute_local_aabb(root: Node3D) -> AABB:
	return _compute_aabb_recursive(root, Transform3D.IDENTITY, true)

static func _compute_aabb_recursive(node: Node, parent_xform: Transform3D, is_root: bool = false) -> AABB:
	var combined := AABB()
	var has_any := false
	var cur_xform := parent_xform
	if not is_root and node is Node3D:
		cur_xform = parent_xform * (node as Node3D).transform

	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var local_aabb := mi.mesh.get_aabb()
			var transformed := _transform_aabb(local_aabb, cur_xform)
			combined = transformed
			has_any = true

	for child in node.get_children():
		var child_aabb := _compute_aabb_recursive(child, cur_xform, false)
		if child_aabb.size.length_squared() > 0.000001:
			if has_any:
				combined = combined.merge(child_aabb)
			else:
				combined = child_aabb
				has_any = true
	return combined

static func build_mesh_colliders(
	target_body: CollisionObject3D,
	visual_root: Node3D,
	opts: Dictionary = {}
) -> int:
	## Generates silhouette-accurate Jolt-friendly collision shapes matching every MeshInstance3D
	## under visual_root, transformed into target_body's exact local coordinate space.
	if target_body == null or visual_root == null:
		return 0
	var mode := String(opts.get("collider_mode", "convex"))
	var hull_shrink := clampf(float(opts.get("hull_shrink", 0.91)), 0.75, 1.0)
	var start_xform := visual_root.transform if visual_root.get_parent() == target_body else Transform3D.IDENTITY
	var count := _collect_mesh_colliders_recursive(target_body, visual_root, start_xform, true, mode, hull_shrink)
	return count

static func _collect_mesh_colliders_recursive(
	target_body: CollisionObject3D,
	node: Node,
	parent_xform: Transform3D,
	is_root: bool,
	mode: String,
	hull_shrink: float = 0.91
) -> int:
	var cur_xform := parent_xform
	if not is_root and node is Node3D:
		cur_xform = parent_xform * (node as Node3D).transform

	var created := 0
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var aabb := mi.mesh.get_aabb()
			if aabb.size.length_squared() > 0.0001:
				var col := CollisionShape3D.new()
				col.name = "MeshCol_" + mi.name
				var shape: Shape3D = null
				if mode == "box":
					var ta := _transform_aabb(aabb, cur_xform)
					var box := BoxShape3D.new()
					box.size = Vector3(maxf(ta.size.x * 0.86, 0.22), maxf(ta.size.y * 0.94, 0.22), maxf(ta.size.z * 0.86, 0.22))
					shape = box
					col.position = ta.get_center()
				elif mode == "trimesh":
					var faces := mi.mesh.get_faces()
					if faces.size() >= 3:
						var baked := PackedVector3Array()
						baked.resize(faces.size())
						for i in range(faces.size()):
							baked[i] = cur_xform * faces[i]
						var tri := ConcavePolygonShape3D.new()
						tri.set_faces(baked)
						shape = tri
				else:
					# Bake scale & rotation straight into convex hull points with inward margin shrink so Jolt colliders hug solid surfaces cleanly!
					var raw_convex := mi.mesh.create_convex_shape(true, true)
					if raw_convex is ConvexPolygonShape3D:
						var pts: PackedVector3Array = (raw_convex as ConvexPolygonShape3D).points
						if pts.size() >= 4:
							var baked_pts := PackedVector3Array()
							baked_pts.resize(pts.size())
							var centroid := Vector3.ZERO
							var min_y := INF
							for i in range(pts.size()):
								var wp := cur_xform * pts[i]
								baked_pts[i] = wp
								centroid += wp
								if wp.y < min_y:
									min_y = wp.y
							centroid /= float(pts.size())
							if hull_shrink < 0.999:
								for i in range(baked_pts.size()):
									var p := baked_pts[i]
									var sx := lerpf(centroid.x, p.x, hull_shrink)
									var sz := lerpf(centroid.z, p.z, hull_shrink)
									var sy := lerpf(min_y, p.y, clampf(hull_shrink + 0.04, 0.85, 0.98))
									baked_pts[i] = Vector3(sx, sy, sz)
							var baked_hull := ConvexPolygonShape3D.new()
							baked_hull.points = baked_pts
							shape = baked_hull
				if shape != null:
					col.shape = shape
					target_body.add_child(col)
					created += 1
				else:
					col.queue_free()

	for child in node.get_children():
		created += _collect_mesh_colliders_recursive(target_body, child, cur_xform, false, mode, hull_shrink)
	return created

static func _transform_aabb(aabb: AABB, xform: Transform3D) -> AABB:
	var p := aabb.position
	var s := aabb.size
	var corners: Array[Vector3] = [
		p,
		p + Vector3(s.x, 0, 0),
		p + Vector3(0, s.y, 0),
		p + Vector3(0, 0, s.z),
		p + Vector3(s.x, s.y, 0),
		p + Vector3(s.x, 0, s.z),
		p + Vector3(0, s.y, s.z),
		p + s
	]
	var min_v := xform * corners[0]
	var max_v := min_v
	for i in range(1, corners.size()):
		var c := xform * corners[i]
		min_v = Vector3(minf(min_v.x, c.x), minf(min_v.y, c.y), minf(min_v.z, c.z))
		max_v = Vector3(maxf(max_v.x, c.x), maxf(max_v.y, c.y), maxf(max_v.z, c.z))
	return AABB(min_v, max_v - min_v)

static func fix_pbr_materials(
	root: Node,
	roughness: float = 0.62,
	metallic: float = 0.0,
	keep_emissive: bool = false,
	emissive_energy: float = 1.15,
	enable_rim: bool = false,
	tint: Color = Color.WHITE,
	cast_shadow: bool = true
) -> void:
	if root is MeshInstance3D:
		var mi := root as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Lock every GLB MeshInstance3D to full LOD0 geometry (no automatic polygon reduction!)
		mi.lod_bias = 128.0
		if mi.mesh != null:
			var surf_count := mi.mesh.get_surface_count()
			for s in range(surf_count):
				var orig := mi.get_active_material(s)
				if orig is BaseMaterial3D:
					var mat := (orig as BaseMaterial3D).duplicate() as BaseMaterial3D
					# Convert AI-GLB unlit emissive-only exports into real lit PBR surfaces
					if mat.albedo_texture == null and mat.emission_texture != null:
						mat.albedo_texture = mat.emission_texture
						mat.albedo_color = tint
						if keep_emissive:
							mat.emission_enabled = true
							mat.emission_energy_multiplier = emissive_energy
						else:
							mat.emission_enabled = false
							mat.emission_texture = null
							mat.emission = Color.BLACK
					else:
						mat.albedo_color = mat.albedo_color * tint
						if keep_emissive:
							mat.emission_enabled = true
							mat.emission_energy_multiplier = emissive_energy

					# Preserve baked GLB PBR roughness/metallic textures when present; otherwise apply tuned scalar
					mat.roughness = 1.0 if mat.roughness_texture != null else roughness
					mat.metallic = 1.0 if mat.metallic_texture != null else metallic
					mat.metallic_specular = 0.55
					mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					mat.cull_mode = BaseMaterial3D.CULL_DISABLED
					if enable_rim:
						mat.rim_enabled = true
						mat.rim = 0.36
						mat.rim_tint = 0.65
					mi.set_surface_override_material(s, mat)

	for child in root.get_children():
		fix_pbr_materials(child, roughness, metallic, keep_emissive, emissive_energy, enable_rim, tint, cast_shadow)

## Mounts a GLB uniformly scaled to target_height, centered in X/Z, with bottom grounded at local Y=0.
static func mount_uniform_grounded(
	parent: Node3D,
	res_path: String,
	target_height: float,
	yaw_deg: float = 0.0,
	local_offset: Vector3 = Vector3.ZERO,
	opts: Dictionary = {}
) -> Node3D:
	var inst := instantiate_glb(res_path)
	if inst == null:
		return null

	var aabb := _compute_aabb_recursive(inst, Transform3D.IDENTITY, true)
	var scale_factor := 1.0
	if opts.has("target_width") and aabb.size.x > 0.001:
		scale_factor = float(opts["target_width"]) / aabb.size.x
	elif opts.has("target_depth") and aabb.size.z > 0.001:
		scale_factor = float(opts["target_depth"]) / aabb.size.z
	elif aabb.size.y > 0.001:
		scale_factor = target_height / aabb.size.y

	var wrapper := Node3D.new()
	wrapper.name = String(opts.get("name", "GlbModel"))
	wrapper.position = local_offset
	wrapper.rotation_degrees = Vector3(
		float(opts.get("pitch_deg", 0.0)),
		yaw_deg,
		float(opts.get("roll_deg", 0.0))
	)

	var center := aabb.get_center()
	inst.scale = Vector3.ONE * scale_factor
	var align_top := bool(opts.get("align_top", false))
	var y_shift := (-aabb.end.y * scale_factor) if align_top else (-aabb.position.y * scale_factor)
	inst.position = Vector3(-center.x * scale_factor, y_shift, -center.z * scale_factor)

	wrapper.add_child(inst)
	fix_pbr_materials(
		inst,
		float(opts.get("roughness", 0.62)),
		float(opts.get("metallic", 0.0)),
		bool(opts.get("keep_emissive", false)),
		float(opts.get("emissive_energy", 1.15)),
		bool(opts.get("enable_rim", false)),
		opts.get("tint", Color.WHITE) as Color,
		bool(opts.get("cast_shadow", true))
	)
	parent.add_child(wrapper)
	return wrapper

## Fits a modular GLB cleanly into a target 3D box (useful for walkways, brick walls, and ledges).
static func mount_box_fitted(
	parent: Node3D,
	res_path: String,
	target_size: Vector3,
	yaw_deg: float = 0.0,
	local_offset: Vector3 = Vector3.ZERO,
	opts: Dictionary = {}
) -> Node3D:
	var inst := instantiate_glb(res_path)
	if inst == null:
		return null

	var aabb := _compute_aabb_recursive(inst, Transform3D.IDENTITY, true)
	var rotated_90 := absf(fmod(absf(yaw_deg), 180.0) - 90.0) < 25.0
	var fit_x := target_size.z if rotated_90 else target_size.x
	var fit_z := target_size.x if rotated_90 else target_size.z

	var sx := fit_x / maxf(aabb.size.x, 0.001)
	var sy := target_size.y / maxf(aabb.size.y, 0.001)
	var sz := fit_z / maxf(aabb.size.z, 0.001)

	var wrapper := Node3D.new()
	wrapper.name = String(opts.get("name", "GlbBoxFitted"))
	wrapper.position = local_offset
	wrapper.rotation_degrees = Vector3(
		float(opts.get("pitch_deg", 0.0)),
		yaw_deg,
		float(opts.get("roll_deg", 0.0))
	)

	var center := aabb.get_center()
	inst.scale = Vector3(sx, sy, sz)
	var align_top := bool(opts.get("align_top", false))
	var align_bottom := bool(opts.get("align_bottom", true))
	var y_shift := -center.y * sy
	if align_top:
		y_shift = -aabb.end.y * sy
	elif align_bottom:
		y_shift = -aabb.position.y * sy
	inst.position = Vector3(-center.x * sx, y_shift, -center.z * sz)

	wrapper.add_child(inst)
	fix_pbr_materials(
		inst,
		float(opts.get("roughness", 0.58)),
		float(opts.get("metallic", 0.0)),
		bool(opts.get("keep_emissive", false)),
		float(opts.get("emissive_energy", 1.15)),
		bool(opts.get("enable_rim", false)),
		opts.get("tint", Color.WHITE) as Color,
		bool(opts.get("cast_shadow", true))
	)
	parent.add_child(wrapper)
	return wrapper

## Partitions a real GLB MeshInstance3D's triangles into a stationary body ArrayMesh and a movable
## hinged part ArrayMesh (preserving exact vertices, normals, UVs & embedded texture material).
static func split_mesh_by_bounds(
	mesh_inst: MeshInstance3D,
	part_min: Vector3,
	part_max: Vector3,
	pivot_local: Vector3
) -> Dictionary:
	var result := {
		"body_mesh": null,
		"part_mesh": null,
		"material": null,
		"body_tris": 0,
		"part_tris": 0,
	}
	if mesh_inst == null or mesh_inst.mesh == null or mesh_inst.mesh.get_surface_count() <= 0:
		return result

	var src_mesh := mesh_inst.mesh
	var mat := mesh_inst.get_active_material(0)
	result["material"] = mat

	var mdt := MeshDataTool.new()
	if mdt.create_from_surface(src_mesh, 0) != OK:
		return result

	var st_body := SurfaceTool.new()
	st_body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_part := SurfaceTool.new()
	st_part.begin(Mesh.PRIMITIVE_TRIANGLES)

	var body_tris := 0
	var part_tris := 0
	var face_count := mdt.get_face_count()

	for f in range(face_count):
		var v0 := mdt.get_face_vertex(f, 0)
		var v1 := mdt.get_face_vertex(f, 1)
		var v2 := mdt.get_face_vertex(f, 2)
		var p0 := mdt.get_vertex(v0)
		var p1 := mdt.get_vertex(v1)
		var p2 := mdt.get_vertex(v2)
		var c := (p0 + p1 + p2) * (1.0 / 3.0)

		var in_part := (
			c.x >= part_min.x and c.x <= part_max.x
			and c.y >= part_min.y and c.y <= part_max.y
			and c.z >= part_min.z and c.z <= part_max.z
		)
		var st := st_part if in_part else st_body
		var shift := pivot_local if in_part else Vector3.ZERO
		for corner in [v0, v1, v2]:
			st.set_normal(mdt.get_vertex_normal(corner))
			st.set_uv(mdt.get_vertex_uv(corner))
			st.add_vertex(mdt.get_vertex(corner) - shift)
		if in_part:
			part_tris += 1
		else:
			body_tris += 1

	var body_mesh := ArrayMesh.new()
	if body_tris > 0:
		st_body.commit(body_mesh)
		if mat != null:
			body_mesh.surface_set_material(0, mat)

	var part_mesh := ArrayMesh.new()
	if part_tris > 0:
		st_part.commit(part_mesh)
		if mat != null:
			part_mesh.surface_set_material(0, mat)

	result["body_mesh"] = body_mesh
	result["part_mesh"] = part_mesh
	result["body_tris"] = body_tris
	result["part_tris"] = part_tris
	return result

## Extracts and caches the lower walkable counter/deck portion of a GLB (stripping any overhead roof/canopy
## above clip_max_y) and mounts it flush to target_size with top surface aligned exactly at local_offset.y.
static func mount_clipped_deck_tile(
	parent: Node3D,
	res_path: String,
	target_size: Vector3,
	local_offset: Vector3,
	clip_max_y: float = 999.0,
	opts: Dictionary = {}
) -> Node3D:
	var resolved := resolve_glb_path(res_path)
	if resolved.is_empty():
		return null

	var cache_key := "%s|%.3f" % [resolved, clip_max_y]
	var cached: Dictionary = _clipped_mesh_cache.get(cache_key, {})
	if cached.is_empty():
		var inst := instantiate_glb(resolved)
		if inst == null:
			return null
		fix_pbr_materials(
			inst,
			float(opts.get("roughness", 0.46)),
			float(opts.get("metallic", 0.06)),
			false,
			1.0,
			false,
			opts.get("tint", Color.WHITE) as Color,
			bool(opts.get("cast_shadow", true))
		)
		var first_mi := _find_first_mesh_instance(inst)
		if first_mi == null or first_mi.mesh == null:
			inst.queue_free()
			return null

		var mat := first_mi.get_active_material(0)
		var out_mesh: ArrayMesh = null
		if clip_max_y < 900.0:
			var mdt := MeshDataTool.new()
			if mdt.create_from_surface(first_mi.mesh, 0) == OK:
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var kept := 0
				for f in range(mdt.get_face_count()):
					var v0 := mdt.get_face_vertex(f, 0)
					var v1 := mdt.get_face_vertex(f, 1)
					var v2 := mdt.get_face_vertex(f, 2)
					var max_y := maxf(mdt.get_vertex(v0).y, maxf(mdt.get_vertex(v1).y, mdt.get_vertex(v2).y))
					if max_y <= clip_max_y:
						for corner in [v0, v1, v2]:
							st.set_normal(mdt.get_vertex_normal(corner))
							st.set_uv(mdt.get_vertex_uv(corner))
							st.add_vertex(mdt.get_vertex(corner))
						kept += 1
				if kept > 0:
					out_mesh = ArrayMesh.new()
					st.commit(out_mesh)
					if mat != null:
						out_mesh.surface_set_material(0, mat)
		if out_mesh == null:
			out_mesh = first_mi.mesh.duplicate() as ArrayMesh
			if mat != null and out_mesh.get_surface_count() > 0:
				out_mesh.surface_set_material(0, mat)

		var aabb := out_mesh.get_aabb()
		cached = {"mesh": out_mesh, "aabb": aabb, "material": mat}
		_clipped_mesh_cache[cache_key] = cached
		inst.queue_free()

	var deck_mesh: ArrayMesh = cached["mesh"]
	var aabb: AABB = cached["aabb"]
	if deck_mesh == null or aabb.size.length_squared() < 0.0001:
		return null

	var sx := target_size.x / maxf(aabb.size.x, 0.001)
	var sy := target_size.y / maxf(aabb.size.y, 0.001)
	var sz := target_size.z / maxf(aabb.size.z, 0.001)
	var center := aabb.get_center()

	var wrapper := Node3D.new()
	wrapper.name = String(opts.get("name", "DeckTile"))
	wrapper.position = local_offset

	var mi := MeshInstance3D.new()
	mi.name = "DeckGlbMesh"
	mi.mesh = deck_mesh
	mi.scale = Vector3(sx, sy, sz)
	mi.position = Vector3(-center.x * sx, -aabb.end.y * sy, -center.z * sz)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(opts.get("cast_shadow", true)) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if cached["material"] != null:
		mi.set_surface_override_material(0, cached["material"])
	wrapper.add_child(mi)
	parent.add_child(wrapper)
	return wrapper

static func _find_first_mesh_instance(root: Node) -> MeshInstance3D:
	if root is MeshInstance3D and (root as MeshInstance3D).mesh != null:
		return root as MeshInstance3D
	for c in root.get_children():
		var found := _find_first_mesh_instance(c)
		if found != null:
			return found
	return null

