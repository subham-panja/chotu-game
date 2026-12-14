class_name ChotuProceduralAnimator
extends Node
## Procedural 54-Bone Skeleton3D Animation Layer for Chotu (chotu_front.glb).
## Runs right after AnimationPlayer (process_priority = 100) and smoothly blends anatomically
## calibrated poses onto Mixamo bones for:
## - Grabbing Idle, Front Push Walk, Front Pull Walk, Drag From Back Idle & Pull Walk
## - Fear Idle (tremble & glance), Fear Creep, Fear Flinch (recoil guard), Fear Flee (over-shoulder look)
## - Heavy Landing Squat & Cold Monsoon Rain Shiver
## - Pick Up (bend down & reach), Lift Up, Holding Idle, Holding Walk, Put Down
## - Ledge Grab & Hang, Pulling Body Up (hoist), Settling Down onto ledge
## - Cable/Pipe Climb Hold, Climb Up, Climb Down
## - Valve Turning, plus subtle 3D Head Look into turns & threats.

enum ActionPose {
	NONE,
	GRAB_IDLE,
	GRAB_PUSH_WALK,
	GRAB_PULL_WALK,
	DRAG_BACK_IDLE,
	DRAG_BACK_PULL,
	PICKUP_DOWN,
	LIFT_UP,
	HOLD_IDLE,
	HOLD_WALK,
	PUT_DOWN,
	LEDGE_HANG,
	LEDGE_PULL_UP,
	LEDGE_SETTLE_DOWN,
	CLIMB_HOLD,
	CLIMB_UP,
	CLIMB_DOWN,
	VALVE_TURN,
	FEAR_IDLE,
	FEAR_CREEP,
	FEAR_FLINCH,
	FEAR_FLEE,
	LAND_HEAVY,
	RAIN_SHIVER,
	THROW_WINDUP,
	THROW_RELEASE,
	INSPECT_KNEEL,
	LEVER_PULL,
	EDGE_BALANCE,
	COVER_HUDDLE,
	AIR_FALL_FLAIL,
	JUMP_RISE,
	LAND_SOFT,
	CROUCH_IDLE,
	KNOCK_CHECK,
	VALVE_CLIMB_UP,
	VALVE_HANG_TURN,
	VALVE_DROP_DOWN,
	SKID_STOP,
	TIRED_PANT,
	WALL_BRACE,
	GIANT_AWE_LOOK,
	HOOD_WIND_SHIELD,
	IDLE_SKY_GAZE,
	CROUCH_PEEK,
	JUMP_APEX_TUCK,
	HARD_LAND_ROLL,
	PUDDLE_STEP_HIGH,
	TURN_PIVOT_LEAN,
	DEATH_COLLAPSE,
	METER_OPEN_DOOR,
	METER_CUT_WIRE,
	METER_CLOSE_DOOR,
	SIDESTEP_WEAVE,
	HIDE_CRAWL_ENTER,
	HIDE_CRAWL_EXIT,
	CAUGHT_STRUGGLE,
	HEAVY_HOLD_IDLE,
	HEAVY_HOLD_WALK,
	HEAVY_THROW_WINDUP,
	HEAVY_THROW_RELEASE,
}

class _ProceduralSkeletonModifier extends SkeletonModifier3D:
	var owner_anim: ChotuProceduralAnimator = null

	func _process_modification() -> void:
		if owner_anim != null and is_instance_valid(owner_anim):
			owner_anim.apply_skeleton_modification()

var _skeleton: Skeleton3D = null
var _modifier: _ProceduralSkeletonModifier = null
var _bones: Dictionary = {}
var _rest_dirs: Dictionary = {}
var _left_fingers: Array[int] = []
var _right_fingers: Array[int] = []

var current_pose: ActionPose = ActionPose.NONE
var _pose_weight: float = 0.0
var _phase_time: float = 0.0
var _life_time: float = 0.0
var _action_progress: float = 0.0
var _turn_look_yaw: float = 0.0
var _threat_look_yaw: float = 0.0
var _smooth_head_yaw: float = 0.0
var _last_emitted_name: StringName = &"locomotion"
var _valve_hand_angle: float = -0.55
var _valve_crank_phase: float = 0.0
var _valve_is_heaving: bool = false

func _ready() -> void:
	process_priority = 100

func bind_skeleton(root: Node) -> bool:
	if _modifier != null and is_instance_valid(_modifier):
		_modifier.queue_free()
		_modifier = null
	_skeleton = _find_skeleton(root)
	_bones.clear()
	_rest_dirs.clear()
	_left_fingers.clear()
	_right_fingers.clear()
	if _skeleton == null:
		return false

	var wanted := [
		"Hips", "Spine", "Spine1", "Spine2", "Neck", "Head",
		"LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
		"RightShoulder", "RightArm", "RightForeArm", "RightHand",
		"LeftUpLeg", "LeftLeg", "LeftFoot",
		"RightUpLeg", "RightLeg", "RightFoot",
	]
	for bname in wanted:
		var idx := _skeleton.find_bone(bname)
		if idx >= 0:
			_bones[bname] = idx

	# Precompute exact armature-space rest direction vectors for each limb segment
	_cache_rest_dir("LeftArm", "LeftForeArm")
	_cache_rest_dir("LeftForeArm", "LeftHand")
	_cache_rest_dir("RightArm", "RightForeArm")
	_cache_rest_dir("RightForeArm", "RightHand")
	_cache_rest_dir("LeftUpLeg", "LeftLeg")
	_cache_rest_dir("LeftLeg", "LeftFoot")
	_cache_rest_dir("RightUpLeg", "RightLeg")
	_cache_rest_dir("RightLeg", "RightFoot")

	# Index finger bones for crisp gripping curls
	for i in range(_skeleton.get_bone_count()):
		var bn := _skeleton.get_bone_name(i)
		if bn.begins_with("LeftHand") and bn != "LeftHand":
			_left_fingers.append(i)
		elif bn.begins_with("RightHand") and bn != "RightHand":
			_right_fingers.append(i)

	# Attach SkeletonModifier3D directly onto Skeleton3D so procedural poses ALWAYS execute
	# strictly AFTER AnimationPlayer evaluation and BEFORE GPU mesh skinning in Godot 4.7+!
	_modifier = _ProceduralSkeletonModifier.new()
	_modifier.name = "ChotuProceduralModifier"
	_modifier.owner_anim = self
	_modifier.active = true
	_modifier.influence = 1.0
	_skeleton.add_child(_modifier)
	return true

func set_pose_state(pose: ActionPose, progress: float = 0.0, turn_look: float = 0.0, threat_look: float = 0.0) -> void:
	if pose != current_pose:
		current_pose = pose
		_phase_time = 0.0
		var state_name := get_pose_name(pose)
		if state_name != _last_emitted_name:
			_last_emitted_name = state_name
			GullyEventBus.chotu_anim_state_changed.emit(state_name)
	_action_progress = clampf(progress, 0.0, 1.0)
	_turn_look_yaw = clampf(turn_look, -0.45, 0.45)
	_threat_look_yaw = clampf(threat_look, -0.85, 0.85)

func set_valve_sync(hand_angle: float, crank_phase: float, is_heaving: bool) -> void:
	_valve_hand_angle = hand_angle
	_valve_crank_phase = clampf(crank_phase, 0.0, 1.0)
	_valve_is_heaving = is_heaving

static func get_pose_name(pose: ActionPose) -> StringName:
	match pose:
		ActionPose.GRAB_IDLE: return &"grab_idle"
		ActionPose.GRAB_PUSH_WALK: return &"grab_push_walk"
		ActionPose.GRAB_PULL_WALK: return &"grab_pull_walk"
		ActionPose.DRAG_BACK_IDLE: return &"drag_back_idle"
		ActionPose.DRAG_BACK_PULL: return &"drag_back_pull"
		ActionPose.PICKUP_DOWN: return &"pickup_down"
		ActionPose.LIFT_UP: return &"lift_up"
		ActionPose.HOLD_IDLE: return &"hold_idle"
		ActionPose.HOLD_WALK: return &"hold_walk"
		ActionPose.PUT_DOWN: return &"put_down"
		ActionPose.LEDGE_HANG: return &"ledge_hang"
		ActionPose.LEDGE_PULL_UP: return &"ledge_pull_up"
		ActionPose.LEDGE_SETTLE_DOWN: return &"ledge_settle_down"
		ActionPose.CLIMB_HOLD: return &"climb_hold"
		ActionPose.CLIMB_UP: return &"climb_up"
		ActionPose.CLIMB_DOWN: return &"climb_down"
		ActionPose.VALVE_TURN: return &"valve_turn"
		ActionPose.FEAR_IDLE: return &"fear_idle"
		ActionPose.FEAR_CREEP: return &"fear_creep"
		ActionPose.FEAR_FLINCH: return &"fear_flinch"
		ActionPose.FEAR_FLEE: return &"fear_flee"
		ActionPose.LAND_HEAVY: return &"land_heavy"
		ActionPose.RAIN_SHIVER: return &"rain_shiver"
		ActionPose.THROW_WINDUP: return &"throw_windup"
		ActionPose.THROW_RELEASE: return &"throw_release"
		ActionPose.INSPECT_KNEEL: return &"inspect_kneel"
		ActionPose.LEVER_PULL: return &"lever_pull"
		ActionPose.EDGE_BALANCE: return &"edge_balance"
		ActionPose.COVER_HUDDLE: return &"cover_huddle"
		ActionPose.AIR_FALL_FLAIL: return &"air_fall_flail"
		ActionPose.JUMP_RISE: return &"jump_rise"
		ActionPose.LAND_SOFT: return &"land_soft"
		ActionPose.CROUCH_IDLE: return &"crouch_idle"
		ActionPose.KNOCK_CHECK: return &"knock_check"
		ActionPose.VALVE_CLIMB_UP: return &"valve_climb_up"
		ActionPose.VALVE_HANG_TURN: return &"valve_hang_turn"
		ActionPose.VALVE_DROP_DOWN: return &"valve_drop_down"
		ActionPose.SKID_STOP: return &"skid_stop"
		ActionPose.TIRED_PANT: return &"tired_pant"
		ActionPose.WALL_BRACE: return &"wall_brace"
		ActionPose.GIANT_AWE_LOOK: return &"giant_awe_look"
		ActionPose.HOOD_WIND_SHIELD: return &"hood_wind_shield"
		ActionPose.IDLE_SKY_GAZE: return &"idle_sky_gaze"
		ActionPose.CROUCH_PEEK: return &"crouch_peek"
		ActionPose.JUMP_APEX_TUCK: return &"jump_apex_tuck"
		ActionPose.HARD_LAND_ROLL: return &"hard_land_roll"
		ActionPose.PUDDLE_STEP_HIGH: return &"puddle_step_high"
		ActionPose.TURN_PIVOT_LEAN: return &"turn_pivot_lean"
		ActionPose.DEATH_COLLAPSE: return &"death_collapse"
		ActionPose.METER_OPEN_DOOR: return &"meter_open_door"
		ActionPose.METER_CUT_WIRE: return &"meter_cut_wire"
		ActionPose.METER_CLOSE_DOOR: return &"meter_close_door"
		ActionPose.SIDESTEP_WEAVE: return &"sidestep_weave"
		ActionPose.HIDE_CRAWL_ENTER: return &"hide_crawl_enter"
		ActionPose.HIDE_CRAWL_EXIT: return &"hide_crawl_exit"
		ActionPose.CAUGHT_STRUGGLE: return &"caught_struggle"
		ActionPose.HEAVY_HOLD_IDLE: return &"heavy_hold_idle"
		ActionPose.HEAVY_HOLD_WALK: return &"heavy_hold_walk"
		ActionPose.HEAVY_THROW_WINDUP: return &"heavy_throw_windup"
		ActionPose.HEAVY_THROW_RELEASE: return &"heavy_throw_release"
		_: return &"locomotion"

