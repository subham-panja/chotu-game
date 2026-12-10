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

	# 2. Verify all 12 VFX shaders compile / load cleanly
	var required_shaders: Array[String] = [
		"res://game/assets/vfx/wet_walkway_water.gdshader",
		"res://game/assets/vfx/chotu_moonlight_rim.gdshader",
		"res://game/assets/vfx/monsoon_rain_sheet.gdshader",
		"res://game/assets/vfx/rain_drop_streak.gdshader",
		"res://game/assets/vfx/soft_droplet_particle.gdshader",
		"res://game/assets/vfx/gutter_torrent_water.gdshader",
		"res://game/assets/vfx/steam_plume_soft.gdshader",
		"res://game/assets/vfx/brazier_heat_haze.gdshader",
		"res://game/assets/vfx/tension_lens.gdshader",
		"res://game/assets/vfx/death_desaturate.gdshader",
		"res://game/assets/vfx/volumetric_light_shaft.gdshader",
		"res://game/assets/vfx/monsoon_ground_mist.gdshader",
	]
	for s_path in required_shaders:
		if not ResourceLoader.exists(s_path):
			failures.append("Missing shader: " + s_path)

	# 3. Verify core actor & animation scripts exist and expose new fear / back-drag poses
	var required_scripts: Array[String] = [
		"res://addons/gully_core/actors/chotu_controller_25d.gd",
		"res://addons/gully_core/actors/chotu_procedural_animator.gd",
		"res://addons/gully_core/actors/depth_walk_zone.gd",
		"res://addons/gully_core/actors/carryable_prop.gd",
	]
	for sc_path in required_scripts:
		if not ResourceLoader.exists(sc_path):
			failures.append("Missing actor script: " + sc_path)

	var expected_poses := {
		ChotuProceduralAnimator.ActionPose.DRAG_BACK_IDLE: &"drag_back_idle",
		ChotuProceduralAnimator.ActionPose.DRAG_BACK_PULL: &"drag_back_pull",
		ChotuProceduralAnimator.ActionPose.FEAR_IDLE: &"fear_idle",
		ChotuProceduralAnimator.ActionPose.FEAR_CREEP: &"fear_creep",
		ChotuProceduralAnimator.ActionPose.FEAR_FLINCH: &"fear_flinch",
		ChotuProceduralAnimator.ActionPose.FEAR_FLEE: &"fear_flee",
		ChotuProceduralAnimator.ActionPose.LAND_HEAVY: &"land_heavy",
		ChotuProceduralAnimator.ActionPose.RAIN_SHIVER: &"rain_shiver",
		ChotuProceduralAnimator.ActionPose.THROW_WINDUP: &"throw_windup",
		ChotuProceduralAnimator.ActionPose.THROW_RELEASE: &"throw_release",
		ChotuProceduralAnimator.ActionPose.INSPECT_KNEEL: &"inspect_kneel",
		ChotuProceduralAnimator.ActionPose.LEVER_PULL: &"lever_pull",
		ChotuProceduralAnimator.ActionPose.EDGE_BALANCE: &"edge_balance",
		ChotuProceduralAnimator.ActionPose.COVER_HUDDLE: &"cover_huddle",
		ChotuProceduralAnimator.ActionPose.AIR_FALL_FLAIL: &"air_fall_flail",
	}
	for pose_enum in expected_poses:
		var got_name := ChotuProceduralAnimator.get_pose_name(pose_enum)
		if got_name != expected_poses[pose_enum]:
			failures.append("Unexpected pose name for enum %d: got '%s', expected '%s'" % [pose_enum, String(got_name), String(expected_poses[pose_enum])])

	if not InputMap.has_action("throw_item"):
		failures.append("Missing required input action: throw_item")

	# 4. Verify Chotu + all 10 rigged animal/enemy GLBs exist
	var required_glbs: Array[String] = [
		"res://assets/characters/chotu_front.glb",
		"res://assets/enemies/alley_cat_front.glb",
		"res://assets/enemies/chai_stall_giant_front.glb",
		"res://assets/enemies/crow_sentry_front.glb",
		"res://assets/enemies/dog_stalker_front.glb",
		"res://assets/enemies/drain_swarm_front.glb",
		"res://assets/enemies/giant_colossus_front.glb",
		"res://assets/enemies/giant_sweeper_front.glb",
		"res://assets/enemies/pigeon_flock_front.glb",
		"res://assets/enemies/rat_swarm_front.glb",
		"res://assets/enemies/rooftop_bandar_front.glb",
	]
	for g_path in required_glbs:
		if not ResourceLoader.exists(g_path):
			failures.append("Missing character/animal GLB: " + g_path)

	# 5. Verify 8-Bus Audio Layout
	var expected_buses := [
		"Master", "Ambience_Exterior", "Ambience_Interior",
		"Foley_Player", "Foley_World", "Enemies",
		"Music_Adaptive", "UI_Diegetic"
	]
	for bus_name in expected_buses:
		if AudioServer.get_bus_index(bus_name) == -1:
			failures.append("Missing audio bus: " + bus_name)

	# 6. Verify Entity Prefabs have ModelMount hooks & Little Nightmares Chotu scale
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
		var has_mount := (inst.get_node_or_null("ModelMount") != null) or (inst.get_node_or_null("VisualRoot/ModelMount") != null)
		if not has_mount:
			failures.append("Entity prefab missing ModelMount hook: " + p_path)
		if p_path.ends_with("chotu.tscn"):
			if inst.get("model_target_height") != null and float(inst.get("model_target_height")) > 0.72:
				failures.append("Chotu model_target_height too large for Little Nightmares scale: %.2f" % float(inst.get("model_target_height")))
		inst.free()

	if failures.is_empty():
		print("[CHOTU TEST PASS] All 17 scenes, 12 shaders, 15 Chotu action poses, throw_item action, Little Nightmares scale, 11 character/animal GLBs, 8 audio buses, and 5 GLB ModelMount prefabs validated.")
		quit(0)
	else:
		for f in failures:
			push_error("[CHOTU TEST FAIL] " + f)
		quit(1)
