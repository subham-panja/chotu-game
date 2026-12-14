extends SceneTree
## Godot 4.8+ Frame-by-Frame Gameplay & Physics Verification Suite.
## Run headless via: godot --headless --path chotu-gully --script res://tests/test_frame_by_frame_gameplay.gd

var _failures: PackedStringArray = PackedStringArray()

func _assert_true(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("[FAIL] " + msg)

func _initialize() -> void:
	print("=== CHOTU GULLY: GODOT FRAME-BY-FRAME TEST SUITE ===")
	_test_real_glb_meter_split()
	_test_stage03_and_04_clipped_glb_decks()
	_test_seesaw_and_tipping_kettle_300_frames()
	_test_horizontal_steam_crouch_safe()

	if _failures.is_empty():
		print("=== ALL GODOT FRAME-BY-FRAME TESTS PASSED ===")
		quit(0)
	else:
		print("=== FAILED %d ASSERTIONS ===" % _failures.size())
		quit(1)

func _test_real_glb_meter_split() -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	var inst := GlbAssetLoader.instantiate_glb("res://assets/stage02/s02_delhi_electric_meter_box_34.glb")
	_assert_true(inst != null, "TC03: Failed to instantiate s02_delhi_electric_meter_box_34.glb")
	if inst == null:
		holder.queue_free()
		return
	holder.add_child(inst)
	var mi := _find_mi(inst)
	_assert_true(mi != null, "TC03: Meter GLB missing MeshInstance3D")
	if mi != null:
		var res := GlbAssetLoader.split_mesh_by_bounds(
			mi,
			InspectableClueProp.METER_GLB_DOOR_MIN,
			InspectableClueProp.METER_GLB_DOOR_MAX,
			InspectableClueProp.METER_GLB_HINGE_LOCAL
		)
		_assert_true(int(res["part_tris"]) >= 2500, "TC03: Real GLB door split triangles too few: %d" % int(res["part_tris"]))
		_assert_true(int(res["body_tris"]) >= 20000, "TC03: Real GLB body split triangles too few: %d" % int(res["body_tris"]))
	holder.queue_free()

func _test_stage03_and_04_clipped_glb_decks() -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	var s03_deck := GrayboxStageFactory.add_tiled_deck_glb(
		holder, "TestS03Deck", 0.0, 9.6, 2.90, 3.5,
		"res://assets/stage03/s03_chai_stall_counter_34.glb", Color(0.24, 0.17, 0.13), 0.44, 3.2, -0.10
	)
	_assert_true(s03_deck.get_node_or_null("DeckTopCap") == null, "TC04: Stage 03 deck must NOT spawn colored DeckTopCap!")
	_assert_true(s03_deck.get_node_or_null("DeckTile_00") != null, "TC04: Stage 03 clipped GLB tile missing!")

	var s04_deck := GrayboxStageFactory.add_tiled_deck_glb(
		holder, "TestS04Deck", 0.0, 9.0, 2.90, 3.5,
		"res://assets/stage04/s04_halwai_marble_slab_34.glb", Color(0.28, 0.23, 0.19), 0.30, 3.0
	)
	_assert_true(s04_deck.get_node_or_null("DeckTopCap") == null, "TC04: Stage 04 marble deck must NOT spawn colored DeckTopCap!")
	_assert_true(s04_deck.get_node_or_null("DeckTile_00") != null, "TC04: Stage 04 marble GLB tile missing!")
	holder.queue_free()

func _test_seesaw_and_tipping_kettle_300_frames() -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	var sp := GrayboxStageFactory.add_seesaw_kettle_setpiece(
		holder, 314.5, 2.90,
		"res://assets/stage03/s03_aluminum_chai_kettle_34.glb",
		"res://assets/stage03/s03_red_steam_valve_34.glb"
	)
	var seesaw: SeesawPlank = sp["seesaw"] as SeesawPlank
	var kettle: TippingKettleProp = sp["kettle"] as TippingKettleProp
	_assert_true(seesaw != null and kettle != null, "TC06: Seesaw or TippingKettle missing!")
	if seesaw != null and kettle != null:
		var left_y := seesaw.get_surface_y_at_world_x(314.5 - 2.3)
		var right_y := seesaw.get_surface_y_at_world_x(314.5 + 2.3)
		_assert_true(left_y - 2.90 <= 0.25, "TC06: Seesaw left end too high to walk onto")
		_assert_true(absf(right_y - (2.90 + 1.48)) <= 0.05, "TC06: Seesaw right end misaligned with shelf")
		kettle.interact_hold(null, 0.016)
		var dt := 1.0 / 60.0
		var crashed := false
		for _f in range(200):
			seesaw._physics_process(dt)
			kettle._physics_process(dt)
			if kettle.phase == TippingKettleProp.KettlePhase.CRASHED:
				crashed = true
				break
		_assert_true(crashed, "TC06: Kettle failed to tip, fall, and crash onto SeesawPlank!")
		for _f in range(90):
			seesaw._physics_process(dt)
		_assert_true(seesaw.get_tilt_degrees() <= -10.0, "TC06: Seesaw failed to slam downward after kettle crash!")
	holder.queue_free()

func _test_horizontal_steam_crouch_safe() -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	var steam := GrayboxStageFactory.add_horizontal_samovar_steam_jet(
		holder, "TestHorizSteam", Vector3(0.0, 3.54, 0.0), 1.0, 3.4, 2.4, 2.2
	)
	_assert_true(steam.crouch_safe, "TC05: Horizontal samovar steam must be crouch_safe!")
	_assert_true(absf(steam.jet_direction.x) > 0.9, "TC05: Horizontal samovar steam jet_direction must be horizontal!")
	holder.queue_free()

func _find_mi(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for c in node.get_children():
		var f := _find_mi(c)
		if f != null:
			return f
	return null