func _process(delta: float) -> void:
	if _skeleton == null or not is_instance_valid(_skeleton):
		return
	var eff_dt := (delta / maxf(Engine.time_scale, 0.08)) if current_pose == ActionPose.DEATH_COLLAPSE else delta
	_phase_time += eff_dt
	_life_time += eff_dt

	var target_w := 0.0 if current_pose == ActionPose.NONE else 1.0
	var fast_blend := (
		current_pose == ActionPose.FEAR_FLINCH
		or current_pose == ActionPose.AIR_FALL_FLAIL
		or current_pose == ActionPose.LEVER_PULL
		or current_pose == ActionPose.KNOCK_CHECK
		or current_pose == ActionPose.LAND_SOFT
		or current_pose == ActionPose.JUMP_RISE
		or current_pose == ActionPose.SKID_STOP
		or current_pose == ActionPose.VALVE_CLIMB_UP
		or current_pose == ActionPose.VALVE_HANG_TURN
		or current_pose == ActionPose.VALVE_DROP_DOWN
		or current_pose == ActionPose.JUMP_APEX_TUCK
		or current_pose == ActionPose.HARD_LAND_ROLL
		or current_pose == ActionPose.TURN_PIVOT_LEAN
		or current_pose == ActionPose.DEATH_COLLAPSE
		or current_pose == ActionPose.METER_OPEN_DOOR
		or current_pose == ActionPose.METER_CUT_WIRE
		or current_pose == ActionPose.METER_CLOSE_DOOR
		or current_pose == ActionPose.SIDESTEP_WEAVE
		or current_pose == ActionPose.HIDE_CRAWL_ENTER
		or current_pose == ActionPose.HIDE_CRAWL_EXIT
		or current_pose == ActionPose.CAUGHT_STRUGGLE
		or current_pose == ActionPose.HEAVY_THROW_WINDUP
		or current_pose == ActionPose.HEAVY_THROW_RELEASE
	)
	var blend_rate := 18.0 if fast_blend else (12.5 if target_w > _pose_weight else 9.0)
	_pose_weight = lerpf(_pose_weight, target_w, clampf(eff_dt * blend_rate, 0.0, 1.0))

	var desired_head_yaw := clampf(_turn_look_yaw + _threat_look_yaw * 0.62, -0.78, 0.78)
	_smooth_head_yaw = lerpf(_smooth_head_yaw, desired_head_yaw, clampf(eff_dt * 7.2, 0.0, 1.0))

func apply_skeleton_modification() -> void:
	if _skeleton == null or not is_instance_valid(_skeleton):
		return

	# Always-on micro-life layer: subtle ribcage breathing + organic dynamic gaze toward turns, clues & predators
	var idle_breath := sin(_life_time * 2.35) * 0.026
	_rotate_bone_armature("Spine", Vector3.RIGHT, idle_breath * 0.55, 0.55)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, idle_breath, 0.62)
	if absf(_smooth_head_yaw) > 0.01:
		_rotate_bone_armature("Neck", Vector3.UP, _smooth_head_yaw * 0.42, 0.75)
		_rotate_bone_armature("Head", Vector3.UP, _smooth_head_yaw * 0.58, 0.80)

	if _pose_weight <= 0.005:
		return

	var w := _pose_weight
	match current_pose:
		ActionPose.GRAB_IDLE:
			_pose_grab_idle(w)
		ActionPose.GRAB_PUSH_WALK:
			_pose_grab_push_walk(w)
		ActionPose.GRAB_PULL_WALK:
			_pose_grab_pull_walk(w)
		ActionPose.DRAG_BACK_IDLE:
			_pose_drag_back(w, false)
		ActionPose.DRAG_BACK_PULL:
			_pose_drag_back(w, true)
		ActionPose.PICKUP_DOWN:
			_pose_pickup_down(w, _action_progress)
		ActionPose.LIFT_UP:
			_pose_lift_up(w, _action_progress)
		ActionPose.HOLD_IDLE:
			_pose_hold_object(w, false)
		ActionPose.HOLD_WALK:
			_pose_hold_object(w, true)
		ActionPose.PUT_DOWN:
			_pose_put_down(w, _action_progress)
		ActionPose.LEDGE_HANG:
			_pose_ledge_hang(w)
		ActionPose.LEDGE_PULL_UP:
			_pose_ledge_pull_up(w, _action_progress)
		ActionPose.LEDGE_SETTLE_DOWN:
			_pose_ledge_settle_down(w, _action_progress)
		ActionPose.CLIMB_HOLD:
			_pose_climb(w, 0.0)
		ActionPose.CLIMB_UP:
			_pose_climb(w, 1.0)
		ActionPose.CLIMB_DOWN:
			_pose_climb(w, -1.0)
		ActionPose.VALVE_TURN:
			_pose_valve_turn(w)
		ActionPose.FEAR_IDLE:
			_pose_fear_idle(w)
		ActionPose.FEAR_CREEP:
			_pose_fear_creep(w)
		ActionPose.FEAR_FLINCH:
			_pose_fear_flinch(w, _action_progress)
		ActionPose.FEAR_FLEE:
			_pose_fear_flee(w)
		ActionPose.LAND_HEAVY:
			_pose_land_heavy(w, _action_progress)
		ActionPose.RAIN_SHIVER:
			_pose_rain_shiver(w)
		ActionPose.THROW_WINDUP:
			_pose_throw_windup(w, _action_progress)
		ActionPose.THROW_RELEASE:
			_pose_throw_release(w, _action_progress)
		ActionPose.HEAVY_HOLD_IDLE:
			_pose_heavy_hold_object(w, false)
		ActionPose.HEAVY_HOLD_WALK:
			_pose_heavy_hold_object(w, true)
		ActionPose.HEAVY_THROW_WINDUP:
			_pose_heavy_throw_windup(w, _action_progress)
		ActionPose.HEAVY_THROW_RELEASE:
			_pose_heavy_throw_release(w, _action_progress)
		ActionPose.INSPECT_KNEEL:
			_pose_inspect_kneel(w, _action_progress)
		ActionPose.LEVER_PULL:
			_pose_lever_pull(w, _action_progress)
		ActionPose.EDGE_BALANCE:
			_pose_edge_balance(w)
		ActionPose.COVER_HUDDLE:
			_pose_cover_huddle(w, _action_progress)
		ActionPose.AIR_FALL_FLAIL:
			_pose_air_fall_flail(w, _action_progress)
		ActionPose.JUMP_RISE:
			_pose_jump_rise(w)
		ActionPose.LAND_SOFT:
			_pose_land_soft(w, _action_progress)
		ActionPose.CROUCH_IDLE:
			_pose_crouch_idle(w)
		ActionPose.KNOCK_CHECK:
			_pose_knock_check(w, _action_progress)
		ActionPose.VALVE_CLIMB_UP:
			_pose_valve_climb_up(w, _action_progress)
		ActionPose.VALVE_HANG_TURN:
			_pose_valve_hang_turn(w)
		ActionPose.VALVE_DROP_DOWN:
			_pose_valve_drop_down(w, _action_progress)
		ActionPose.SKID_STOP:
			_pose_skid_stop(w, _action_progress)
		ActionPose.TIRED_PANT:
			_pose_tired_pant(w)
		ActionPose.WALL_BRACE:
			_pose_wall_brace(w)
		ActionPose.GIANT_AWE_LOOK:
			_pose_giant_awe_look(w)
		ActionPose.HOOD_WIND_SHIELD:
			_pose_hood_wind_shield(w)
		ActionPose.IDLE_SKY_GAZE:
			_pose_idle_sky_gaze(w)
		ActionPose.CROUCH_PEEK:
			_pose_crouch_peek(w)
		ActionPose.JUMP_APEX_TUCK:
			_pose_jump_apex_tuck(w)
		ActionPose.HARD_LAND_ROLL:
			_pose_hard_land_roll(w, _action_progress)
		ActionPose.PUDDLE_STEP_HIGH:
			_pose_puddle_step_high(w)
		ActionPose.TURN_PIVOT_LEAN:
			_pose_turn_pivot_lean(w, _action_progress)
		ActionPose.DEATH_COLLAPSE:
			_pose_death_collapse(w, _action_progress)
		ActionPose.METER_OPEN_DOOR:
			_pose_meter_open_door(w, _action_progress)
		ActionPose.METER_CUT_WIRE:
			_pose_meter_cut_wire(w, _action_progress)
		ActionPose.METER_CLOSE_DOOR:
			_pose_meter_close_door(w, _action_progress)
		ActionPose.SIDESTEP_WEAVE:
			_pose_sidestep_weave(w)
		ActionPose.HIDE_CRAWL_ENTER:
			_pose_hide_crawl_enter(w, _action_progress)
		ActionPose.HIDE_CRAWL_EXIT:
			_pose_hide_crawl_exit(w, _action_progress)
		ActionPose.CAUGHT_STRUGGLE:
			_pose_caught_struggle(w)

# =============================================================================
# PROCEDURAL ACTION POSES (Armature Space: +Z Forward, +Y Up, +X Left)
# =============================================================================

func _pose_grab_idle(w: float) -> void:
	var breathe := sin(_phase_time * 3.0) * 0.03
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.14 + breathe, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.10, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.14, w)
	# Both arms forward gripping crate edge
	_aim_bone_to_dir("LeftArm", Vector3(0.06, -0.06 + breathe, 0.99).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.06, -0.06 + breathe, 0.99).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.06, 0.04, 0.99).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.06, 0.04, 0.99).normalized(), w)
	_apply_finger_curl(0.55 * w)

func _pose_grab_push_walk(w: float) -> void:
	var strain := sin(_phase_time * 7.2)
	# Heavy forward torso lean driving into crate
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.28 + strain * 0.04, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.20, w)
	_rotate_bone_armature("Spine2", Vector3.UP, strain * 0.07, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.26, w)
	# Arms locked straight ahead bracing onto crate face
	_aim_bone_to_dir("LeftArm", Vector3(0.05, 0.02 + strain * 0.03, 0.99).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.05, 0.02 - strain * 0.03, 0.99).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.04, 0.06, 0.99).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.04, 0.06, 0.99).normalized(), w)
	_apply_finger_curl(0.62 * w)

func _pose_grab_pull_walk(w: float) -> void:
	var haul := sin(_phase_time * 6.8)
	# Torso leaned backward counter-balancing crate weight
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.18 + haul * 0.04, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.14, w)
	_rotate_bone_armature("Spine2", Vector3.UP, haul * 0.08, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.16, w)
	# Arms pulling tight with bent forearms hauling backward
	_aim_bone_to_dir("LeftArm", Vector3(0.14, -0.12, 0.98).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.14, -0.12, 0.98).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.14, 0.18 + haul * 0.06, 0.96).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.14, 0.18 - haul * 0.06, 0.96).normalized(), w)
	_apply_finger_curl(0.78 * w)

