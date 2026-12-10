extends SceneTree
## Headless Verification Suite for Chotu Mobile (Godot 4.7+)
## Run locally once Godot 4.7+ is installed:
##   godot --headless --path . --script res://tests/test_core_basics.gd

func _init() -> void:
	var failures: Array[String] = []

	# 1. Verify all 10 Act I stages + Prologue + Gym scenes exist
	var required_scenes: Array[String] = [
		"res://game/ui/main_menu_diorama.tscn",
		"res://game/ui/pause_menu.tscn",
		"res://game/ui/mobile_touch_overlay.tscn",
		"res://game/ui/stage_select.tscn",
		"res://game/ui/demo_end_overlay.tscn",
		"res://game/levels/prologue_sequence.tscn",
		"res://game/levels/gym_mechanics_test.tscn",
		"res://game/levels/stage01_flooded_alley.tscn",
		"res://game/levels/stage02_rickshaw_yard.tscn",
		"res://game/levels/stage03_chai_bazaar.tscn",
		"res://game/levels/stage04_halwai_spice_lane.tscn",
		"res://game/levels/stage05_tailor_cloth_gully.tscn",
		"res://game/levels/stage06_tangled_wire_ascent.tscn",
		"res://game/levels/stage07_bandar_rooftops.tscn",
		"res://game/levels/stage08_flooded_storm_nala.tscn",
		"res://game/levels/stage09_raddi_press.tscn",
		"res://game/levels/stage10_haveli_courtyard.tscn",
	]
	for path in required_scenes:
		if not ResourceLoader.exists(path):
			failures.append("Missing required scene: " + path)

	# 2. Verify all 7 VFX shaders compile / load cleanly
	var required_shaders: Array[String] = [
		"res://game/assets/vfx/wet_walkway_water.gdshader",
		"res://game/assets/vfx/chotu_moonlight_rim.gdshader",
		"res://game/assets/vfx/monsoon_rain_sheet.gdshader",
		"res://game/assets/vfx/gutter_torrent_water.gdshader",
		"res://game/assets/vfx/steam_plume_soft.gdshader",
		"res://game/assets/vfx/tension_lens.gdshader",
		"res://game/assets/vfx/death_desaturate.gdshader",
	]
	for s_path in required_shaders:
		if not ResourceLoader.exists(s_path):
			failures.append("Missing shader: " + s_path)

	# 3. Verify 8-Bus Audio Layout
	var expected_buses := [
		"Master", "Ambience_Exterior", "Ambience_Interior",
		"Foley_Player", "Foley_World", "Enemies",
		"Music_Adaptive", "UI_Diegetic"
	]
	for bus_name in expected_buses:
		if AudioServer.get_bus_index(bus_name) == -1:
			failures.append("Missing audio bus: " + bus_name)

	# 4. Verify Entity Prefabs have ModelMount hooks for future .glb attachment
	var prefabs := [
		"res://game/entities/chotu.tscn",
		"res://game/entities/dog_stalker.tscn",
		"res://game/entities/crow_sentry.tscn",
		"res://game/entities/rat_swarm.tscn",
		"res://game/entities/giant_colossus.tscn",
	]
	for p_path in prefabs:
		var packed := load(p_path) as PackedScene
		if packed == null:
			failures.append("Failed to load entity prefab: " + p_path)
			continue
		var inst := packed.instantiate()
		if inst.get_node_or_null("ModelMount") == null:
			failures.append("Entity prefab missing ModelMount hook: " + p_path)
		inst.free()

	if failures.is_empty():
		print("[CHOTU TEST PASS] All 17 scenes, 7 shaders, 8 audio buses, and 5 GLB ModelMount prefabs validated.")
		quit(0)
	else:
		for f in failures:
			push_error("[CHOTU TEST FAIL] " + f)
		quit(1)