func _pose_drag_back(w: float, pulling: bool) -> void:
	# Dragging FROM BACK: Chotu turns away from crate, leans forward, and reaches BOTH arms behind hips hauling it!
	var heave := sin(_phase_time * (6.8 if pulling else 2.6))
	var lean_s := (0.34 + heave * 0.045) if pulling else (0.16 + heave * 0.02)
	var lean_s1 := 0.24 if pulling else 0.10
	_rotate_bone_armature("Spine", Vector3.RIGHT, lean_s, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, lean_s1, w)
	_rotate_bone_armature("Spine2", Vector3.UP, heave * (0.13 if pulling else 0.02), w)
	_rotate_bone_armature("Neck", Vector3.RIGHT, -0.14 if pulling else -0.06, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.22 if pulling else -0.10, w)
	# Arms extended backward behind Chotu's hips gripping the crate behind him
	var y_arm := -0.34 if pulling else -0.46
	var y_fore := -0.12 if pulling else -0.24
	var tug := heave * (0.06 if pulling else 0.015)
	_aim_bone_to_dir("LeftArm", Vector3(0.16, y_arm + tug, -0.92).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.16, y_arm - tug, -0.92).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.08, y_fore + tug, -0.98).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.08, y_fore - tug, -0.98).normalized(), w)
	_apply_finger_curl((0.90 if pulling else 0.80) * w)

func _pose_pickup_down(w: float, t: float) -> void:
	var crouch := sin(clampf(t, 0.0, 1.0) * PI * 0.5)
	# Bend hips & knees down, hinge spine forward, reach both hands down to grab prop
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.42 * crouch, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.34 * crouch, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.22 * crouch, w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.58, 0.80).normalized(), w * crouch)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.78, -0.62).normalized(), w * crouch)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.08, -0.58, 0.80).normalized(), w * crouch)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.78, -0.62).normalized(), w * crouch)
	_aim_bone_to_dir("LeftArm", Vector3(0.08, -0.72, 0.68).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.08, -0.72, 0.68).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.18, -0.62, 0.76).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.18, -0.62, 0.76).normalized(), w)
	_apply_finger_curl(lerpf(0.25, 0.82, crouch) * w)

func _pose_lift_up(w: float, t: float) -> void:
	var lift := clampf(t, 0.0, 1.0)
	var rem := 1.0 - lift
	# Rise smoothly from low crouch into upright chest-hold
	_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(0.38, -0.06, lift), w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(0.28, -0.04, lift), w)
	_rotate_bone_armature("Head", Vector3.RIGHT, lerpf(-0.18, 0.04, lift), w)
	if rem > 0.05:
		_aim_bone_to_dir("LeftUpLeg", Vector3(0.06, -0.70, 0.70).normalized(), w * rem * 0.8)
		_aim_bone_to_dir("LeftLeg", Vector3(0.03, -0.84, -0.54).normalized(), w * rem * 0.8)
		_aim_bone_to_dir("RightUpLeg", Vector3(-0.06, -0.70, 0.70).normalized(), w * rem * 0.8)
		_aim_bone_to_dir("RightLeg", Vector3(-0.03, -0.84, -0.54).normalized(), w * rem * 0.8)
	var arm_y := lerpf(-0.68, -0.22, lift)
	var fore_y := lerpf(-0.55, 0.26, lift)
	_aim_bone_to_dir("LeftArm", Vector3(0.14, arm_y, 0.74).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.14, arm_y, 0.74).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.46, fore_y, 0.82).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.46, fore_y, 0.82).normalized(), w)
	_apply_finger_curl(0.84 * w)

func _pose_hold_object(w: float, walking: bool) -> void:
	var bob := sin(_phase_time * (9.0 if walking else 2.6)) * (0.05 if walking else 0.02)
	var sway := cos(_phase_time * 4.5) * (0.04 if walking else 0.01)
	# Slight proud counterbalance back lean while carrying weight in front of chest
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.07 + bob * 0.4, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.05, w)
	_rotate_bone_armature("Spine2", Vector3.UP, sway, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.06, w)
	# Elbows tucked at sides, forearms cradling inward to hold prop in both hands
	_aim_bone_to_dir("LeftArm", Vector3(0.18, -0.44 + bob, 0.88).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.18, -0.44 + bob, 0.88).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.48, 0.16 + bob, 0.86).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.48, 0.16 + bob, 0.86).normalized(), w)
	_apply_finger_curl(0.82 * w)

func _pose_put_down(w: float, t: float) -> void:
	var bend := sin(clampf(t, 0.0, 1.0) * PI)
	# Bend knees & reach down gently, releasing fingers at peak extension
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.36 * bend, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.28 * bend, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.18 * bend, w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.64, 0.76).normalized(), w * bend)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.82, -0.56).normalized(), w * bend)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.08, -0.64, 0.76).normalized(), w * bend)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.82, -0.56).normalized(), w * bend)
	_aim_bone_to_dir("LeftArm", Vector3(0.12, lerpf(-0.35, -0.78, bend), 0.72).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.12, lerpf(-0.35, -0.78, bend), 0.72).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.24, lerpf(0.10, -0.62, bend), 0.78).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.24, lerpf(0.10, -0.62, bend), 0.78).normalized(), w)
	_apply_finger_curl(lerpf(0.75, 0.12, clampf(t, 0.0, 1.0)) * w)

func _pose_ledge_hang(w: float) -> void:
	var dangle := sin(_phase_time * 4.8)
	# Both arms stretched straight UP gripping the ledge lip!
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.10, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.35, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.16, 0.94, 0.30).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.16, 0.94, 0.30).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.05, 0.92, 0.38).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.05, 0.92, 0.38).normalized(), w)
	# Legs dangling and slightly kicking against the brick wall
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.06, -0.94, 0.25 + dangle * 0.14).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.86, -0.45 + dangle * 0.12).normalized(), w)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.06, -0.94, 0.18 - dangle * 0.14).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.86, -0.48 - dangle * 0.12).normalized(), w)
	_apply_finger_curl(0.88 * w)

func _pose_ledge_pull_up(w: float, t: float) -> void:
	var p := clampf(t, 0.0, 1.0)
	# Pulling body UP over the ledge: elbows yank downward-back, torso pitches forward, right knee drives up!
	_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(-0.05, 0.44, p), w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(0.0, 0.30, p), w)
	_rotate_bone_armature("Head", Vector3.RIGHT, lerpf(-0.30, -0.10, p), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.32, lerpf(0.85, -0.15, p), lerpf(0.38, 0.85, p)).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.32, lerpf(0.85, -0.15, p), lerpf(0.38, 0.85, p)).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.12, lerpf(0.65, -0.65, p), lerpf(0.74, 0.72, p)).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.12, lerpf(0.65, -0.65, p), lerpf(0.74, 0.72, p)).normalized(), w)
	# Right knee hikes high onto the ledge while left leg pushes up behind
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.10, lerpf(-0.5, 0.38, p), lerpf(0.75, 0.92, p)).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.05, -0.86, -0.48).normalized(), w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.84, lerpf(0.25, -0.25, p)).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.05, -0.78, -0.62).normalized(), w)
	_apply_finger_curl(0.85 * w)

func _pose_ledge_settle_down(w: float, t: float) -> void:
	var p := clampf(t, 0.0, 1.0)
	var squat := 1.0 - p
	# Pushing off ledge onto both feet and rising cleanly out of landing crouch
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.32 * squat, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.22 * squat, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.26, -0.58, 0.74).normalized(), w * squat)
	_aim_bone_to_dir("RightArm", Vector3(-0.26, -0.58, 0.74).normalized(), w * squat)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.10, -0.78, 0.62).normalized(), w * squat)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.10, -0.78, 0.62).normalized(), w * squat)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.68, 0.72).normalized(), w * squat)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.84, -0.54).normalized(), w * squat)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.08, -0.68, 0.72).normalized(), w * squat)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.84, -0.54).normalized(), w * squat)
	_apply_finger_curl(0.25 * squat * w)

func _pose_climb(w: float, climb_dir: float) -> void:
	var cycle := _phase_time * 6.5 * (1.0 if climb_dir >= 0.0 else -1.0)
	var alt := sin(cycle) if absf(climb_dir) > 0.1 else 0.0
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.16, w)
	_rotate_bone_armature("Spine2", Vector3.UP, alt * 0.14, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.28 if climb_dir >= 0.0 else 0.22, w)
	# Alternating hand-over-hand climb up / slide down on cable or drainpipe
	_aim_bone_to_dir("LeftArm", Vector3(0.14, 0.52 + alt * 0.44, 0.76).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.14, 0.52 - alt * 0.44, 0.76).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.12, 0.72 + alt * 0.28, 0.64).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.12, 0.72 - alt * 0.28, 0.64).normalized(), w)
	# Opposite knees driving up & down
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.10, -0.45 - alt * 0.35, 0.82).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.06, -0.82, -0.56).normalized(), w)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.10, -0.45 + alt * 0.35, 0.82).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.06, -0.82, -0.56).normalized(), w)
	_apply_finger_curl(0.86 * w)

func _pose_valve_turn(w: float) -> void:
	# 1:1 action-synced standing valve wheel turn: hands clamp onto the wheel rim, heave through
	# the exact rotation angle of SteamValve._wheel_node, then lift off to regrip!
	var a := _valve_hand_angle
	var pull_off := 0.0
	var grip_curl := 0.92
	if _valve_crank_phase < 0.16:
		var u := _valve_crank_phase / 0.16
		pull_off = lerpf(0.22, 0.0, u)
		grip_curl = lerpf(0.25, 0.92, u)
	elif _valve_crank_phase >= 0.72:
		var u := (_valve_crank_phase - 0.72) / 0.28
		pull_off = sin(u * PI) * 0.28
		grip_curl = 0.22
	var rim_r := 0.28
	var lx := cos(a) * rim_r
	var ly := sin(a) * rim_r
	var fwd_z := lerpf(0.94, 0.66, pull_off)
	var heave_strain := 1.0 if _valve_is_heaving else 0.25
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.16 + ly * 0.16 * heave_strain, w)
	_rotate_bone_armature("Spine1", Vector3.FORWARD, -lx * 0.24 * heave_strain, w)
	_rotate_bone_armature("Spine2", Vector3.UP, lx * 0.56, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.14, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.16 + lx, 0.14 + ly, fwd_z).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.16 - lx, 0.14 - ly, fwd_z).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.08 + lx * 1.12, 0.20 + ly * 1.12, fwd_z).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.08 - lx * 1.12, 0.20 - ly * 1.12, fwd_z).normalized(), w)
	_apply_finger_curl(grip_curl * w)

func _pose_fear_idle(w: float) -> void:
	# Frozen in dread: hunched shoulders, defensive tucked arms, nervous tremble & anxious glances toward threat
	var tremble := sin(_phase_time * 26.0) * 0.022
	var glance := sin(_phase_time * 2.1) * 0.24 + _threat_look_yaw * 0.65
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.15 + tremble, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.16, w)
	_rotate_bone_armature("Spine2", Vector3.UP, tremble * 1.4, w)
	_rotate_bone_armature("Neck", Vector3.UP, glance * 0.45, w)
	_rotate_bone_armature("Head", Vector3.UP, glance * 0.55, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.08, w)
	# Protective arms tucked close to chest / gripping raincoat hood straps
	_aim_bone_to_dir("LeftArm", Vector3(0.20, -0.66 + tremble, 0.72).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.20, -0.66 - tremble, 0.72).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.48, 0.54 + tremble, 0.69).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.48, 0.54 - tremble, 0.69).normalized(), w)
	_apply_finger_curl(0.68 * w)

func _pose_fear_creep(w: float) -> void:
	# Trembling defensive stealth crouch when predator is nearby
	var tremble := sin(_phase_time * 22.0) * 0.018
	var peek := _threat_look_yaw * 0.70 + sin(_phase_time * 1.7) * 0.16
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.18, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.16, w)
	_rotate_bone_armature("Neck", Vector3.UP, peek * 0.45, w)
	_rotate_bone_armature("Head", Vector3.UP, peek * 0.55, w)
	# Right hand clutches raincoat chest/collar, left arm low ready to bolt
	_aim_bone_to_dir("RightArm", Vector3(-0.18, -0.62 + tremble, 0.76).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.54, 0.48, 0.68).normalized(), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.24, -0.78, 0.58).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.22, -0.35, 0.90).normalized(), w)
	_apply_finger_curl(0.58 * w)

func _pose_fear_flinch(w: float, t: float) -> void:
	# Sudden shock recoil (thunderclap, dog growl, crow alarm): arms fly up guarding face & hood!
	var recoil := sin(clampf(t, 0.0, 1.0) * PI)
	var jolt := pow(recoil, 0.65)
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.16 * jolt, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.24 * jolt, w)
	_rotate_bone_armature("Spine2", Vector3.UP, -0.18 * jolt, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.24 * jolt, w)
	_rotate_bone_armature("Head", Vector3.UP, _threat_look_yaw * 0.55 * jolt, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.32, 0.26, 0.90).normalized(), w * jolt)
	_aim_bone_to_dir("RightArm", Vector3(-0.32, 0.30, 0.88).normalized(), w * jolt)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.62, 0.72, 0.30).normalized(), w * jolt)
	_aim_bone_to_dir("RightForeArm", Vector3(0.62, 0.74, 0.28).normalized(), w * jolt)
	_apply_finger_curl(lerpf(0.15, 0.72, t) * w)

func _pose_fear_flee(w: float) -> void:
	# Tense upright athletic sprint with occasional quick glance over shoulder — head stays up, NEVER pitched face-down!
	var panic_cycle := sin(_phase_time * 2.2)
	var look_back := clampf(panic_cycle, 0.0, 1.0) * 0.58
	var look_sign := -1.0 if _threat_look_yaw < 0.0 else 1.0
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.08, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.06, w)
	_rotate_bone_armature("Spine2", Vector3.UP, look_back * 0.22 * look_sign, w)
	_rotate_bone_armature("Neck", Vector3.UP, look_back * 0.36 * look_sign, w)
	_rotate_bone_armature("Head", Vector3.UP, look_back * 0.44 * look_sign, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.14, w)

func _pose_land_heavy(w: float, t: float) -> void:
	# Deep impact squat steadying hands near wet cobbles after high drop
	var squat := sin(clampf(t, 0.0, 1.0) * PI)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.38 * squat, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.26 * squat, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.18 * squat, w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.10, -0.58, 0.80).normalized(), w * squat)
	_aim_bone_to_dir("LeftLeg", Vector3(0.05, -0.80, -0.58).normalized(), w * squat)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.10, -0.58, 0.80).normalized(), w * squat)
	_aim_bone_to_dir("RightLeg", Vector3(-0.05, -0.80, -0.58).normalized(), w * squat)
	_aim_bone_to_dir("LeftArm", Vector3(0.28, -0.68, 0.66).normalized(), w * squat)
	_aim_bone_to_dir("RightArm", Vector3(-0.28, -0.68, 0.66).normalized(), w * squat)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.12, -0.82, 0.55).normalized(), w * squat)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.12, -0.82, 0.55).normalized(), w * squat)

func _pose_rain_shiver(w: float) -> void:
	# Cold midnight monsoon shiver: gentle body tremble, right hand pulling hood collar tight
	var shiver := sin(_phase_time * 18.0) * 0.016 * (0.5 + 0.5 * sin(_phase_time * 2.2))
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.08 + shiver, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.08, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.10, w)
	_rotate_bone_armature("Head", Vector3.UP, sin(_phase_time * 0.9) * 0.14, w)
	_aim_bone_to_dir("RightArm", Vector3(-0.18, -0.56 + shiver, 0.80).normalized(), w * 0.85)
	_aim_bone_to_dir("RightForeArm", Vector3(0.52, 0.58, 0.62).normalized(), w * 0.85)
	_aim_bone_to_dir("LeftArm", Vector3(0.14, -0.78 - shiver, 0.60).normalized(), w * 0.72)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.56, 0.22, 0.80).normalized(), w * 0.72)
	_apply_finger_curl(0.52 * w)

func _pose_throw_windup(w: float, t: float) -> void:
	# Dramatic Little Nightmares windup: coils torso back, right arm cocks behind shoulder, left aims forward
	var p := sin(clampf(t, 0.0, 1.0) * PI * 0.5)
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.14 * p, w)
	_rotate_bone_armature("Spine1", Vector3.UP, -0.42 * p, w)
	_rotate_bone_armature("Spine2", Vector3.UP, -0.28 * p, w)
	_rotate_bone_armature("Head", Vector3.UP, 0.54 * p, w)
	_aim_bone_to_dir("RightArm", Vector3(-0.46, 0.54, -0.70).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.22, 0.88, -0.42).normalized(), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.28, 0.14, 0.94).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.10, 0.24, 0.96).normalized(), w)
	_apply_finger_curl(0.85 * w)

func _pose_throw_release(w: float, t: float) -> void:
	# Whipping follow-through: chest lunges forward, right arm snaps forward-up releasing decoy!
	var p := clampf(t, 0.0, 1.0)
	var snap := sin(p * PI * 0.5)
	_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(-0.10, 0.30, snap), w)
	_rotate_bone_armature("Spine1", Vector3.UP, lerpf(-0.32, 0.36, snap), w)
	_rotate_bone_armature("Spine2", Vector3.UP, lerpf(-0.20, 0.24, snap), w)
	_rotate_bone_armature("Head", Vector3.UP, lerpf(0.38, -0.24, snap), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.14, lerpf(0.55, 0.22, snap), lerpf(-0.35, 0.96, snap)).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.06, lerpf(0.75, 0.08, snap), lerpf(0.20, 0.98, snap)).normalized(), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.32, -0.42, -0.84).normalized(), w * snap)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.18, -0.28, -0.94).normalized(), w * snap)
	_apply_finger_curl(lerpf(0.82, 0.05, snap) * w)

func _pose_heavy_hold_object(w: float, walking: bool) -> void:
	# Strained two-handed carry of a bulky heavy oil/ghee tin canister or concrete breaker block:
	# deep counterbalance back-lean, wider hugged arms, heavy trudging bob!
	var trudge := sin(_phase_time * (6.2 if walking else 2.2)) * (0.075 if walking else 0.022)
	var sway := cos(_phase_time * 3.1) * (0.095 if walking else 0.015)
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.22 + trudge * 0.45, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.14, w)
	_rotate_bone_armature("Spine2", Vector3.FORWARD, sway, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.16, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.32, -0.52 + trudge, 0.78).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.32, -0.52 + trudge, 0.78).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.36, 0.04 + trudge, 0.92).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.36, 0.04 + trudge, 0.92).normalized(), w)
	_apply_finger_curl(0.95 * w)

func _pose_heavy_throw_windup(w: float, t: float) -> void:
	# Realistic heavy two-handed heave windup: Chotu squats deep, dips the heavy tin canister down & back
	# with both hands straining, shoulders trembling under the weight before heaving it forward!
	var p := clampf(t, 0.0, 1.0)
	var dip := sin(p * PI * 0.5)
	var strain := sin(_phase_time * 28.0) * 0.018 * dip
	_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(-0.18, 0.34, dip) + strain, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(-0.10, 0.24, dip), w)
	_rotate_bone_armature("Head", Vector3.RIGHT, lerpf(0.10, -0.16, dip), w)
	# Deep squat bracing both knees to muster leverage
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.14, lerpf(-0.82, -0.48, dip), lerpf(0.54, 0.86, dip)).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.06, -0.78, -0.62).normalized(), w * dip)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.14, lerpf(-0.82, -0.48, dip), lerpf(0.54, 0.86, dip)).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.06, -0.78, -0.62).normalized(), w * dip)
	# Both arms swing down-and-back around the heavy canister
	_aim_bone_to_dir("LeftArm", Vector3(0.34, lerpf(-0.46, -0.74, dip) + strain, lerpf(0.80, 0.32, dip)).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.34, lerpf(-0.46, -0.74, dip) - strain, lerpf(0.80, 0.32, dip)).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.24, lerpf(0.08, -0.52, dip), lerpf(0.92, 0.68, dip)).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.24, lerpf(0.08, -0.52, dip), lerpf(0.92, 0.68, dip)).normalized(), w)
	_apply_finger_curl(0.98 * w)

func _pose_heavy_throw_release(w: float, t: float) -> void:
	# Explosive two-handed upward-forward chest heave: knees drive up straight, both arms shove forward-up
	# and stumble slightly forward on follow-through!
	var p := clampf(t, 0.0, 1.0)
	var heave := sin(minf(p * 1.35, 1.0) * PI * 0.5)
	var settle := clampf((p - 0.55) / 0.45, 0.0, 1.0)
	_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(0.30, -0.18, heave) + 0.24 * settle, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(0.22, -0.12, heave) + 0.16 * settle, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, lerpf(-0.14, 0.12, heave), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.28, lerpf(-0.62, 0.38, heave), lerpf(0.45, 0.88, heave)).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.28, lerpf(-0.62, 0.38, heave), lerpf(0.45, 0.88, heave)).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.10, lerpf(-0.38, 0.46, heave), lerpf(0.75, 0.88, heave)).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.10, lerpf(-0.38, 0.46, heave), lerpf(0.75, 0.88, heave)).normalized(), w)
	_apply_finger_curl(lerpf(0.95, 0.08, heave) * w)

func _pose_inspect_kneel(w: float, t: float) -> void:
	# Curious child kneeling to inspect a clay diya / clue on wet cobbles
	var kneel := sin(clampf(t, 0.0, 1.0) * PI)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.34 * kneel, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.26 * kneel, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.14 * kneel, w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.10, -0.52, 0.84).normalized(), w * kneel)
	_aim_bone_to_dir("LeftLeg", Vector3(0.05, -0.78, -0.62).normalized(), w * kneel)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.10, -0.66, 0.74).normalized(), w * kneel)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.82, -0.56).normalized(), w * kneel)
	_aim_bone_to_dir("RightArm", Vector3(-0.10, -0.56, 0.82).normalized(), w * kneel)
	_aim_bone_to_dir("RightForeArm", Vector3(0.08, -0.48, 0.87).normalized(), w * kneel)
	_aim_bone_to_dir("LeftArm", Vector3(0.18, -0.72, 0.66).normalized(), w * kneel)
	_apply_finger_curl(0.28 * kneel * w)

func _pose_lever_pull(w: float, t: float) -> void:
	# Dramatic 3-beat full-body electric meter / wall-switch pull:
	# Beat 1 (0.00..0.38): Reach BOTH hands high up to grip the overhead breaker handle, stretching upward
	# Beat 2 (0.38..0.68): Throw body weight downward into a deep squat yanking the lever down!
	# Beat 3 (0.68..1.00): Startled spark recoil & shield face, then recover cleanly
	var p := clampf(t, 0.0, 1.0)
	if p < 0.38:
		var u := sin((p / 0.38) * PI * 0.5)
		_rotate_bone_armature("Spine", Vector3.RIGHT, -0.18 * u, w)
		_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.12 * u, w)
		_rotate_bone_armature("Head", Vector3.RIGHT, -0.40 * u, w)
		_aim_bone_to_dir("RightArm", Vector3(-0.14, lerpf(-0.1, 0.90, u), lerpf(0.70, 0.42, u)).normalized(), w)
		_aim_bone_to_dir("RightForeArm", Vector3(0.06, lerpf(0.15, 0.92, u), lerpf(0.85, 0.38, u)).normalized(), w)
		_aim_bone_to_dir("LeftArm", Vector3(0.16, lerpf(-0.1, 0.86, u), lerpf(0.70, 0.48, u)).normalized(), w)
		_aim_bone_to_dir("LeftForeArm", Vector3(-0.08, lerpf(0.15, 0.88, u), lerpf(0.85, 0.44, u)).normalized(), w)
		_apply_finger_curl(lerpf(0.25, 0.92, u) * w)
	elif p < 0.68:
		var u := (p - 0.38) / 0.30
		var slam := u * u * (3.0 - 2.0 * u)
		var arm_y := lerpf(0.90, -0.58, slam)
		var fore_y := lerpf(0.92, -0.46, slam)
		var arm_z := lerpf(0.42, 0.80, slam)
		_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(-0.18, 0.38, slam), w)
		_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(-0.12, 0.28, slam), w)
		_rotate_bone_armature("Head", Vector3.RIGHT, lerpf(-0.40, 0.14, slam), w)
		# Deep knee bend putting whole tiny body weight into the breaker switch!
		_aim_bone_to_dir("LeftUpLeg", Vector3(0.09, -0.60, 0.78).normalized(), w * slam * 0.85)
		_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.80, -0.58).normalized(), w * slam * 0.85)
		_aim_bone_to_dir("RightUpLeg", Vector3(-0.09, -0.60, 0.78).normalized(), w * slam * 0.85)
		_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.80, -0.58).normalized(), w * slam * 0.85)
		_aim_bone_to_dir("RightArm", Vector3(-0.15, arm_y, arm_z).normalized(), w)
		_aim_bone_to_dir("RightForeArm", Vector3(0.08, fore_y, 0.88).normalized(), w)
		_aim_bone_to_dir("LeftArm", Vector3(0.15, arm_y + 0.04, arm_z).normalized(), w)
		_aim_bone_to_dir("LeftForeArm", Vector3(-0.08, fore_y + 0.04, 0.88).normalized(), w)
		_apply_finger_curl(0.92 * w)
	else:
		var u := (p - 0.68) / 0.32
		var recoil := sin(u * PI)
		_rotate_bone_armature("Spine", Vector3.RIGHT, -0.18 * recoil, w)
		_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.14 * recoil, w)
		_rotate_bone_armature("Head", Vector3.RIGHT, 0.22 * recoil, w)
		_rotate_bone_armature("Head", Vector3.UP, -0.26 * recoil, w)
		_aim_bone_to_dir("RightArm", Vector3(-0.26, 0.12 * recoil - 0.35 * (1.0 - recoil), 0.84).normalized(), w * (1.0 - u * 0.55))
		_aim_bone_to_dir("RightForeArm", Vector3(0.46, 0.58, 0.66).normalized(), w * recoil)
		_aim_bone_to_dir("LeftArm", Vector3(0.28, 0.18 * recoil - 0.40 * (1.0 - recoil), 0.80).normalized(), w * (1.0 - u * 0.55))
		_aim_bone_to_dir("LeftForeArm", Vector3(-0.48, 0.62, 0.62).normalized(), w * recoil)
		_apply_finger_curl(lerpf(0.60, 0.12, u) * w)

func _pose_edge_balance(w: float) -> void:
	# Iconic Little Nightmares ledge teeter: leans back from the abyss, arms windmilling nervously, peering down!
	var sway := sin(_phase_time * 3.8)
	var windmill := cos(_phase_time * 5.2)
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.20 + sway * 0.06, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.14, w)
	_rotate_bone_armature("Spine2", Vector3.FORWARD, sway * 0.14, w)
	_rotate_bone_armature("Neck", Vector3.RIGHT, 0.28, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.34, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.84, 0.14 + windmill * 0.28, -0.18 + sway * 0.22).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.84, 0.14 - windmill * 0.28, -0.18 - sway * 0.22).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.76, 0.38 + windmill * 0.22, 0.24).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.76, 0.38 - windmill * 0.22, 0.24).normalized(), w)
	_apply_finger_curl(0.18 * w)

func _pose_cover_huddle(w: float, tension: float) -> void:
	# Realistic sitting-huddle inside hiding crate / dark crawlspace:
	# Seated down with knees tucked compactly to chest, shins folded under, arms hugging knees & peeking cautiously out!
	var t := clampf(tension, 0.0, 1.0)
	var breath_freq := lerpf(3.0, 8.2, t)
	var breath := sin(_phase_time * breath_freq) * lerpf(0.025, 0.052, t)
	var tremble := sin(_phase_time * 24.0) * 0.016 * t
	var peek := _threat_look_yaw * 0.65 + sin(_phase_time * 1.45) * 0.16
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.34 + breath, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.28 + tremble, w)
	_rotate_bone_armature("Neck", Vector3.UP, peek * 0.45, w)
	_rotate_bone_armature("Head", Vector3.UP, peek * 0.55, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.34, w)
	# Seated bent legs: thighs pitched steeply forward-up, shins tucked cleanly underneath seat!
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.16, 0.22, 0.96).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.06, -0.76, -0.64).normalized(), w)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.16, 0.18, 0.97).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.06, -0.78, -0.62).normalized(), w)
	# Arms wrapped snugly around tucked knees in protective seated huddle
	_aim_bone_to_dir("LeftArm", Vector3(0.24, -0.60 + tremble, 0.76).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.24, -0.60 - tremble, 0.76).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.54, 0.18, 0.82).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.54, 0.18, 0.82).normalized(), w)
	_apply_finger_curl(lerpf(0.52, 0.88, t) * w)

func _pose_air_fall_flail(w: float, intensity: float) -> void:
	# Plunging mid-air fall: windmilling arms & bicycling legs in startled horror
	var amp := lerpf(0.55, 1.0, clampf(intensity, 0.0, 1.0))
	var flail := sin(_phase_time * 16.5) * amp
	var kick := cos(_phase_time * 15.0) * amp
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.18 * amp, w)
	_rotate_bone_armature("Spine1", Vector3.UP, flail * 0.16, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.28 * amp, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.58, 0.66 + flail * 0.34, 0.34 - flail * 0.26).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.58, 0.66 - flail * 0.34, 0.34 + flail * 0.26).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.32, 0.84, 0.42 + flail * 0.25).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.32, 0.84, 0.42 - flail * 0.25).normalized(), w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.10, -0.68, 0.42 + kick * 0.48).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.05, -0.82, -0.45 - kick * 0.34).normalized(), w)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.10, -0.68, 0.42 - kick * 0.48).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.05, -0.82, -0.45 + kick * 0.34).normalized(), w)
	_apply_finger_curl(0.12 * w)

func _pose_jump_rise(w: float) -> void:
	# Crisp Little Nightmares leap takeoff: eager upward arm reach and tucked trailing knees!
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.14, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.10, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.16, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.34, 0.64, 0.68).normalized(), w * 0.85)
	_aim_bone_to_dir("RightArm", Vector3(-0.34, 0.72, 0.60).normalized(), w * 0.85)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.16, 0.80, 0.56).normalized(), w * 0.80)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.16, 0.84, 0.52).normalized(), w * 0.80)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.08, -0.42, 0.90).normalized(), w * 0.82)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.68, -0.72).normalized(), w * 0.82)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.86, -0.44).normalized(), w * 0.68)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.74, -0.66).normalized(), w * 0.68)
	_apply_finger_curl(0.24 * w)

func _pose_land_soft(w: float, t: float) -> void:
	# Responsive cushioned shock absorb on every normal jump landing
	var absorb := sin(clampf(t, 0.0, 1.0) * PI)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.24 * absorb, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.18 * absorb, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.14 * absorb, w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.68, 0.72).normalized(), w * absorb * 0.72)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.82, -0.56).normalized(), w * absorb * 0.72)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.08, -0.68, 0.72).normalized(), w * absorb * 0.72)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.82, -0.56).normalized(), w * absorb * 0.72)
	_aim_bone_to_dir("LeftArm", Vector3(0.36, -0.58, 0.72).normalized(), w * absorb * 0.78)
	_aim_bone_to_dir("RightArm", Vector3(-0.36, -0.58, 0.72).normalized(), w * absorb * 0.78)

func _pose_crouch_idle(w: float) -> void:
	# Alert low stealth crouch with steady breathing and watchful head scan (replaces static frozen walk frame)
	var breath := sin(_phase_time * 3.0) * 0.035
	var scan := sin(_phase_time * 1.15) * 0.16 + _threat_look_yaw * 0.45
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.30 + breath, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.24 + breath * 0.6, w)
	_rotate_bone_armature("Neck", Vector3.UP, scan * 0.40, w)
	_rotate_bone_armature("Head", Vector3.UP, scan * 0.55, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.26, w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.10, -0.56, 0.82).normalized(), w * 0.85)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.78, -0.62).normalized(), w * 0.85)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.10, -0.62, 0.78).normalized(), w * 0.85)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.80, -0.58).normalized(), w * 0.85)
	_aim_bone_to_dir("LeftArm", Vector3(0.24, -0.72 + breath, 0.65).normalized(), w * 0.88)
	_aim_bone_to_dir("RightArm", Vector3(-0.24, -0.66 - breath, 0.71).normalized(), w * 0.88)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.14, -0.58, 0.80).normalized(), w * 0.85)
	_aim_bone_to_dir("RightForeArm", Vector3(0.18, -0.34, 0.92).normalized(), w * 0.85)
	_apply_finger_curl(0.36 * w)

func _pose_knock_check(w: float, t: float) -> void:
	# Reaches up to double-knock / rattle a locked shuttered stall or stalled auto-rickshaw!
	var p := clampf(t, 0.0, 1.0)
	var envelope := sin(p * PI)
	var knock_pulse := pow(absf(sin(p * PI * 3.0)), 1.5)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.14 * envelope + knock_pulse * 0.06, w)
	_rotate_bone_armature("Spine1", Vector3.UP, -0.14 * envelope, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.16 * envelope, w)
	_aim_bone_to_dir("RightArm", Vector3(-0.12, 0.28 + knock_pulse * 0.12, 0.94).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.08, 0.56 - knock_pulse * 0.24, 0.80 + knock_pulse * 0.18).normalized(), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.22, -0.10, 0.96).normalized(), w * 0.80)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.08, 0.12, 0.98).normalized(), w * 0.80)
	_apply_finger_curl(0.86 * w)

func _pose_valve_climb_up(w: float, t: float) -> void:
	# Energetic hand-over-hand scrambling up the vertical iron steam pipe rungs toward an overhead valve!
	var step := sin(_phase_time * 13.5 + t * 4.0)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.22, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.14, w)
	_rotate_bone_armature("Spine2", Vector3.UP, step * 0.20, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.38, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.16, 0.62 + step * 0.36, 0.68).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.16, 0.62 - step * 0.36, 0.68).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.12, 0.82 + step * 0.20, 0.54).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.12, 0.82 - step * 0.20, 0.54).normalized(), w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.14, -0.32 - step * 0.44, 0.84).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.06, -0.78, -0.60).normalized(), w)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.14, -0.32 + step * 0.44, 0.84).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.06, -0.78, -0.60).normalized(), w)
	_apply_finger_curl(0.92 * w)

func _pose_valve_hang_turn(w: float) -> void:
	# Perched high on the steam pipe rungs: feet braced tight, both hands physically locked onto
	# the red wheel rim turning 1:1 with SteamValve._wheel_node, then lifting off to regrip each ratchet beat!
	var a := _valve_hand_angle
	var pull_off := 0.0
	var grip_curl := 0.95
	if _valve_crank_phase < 0.16:
		var u := _valve_crank_phase / 0.16
		pull_off = lerpf(0.24, 0.0, u)
		grip_curl = lerpf(0.26, 0.95, u)
	elif _valve_crank_phase >= 0.72:
		var u := (_valve_crank_phase - 0.72) / 0.28
		pull_off = sin(u * PI) * 0.30
		grip_curl = 0.20
	var rim_r := 0.32
	var lx := cos(a) * rim_r
	var ly := sin(a) * rim_r
	var fwd_z := lerpf(0.90, 0.62, pull_off)
	var heave_strain := 1.0 if _valve_is_heaving else 0.28
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.20 + ly * 0.18 * heave_strain, w)
	_rotate_bone_armature("Spine1", Vector3.FORWARD, -lx * 0.26 * heave_strain, w)
	_rotate_bone_armature("Spine2", Vector3.UP, lx * 0.68, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.22, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.18 + lx, 0.28 + ly, fwd_z).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.18 - lx, 0.28 - ly, fwd_z).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.08 + lx * 1.15, 0.34 + ly * 1.15, fwd_z).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.08 - lx * 1.15, 0.34 - ly * 1.15, fwd_z).normalized(), w)
	# Knees tucked & hooked tightly onto the iron pipe rungs
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.22, -0.35, 0.90).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(-0.10, -0.74, -0.66).normalized(), w)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.22, -0.42, 0.88).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(0.10, -0.76, -0.64).normalized(), w)
	_apply_finger_curl(grip_curl * w)

func _pose_valve_drop_down(w: float, t: float) -> void:
	# Clean push-off back down to the wet cobbles with arms flared for balance and knees tucked for landing
	var p := clampf(t, 0.0, 1.0)
	_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(-0.12, 0.18, p), w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.24, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.58, 0.42 - p * 0.38, 0.52).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.58, 0.42 - p * 0.38, 0.52).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.32, 0.54 - p * 0.42, 0.62).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.32, 0.54 - p * 0.42, 0.62).normalized(), w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.62, 0.78).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.82, -0.56).normalized(), w)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.08, -0.70, 0.70).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.86, -0.50).normalized(), w)
	_apply_finger_curl(0.20 * w)

func _pose_skid_stop(w: float, t: float) -> void:
	# Sudden monsoon sprint brake: heels dig into wet stone, torso leans sharply back, arms fling wide for balance!
	var brake := sin(clampf(t, 0.0, 1.0) * PI)
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.32 * brake, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.18 * brake, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.26 * brake, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.74, 0.16, -0.48).normalized(), w * brake)
	_aim_bone_to_dir("RightArm", Vector3(-0.74, 0.22, -0.44).normalized(), w * brake)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.62, 0.36, 0.42).normalized(), w * brake)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.62, 0.40, 0.38).normalized(), w * brake)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.08, -0.52, 0.84).normalized(), w * brake)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.88, 0.44).normalized(), w * brake)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.78, -0.62).normalized(), w * brake)
	_apply_finger_curl(0.15 * w)

func _pose_tired_pant(w: float) -> void:
	# Exhausted after sprinting: hunched forward with both hands braced on knees, chest heaving in rapid breaths
	var heave := sin(_phase_time * 7.4)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.36 + heave * 0.055, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.26 + heave * 0.04, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.14 - heave * 0.04, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.16, -0.78, 0.60).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.16, -0.78, 0.60).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.12, -0.84, 0.52).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.12, -0.84, 0.52).normalized(), w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.08, -0.72, 0.68).normalized(), w * 0.65)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.08, -0.72, 0.68).normalized(), w * 0.65)
	_apply_finger_curl(0.32 * w)

func _pose_wall_brace(w: float) -> void:
	# Crouching right beside a wet brick wall or crate: one palm pressed gingerly against surface while peeking forward
	var breath := sin(_phase_time * 2.8) * 0.025
	var peek := _threat_look_yaw * 0.55 + sin(_phase_time * 1.4) * 0.14
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.28 + breath, w)
	_rotate_bone_armature("Spine1", Vector3.UP, -0.18, w)
	_rotate_bone_armature("Neck", Vector3.UP, peek * 0.45, w)
	_rotate_bone_armature("Head", Vector3.UP, peek * 0.55, w)
	_aim_bone_to_dir("RightArm", Vector3(-0.14, 0.06, 0.98).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.08, 0.26, 0.96).normalized(), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.24, -0.74, 0.62).normalized(), w * 0.85)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.20, -0.45, 0.86).normalized(), w * 0.85)
	_apply_finger_curl(0.14 * w)

func _pose_giant_awe_look(w: float) -> void:
	# Craning head steeply up toward a towering 10-meter Giant Colossus looming above the parapet!
	var tremble := sin(_phase_time * 14.0) * 0.012
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.12 + tremble, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.10, w)
	_rotate_bone_armature("Neck", Vector3.RIGHT, -0.34, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.42, w)
	_rotate_bone_armature("Head", Vector3.UP, _threat_look_yaw * 0.60, w)
	# Right hand clutches raincoat collar in dread while left hand hangs tense at side
	_aim_bone_to_dir("RightArm", Vector3(-0.20, -0.58, 0.78).normalized(), w * 0.82)
	_aim_bone_to_dir("RightForeArm", Vector3(0.56, 0.62, 0.54).normalized(), w * 0.82)
	_apply_finger_curl(0.62 * w)

func _pose_hood_wind_shield(w: float) -> void:
	# Bracing into driving monsoon gale or thunderburst: leaning in and clamping one hand onto the yellow hood brim!
	var gust := sin(_phase_time * 9.5) * 0.035
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.22 + gust, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.16, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.20, w)
	_aim_bone_to_dir("RightArm", Vector3(-0.26, 0.44 + gust, 0.84).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(0.62, 0.72, 0.30).normalized(), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.28, -0.52, 0.80).normalized(), w * 0.75)
	_apply_finger_curl(0.72 * w)

func _pose_idle_sky_gaze(w: float) -> void:
	# Quiet emotional beat in calm monsoon rain: Chotu tilts his hooded face up toward the clouds,
	# remembering his father's voice, with soft rhythmic breathing and relaxed hanging arms.
	var sway := sin(_phase_time * 1.15) * 0.03
	var breath := sin(_phase_time * 2.0) * 0.024
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.07 + breath, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.08 + breath * 0.6, w)
	_rotate_bone_armature("Neck", Vector3.RIGHT, -0.26, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.34, w)
	_rotate_bone_armature("Head", Vector3.UP, sway * 3.2, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.14, -0.94, 0.24).normalized(), w * 0.68)
	_aim_bone_to_dir("RightArm", Vector3(-0.14, -0.94, 0.24).normalized(), w * 0.68)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.08, -0.86, 0.50).normalized(), w * 0.62)
	_aim_bone_to_dir("RightForeArm", Vector3(0.08, -0.86, 0.50).normalized(), w * 0.62)
	_apply_finger_curl(0.18 * w)

func _pose_crouch_peek(w: float) -> void:
	# Alert low cover peek: body tucked close behind cover while neck cranes subtly around edge toward danger
	var scan := _threat_look_yaw * 0.72 + sin(_phase_time * 1.35) * 0.14
	var breath := sin(_phase_time * 3.8) * 0.028
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.34 + breath, w)
	_rotate_bone_armature("Spine1", Vector3.UP, clampf(scan * 0.38, -0.24, 0.24), w)
	_rotate_bone_armature("Spine2", Vector3.RIGHT, 0.14, w)
	_rotate_bone_armature("Neck", Vector3.UP, scan * 0.45, w)
	_rotate_bone_armature("Head", Vector3.UP, scan * 0.55, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.24, w)
	_aim_bone_to_dir("RightArm", Vector3(-0.20, -0.58, 0.78).normalized(), w * 0.88)
	_aim_bone_to_dir("RightForeArm", Vector3(0.24, -0.22, 0.94).normalized(), w * 0.88)
	_aim_bone_to_dir("LeftArm", Vector3(0.26, -0.78, 0.56).normalized(), w * 0.86)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.16, -0.54, 0.82).normalized(), w * 0.86)
	_apply_finger_curl(0.42 * w)

func _pose_jump_apex_tuck(w: float) -> void:
	# Crisp mid-air jump apex tuck: compact silhouette over gaps with knees gathered and arms poised
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.22, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.16, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.12, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.46, 0.18, 0.84).normalized(), w * 0.88)
	_aim_bone_to_dir("RightArm", Vector3(-0.46, 0.22, 0.82).normalized(), w * 0.88)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.18, 0.42, 0.88).normalized(), w * 0.85)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.18, 0.46, 0.86).normalized(), w * 0.85)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.10, -0.28, 0.95).normalized(), w * 0.88)
	_aim_bone_to_dir("LeftLeg", Vector3(0.04, -0.54, -0.84).normalized(), w * 0.88)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.10, -0.22, 0.97).normalized(), w * 0.88)
	_aim_bone_to_dir("RightLeg", Vector3(-0.04, -0.50, -0.86).normalized(), w * 0.88)
	_apply_finger_curl(0.30 * w)

func _pose_hard_land_roll(w: float, t: float) -> void:
	# Momentum-absorbing forward shoulder tuck & recovery spring after a tall moving drop!
	var p := clampf(t, 0.0, 1.0)
	var tuck := sin(p * PI)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.64 * tuck, w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.48 * tuck, w)
	_rotate_bone_armature("Spine2", Vector3.UP, 0.34 * tuck, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.38 * tuck, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.28, -0.45, 0.84).normalized(), w * tuck)
	_aim_bone_to_dir("RightArm", Vector3(-0.34, -0.28, 0.88).normalized(), w * tuck)
	_aim_bone_to_dir("LeftForeArm", Vector3(-0.46, 0.14, 0.86).normalized(), w * tuck)
	_aim_bone_to_dir("RightForeArm", Vector3(0.46, 0.22, 0.86).normalized(), w * tuck)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.12, -0.36, 0.92).normalized(), w * tuck)
	_aim_bone_to_dir("LeftLeg", Vector3(0.05, -0.66, -0.74).normalized(), w * tuck)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.12, -0.44, 0.88).normalized(), w * tuck)
	_aim_bone_to_dir("RightLeg", Vector3(-0.05, -0.70, -0.70).normalized(), w * tuck)
	_apply_finger_curl(0.65 * tuck * w)

func _pose_puddle_step_high(w: float) -> void:
	# Careful wading through standing monsoon puddles: arms held slightly out for balance, torso poised
	var wade := sin(_phase_time * 7.2)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.10, w * 0.72)
	_rotate_bone_armature("Spine2", Vector3.FORWARD, wade * 0.08, w * 0.78)
	_rotate_bone_armature("Head", Vector3.RIGHT, 0.16, w * 0.72)
	_aim_bone_to_dir("LeftArm", Vector3(0.48, -0.74 + wade * 0.10, 0.44).normalized(), w * 0.62)
	_aim_bone_to_dir("RightArm", Vector3(-0.48, -0.74 - wade * 0.10, 0.44).normalized(), w * 0.62)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.32, -0.52 + wade * 0.08, 0.78).normalized(), w * 0.56)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.32, -0.52 - wade * 0.08, 0.78).normalized(), w * 0.56)
	_apply_finger_curl(0.16 * w)

func _pose_turn_pivot_lean(w: float, t: float) -> void:
	# Weighty grounded pivot when abruptly changing direction on wet cobbles: shoulders counter-twist cleanly
	var pivot := sin(clampf(t, 0.0, 1.0) * PI)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.16 * pivot, w)
	_rotate_bone_armature("Spine1", Vector3.UP, -0.28 * pivot, w)
	_rotate_bone_armature("Spine2", Vector3.FORWARD, 0.14 * pivot, w)
	_rotate_bone_armature("Head", Vector3.UP, 0.26 * pivot, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.42, -0.62, 0.64).normalized(), w * pivot * 0.74)
	_aim_bone_to_dir("RightArm", Vector3(-0.42, -0.54, 0.72).normalized(), w * pivot * 0.74)
	_apply_finger_curl(0.24 * pivot * w)

func _pose_death_collapse(w: float, t: float) -> void:
	# Multi-beat cinematic Little Nightmares collapse (replaces stiff plank tip-over!):
	# Beat 1 (0.00..0.28): Shock recoil — torso jolts back, head throws upward, hands fly to chest/collar
	# Beat 2 (0.28..0.68): Knees buckle inward, spine curls forward & side-slumps, arms go heavy
	# Beat 3 (0.68..1.00): Limp crumpled slump on wet cobbles with head resting sideways and slack fingers
	var p := clampf(t, 0.0, 1.0)
	if p < 0.28:
		var u := sin((p / 0.28) * PI * 0.5)
		_rotate_bone_armature("Spine", Vector3.RIGHT, -0.26 * u, w)
		_rotate_bone_armature("Spine1", Vector3.RIGHT, -0.18 * u, w)
		_rotate_bone_armature("Spine2", Vector3.UP, -0.22 * u, w)
		_rotate_bone_armature("Head", Vector3.RIGHT, -0.32 * u, w)
		_aim_bone_to_dir("LeftArm", Vector3(0.32, 0.24, 0.88).normalized(), w * u)
		_aim_bone_to_dir("RightArm", Vector3(-0.32, 0.20, 0.90).normalized(), w * u)
		_aim_bone_to_dir("LeftForeArm", Vector3(-0.56, 0.62, 0.54).normalized(), w * u)
		_aim_bone_to_dir("RightForeArm", Vector3(0.56, 0.58, 0.58).normalized(), w * u)
		_aim_bone_to_dir("LeftUpLeg", Vector3(0.10, -0.82, 0.54).normalized(), w * u * 0.6)
		_aim_bone_to_dir("RightUpLeg", Vector3(-0.10, -0.86, 0.46).normalized(), w * u * 0.6)
		_apply_finger_curl(0.75 * u * w)
	elif p < 0.68:
		var u := (p - 0.28) / 0.40
		var s := u * u * (3.0 - 2.0 * u)
		_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(-0.26, 0.56, s), w)
		_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(-0.18, 0.42, s), w)
		_rotate_bone_armature("Spine2", Vector3.FORWARD, lerpf(0.0, 0.46, s), w)
		_rotate_bone_armature("Neck", Vector3.RIGHT, lerpf(-0.10, 0.34, s), w)
		_rotate_bone_armature("Head", Vector3.FORWARD, lerpf(0.0, 0.38, s), w)
		# Buckling knees crumpling underneath Chotu
		_aim_bone_to_dir("LeftUpLeg", Vector3(0.18, lerpf(-0.82, -0.32, s), lerpf(0.54, 0.92, s)).normalized(), w)
		_aim_bone_to_dir("LeftLeg", Vector3(0.06, -0.68, -0.72).normalized(), w)
		_aim_bone_to_dir("RightUpLeg", Vector3(-0.14, lerpf(-0.86, -0.44, s), lerpf(0.46, 0.88, s)).normalized(), w)
		_aim_bone_to_dir("RightLeg", Vector3(-0.08, -0.64, -0.76).normalized(), w)
		# Arms dropping lifelessly toward ground
		_aim_bone_to_dir("LeftArm", Vector3(0.42, lerpf(0.24, -0.72, s), lerpf(0.88, 0.54, s)).normalized(), w)
		_aim_bone_to_dir("RightArm", Vector3(-0.36, lerpf(0.20, -0.78, s), lerpf(0.90, 0.48, s)).normalized(), w)
		_aim_bone_to_dir("LeftForeArm", Vector3(0.18, lerpf(0.62, -0.68, s), lerpf(0.54, 0.70, s)).normalized(), w)
		_aim_bone_to_dir("RightForeArm", Vector3(-0.18, lerpf(0.58, -0.74, s), lerpf(0.58, 0.64, s)).normalized(), w)
		_apply_finger_curl(lerpf(0.75, 0.22, s) * w)
	else:
		var u := (p - 0.68) / 0.32
		var settle := sin(u * PI * 0.5)
		_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(0.56, 0.72, settle), w)
		_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(0.42, 0.54, settle), w)
		_rotate_bone_armature("Spine2", Vector3.FORWARD, lerpf(0.46, 0.62, settle), w)
		_rotate_bone_armature("Neck", Vector3.RIGHT, 0.38, w)
		_rotate_bone_armature("Head", Vector3.FORWARD, lerpf(0.38, 0.56, settle), w)
		_rotate_bone_armature("Head", Vector3.RIGHT, 0.28, w)
		_aim_bone_to_dir("LeftUpLeg", Vector3(0.24, -0.26, 0.92).normalized(), w)
		_aim_bone_to_dir("LeftLeg", Vector3(0.10, -0.58, -0.80).normalized(), w)
		_aim_bone_to_dir("RightUpLeg", Vector3(-0.16, -0.46, 0.86).normalized(), w)
		_aim_bone_to_dir("RightLeg", Vector3(-0.08, -0.62, -0.78).normalized(), w)
		_aim_bone_to_dir("LeftArm", Vector3(0.62, -0.68, 0.38).normalized(), w)
		_aim_bone_to_dir("RightArm", Vector3(-0.48, -0.76, 0.44).normalized(), w)
		_aim_bone_to_dir("LeftForeArm", Vector3(0.54, -0.66, 0.52).normalized(), w)
		_aim_bone_to_dir("RightForeArm", Vector3(-0.34, -0.72, 0.60).normalized(), w)
		_apply_finger_curl(0.08 * w)

func _pose_meter_open_door(w: float, t: float) -> void:
	# Step 1 of Electric Meter sequence (RIGHT-hinged door -> latch on Chotu's LEFT / +X armature):
	# Phase A (0.00..0.32): Left hand reaches directly onto the metal latch & clamps fingers BEFORE door moves!
	# Phase B (0.32..1.00): Left hand physically pulls the door open across from left (+X) to right (-X), synced 1:1!
	var p := clampf(t, 0.0, 1.0)
	if p < 0.32:
		var reach := p / 0.32
		var ease_r := reach * reach * (3.0 - 2.0 * reach)
		_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(0.06, 0.14, ease_r), w)
		_rotate_bone_armature("Spine1", Vector3.UP, lerpf(0.0, 0.14, ease_r), w)
		_rotate_bone_armature("Head", Vector3.RIGHT, -0.10, w)
		_rotate_bone_armature("Head", Vector3.UP, lerpf(0.0, 0.12, ease_r), w)
		_aim_bone_to_dir("LeftArm", Vector3(lerpf(0.18, 0.28, ease_r), lerpf(-0.18, 0.14, ease_r), lerpf(0.75, 0.94, ease_r)).normalized(), w)
		_aim_bone_to_dir("LeftForeArm", Vector3(lerpf(0.08, 0.22, ease_r), lerpf(-0.04, 0.20, ease_r), lerpf(0.84, 0.96, ease_r)).normalized(), w)
		_aim_bone_to_dir("RightArm", Vector3(-0.26, -0.22, 0.92).normalized(), w * 0.85)
		_aim_bone_to_dir("RightForeArm", Vector3(-0.10, 0.02, 0.98).normalized(), w * 0.85)
		_apply_finger_curl(lerpf(0.18, 0.92, ease_r) * w)
	else:
		var u := (p - 0.32) / 0.68
		var sweep := u * u * (3.0 - 2.0 * u)
		_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(0.14, -0.08, sweep), w)
		_rotate_bone_armature("Spine1", Vector3.UP, lerpf(0.14, -0.28, sweep), w)
		_rotate_bone_armature("Head", Vector3.RIGHT, -0.08, w)
		_rotate_bone_armature("Head", Vector3.UP, lerpf(0.12, -0.18, sweep), w)
		# Left hand tracks the swinging latch arc outward & across to the right-hinged side (-X)!
		var lx := lerpf(0.28, -0.34, sweep)
		var lz := lerpf(0.94, 0.60, sweep)
		_aim_bone_to_dir("LeftArm", Vector3(lx, 0.14, lz).normalized(), w)
		_aim_bone_to_dir("LeftForeArm", Vector3(lx - 0.10, 0.22, lz).normalized(), w)
		_aim_bone_to_dir("RightArm", Vector3(-0.28, -0.22, 0.90).normalized(), w * 0.82)
		_aim_bone_to_dir("RightForeArm", Vector3(-0.12, 0.02, 0.96).normalized(), w * 0.82)
		_apply_finger_curl(0.92 * w)

func _pose_meter_cut_wire(w: float, t: float) -> void:
	# Step 2 of Electric Meter sequence: lean closely inside cabinet to snip live copper wire, then flinch on spark!
	var p := clampf(t, 0.0, 1.0)
	if p < 0.68:
		var u := p / 0.68
		var snip := sin(u * PI * 3.0) * 0.06
		_rotate_bone_armature("Spine", Vector3.RIGHT, 0.22 + snip * 0.4, w)
		_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.16, w)
		_rotate_bone_armature("Head", Vector3.RIGHT, -0.06, w)
		# Both hands reach directly into the open interior wiring bay
		_aim_bone_to_dir("RightArm", Vector3(-0.08, 0.16 + snip, 0.98).normalized(), w)
		_aim_bone_to_dir("RightForeArm", Vector3(0.14, 0.24 - snip * 1.4, 0.96).normalized(), w)
		_aim_bone_to_dir("LeftArm", Vector3(0.12, 0.12, 0.98).normalized(), w)
		_aim_bone_to_dir("LeftForeArm", Vector3(-0.16, 0.20, 0.96).normalized(), w)
		_apply_finger_curl(0.92 * w)
	else:
		# Startled electric spark recoil!
		var u := (p - 0.68) / 0.32
		var recoil := sin(u * PI)
		_rotate_bone_armature("Spine", Vector3.RIGHT, -0.22 * recoil, w)
		_rotate_bone_armature("Spine1", Vector3.RIGHT, 0.12 * recoil, w)
		_rotate_bone_armature("Head", Vector3.RIGHT, 0.20 * recoil, w)
		_rotate_bone_armature("Head", Vector3.UP, -0.28 * recoil, w)
		_aim_bone_to_dir("RightArm", Vector3(-0.28, 0.22 * recoil - 0.12, 0.84).normalized(), w)
		_aim_bone_to_dir("RightForeArm", Vector3(0.48, 0.62, 0.62).normalized(), w * recoil)
		_aim_bone_to_dir("LeftArm", Vector3(0.28, 0.22 * recoil - 0.14, 0.84).normalized(), w)
		_aim_bone_to_dir("LeftForeArm", Vector3(-0.48, 0.62, 0.62).normalized(), w * recoil)
		_apply_finger_curl(lerpf(0.70, 0.18, u) * w)

func _pose_meter_close_door(w: float, t: float) -> void:
	# Step 3 of Electric Meter sequence: right hand catches the open right-hinged door (-X) & pushes it firmly shut (+X)!
	var p := clampf(t, 0.0, 1.0)
	if p < 0.22:
		var catch_u := p / 0.22
		_rotate_bone_armature("Spine", Vector3.RIGHT, 0.04, w)
		_rotate_bone_armature("Spine1", Vector3.UP, lerpf(0.0, -0.24, catch_u), w)
		_rotate_bone_armature("Head", Vector3.UP, lerpf(0.0, -0.18, catch_u), w)
		_aim_bone_to_dir("RightArm", Vector3(lerpf(-0.18, -0.44, catch_u), 0.14, lerpf(0.84, 0.62, catch_u)).normalized(), w)
		_aim_bone_to_dir("RightForeArm", Vector3(lerpf(-0.08, -0.48, catch_u), 0.20, lerpf(0.88, 0.64, catch_u)).normalized(), w)
		_aim_bone_to_dir("LeftArm", Vector3(0.24, -0.32, 0.86).normalized(), w * 0.72)
		_apply_finger_curl(lerpf(0.20, 0.72, catch_u) * w)
	else:
		var u := (p - 0.22) / 0.78
		var shut := u * u * (3.0 - 2.0 * u)
		_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(0.04, 0.16, shut), w)
		_rotate_bone_armature("Spine1", Vector3.UP, lerpf(-0.24, 0.12, shut), w)
		_rotate_bone_armature("Head", Vector3.RIGHT, -0.06, w)
		var rx := lerpf(-0.44, 0.14, shut)
		var rz := lerpf(0.62, 0.96, shut)
		_aim_bone_to_dir("RightArm", Vector3(rx, 0.14, rz).normalized(), w)
		_aim_bone_to_dir("RightForeArm", Vector3(rx + 0.10, 0.20, rz).normalized(), w)
		_aim_bone_to_dir("LeftArm", Vector3(0.22, -0.34, 0.86).normalized(), w * 0.72)
		_apply_finger_curl(lerpf(0.72, 0.18, shut) * w)

func _pose_sidestep_weave(w: float) -> void:
	# Natural human crouch sidestep around the Auto-Rickshaw's solid front tire: angled shoulders & steady balance
	var step := sin(_phase_time * 8.2)
	_rotate_bone_armature("Spine", Vector3.RIGHT, 0.24, w)
	_rotate_bone_armature("Spine1", Vector3.UP, 0.34, w)
	_rotate_bone_armature("Spine2", Vector3.FORWARD, step * 0.10, w)
	_rotate_bone_armature("Head", Vector3.UP, -0.26, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.46, -0.58, 0.66).normalized(), w * 0.76)
	_aim_bone_to_dir("RightArm", Vector3(-0.34, -0.44, 0.82).normalized(), w * 0.76)
	_apply_finger_curl(0.28 * w)

func _pose_hide_crawl_enter(w: float, t: float) -> void:
	# Realistic crate/alcove crawl-in: duck low, hands grip wooden crate lip, crawl head-first into opening!
	var p := clampf(t, 0.0, 1.0)
	var crawl_step := sin(p * PI * 2.0)
	_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(0.28, 0.46, p), w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(0.20, 0.34, p), w)
	_rotate_bone_armature("Spine2", Vector3.UP, crawl_step * 0.14, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, lerpf(-0.18, -0.32, p), w)
	_aim_bone_to_dir("LeftArm", Vector3(0.22, -0.38 + crawl_step * 0.10, 0.88).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.22, -0.38 - crawl_step * 0.10, 0.88).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.08, -0.68, 0.72).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.08, -0.68, 0.72).normalized(), w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.14, -0.48, 0.86).normalized(), w * 0.85)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.14, -0.58, 0.80).normalized(), w * 0.85)
	_apply_finger_curl(0.55 * w)

func _pose_hide_crawl_exit(w: float, t: float) -> void:
	# Realistic crate/alcove crawl-out: peek carefully past opening, push off crate floor, step out crouched!
	var p := clampf(t, 0.0, 1.0)
	var rise := p * p * (3.0 - 2.0 * p)
	_rotate_bone_armature("Spine", Vector3.RIGHT, lerpf(0.42, 0.18, rise), w)
	_rotate_bone_armature("Spine1", Vector3.RIGHT, lerpf(0.30, 0.12, rise), w)
	_rotate_bone_armature("Head", Vector3.RIGHT, lerpf(-0.26, -0.06, rise), w)
	_rotate_bone_armature("Head", Vector3.UP, sin(p * PI) * 0.24, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.26, -0.52, 0.80).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.26, -0.52, 0.80).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.12, -0.76, 0.62).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.12, -0.76, 0.62).normalized(), w)
	_apply_finger_curl(0.32 * w)

func _pose_caught_struggle(w: float) -> void:
	# Helpless dangling struggle in the Alley Cat's jaws: arched back, kicking legs, flailing hands!
	var kick := sin(_phase_time * 18.0)
	var thrash := cos(_phase_time * 14.0)
	_rotate_bone_armature("Spine", Vector3.RIGHT, -0.22 + kick * 0.12, w)
	_rotate_bone_armature("Spine1", Vector3.FORWARD, thrash * 0.22, w)
	_rotate_bone_armature("Spine2", Vector3.UP, kick * 0.26, w)
	_rotate_bone_armature("Head", Vector3.RIGHT, -0.34, w)
	_rotate_bone_armature("Head", Vector3.UP, -thrash * 0.30, w)
	_aim_bone_to_dir("LeftArm", Vector3(0.56, 0.42 + kick * 0.34, 0.60).normalized(), w)
	_aim_bone_to_dir("RightArm", Vector3(-0.56, 0.42 - kick * 0.34, 0.60).normalized(), w)
	_aim_bone_to_dir("LeftForeArm", Vector3(0.30, 0.78, 0.52).normalized(), w)
	_aim_bone_to_dir("RightForeArm", Vector3(-0.30, 0.78, 0.52).normalized(), w)
	_aim_bone_to_dir("LeftUpLeg", Vector3(0.18, -0.66 + kick * 0.32, 0.62 * kick).normalized(), w)
	_aim_bone_to_dir("RightUpLeg", Vector3(-0.18, -0.66 - kick * 0.32, -0.62 * kick).normalized(), w)
	_aim_bone_to_dir("LeftLeg", Vector3(0.10, -0.82, -0.52 + kick * 0.35).normalized(), w)
	_aim_bone_to_dir("RightLeg", Vector3(-0.10, -0.82, -0.52 - kick * 0.35).normalized(), w)
	_apply_finger_curl(0.14 * w)

# =============================================================================
# LOW-LEVEL ARMATURE-SPACE SKELETON HELPERS
# =============================================================================

func _cache_rest_dir(bone_name: String, child_name: String) -> void:
	if not _bones.has(bone_name) or not _bones.has(child_name):
		return
	var b_idx: int = int(_bones[bone_name])
	var c_idx: int = int(_bones[child_name])
	var p0 := _skeleton.get_bone_global_rest(b_idx).origin
	var p1 := _skeleton.get_bone_global_rest(c_idx).origin
	var dir := (p1 - p0).normalized()
	if dir.length_squared() > 0.01:
		_rest_dirs[bone_name] = dir

func _aim_bone_to_dir(bone_name: String, desired_dir: Vector3, weight: float) -> void:
	if weight <= 0.001 or not _bones.has(bone_name) or not _rest_dirs.has(bone_name):
		return
	var b_idx: int = int(_bones[bone_name])
	var rest_dir: Vector3 = _rest_dirs[bone_name]
	var delta_arm := Quaternion(rest_dir, desired_dir.normalized())

	var parent_idx := _skeleton.get_bone_parent(b_idx)
	var parent_global_basis := Basis.IDENTITY
	if parent_idx >= 0:
		parent_global_basis = _skeleton.get_bone_global_pose(parent_idx).basis.orthonormalized()

	var rest_global_basis := _skeleton.get_bone_global_rest(b_idx).basis.orthonormalized()
	var target_global_basis := Basis(delta_arm) * rest_global_basis
	var target_local_quat := (parent_global_basis.inverse() * target_global_basis).orthonormalized().get_rotation_quaternion()
	var current_quat := _skeleton.get_bone_pose_rotation(b_idx)
	_skeleton.set_bone_pose_rotation(b_idx, current_quat.slerp(target_local_quat, clampf(weight, 0.0, 1.0)))

func _rotate_bone_armature(bone_name: String, axis: Vector3, angle_rad: float, weight: float) -> void:
	if weight <= 0.001 or absf(angle_rad) <= 0.0005 or not _bones.has(bone_name):
		return
	var b_idx: int = int(_bones[bone_name])
	var delta_arm := Basis(axis.normalized(), angle_rad * clampf(weight, 0.0, 1.0))

	var parent_idx := _skeleton.get_bone_parent(b_idx)
	var parent_global_basis := Basis.IDENTITY
	if parent_idx >= 0:
		parent_global_basis = _skeleton.get_bone_global_pose(parent_idx).basis.orthonormalized()

	var cur_global_basis := _skeleton.get_bone_global_pose(b_idx).basis.orthonormalized()
	var new_global_basis := delta_arm * cur_global_basis
	var new_local_quat := (parent_global_basis.inverse() * new_global_basis).orthonormalized().get_rotation_quaternion()
	_skeleton.set_bone_pose_rotation(b_idx, new_local_quat)

func _apply_finger_curl(curl: float) -> void:
	if curl <= 0.01:
		return
	var q_curl := Quaternion(Vector3.RIGHT, curl * 0.72)
	for f_idx in _left_fingers:
		var rest_q := _skeleton.get_bone_rest(f_idx).basis.get_rotation_quaternion()
		_skeleton.set_bone_pose_rotation(f_idx, rest_q * q_curl)
	for f_idx in _right_fingers:
		var rest_q := _skeleton.get_bone_rest(f_idx).basis.get_rotation_quaternion()
		_skeleton.set_bone_pose_rotation(f_idx, rest_q * q_curl)

func _find_skeleton(root: Node) -> Skeleton3D:
	if root == null:
		return null
	if root is Skeleton3D:
		return root as Skeleton3D
	for c in root.get_children():
		var found := _find_skeleton(c)
		if found:
			return found
	return null
