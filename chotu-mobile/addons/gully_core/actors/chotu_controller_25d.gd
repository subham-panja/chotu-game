class_name ChotuController25D
extends CharacterBody3D
## Hands-Free 2.5D / Contextual-4D Stealth-Horror Character Controller (GDD v2.0 & Level Design v4.1).
## - Default 2-Directional Walk (A/D along X; W/S disabled except while climbing)
## - Contextual 4-Directional Walk (W/A/S/D) inside DepthWalkZone plazas/courtyards with full 360-deg 3D facing!
## - Full 54-bone skeletal + procedural animation suite: idle, walk, sprint, crouch_walk, jump,
##   grab_idle, grab_push_walk, grab_pull_walk, pickup_down, lift_up, hold_idle, hold_walk, put_down,
##   ledge_hang, ledge_pull_up, ledge_settle_down, climb_hold, climb_up, climb_down, valve_turn.
## - Complete pooled Chotu VFXRig + live wet-cobble water ripple broadcaster.

# Haunted stealth-horror movement speeds (calibrated 1:1 with Mixamo stride so feet NEVER glide!)
const WALK_SPEED := 1.65
const CROUCH_SPEED := 0.92
const SPRINT_SPEED := 2.85
const GRAB_MOVE_SPEED := 0.98
const HOLD_WALK_SPEED := 1.32
const HEAVY_HOLD_WALK_SPEED := 0.96
const CLIMB_SPEED := 1.85

# Exact stride speed references matching chotu_front.glb walk/sprint/crouch_walk root travel
const ANIM_WALK_STRIDE_SPEED := 1.72
const ANIM_SPRINT_STRIDE_SPEED := 2.95
const ANIM_CROUCH_STRIDE_SPEED := 1.02

const GRAVITY := 24.0
const JUMP_VELOCITY := 7.85 # Crisp Little Nightmares hop for a tiny 0.66m raincoat child
const JUMP_RELEASE_MULT := 0.55
const COYOTE_TIME := 0.13
const JUMP_BUFFER_TIME := 0.15

const LEDGE_HANG_SEC := 0.16
const LEDGE_PULL_UP_SEC := 0.28
const LEDGE_SETTLE_SEC := 0.16
const LEDGE_CLIMB_DOWN_TURN_SEC := 0.22
const LEDGE_CLIMB_DOWN_DESCEND_SEC := 0.62
const STAIR_CLIMB_SEC := 0.30
const PICKUP_DOWN_SEC := 0.26
const LIFT_UP_SEC := 0.28
const PUT_DOWN_SEC := 0.26
const THROW_CHARGE_MAX_SEC := 1.05
const THROW_WINDUP_SEC := 0.12
const THROW_RELEASE_SEC := 0.24
const THROW_SPEED_HORIZ_MIN := 3.2
const THROW_SPEED_HORIZ_MAX := 11.4
const THROW_SPEED_UP_MIN := 2.6
const THROW_SPEED_UP_MAX := 5.5
const INSPECT_ANIM_SEC := 0.85
const LEVER_ANIM_SEC := 0.95
const KNOCK_ANIM_SEC := 0.78
const FEAR_FLINCH_SEC := 0.48
const LAND_HEAVY_SEC := 0.32
const LAND_SOFT_SEC := 0.22
const VALVE_CLIMB_UP_SEC := 0.42
const VALVE_DROP_DOWN_SEC := 0.26
const SKID_STOP_SEC := 0.26
const TIRED_PANT_SEC := 1.25
const IDLE_FEAR_DELAY_SEC := 2.8

const STAND_HEIGHT := 0.64
const CROUCH_HEIGHT := 0.38
const CAPSULE_RADIUS := 0.145

const DEFAULT_CHARACTER_GLB := "res://assets/characters/chotu_front.glb"

enum LedgePhase { NONE, HANG, PULL_UP, SETTLE_DOWN, CLIMB_DOWN_TURN, CLIMB_DOWN_DESCEND }
enum CarryPhase { NONE, PICKUP_DOWN, LIFT_UP, HOLDING, PUT_DOWN, THROW_CHARGE, THROW_WINDUP, THROW_RELEASE }
enum ValvePhase { NONE, CLIMB_UP, CRANKING, DROP_DOWN }

@export var character_glb_path: String = DEFAULT_CHARACTER_GLB
@export var model_target_height: float = 0.66
@export var model_yaw_offset_deg: float = 90.0 # chotu_front.glb faces +Z; +90 deg aligns front to +X
@export var turn_lerp_speed: float = 13.5
@export var track_z_center: float = 0.0
@export var z_bound_min: float = -0.05
@export var z_bound_max: float = 0.05
@export var floor_surface_tag: StringName = &"wet_cobble"

var facing_sign: int = 1
var facing_dir: Vector3 = Vector3.RIGHT
var is_4d_movement_active: bool = false
var active_depth_zone_label: String = ""
var is_crouching: bool = false
var is_sprinting: bool = false
var is_in_puddle: bool = false
var is_in_crawlspace: bool = false
var is_hidden_in_spot: bool = false
var is_climbing: bool = false
var is_hoisting_ledge: bool = false
var is_dead: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _step_distance_acc: float = 0.0
var _was_on_floor: bool = true
var _crawlspace_count: int = 0
var _puddle_count: int = 0
var _depth_zones: Array[Dictionary] = []
var _grabbed_prop: InteractableProp = null
var _grab_offset_x: float = 0.0
var _drag_crate_side: int = 1
var _drag_from_back: bool = false
var _pull_sustain_timer: float = 0.0
var _carried_prop: CarryableProp = null
var _pending_carry_prop: CarryableProp = null
var _carry_phase: CarryPhase = CarryPhase.NONE
var _carry_timer: float = 0.0
var _throw_charge: float = 0.0
var _is_turning_valve: bool = false
var _nearby_interactables: Array[Node] = []
var _nearby_hiding_spots: Array[HidingSpot] = []
var _active_hiding_spot: HidingSpot = null
var _hide_hold_timer: float = 0.0
var _active_cable: ClimbableCable = null
var _external_wind_x: float = 0.0
var _target_visual_yaw: float = 0.0
var _anim_lookup: Dictionary = {}
var _current_logical_anim: String = ""
var _anim_time: float = 0.0
var _squash_y: float = 1.0
var _squash_vel: float = 0.0
var _lean_pitch: float = 0.0
var _bank_roll: float = 0.0
var _last_air_vy: float = 0.0
var _air_fall_time: float = 0.0
var _is_edge_teetering: bool = false
var _death_tween: Tween = null
var _death_collapse_progress: float = 0.0
var _breath_timer: float = 0.0
var _coat_shake_timer: float = 4.2
var _current_tension: float = 0.0
var _prev_tension: float = 0.0
var _flinch_timer: float = 0.0
var _flinch_cooldown: float = 0.0
var _land_heavy_timer: float = 0.0
var _land_soft_timer: float = 0.0
var _idle_rain_timer: float = 0.0
var _no_input_timer: float = 0.0
var _action_anim_timer: float = 0.0
var _action_anim_duration: float = 0.45
var _action_anim_pose: ChotuProceduralAnimator.ActionPose = ChotuProceduralAnimator.ActionPose.NONE
var _active_interact_target: Node = null
var _interact_fired: bool = false
var _interact_trigger_t: float = 0.48
var _throw_released_prop: bool = false
var _aim_dots: Array[MeshInstance3D] = []
var _aim_arc_holder: Node3D = null

# Tall stair climbing state
var _is_stair_climbing: bool = false
var _stair_timer: float = 0.0
var _stair_start_pos: Vector3 = Vector3.ZERO
var _stair_end_pos: Vector3 = Vector3.ZERO

# Realistic high steam valve climb -> hang-and-crank -> drop-down state
var _valve_phase: ValvePhase = ValvePhase.NONE
var _active_valve: SteamValve = null
var _valve_timer: float = 0.0
var _valve_base_pos: Vector3 = Vector3.ZERO
var _valve_top_pos: Vector3 = Vector3.ZERO

# Expressive locomotion state (sprint skid-stop, post-sprint pant, toggle-crouch, giant proximity)
var _sprint_sustain_timer: float = 0.0
var _was_sprinting_last_frame: bool = false
var _last_sprint_dir_x: float = 0.0
var _skid_stop_timer: float = 0.0
var _tired_pant_timer: float = 0.0
var _crouch_toggled_on: bool = false

# 3-phase ledge grab/hang/pull-up + high-ledge slow climb-down state
var _ledge_phase: LedgePhase = LedgePhase.NONE
var _ledge_timer: float = 0.0
var _ledge_start_pos: Vector3 = Vector3.ZERO
var _ledge_hang_pos: Vector3 = Vector3.ZERO
var _ledge_top_pos: Vector3 = Vector3.ZERO
var _climb_down_edge_pos: Vector3 = Vector3.ZERO
var _climb_down_land_pos: Vector3 = Vector3.ZERO
var _climb_down_face_dir: Vector3 = Vector3.RIGHT

var _collision_shape: CollisionShape3D
var _capsule: CapsuleShape3D
var _visual_root: Node3D
var _graybox_visuals: Node3D
var _model_mount: Node3D
var _mounted_model: Node3D
var _anim_player: AnimationPlayer
var _proc_anim: ChotuProceduralAnimator
var _contact_shadow: MeshInstance3D

var _stand_ceiling_cast: ShapeCast3D
var _ledge_chest_ray: RayCast3D
var _ledge_head_ray: RayCast3D
var _ledge_surface_ray: RayCast3D
var _edge_drop_ray: RayCast3D
var _climb_down_floor_ray: RayCast3D
var _stair_shin_ray: RayCast3D
var _stair_step_ray: RayCast3D

# Pooled Chotu VFXRig particles (all zero-shadow for Forward Mobile)
var _vfx_micro_splash: GPUParticles3D
var _vfx_sprint_spray: GPUParticles3D
var _vfx_puddle_crown: GPUParticles3D
var _vfx_land_spray: GPUParticles3D
var _vfx_ledge_dust: GPUParticles3D
var _vfx_raincoat_shake: GPUParticles3D
var _vfx_cold_breath: GPUParticles3D
var _vfx_grab_dust: GPUParticles3D

func _ready() -> void:
	add_to_group("player")
	collision_layer = 1 << 1 # Layer 2: Player
	collision_mask = (1 << 0) | (1 << 3) # World + Interactable
	floor_max_angle = deg_to_rad(52.0)
	floor_stop_on_slope = true
	floor_constant_speed = true
	floor_block_on_wall = true
	floor_snap_length = 0.18
	wall_min_slide_angle = deg_to_rad(15.0)
	safe_margin = 0.012
	max_slides = 6

	_collision_shape = get_node_or_null("CollisionShape3D")
	if _collision_shape and _collision_shape.shape is CapsuleShape3D:
		_capsule = _collision_shape.shape as CapsuleShape3D
		_capsule.radius = CAPSULE_RADIUS
		_capsule.height = STAND_HEIGHT
		_collision_shape.position.y = STAND_HEIGHT * 0.5

	_visual_root = get_node_or_null("VisualRoot")
	_graybox_visuals = get_node_or_null("VisualRoot/GrayboxVisuals")
	_model_mount = get_node_or_null("VisualRoot/ModelMount")

	_proc_anim = ChotuProceduralAnimator.new()
	_proc_anim.name = "ChotuProceduralAnimator"
	add_child(_proc_anim)

	_setup_raycasts()
	_setup_vfx_rig()
	_setup_throw_aim_arc()
	_setup_contact_shadow()
	_auto_mount_character_glb()
	_refresh_animation_player()

	GullyEventBus.player_died.connect(_on_player_died)
	GullyEventBus.tension_changed.connect(_on_tension_changed)
	GullyEventBus.crow_alarm_triggered.connect(_on_crow_alarm_flinch)
	GullyEventBus.camera_trauma_requested.connect(_on_trauma_flinch)
	GullyEventBus.movement_mode_changed.emit(false, "")

func _setup_raycasts() -> void:
	# Wide full-capsule-radius ShapeCast3D so Chotu cannot stand up with his back shoulder clipping into a crawlspace lip
	_stand_ceiling_cast = ShapeCast3D.new()
	_stand_ceiling_cast.name = "StandCeilingShapeCast"
	var cyl := CylinderShape3D.new()
	cyl.radius = CAPSULE_RADIUS * 0.96
	cyl.height = 0.08
	_stand_ceiling_cast.shape = cyl
	_stand_ceiling_cast.position = Vector3(0.0, 0.24, 0.0)
	_stand_ceiling_cast.target_position = Vector3(0.0, 0.44, 0.0)
	_stand_ceiling_cast.collision_mask = (1 << 0) | (1 << 3)
	_stand_ceiling_cast.exclude_parent = true
	add_child(_stand_ceiling_cast)

	# Calibrated for tiny 0.64m Chotu (chest at 0.42m, head clearance at 0.90m, surface probe down from 0.98m)
	_ledge_chest_ray = RayCast3D.new()
	_ledge_chest_ray.position = Vector3(0.0, 0.42, 0.0)
	_ledge_chest_ray.target_position = Vector3(0.38, 0.0, 0.0)
	_ledge_chest_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_ledge_chest_ray)

	_ledge_head_ray = RayCast3D.new()
	_ledge_head_ray.position = Vector3(0.0, 0.90, 0.0)
	_ledge_head_ray.target_position = Vector3(0.48, 0.0, 0.0)
	_ledge_head_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_ledge_head_ray)

	_ledge_surface_ray = RayCast3D.new()
	_ledge_surface_ray.position = Vector3(0.42, 0.98, 0.0)
	_ledge_surface_ray.target_position = Vector3(0.0, -0.80, 0.0)
	_ledge_surface_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_ledge_surface_ray)

	_edge_drop_ray = RayCast3D.new()
	_edge_drop_ray.position = Vector3(0.32, 0.24, 0.0)
	_edge_drop_ray.target_position = Vector3(0.0, -1.05, 0.0)
	_edge_drop_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_edge_drop_ray)

	# Deep probe ahead of a high ledge to locate safe lower landing floor for careful hand-over-hand climb-down
	_climb_down_floor_ray = RayCast3D.new()
	_climb_down_floor_ray.position = Vector3(0.44, 0.22, 0.0)
	_climb_down_floor_ray.target_position = Vector3(0.0, -4.2, 0.0)
	_climb_down_floor_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_climb_down_floor_ray)

	# Tall stair riser detector (shin level + top tread probe)
	_stair_shin_ray = RayCast3D.new()
	_stair_shin_ray.position = Vector3(0.0, 0.14, 0.0)
	_stair_shin_ray.target_position = Vector3(0.36, 0.0, 0.0)
	_stair_shin_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_stair_shin_ray)

	_stair_step_ray = RayCast3D.new()
	_stair_step_ray.position = Vector3(0.34, 0.62, 0.0)
	_stair_step_ray.target_position = Vector3(0.0, -0.58, 0.0)
	_stair_step_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_stair_step_ray)

func _setup_vfx_rig() -> void:
	var rig := Node3D.new()
	rig.name = "VFXRig"
	add_child(rig)

	_vfx_micro_splash = _make_droplet_emitter(rig, "VFX_FootstepMicroSplash", Vector3(0, 0.04, 0), 8, 0.28, 0.55, 1.2, 45.0, Color(0.72, 0.86, 0.98, 0.72), 0.022, 0.044)
	_vfx_sprint_spray = _make_droplet_emitter(rig, "VFX_SprintSpray", Vector3(0, 0.06, 0), 18, 0.38, 1.35, 2.5, 36.0, Color(0.76, 0.89, 1.0, 0.78), 0.026, 0.056)
	_vfx_puddle_crown = _make_droplet_emitter(rig, "VFX_PuddleCrownSprint", Vector3(0, 0.05, 0), 26, 0.44, 1.6, 2.9, 62.0, Color(0.80, 0.92, 1.0, 0.84), 0.030, 0.064)
	_vfx_land_spray = _make_droplet_emitter(rig, "VFX_LandImpactSpray", Vector3(0, 0.04, 0), 20, 0.36, 1.25, 2.4, 72.0, Color(0.74, 0.88, 0.98, 0.80), 0.026, 0.058)
	_vfx_ledge_dust = _make_droplet_emitter(rig, "VFX_LedgeDripScrape", Vector3(0, 0.62, 0), 12, 0.45, 0.3, 1.0, 48.0, Color(0.68, 0.42, 0.30, 0.78), 0.022, 0.048)
	_vfx_raincoat_shake = _make_droplet_emitter(rig, "VFX_RaincoatShake", Vector3(0, 0.50, 0), 9, 0.30, 0.55, 1.25, 78.0, Color(0.74, 0.88, 1.0, 0.74), 0.020, 0.040)
	_vfx_grab_dust = _make_droplet_emitter(rig, "VFX_GrabDustBurst", Vector3(0, 0.30, 0), 10, 0.34, 0.45, 1.15, 60.0, Color(0.82, 0.74, 0.62, 0.65), 0.028, 0.058)

	# Soft cold monsoon breath vapor from Chotu's hood
	_vfx_cold_breath = GPUParticles3D.new()
	_vfx_cold_breath.name = "VFX_ColdBreathVapor"
	_vfx_cold_breath.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vfx_cold_breath.position = Vector3(0.0, 0.54, 0.0)
	_vfx_cold_breath.one_shot = true
	_vfx_cold_breath.explosiveness = 0.72
	_vfx_cold_breath.amount = 4
	_vfx_cold_breath.lifetime = 1.05
	_vfx_cold_breath.emitting = false

	var bpm := ParticleProcessMaterial.new()
	bpm.direction = Vector3(1.0, 0.35, 0.0)
	bpm.spread = 22.0
	bpm.initial_velocity_min = 0.28
	bpm.initial_velocity_max = 0.55
	bpm.gravity = Vector3(0.0, 0.25, 0.0)
	bpm.scale_min = 0.14
	bpm.scale_max = 0.34
	bpm.color = Color(0.86, 0.92, 0.98, 0.26)
	_vfx_cold_breath.process_material = bpm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.26, 0.26)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(0.84, 0.92, 0.99))
		sh.set_shader_parameter("softness", 2.1)
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.86, 0.92, 0.98, 0.26)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_vfx_cold_breath.draw_pass_1 = qm
	rig.add_child(_vfx_cold_breath)

func _make_droplet_emitter(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	amount: int,
	lifetime: float,
	vmin: float,
	vmax: float,
	spread: float,
	col: Color,
	smin: float,
	smax: float
) -> GPUParticles3D:
	var gp := GPUParticles3D.new()
	gp.name = node_name
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gp.position = pos
	gp.emitting = false
	gp.one_shot = true
	gp.explosiveness = 0.92
	gp.amount = amount
	gp.lifetime = lifetime

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = spread
	pm.initial_velocity_min = vmin
	pm.initial_velocity_max = vmax
	pm.gravity = Vector3(0.0, -9.8, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 1.15
	pm.color = col
	gp.process_material = pm

	var qm := QuadMesh.new()
	var quad_sz := clampf((smin + smax) * 0.52, 0.022, 0.048)
	qm.size = Vector2(quad_sz, quad_sz)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(col.r, col.g, col.b))
		sh.set_shader_parameter("opacity", clampf(col.a, 0.45, 0.80))
		sh.set_shader_parameter("softness", 2.5)
		sh.set_shader_parameter("hot_core", 0.25)
		qm.material = sh
	else:
		var dmat := StandardMaterial3D.new()
		dmat.albedo_color = col
		dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		qm.material = dmat
	gp.draw_pass_1 = qm
	parent.add_child(gp)
	return gp

func _setup_throw_aim_arc() -> void:
	_aim_arc_holder = Node3D.new()
	_aim_arc_holder.name = "DiegeticThrowArc"
	_aim_arc_holder.top_level = true
	_aim_arc_holder.visible = false
	add_child(_aim_arc_holder)

	var dot_count := 9
	for i in range(dot_count):
		var mi := MeshInstance3D.new()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sph := SphereMesh.new()
		var t := float(i) / float(dot_count - 1)
		var r := lerpf(0.032, 0.052, t) if i == dot_count - 1 else lerpf(0.026, 0.018, t)
		sph.radius = r
		sph.height = r * 2.0
		mi.mesh = sph
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(1.0, 0.78, 0.36, lerpf(0.75, 0.30, t))
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.74, 0.30)
		mat.emission_energy_multiplier = 1.4
		mi.material_override = mat
		_aim_arc_holder.add_child(mi)
		_aim_dots.append(mi)

func _compute_throw_velocities(power: float) -> Vector2:
	var p := clampf(power, 0.0, 1.0)
	var mult := _carried_prop.get_throw_speed_multiplier() if (_carried_prop != null and is_instance_valid(_carried_prop)) else 1.0
	var horiz := lerpf(THROW_SPEED_HORIZ_MIN, THROW_SPEED_HORIZ_MAX, p) * mult
	var up := lerpf(THROW_SPEED_UP_MIN, THROW_SPEED_UP_MAX, p) * mult
	return Vector2(horiz, up)

func _update_throw_aim_arc() -> void:
	if _aim_arc_holder == null:
		return
	var show_arc := _carried_prop != null and is_instance_valid(_carried_prop) and (
		_carry_phase == CarryPhase.HOLDING
		or _carry_phase == CarryPhase.THROW_CHARGE
		or _carry_phase == CarryPhase.THROW_WINDUP
	)
	_aim_arc_holder.visible = show_arc
	if not show_arc:
		return
	var fwd := facing_dir.normalized()
	if fwd.length_squared() < 0.01:
		fwd = Vector3(float(facing_sign), 0.0, 0.0)
	var preview_power := _throw_charge if (_carry_phase == CarryPhase.THROW_CHARGE or _carry_phase == CarryPhase.THROW_WINDUP) else 0.25
	var v_pair := _compute_throw_velocities(preview_power)
	var origin := global_position + fwd * 0.42 + Vector3(0.0, 0.44, 0.0)
	var v0 := fwd * v_pair.x + Vector3(0.0, v_pair.y, 0.0)
	var g := ProjectSettings.get_setting("physics/3d/default_gravity", 9.8) as float
	var dot_col := Color(0.95, 0.78, 0.36).lerp(Color(1.0, 0.38, 0.18), preview_power)
	for i in range(_aim_dots.size()):
		var t := (0.06 + preview_power * 0.025) * float(i + 1)
		var p := origin + v0 * t + Vector3(0.0, -0.5 * g * t * t, 0.0)
		if p.y < global_position.y + 0.03:
			p.y = global_position.y + 0.03
		_aim_dots[i].global_position = p
		var dmat := _aim_dots[i].material_override as StandardMaterial3D
		if dmat:
			var frac := float(i) / maxf(float(_aim_dots.size() - 1), 1.0)
			dmat.albedo_color = Color(dot_col.r, dot_col.g, dot_col.b, lerpf(0.82, 0.28, frac))
			dmat.emission = dot_col

func _setup_contact_shadow() -> void:
	# Grounded soft dark contact shadow under Chotu's feet (NO default light on Chotu!)
	_contact_shadow = MeshInstance3D.new()
	_contact_shadow.name = "ChotuContactShadow"
	_contact_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.24
	cyl.height = 0.012
	cyl.radial_segments = 16
	_contact_shadow.mesh = cyl
	_contact_shadow.position = Vector3(0.0, 0.014, 0.0)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.01, 0.015, 0.025, 0.56)
	_contact_shadow.material_override = smat
	add_child(_contact_shadow)

func _auto_mount_character_glb() -> void:
	if _model_mount == null:
		return
	if _model_mount.get_child_count() > 0:
		GlbAssetLoader.fix_pbr_materials(_model_mount, 0.54, 0.0, false, 1.0, true, Color.WHITE)
		if _graybox_visuals:
			_graybox_visuals.visible = false
		_proc_anim.bind_skeleton(_model_mount)
		return
	if ResourceLoader.exists(character_glb_path):
		var mounted := GlbAssetLoader.mount_uniform_grounded(
			_model_mount,
			character_glb_path,
			model_target_height,
			model_yaw_offset_deg,
			Vector3.ZERO,
			{
				"name": "ChotuRig",
				"roughness": 0.54,
				"metallic": 0.0,
				"keep_emissive": false,
				"enable_rim": true,
				"tint": Color(1.0, 0.98, 0.95)
			}
		)
		if mounted != null:
			_mounted_model = mounted
			if _graybox_visuals:
				_graybox_visuals.visible = false
			_proc_anim.bind_skeleton(_model_mount)

func attach_glb_model(glb_scene: PackedScene) -> void:
	if _model_mount == null or glb_scene == null:
		return
	for child in _model_mount.get_children():
		child.queue_free()
	var inst := glb_scene.instantiate() as Node3D
	if inst == null:
		return
	var aabb := GlbAssetLoader.compute_local_aabb(inst)
	var scale_factor := model_target_height / maxf(aabb.size.y, 0.001)
	var center := aabb.get_center()
	var wrapper := Node3D.new()
	wrapper.name = "ChotuRig"
	wrapper.rotation_degrees = Vector3(0.0, model_yaw_offset_deg, 0.0)
	inst.scale = Vector3.ONE * scale_factor
	inst.position = Vector3(-center.x * scale_factor, -aabb.position.y * scale_factor, -center.z * scale_factor)
	wrapper.add_child(inst)
	GlbAssetLoader.fix_pbr_materials(inst, 0.54, 0.0, false, 1.0, true, Color.WHITE)
	_model_mount.add_child(wrapper)
	_mounted_model = wrapper
	if _graybox_visuals:
		_graybox_visuals.visible = false
	_proc_anim.bind_skeleton(_model_mount)
	_refresh_animation_player()

func _refresh_animation_player() -> void:
	_anim_lookup.clear()
	if _model_mount:
		_anim_player = _find_animation_player(_model_mount)
	if _anim_player == null:
		_anim_player = get_node_or_null("AnimationPlayer")
	if _anim_player == null:
		return

	var loop_clips := ["idle", "walk", "sprint", "run", "crouch_walk", "crawl", "crouch_idle", "push", "pull", "climb"]
	var raw_list := _anim_player.get_animation_list()
	for raw_name in raw_list:
		var lower := String(raw_name).to_lower()
		_anim_lookup[lower] = String(raw_name)
		var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
		_anim_lookup[short_name] = String(raw_name)
		var anim_res := _anim_player.get_animation(raw_name)
		if anim_res != null:
			if short_name in loop_clips:
				anim_res.loop_mode = Animation.LOOP_LINEAR
			elif short_name == "jump" or short_name == "death" or short_name == "land":
				anim_res.loop_mode = Animation.LOOP_NONE

	_play_anim("idle", 0.05, 1.0)

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_animation_player(c)
		if found:
			return found
	return null

func _resolve_anim(clip_key: String) -> String:
	var k := clip_key.to_lower()
	if _anim_lookup.has(k):
		return String(_anim_lookup[k])
	match k:
		"run":
			if _anim_lookup.has("sprint"):
				return String(_anim_lookup["sprint"])
		"crawl", "crouch", "crouch_idle":
			if _anim_lookup.has("crouch_walk"):
				return String(_anim_lookup["crouch_walk"])
		"push_pull", "push", "pull":
			if _anim_lookup.has("walk"):
				return String(_anim_lookup["walk"])
		"fall", "climb", "climb_idle", "ledge_hoist":
			if _anim_lookup.has("jump"):
				return String(_anim_lookup["jump"])
	return ""

func get_facing_sign() -> int:
	return facing_sign

func get_facing_vector() -> Vector3:
	return facing_dir

func set_external_wind(force_x: float) -> void:
	_external_wind_x = force_x

# =============================================================================
# CONTEXTUAL 2-DIRECTIONAL / 4-DIRECTIONAL DEPTH ZONE MANAGEMENT
# =============================================================================

func enter_depth_zone(cfg: Dictionary) -> void:
	var zid := String(cfg.get("id", ""))
	for i in range(_depth_zones.size() - 1, -1, -1):
		if String(_depth_zones[i].get("id", "")) == zid:
			_depth_zones.remove_at(i)
	_depth_zones.append(cfg)
	_refresh_depth_zone_state()

func exit_depth_zone(zone_id: String) -> void:
	for i in range(_depth_zones.size() - 1, -1, -1):
		if String(_depth_zones[i].get("id", "")) == zone_id:
			_depth_zones.remove_at(i)
			break
	_refresh_depth_zone_state()

func _refresh_depth_zone_state() -> void:
	if _depth_zones.is_empty():
		is_4d_movement_active = false
		active_depth_zone_label = ""
		z_bound_min = track_z_center - 0.04
		z_bound_max = track_z_center + 0.04
		# Snap facing cleanly back to 2-directional left/right
		facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
		_target_visual_yaw = 0.0 if facing_sign > 0 else PI
		_update_ledge_ray_directions()
	else:
		var top: Dictionary = _depth_zones[_depth_zones.size() - 1]
		is_4d_movement_active = true
		active_depth_zone_label = String(top.get("label", "Open Courtyard"))
		z_bound_min = float(top.get("z_min", -1.45))
		z_bound_max = float(top.get("z_max", 1.35))
		track_z_center = float(top.get("return_z", 0.0))
	GullyEventBus.movement_mode_changed.emit(is_4d_movement_active, active_depth_zone_label)

func enter_crawlspace() -> void:
	_crawlspace_count += 1
	is_in_crawlspace = true
	_emit_exposure()

func exit_crawlspace() -> void:
	_crawlspace_count = maxi(0, _crawlspace_count - 1)
	is_in_crawlspace = _crawlspace_count > 0
	_emit_exposure()

func enter_puddle() -> void:
	_puddle_count += 1
	is_in_puddle = true

func exit_puddle() -> void:
	_puddle_count = maxi(0, _puddle_count - 1)
	is_in_puddle = _puddle_count > 0

func register_interactable(node: Node) -> void:
	if not _nearby_interactables.has(node):
		_nearby_interactables.append(node)

func unregister_interactable(node: Node) -> void:
	_nearby_interactables.erase(node)
	if _grabbed_prop == node:
		_release_grab()

func register_hiding_spot(spot: HidingSpot) -> void:
	if not _nearby_hiding_spots.has(spot):
		_nearby_hiding_spots.append(spot)

func unregister_hiding_spot(spot: HidingSpot) -> void:
	_nearby_hiding_spots.erase(spot)
	if _active_hiding_spot == spot and not is_hidden_in_spot:
		_active_hiding_spot = null
		_hide_hold_timer = 0.0

func _on_tension_changed(tension: float, _tier: int) -> void:
	if tension - _prev_tension >= 0.25 and tension >= 0.45:
		_trigger_fear_flinch()
	_prev_tension = _current_tension
	_current_tension = tension

func _on_crow_alarm_flinch(alarm_pos: Vector3) -> void:
	if global_position.distance_to(alarm_pos) <= 18.0:
		_trigger_fear_flinch()

func _on_trauma_flinch(amount: float, source_pos: Vector3) -> void:
	if amount >= 0.14 and (source_pos == Vector3.ZERO or global_position.distance_to(source_pos) <= 24.0):
		_trigger_fear_flinch()

func _trigger_fear_flinch() -> void:
	if is_dead or is_hidden_in_spot or _flinch_cooldown > 0.0 or _grabbed_prop != null or is_climbing or is_hoisting_ledge:
		return
	_flinch_timer = FEAR_FLINCH_SEC
	_flinch_cooldown = 2.4
	_trigger_particle(_vfx_raincoat_shake)

func _update_ledge_ray_directions() -> void:
	var dir := facing_dir.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector3(float(facing_sign), 0.0, 0.0)
	_ledge_chest_ray.target_position = dir * 0.38
	_ledge_head_ray.target_position = dir * 0.48
	_ledge_surface_ray.position = Vector3(dir.x * 0.42, 0.98, dir.z * 0.42)
	if _edge_drop_ray:
		_edge_drop_ray.position = Vector3(dir.x * 0.32, 0.24, dir.z * 0.32)
	if _climb_down_floor_ray:
		_climb_down_floor_ray.position = Vector3(dir.x * 0.44, 0.22, dir.z * 0.44)
	if _stair_shin_ray:
		_stair_shin_ray.target_position = dir * 0.36
	if _stair_step_ray:
		_stair_step_ray.position = Vector3(dir.x * 0.34, 0.62, dir.z * 0.34)

func _physics_process(delta: float) -> void:
	_anim_time += delta
	if is_dead:
		var unscaled_dt := delta / maxf(Engine.time_scale, 0.02)
		_death_collapse_progress = clampf(_death_collapse_progress + unscaled_dt / 1.35, 0.0, 1.0)
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.DEATH_COLLAPSE, _death_collapse_progress, 0.0, 0.0)
		_update_throw_aim_arc()
		return

	if _contact_shadow:
		_contact_shadow.visible = is_on_floor() and not is_climbing and not is_hoisting_ledge and not is_hidden_in_spot

	# Cold breath vapor puffs in midnight monsoon air
	_process_ambient_body_vfx(delta)
	_update_throw_aim_arc()

	# Smoothly rotate visual root toward facing direction & track turn angular delta for banking + head look
	var prev_yaw := _visual_root.rotation.y if _visual_root else 0.0
	if _visual_root:
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, _target_visual_yaw, clampf(turn_lerp_speed * delta, 0.0, 1.0))

	# 0. Hidden inside a HidingSpot alcove (Hold [H] / [E] to unhide!)
	if is_hidden_in_spot:
		_process_hidden_in_spot(delta)
		return

	# 1. Multi-phase Ledge Grab -> Hang -> Pull Body Up -> Settle Down / High-Ledge Climb Down!
	if _ledge_phase != LedgePhase.NONE:
		_process_ledge_hoist(delta)
		return

	# 1b. Tall stone stair climbing step-up animation!
	if _is_stair_climbing:
		_process_stair_climb(delta)
		return

	# 2. Pick Up / Lift Up / Put Down / Charge Throw / Throw Windup / Throw Release transitions!
	if (
		_carry_phase == CarryPhase.PICKUP_DOWN
		or _carry_phase == CarryPhase.LIFT_UP
		or _carry_phase == CarryPhase.PUT_DOWN
		or _carry_phase == CarryPhase.THROW_CHARGE
		or _carry_phase == CarryPhase.THROW_WINDUP
		or _carry_phase == CarryPhase.THROW_RELEASE
	):
		_process_carry_transition(delta)
		return

	# 3. Realistic High Steam Valve Climb -> Hang & Crank -> Drop Down!
	if _valve_phase != ValvePhase.NONE:
		_process_valve_climb(delta)
		return

	# 4. Full-body physical interaction lock (Meter Box smash, Diya kneel, Stall/Rickshaw knock!)
	if _active_interact_target != null:
		_process_action_interaction(delta)
		return

	var input_x := Input.get_axis("move_left", "move_right")
	var raw_input_z := Input.get_axis("move_in", "move_out")
	# W/S only activates for ground walking inside contextual 4D DepthWalkZones (still active when climbing!)
	var input_z := raw_input_z if (is_4d_movement_active and _grabbed_prop == null and not is_in_crawlspace) else 0.0

	# Track completely idle no-button time so Chotu enters FEAR_IDLE automatically when player stops pressing buttons!
	var any_player_input := (
		absf(input_x) > 0.08
		or absf(raw_input_z) > 0.08
		or Input.is_action_pressed("jump")
		or Input.is_action_pressed("crouch")
		or Input.is_action_pressed("sprint")
		or Input.is_action_pressed("interact")
		or Input.is_action_pressed("throw_item")
		or Input.is_action_pressed("hide_cover")
	)
	if any_player_input:
		_no_input_timer = 0.0
	else:
		_no_input_timer += delta

	# Normalize diagonal 4D vector so diagonal speed matches cardinal speed
	var move_2d := Vector2(input_x, input_z)
	if move_2d.length() > 1.0:
		move_2d = move_2d.normalized()

	# Climbing state (W/S climbs up/down regardless of 2D/4D zone!)
	if is_climbing and _active_cable:
		_process_climbing(delta, input_x, raw_input_z)
		return

	# Full 3D facing inside 4D zones; pure 2-directional facing outside!
	if _grabbed_prop == null:
		if is_4d_movement_active and move_2d.length() > 0.12:
			facing_dir = Vector3(move_2d.x, 0.0, move_2d.y).normalized()
			if absf(move_2d.x) > 0.15:
				facing_sign = 1 if move_2d.x > 0.0 else -1
			_target_visual_yaw = atan2(-facing_dir.z, facing_dir.x)
			_update_ledge_ray_directions()
		elif not is_4d_movement_active and absf(input_x) > 0.10:
			facing_sign = 1 if input_x > 0.0 else -1
			facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
			_target_visual_yaw = 0.0 if facing_sign > 0 else PI
			_update_ledge_ray_directions()

	# High-ledge careful climb-down: if standing near a high drop (> 0.95m), pressing Crouch or walking slowly toward edge grabs & climbs down!
	if is_on_floor() and _carried_prop == null and _grabbed_prop == null and not is_in_crawlspace:
		if _try_start_ledge_climb_down(input_x, move_2d.length()):
			return

	# Crouch & full-width ceiling check (supports both Hold & Toggle crouch from Controller Settings!)
	var settings_mgr := get_node_or_null("/root/GameSettingsManager")
	var use_toggle_crouch := settings_mgr != null and bool(settings_mgr.get("crouch_toggle"))
	if use_toggle_crouch:
		if Input.is_action_just_pressed("crouch") and _carried_prop == null and _grabbed_prop == null:
			_crouch_toggled_on = not _crouch_toggled_on
		if _carried_prop != null or _grabbed_prop != null:
			_crouch_toggled_on = false
	else:
		_crouch_toggled_on = false
	var crouch_input := _crouch_toggled_on if use_toggle_crouch else Input.is_action_pressed("crouch")
	var want_crouch := (crouch_input and _carried_prop == null and _grabbed_prop == null) or is_in_crawlspace
	if not want_crouch and is_crouching and _stand_ceiling_cast:
		_stand_ceiling_cast.force_shapecast_update()
		if _stand_ceiling_cast.is_colliding():
			want_crouch = true
	if want_crouch != is_crouching:
		is_crouching = want_crouch
		_apply_crouch_capsule(is_crouching)
		_trigger_particle(_vfx_raincoat_shake)
		GullyAudioManager.play_sfx("sfx_chotu_raincoat_rustle", global_position, true, 8.0)

	# Interact / Hide Spot / Grab Crate / Pick Up & Put Down Prop / Valve / Cable / Clue
	_handle_interactions()
	if is_hidden_in_spot:
		return

	# Jump buffering & coyote time
	if is_on_floor():
		_coyote_timer = COYOTE_TIME
		if not _was_on_floor:
			_on_landed()
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	# Sprint only when standing, moving, and hands free
	is_sprinting = Input.is_action_pressed("sprint") and not is_crouching and _grabbed_prop == null and _carried_prop == null and move_2d.length() > 0.12
	if is_sprinting and is_on_floor():
		_sprint_sustain_timer += delta
		if absf(move_2d.x) > 0.15:
			var cur_dir := 1.0 if move_2d.x > 0.0 else -1.0
			if _was_sprinting_last_frame and _last_sprint_dir_x != 0.0 and cur_dir != _last_sprint_dir_x and _sprint_sustain_timer > 0.35:
				_skid_stop_timer = SKID_STOP_SEC
				_trigger_particle(_vfx_sprint_spray)
				GullyAudioManager.play_sfx("sfx_puddle_splash_step_walk", global_position, true, 9.0)
			_last_sprint_dir_x = cur_dir
		_tired_pant_timer = 0.0
	else:
		if _was_sprinting_last_frame and is_on_floor():
			if move_2d.length() < 0.12 and _sprint_sustain_timer >= 0.45:
				_skid_stop_timer = SKID_STOP_SEC
				_trigger_particle(_vfx_sprint_spray)
			if _sprint_sustain_timer >= 2.6:
				_tired_pant_timer = TIRED_PANT_SEC
				_breath_timer = 0.10
		_sprint_sustain_timer = maxf(0.0, _sprint_sustain_timer - delta * 2.0)
		if move_2d.length() > 0.15:
			_tired_pant_timer = 0.0
	_was_sprinting_last_frame = is_sprinting

	# Horizontal speed (slower haunted pacing; extra heavy when carrying Heavy Breaker Block!)
	var move_speed := WALK_SPEED
	if _grabbed_prop != null:
		move_speed = GRAB_MOVE_SPEED
	elif _carried_prop != null:
		move_speed = HEAVY_HOLD_WALK_SPEED if _carried_prop.is_heavy_object() else HOLD_WALK_SPEED
	elif is_crouching:
		move_speed = CROUCH_SPEED
	elif is_sprinting:
		move_speed = SPRINT_SPEED

	# Tick fear flinch, landing crouch, skid, pant, and interaction timers
	_flinch_timer = maxf(0.0, _flinch_timer - delta)
	_flinch_cooldown = maxf(0.0, _flinch_cooldown - delta)
	_land_heavy_timer = maxf(0.0, _land_heavy_timer - delta)
	_land_soft_timer = maxf(0.0, _land_soft_timer - delta)
	_skid_stop_timer = maxf(0.0, _skid_stop_timer - delta)
	_tired_pant_timer = maxf(0.0, _tired_pant_timer - delta)
	if _action_anim_timer > 0.0:
		_action_anim_timer = maxf(0.0, _action_anim_timer - delta)
		if _action_anim_timer <= 0.0:
			_action_anim_pose = ChotuProceduralAnimator.ActionPose.NONE

	if _grabbed_prop != null:
		# Contextual Front-Drag vs Back-Drag:
		# - Pushing into crate -> faces crate (GRAB_PUSH_WALK)
		# - Pulling away -> starts Front Pull (GRAB_PULL_WALK); holding pull > 0.65s or holding Shift pivots Chotu's back to crate (DRAG_BACK_PULL)!
		var toward_crate := input_x * float(_drag_crate_side)
		if toward_crate > 0.08:
			_drag_from_back = false
			_pull_sustain_timer = 0.0
			facing_sign = _drag_crate_side
			facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
			_target_visual_yaw = 0.0 if facing_sign > 0 else PI
		elif toward_crate < -0.08:
			_pull_sustain_timer += delta
			if Input.is_action_pressed("sprint") or _pull_sustain_timer >= 0.65:
				_drag_from_back = true
				facing_sign = -_drag_crate_side
				facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
				_target_visual_yaw = 0.0 if facing_sign > 0 else PI
		else:
			_pull_sustain_timer = maxf(0.0, _pull_sustain_timer - delta * 1.5)

		# Move Chotu and swept crate cleanly in lockstep at exact physical hand contact distance.
		# When pulling away from the crate, also sweep Chotu's own body backward so he never clips into a wall behind him!
		var drag_spd := GRAB_MOVE_SPEED * (1.08 if _drag_from_back else 1.0)
		var eff_speed_x := input_x * drag_spd
		if toward_crate < -0.08 and absf(eff_speed_x) > 0.001:
			var desired_pull_dx := eff_speed_x * delta
			var player_sweep_xf := global_transform.translated(Vector3(0.0, 0.04, 0.0))
			if test_move(player_sweep_xf, Vector3(desired_pull_dx, 0.0, 0.0)):
				var lo := 0.0
				var hi := 1.0
				for _step in range(6):
					var mid := (lo + hi) * 0.5
					if test_move(player_sweep_xf, Vector3(desired_pull_dx * mid, 0.0, 0.0)):
						hi = mid
					else:
						lo = mid
				eff_speed_x = (desired_pull_dx * lo) / maxf(delta, 0.001)
		var crate_dx := _grabbed_prop.apply_push_pull(eff_speed_x, delta)
		var contact_dist := _grabbed_prop.get_half_width() + CAPSULE_RADIUS + 0.04
		var ideal_chotu_x := _grabbed_prop.global_position.x - float(_drag_crate_side) * contact_dist
		var align_vel_x := clampf((ideal_chotu_x - global_position.x) * 14.0, -3.0, 3.0)
		velocity.x = (crate_dx / maxf(delta, 0.001)) + align_vel_x * 0.25 if absf(input_x) > 0.05 else align_vel_x
		velocity.z = 0.0
		if absf(crate_dx) > 0.001:
			GullyEventBus.noise_emitted.emit(global_position, 0.55, 14.0, &"crate_drag")
		var drag_hint := "Drag" if _drag_from_back else "Push / Pull"
		GullyEventBus.interaction_hint_changed.emit(true, drag_hint, _grabbed_prop.global_position + Vector3(0.0, 1.15, 0.0))
	else:
		velocity.x = move_2d.x * move_speed + _external_wind_x
		if is_4d_movement_active:
			velocity.z = move_2d.y * move_speed
		else:
			# Smoothly guide Chotu back onto the 2D track center when leaving a 4D courtyard
			var z_err := track_z_center - global_position.z
			velocity.z = clampf(z_err * 8.0, -3.5, 3.5) if absf(z_err) > 0.015 else 0.0

	# Tall stone stair climb check when moving or jumping toward a tall step riser (0.18m..0.54m)
	if is_on_floor() and not is_crouching and _grabbed_prop == null and _carried_prop == null and move_2d.length() > 0.25:
		if _try_start_stair_climb(_jump_buffer_timer > 0.0):
			_jump_buffer_timer = 0.0
			return

	# Gravity & Jump execution
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
		if Input.is_action_just_released("jump") and velocity.y > 0.0:
			velocity.y *= JUMP_RELEASE_MULT
		if _carried_prop == null and _grabbed_prop == null:
			_check_ledge_grab(move_2d.length())
	elif _jump_buffer_timer > 0.0 and _coyote_timer > 0.0 and not is_crouching and _grabbed_prop == null:
		var jump_mult := 0.72 if (_carried_prop != null and _carried_prop.is_heavy_object()) else (0.84 if _carried_prop != null else 1.0)
		velocity.y = JUMP_VELOCITY * jump_mult
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_squash_y = 1.15
		_squash_vel = 0.0
		GullyAudioManager.play_sfx("sfx_chotu_jump_takeoff", global_position, true, 10.0)
		GullyEventBus.noise_emitted.emit(global_position, 0.30, 8.0, &"jump")
		GullyEventBus.foot_ripple_requested.emit(global_position, 0.55)
		_trigger_particle(_vfx_micro_splash)
		_play_anim("jump", 0.08, 1.45, true)

	if not is_on_floor():
		_last_air_vy = minf(_last_air_vy, velocity.y)
		if velocity.y < -1.8:
			_air_fall_time += delta
		else:
			_air_fall_time = 0.0
	else:
		_air_fall_time = 0.0

	_was_on_floor = is_on_floor()
	move_and_slide()

	# Keep Chotu cleanly clamped within active Z bounds
	if is_4d_movement_active:
		global_position.z = clampf(global_position.z, z_bound_min, z_bound_max)
	else:
		if absf(global_position.z - track_z_center) < 0.02:
			global_position.z = track_z_center

	# Keep carried object anchored to Chotu's hands
	if _carried_prop != null and is_instance_valid(_carried_prop):
		var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
		_carried_prop.update_carry_pose(global_position, cur_yaw)

	# Footstep cadence tuned for tiny 0.66m Chotu steps
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and horiz_speed > 0.20:
		_step_distance_acc += horiz_speed * delta
		var stride := 0.46 if is_crouching else (0.82 if is_sprinting else 0.60)
		if _step_distance_acc >= stride:
			_step_distance_acc = 0.0
			_emit_footstep()

	# Track continuous idle time in monsoon rain for subtle cold shiver animation
	if is_on_floor() and horiz_speed < 0.12 and not is_in_crawlspace and _grabbed_prop == null and _carried_prop == null:
		_idle_rain_timer += delta
	else:
		_idle_rain_timer = 0.0

	_emit_exposure()
	_update_locomotion_anim(input_x, horiz_speed)
	var yaw_rate := (angle_difference(prev_yaw, _visual_root.rotation.y) / maxf(delta, 0.001)) if _visual_root else 0.0
	_update_secondary_motion(delta, input_x, horiz_speed, yaw_rate)

func _process_ambient_body_vfx(delta: float) -> void:
	# Cold breath vapor puffs faster under high tension
	_breath_timer -= delta
	var interval := lerpf(2.8, 0.95, clampf(_current_tension, 0.0, 1.0))
	if _breath_timer <= 0.0 and _vfx_cold_breath:
		_breath_timer = interval
		var bpm := _vfx_cold_breath.process_material as ParticleProcessMaterial
		if bpm:
			bpm.direction = Vector3(facing_dir.x, 0.35, facing_dir.z).normalized()
		_vfx_cold_breath.position = Vector3(facing_dir.x * 0.12, 0.30 if is_crouching else 0.54, facing_dir.z * 0.12)
		_trigger_particle(_vfx_cold_breath)

	# Periodic rainwater shake off Chotu's hood when standing idle in the monsoon
	if is_on_floor() and velocity.length() < 0.15 and not is_in_crawlspace:
		_coat_shake_timer -= delta
		if _coat_shake_timer <= 0.0:
			_coat_shake_timer = 5.2
			_trigger_particle(_vfx_raincoat_shake)

func _process_climbing(delta: float, input_x: float, input_z: float) -> void:
	var climb_y := -input_z # W/Up climbs upward, S/Down climbs downward
	velocity = Vector3(input_x * CLIMB_SPEED * 0.60, climb_y * CLIMB_SPEED, 0.0)
	move_and_slide()
	_play_anim("idle", 0.14, 0.4)
	if climb_y > 0.15:
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.CLIMB_UP, 0.0, 0.0)
	elif climb_y < -0.15:
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.CLIMB_DOWN, 0.0, 0.0)
	else:
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.CLIMB_HOLD, 0.0, 0.0)
	_update_secondary_motion(delta, input_x, velocity.length(), 0.0)

	if Input.is_action_just_pressed("jump"):
		is_climbing = false
		_active_cable = null
		velocity.y = JUMP_VELOCITY * 0.78
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
	elif not Input.is_action_pressed("interact"):
		# Clean release without unwanted upward launch
		is_climbing = false
		_active_cable = null
		velocity.y = minf(velocity.y, 0.0)
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)

func _process_hidden_in_spot(delta: float) -> void:
	velocity = Vector3.ZERO
	if _active_hiding_spot == null or not is_instance_valid(_active_hiding_spot):
		_exit_hiding_spot()
		return
	var anchor := _active_hiding_spot.get_hide_world_position()
	global_position = global_position.lerp(anchor, clampf(delta * 10.0, 0.0, 1.0))
	# Face out toward the alley slightly to peek at predators passing by
	_target_visual_yaw = -PI * 0.5
	_play_anim("idle", 0.14, 0.30)
	_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HIDE_SPOT_CROUCH, _current_tension, 0.0, _compute_threat_look_yaw())
	_emit_exposure()

	var hold_unhide := Input.is_action_pressed("hide_cover") or Input.is_action_pressed("interact")
	var req_dur := maxf(_active_hiding_spot.hold_exit_duration, 0.20)
	if hold_unhide:
		_hide_hold_timer += delta
		var pct := int(clampf((_hide_hold_timer / req_dur) * 100.0, 0.0, 100.0))
		GullyEventBus.interaction_hint_changed.emit(true, "HOLD_HIDE:Unhide (%d%%)" % pct, global_position + Vector3(0.0, 0.85, 0.0))
		if _hide_hold_timer >= req_dur:
			_exit_hiding_spot()
	else:
		_hide_hold_timer = maxf(0.0, _hide_hold_timer - delta * 2.5)
		GullyEventBus.interaction_hint_changed.emit(true, "HOLD_HIDE:Unhide", global_position + Vector3(0.0, 0.85, 0.0))
	_update_secondary_motion(delta, 0.0, 0.0, 0.0)

func _enter_hiding_spot(spot: HidingSpot) -> void:
	if spot == null:
		return
	_release_grab()
	_active_hiding_spot = spot
	_active_hiding_spot.set_occupied(true)
	is_hidden_in_spot = true
	_hide_hold_timer = 0.0
	is_crouching = true
	_apply_crouch_capsule(true)
	GullyAudioManager.play_sfx("sfx_chotu_hide_enter", global_position, true, 8.0)
	GullyEventBus.hide_state_changed.emit(true, spot.spot_label)
	_emit_exposure()

func _exit_hiding_spot() -> void:
	var exit_pos := global_position
	if _active_hiding_spot != null and is_instance_valid(_active_hiding_spot):
		exit_pos = _active_hiding_spot.get_exit_world_position()
		_active_hiding_spot.set_occupied(false)
	is_hidden_in_spot = false
	_active_hiding_spot = null
	_hide_hold_timer = 0.0
	global_position = Vector3(exit_pos.x, global_position.y, track_z_center if not is_4d_movement_active else exit_pos.z)
	is_crouching = false
	_apply_crouch_capsule(false)
	facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
	_target_visual_yaw = 0.0 if facing_sign > 0 else PI
	GullyAudioManager.play_sfx("sfx_chotu_hide_exit", global_position, true, 8.0)
	GullyEventBus.hide_state_changed.emit(false, "")
	GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
	_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
	_emit_exposure()

func _try_start_stair_climb(jump_pressed: bool) -> bool:
	if _stair_shin_ray == null or _stair_step_ray == null:
		return false
	_stair_shin_ray.force_raycast_update()
	if not _stair_shin_ray.is_colliding():
		return false
	_stair_step_ray.force_raycast_update()
	if not _stair_step_ray.is_colliding():
		return false
	if _stair_step_ray.get_collision_normal().y < 0.72:
		return false
	var step_top_y := _stair_step_ray.get_collision_point().y + 0.02
	var step_dy := step_top_y - global_position.y
	# Tall risers (0.18m..0.52m): small steps climb smoothly; very tall steps (> 0.34m) require jump or deliberate push!
	if step_dy < 0.18 or step_dy > 0.54:
		return false
	if step_dy > 0.34 and not jump_pressed:
		return false
	var dir := facing_dir.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector3(float(facing_sign), 0.0, 0.0)
	var dest := Vector3(global_position.x + dir.x * 0.38, step_top_y, global_position.z + dir.z * 0.38)
	if test_move(Transform3D(Basis.IDENTITY, dest), Vector3(0.0, 0.02, 0.0)):
		return false
	_is_stair_climbing = true
	_stair_timer = 0.0
	_stair_start_pos = global_position
	_stair_end_pos = dest
	velocity = Vector3.ZERO
	GullyAudioManager.play_sfx("sfx_chotu_stair_climb_step", global_position, true, 8.0)
	_trigger_particle(_vfx_ledge_dust)
	return true

func _process_stair_climb(delta: float) -> void:
	_stair_timer += delta
	velocity = Vector3.ZERO
	var t := clampf(_stair_timer / STAIR_CLIMB_SEC, 0.0, 1.0)
	var ease_t := t * t * (3.0 - 2.0 * t)
	var arc_pos := _stair_start_pos.lerp(_stair_end_pos, ease_t)
	arc_pos.y += sin(t * PI) * 0.12
	global_position = arc_pos
	_play_anim("idle", 0.08, 0.25)
	_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.STAIR_CLIMB, ease_t, 0.0, 0.0)
	_update_secondary_motion(delta, 0.0, 0.0, 0.0)
	if _stair_timer >= STAIR_CLIMB_SEC:
		global_position = _stair_end_pos
		_is_stair_climbing = false
		_squash_y = 0.90
		GullyEventBus.foot_ripple_requested.emit(global_position, 0.32)
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)

func _try_start_ledge_climb_down(input_x: float, move_mag: float) -> bool:
	if _edge_drop_ray == null or _climb_down_floor_ray == null:
		return false
	_edge_drop_ray.force_raycast_update()
	if _edge_drop_ray.is_colliding():
		return false
	_climb_down_floor_ray.force_raycast_update()
	if not _climb_down_floor_ray.is_colliding():
		return false
	if _climb_down_floor_ray.get_collision_normal().y < 0.72:
		return false
	var land_pt := _climb_down_floor_ray.get_collision_point()
	var drop_h := global_position.y - land_pt.y
	if drop_h < 0.90 or drop_h > 3.60:
		return false
	# Show contextual hint near high edge; grab & climb down slowly when pressing Crouch or walking slowly toward edge (not sprinting!)
	var dir := facing_dir.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector3(float(facing_sign), 0.0, 0.0)
	var walking_off_edge := move_mag > 0.15 and not Input.is_action_pressed("sprint") and not Input.is_action_pressed("jump") and (input_x * float(facing_sign) > 0.10 or is_4d_movement_active)
	var explicit_climb_down := Input.is_action_just_pressed("crouch")
	if not walking_off_edge and not explicit_climb_down:
		return false
	is_hoisting_ledge = true
	_ledge_phase = LedgePhase.CLIMB_DOWN_TURN
	_ledge_timer = 0.0
	_ledge_start_pos = global_position
	_climb_down_face_dir = -dir
	_climb_down_edge_pos = Vector3(global_position.x + dir.x * 0.34, global_position.y - 0.44, global_position.z + dir.z * 0.34)
	_climb_down_land_pos = Vector3(land_pt.x, land_pt.y + 0.03, land_pt.z)
	velocity = Vector3.ZERO
	_target_visual_yaw = atan2(-_climb_down_face_dir.z, _climb_down_face_dir.x)
	GullyAudioManager.play_sfx("sfx_chotu_ledge_climb_down", global_position, true, 9.0)
	_trigger_particle(_vfx_ledge_dust)
	return true

func _process_ledge_hoist(delta: float) -> void:
	_ledge_timer += delta
	velocity = Vector3.ZERO
	match _ledge_phase:
		LedgePhase.HANG:
			var t := clampf(_ledge_timer / LEDGE_HANG_SEC, 0.0, 1.0)
			global_position = _ledge_start_pos.lerp(_ledge_hang_pos, t)
			_play_anim("idle", 0.08, 0.2)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.LEDGE_HANG, t, 0.0)
			if Input.is_action_pressed("crouch"):
				_ledge_phase = LedgePhase.NONE
				is_hoisting_ledge = false
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
				return
			if _ledge_timer >= LEDGE_HANG_SEC:
				_ledge_phase = LedgePhase.PULL_UP
				_ledge_timer = 0.0
				_trigger_particle(_vfx_ledge_dust)
		LedgePhase.PULL_UP:
			var t := clampf(_ledge_timer / LEDGE_PULL_UP_SEC, 0.0, 1.0)
			var ease_t := t * t * (3.0 - 2.0 * t)
			var mid := Vector3(_ledge_hang_pos.x, _ledge_top_pos.y + 0.06, _ledge_hang_pos.z)
			global_position = _ledge_hang_pos.lerp(mid, ease_t).lerp(_ledge_top_pos, ease_t * 0.75)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.LEDGE_PULL_UP, ease_t, 0.0)
			if _ledge_timer >= LEDGE_PULL_UP_SEC:
				_ledge_phase = LedgePhase.SETTLE_DOWN
				_ledge_timer = 0.0
				_squash_y = 0.84
				GullyAudioManager.play_sfx("sfx_chotu_land_wet_stone", global_position, true, 9.0)
				GullyEventBus.foot_ripple_requested.emit(_ledge_top_pos, 0.45)
				_trigger_particle(_vfx_micro_splash)
		LedgePhase.SETTLE_DOWN:
			var t := clampf(_ledge_timer / LEDGE_SETTLE_SEC, 0.0, 1.0)
			global_position = global_position.lerp(_ledge_top_pos, clampf(delta * 16.0, 0.0, 1.0))
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.LEDGE_SETTLE_DOWN, t, 0.0)
			if _ledge_timer >= LEDGE_SETTLE_SEC:
				global_position = _ledge_top_pos
				_ledge_phase = LedgePhase.NONE
				is_hoisting_ledge = false
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
		LedgePhase.CLIMB_DOWN_TURN:
			var t := clampf(_ledge_timer / LEDGE_CLIMB_DOWN_TURN_SEC, 0.0, 1.0)
			var ease_t := t * t * (3.0 - 2.0 * t)
			global_position = _ledge_start_pos.lerp(_climb_down_edge_pos, ease_t)
			_play_anim("idle", 0.08, 0.2)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.LEDGE_CLIMB_DOWN, ease_t * 0.35, 0.0)
			if _ledge_timer >= LEDGE_CLIMB_DOWN_TURN_SEC:
				_ledge_phase = LedgePhase.CLIMB_DOWN_DESCEND
				_ledge_timer = 0.0
		LedgePhase.CLIMB_DOWN_DESCEND:
			var t := clampf(_ledge_timer / LEDGE_CLIMB_DOWN_DESCEND_SEC, 0.0, 1.0)
			var ease_t := t * t * (3.0 - 2.0 * t)
			global_position = _climb_down_edge_pos.lerp(_climb_down_land_pos, ease_t)
			_play_anim("idle", 0.08, 0.2)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.LEDGE_CLIMB_DOWN, 0.35 + ease_t * 0.65, 0.0)
			if _ledge_timer >= LEDGE_CLIMB_DOWN_DESCEND_SEC:
				global_position = _climb_down_land_pos
				_ledge_phase = LedgePhase.NONE
				is_hoisting_ledge = false
				_squash_y = 0.86
				_land_soft_timer = LAND_SOFT_SEC
				facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
				_target_visual_yaw = 0.0 if facing_sign > 0 else PI
				GullyAudioManager.play_sfx("sfx_chotu_land_wet_stone", global_position, true, 9.0)
				GullyEventBus.foot_ripple_requested.emit(global_position, 0.40)
				_trigger_particle(_vfx_micro_splash)
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
	_update_secondary_motion(delta, 0.0, 0.0, 0.0)

func _process_carry_transition(delta: float) -> void:
	_carry_timer += delta
	velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 14.0, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 14.0, 0.0, 1.0))
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	move_and_slide()
	_play_anim("idle", 0.12, 0.35)

	match _carry_phase:
		CarryPhase.PICKUP_DOWN:
			var t := clampf(_carry_timer / PICKUP_DOWN_SEC, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.PICKUP_DOWN, t, 0.0)
			if _carry_timer >= PICKUP_DOWN_SEC:
				if _pending_carry_prop != null and is_instance_valid(_pending_carry_prop):
					_carried_prop = _pending_carry_prop
					_pending_carry_prop = null
					_carried_prop.begin_carry(self)
					_trigger_particle(_vfx_grab_dust)
					var sfx := "sfx_chotu_pickup_heavy_block" if _carried_prop.is_heavy_object() else "sfx_chotu_pickup_prop"
					GullyAudioManager.play_sfx(sfx, global_position, true, 8.0)
					_carry_phase = CarryPhase.LIFT_UP
					_carry_timer = 0.0
				else:
					_carry_phase = CarryPhase.NONE
					_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
		CarryPhase.LIFT_UP:
			var t := clampf(_carry_timer / LIFT_UP_SEC, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.LIFT_UP, t, 0.0)
			if _carried_prop != null and is_instance_valid(_carried_prop):
				var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
				var lift_y := lerpf(0.14, _carried_prop.hold_offset_local.y, t)
				var fwd := Vector3(cos(cur_yaw), 0.0, -sin(cur_yaw))
				_carried_prop.global_position = global_position + fwd * _carried_prop.hold_offset_local.x + Vector3(0.0, lift_y, 0.0)
			if _carry_timer >= LIFT_UP_SEC:
				_carry_phase = CarryPhase.HOLDING
				_carry_timer = 0.0
		CarryPhase.PUT_DOWN:
			var t := clampf(_carry_timer / PUT_DOWN_SEC, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.PUT_DOWN, t, 0.0)
			if _carried_prop != null and is_instance_valid(_carried_prop):
				var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
				var fwd := Vector3(cos(cur_yaw), 0.0, -sin(cur_yaw))
				var down_y := lerpf(_carried_prop.hold_offset_local.y, 0.14, minf(t * 1.4, 1.0))
				_carried_prop.global_position = global_position + fwd * (_carried_prop.hold_offset_local.x + 0.10) + Vector3(0.0, down_y, 0.0)
				if t >= 0.55:
					var drop_pos := _safe_forward_point(fwd, 0.42, 0.16)
					_carried_prop.release_carry(drop_pos, Vector3.ZERO)
					_carried_prop = null
					_trigger_particle(_vfx_grab_dust)
			if _carry_timer >= PUT_DOWN_SEC:
				_carry_phase = CarryPhase.NONE
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
		CarryPhase.THROW_CHARGE:
			# Hold [F] / RMB to build throw power from 0% -> 100%, release to launch along scaled arc!
			var aim_x := Input.get_axis("move_left", "move_right")
			if absf(aim_x) > 0.15:
				facing_sign = 1 if aim_x > 0.0 else -1
				facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
				_target_visual_yaw = 0.0 if facing_sign > 0 else PI
			_throw_charge = clampf(_throw_charge + delta / THROW_CHARGE_MAX_SEC, 0.0, 1.0)
			GullyEventBus.throw_charge_changed.emit(true, _throw_charge)
			GullyEventBus.interaction_hint_changed.emit(true, "THROW_CHARGE:%d" % int(_throw_charge * 100.0), global_position + Vector3(0.0, 0.90, 0.0))
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.THROW_CHARGE, _throw_charge, 0.0)
			if _carried_prop != null and is_instance_valid(_carried_prop):
				var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
				var fwd := Vector3(cos(cur_yaw), 0.0, -sin(cur_yaw))
				var wind_back := lerpf(_carried_prop.hold_offset_local.x, -0.18, _throw_charge)
				var wind_y := lerpf(_carried_prop.hold_offset_local.y, 0.56, _throw_charge)
				_carried_prop.global_position = global_position + fwd * wind_back + Vector3(0.0, wind_y, 0.0)
			# Cancel charge if player taps E/Crouch
			if Input.is_action_just_pressed("crouch"):
				GullyEventBus.throw_charge_changed.emit(false, 0.0)
				_throw_charge = 0.0
				_carry_phase = CarryPhase.HOLDING
				_carry_timer = 0.0
				return
			# Release throw_item -> launch!
			if not Input.is_action_pressed("throw_item"):
				GullyEventBus.throw_charge_changed.emit(false, 0.0)
				_carry_phase = CarryPhase.THROW_WINDUP
				_carry_timer = 0.0
				_throw_released_prop = false
		CarryPhase.THROW_WINDUP:
			var t := clampf(_carry_timer / THROW_WINDUP_SEC, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.THROW_WINDUP, maxf(t, _throw_charge), 0.0)
			if _carried_prop != null and is_instance_valid(_carried_prop):
				var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
				var fwd := Vector3(cos(cur_yaw), 0.0, -sin(cur_yaw))
				var wind_back := lerpf(_carried_prop.hold_offset_local.x, -0.16, maxf(t, _throw_charge))
				var wind_y := lerpf(_carried_prop.hold_offset_local.y, 0.56, maxf(t, _throw_charge))
				_carried_prop.global_position = global_position + fwd * wind_back + Vector3(0.0, wind_y, 0.0)
			if _carry_timer >= THROW_WINDUP_SEC:
				_carry_phase = CarryPhase.THROW_RELEASE
				_carry_timer = 0.0
				_throw_released_prop = false
		CarryPhase.THROW_RELEASE:
			var t := clampf(_carry_timer / THROW_RELEASE_SEC, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.THROW_RELEASE, t, 0.0)
			if not _throw_released_prop and t >= 0.25 and _carried_prop != null and is_instance_valid(_carried_prop):
				_throw_released_prop = true
				var fwd := facing_dir.normalized()
				if fwd.length_squared() < 0.01:
					fwd = Vector3(float(facing_sign), 0.0, 0.0)
				var v_pair := _compute_throw_velocities(_throw_charge)
				var release_pos := _safe_forward_point(fwd, 0.42, 0.44)
				var impulse := fwd * v_pair.x + Vector3(0.0, v_pair.y, 0.0)
				_carried_prop.release_carry(release_pos, impulse)
				_carried_prop = null
				_throw_charge = 0.0
				_squash_y = 1.12
				_trigger_particle(_vfx_grab_dust)
			if _carry_timer >= THROW_RELEASE_SEC:
				_carry_phase = CarryPhase.NONE
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)

	_update_secondary_motion(delta, 0.0, 0.0, 0.0)

func _process_action_interaction(delta: float) -> void:
	# Smoothly plant Chotu facing the meter box / clue / shutter while performing the full-body action animation,
	# firing interact_hold() on the EXACT contact frame (e.g. when both hands yank the breaker lever down!).
	velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 16.0, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 16.0, 0.0, 1.0))
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	move_and_slide()

	if _active_interact_target is Node3D and is_instance_valid(_active_interact_target):
		var to_obj := (_active_interact_target as Node3D).global_position - global_position
		to_obj.y = 0.0
		if to_obj.length_squared() > 0.005:
			facing_dir = to_obj.normalized()
			if absf(facing_dir.x) > 0.12:
				facing_sign = 1 if facing_dir.x > 0.0 else -1
			_target_visual_yaw = atan2(-facing_dir.z, facing_dir.x)

	_action_anim_timer = maxf(0.0, _action_anim_timer - delta)
	var prog := clampf(1.0 - (_action_anim_timer / maxf(_action_anim_duration, 0.01)), 0.0, 1.0)
	_play_anim("idle", 0.10, 0.35)
	_proc_anim.set_pose_state(_action_anim_pose, prog, 0.0, 0.0)

	# Fire the world effect right at physical hand contact!
	if not _interact_fired and prog >= _interact_trigger_t:
		_interact_fired = true
		if _active_interact_target != null and is_instance_valid(_active_interact_target) and _active_interact_target.has_method("interact_hold"):
			_active_interact_target.interact_hold(self, delta)
		if _action_anim_pose == ChotuProceduralAnimator.ActionPose.LEVER_PULL:
			_squash_y = 0.80
			_squash_vel = -1.2
			_trigger_particle(_vfx_raincoat_shake)
		elif _action_anim_pose == ChotuProceduralAnimator.ActionPose.KNOCK_CHECK:
			_squash_y = 0.92
			_trigger_particle(_vfx_grab_dust)

	_update_secondary_motion(delta, 0.0, 0.0, 0.0)

	if _action_anim_timer <= 0.0:
		_active_interact_target = null
		_interact_fired = false
		_action_anim_pose = ChotuProceduralAnimator.ActionPose.NONE
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)

func _process_valve_climb(delta: float) -> void:
	# Realistic 3-phase high steam valve sequence:
	# 1) CLIMB_UP: scramble hand-over-hand up the copper pipe rungs to reach the overhead red wheel!
	# 2) CRANKING: brace feet on pipe rungs and crank the valve wheel with both hands while Interact is held!
	# 3) DROP_DOWN: spring cleanly back down to the wet cobbles when valve shuts or player releases Interact!
	velocity = Vector3.ZERO
	if _active_valve == null or not is_instance_valid(_active_valve):
		_valve_phase = ValvePhase.NONE
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
		return

	# Face straight into the valve pipe (-Z)
	facing_dir = Vector3(0.0, 0.0, -1.0)
	_target_visual_yaw = PI * 0.5
	_valve_timer += delta
	_play_anim("idle", 0.10, 0.30)

	match _valve_phase:
		ValvePhase.CLIMB_UP:
			var t := clampf(_valve_timer / VALVE_CLIMB_UP_SEC, 0.0, 1.0)
			var ease_t := t * t * (3.0 - 2.0 * t)
			global_position = _valve_base_pos.lerp(_valve_top_pos, ease_t)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.VALVE_CLIMB_UP, ease_t, 0.0, 0.0)
			GullyEventBus.interaction_hint_changed.emit(true, "Climbing to Valve...", _active_valve.global_position + Vector3(0.0, 0.65, 0.0))
			if not Input.is_action_pressed("interact") or Input.is_action_just_pressed("jump"):
				_valve_phase = ValvePhase.DROP_DOWN
				_valve_timer = 0.0
				_valve_top_pos = global_position
			elif _valve_timer >= VALVE_CLIMB_UP_SEC:
				_valve_phase = ValvePhase.CRANKING
				_valve_timer = 0.0
				global_position = _valve_top_pos
				_trigger_particle(_vfx_grab_dust)
		ValvePhase.CRANKING:
			global_position = global_position.lerp(_valve_top_pos, clampf(delta * 16.0, 0.0, 1.0))
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.VALVE_HANG_TURN, _active_valve.get_progress_ratio(), 0.0, 0.0)
			_active_valve.interact_hold(self, delta)
			var pct := int(clampf(_active_valve.get_progress_ratio() * 100.0, 0.0, 100.0))
			GullyEventBus.interaction_hint_changed.emit(true, "Turning Valve (%d%%)" % pct, _active_valve.global_position + Vector3(0.0, 0.65, 0.0))
			if _active_valve.is_closed() or not Input.is_action_pressed("interact") or Input.is_action_just_pressed("jump"):
				_valve_phase = ValvePhase.DROP_DOWN
				_valve_timer = 0.0
				GullyAudioManager.play_sfx("sfx_chotu_raincoat_rustle", global_position, true, 8.0)
		ValvePhase.DROP_DOWN:
			var t := clampf(_valve_timer / VALVE_DROP_DOWN_SEC, 0.0, 1.0)
			var drop_t := t * t
			var land_pos := Vector3(_valve_base_pos.x, _valve_base_pos.y, track_z_center if not is_4d_movement_active else _valve_base_pos.z)
			global_position = _valve_top_pos.lerp(land_pos, drop_t)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.VALVE_DROP_DOWN, t, 0.0, 0.0)
			GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
			if _valve_timer >= VALVE_DROP_DOWN_SEC:
				global_position = land_pos
				_valve_phase = ValvePhase.NONE
				_active_valve = null
				_squash_y = 0.82
				_land_soft_timer = LAND_SOFT_SEC
				facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
				_target_visual_yaw = 0.0 if facing_sign > 0 else PI
				GullyAudioManager.play_sfx("sfx_chotu_land_wet_stone", global_position, true, 10.0)
				GullyEventBus.foot_ripple_requested.emit(global_position, 0.65)
				_trigger_particle(_vfx_land_spray)
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
	_update_secondary_motion(delta, 0.0, 0.0, 0.0)

func _safe_forward_point(fwd: Vector3, dist: float, y_offset: float) -> Vector3:
	var origin := global_position + Vector3(0.0, y_offset, 0.0)
	var dir := Vector3(fwd.x, 0.0, fwd.z)
	if dir.length_squared() < 0.001:
		dir = Vector3(float(facing_sign), 0.0, 0.0)
	else:
		dir = dir.normalized()
	var world := get_world_3d()
	if world != null and world.direct_space_state != null:
		var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * (dist + 0.16), 1 << 0)
		q.exclude = [get_rid()]
		var hit := world.direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			var hit_pos: Vector3 = hit["position"]
			var safe_d := maxf(0.14, origin.distance_to(hit_pos) - 0.18)
			return origin + dir * minf(dist, safe_d)
	return origin + dir * dist

func _get_nearest_hiding_spot() -> HidingSpot:
	var best: HidingSpot = null
	var best_d := 999.0
	for s in _nearby_hiding_spots:
		if is_instance_valid(s) and not s.is_occupied:
			var d := global_position.distance_to(s.global_position)
			if d < best_d:
				best_d = d
				best = s
	return best

func _handle_interactions() -> void:
	_is_turning_valve = false
	var dt := get_physics_process_delta_time()

	# Carrying a throwable / breaker prop:
	# - Hold [F] / RMB to CHARGE throw power (0% -> 100%) and release to hurl far!
	# - Press [E] near a BreakableMeterBox while carrying a heavy_block to smash it directly!
	# - Press [E] elsewhere to place down gently.
	if _carried_prop != null and is_instance_valid(_carried_prop):
		var near_meter: Node = null
		for item in _nearby_interactables:
			if is_instance_valid(item) and item.has_method("try_smash_with_prop") and item.has_method("is_broken") and not bool(item.is_broken()):
				near_meter = item
				break
		if near_meter != null and _carried_prop.is_heavy_object():
			GullyEventBus.interaction_hint_changed.emit(true, "Smash Electric Meter", (near_meter as Node3D).global_position + Vector3(0.0, 0.72, 0.0))
			if Input.is_action_just_pressed("interact"):
				if bool(near_meter.try_smash_with_prop(_carried_prop)):
					var drop_pos := (near_meter as Node3D).global_position + Vector3(0.0, 0.35, 0.35)
					_carried_prop.release_carry(drop_pos, Vector3(0.0, 0.8, 1.2))
					_carried_prop = null
					_carry_phase = CarryPhase.NONE
					_squash_y = 0.82
					return
		else:
			GullyEventBus.interaction_hint_changed.emit(true, "HOLDING_DECOY", global_position + Vector3(0.0, 0.88, 0.0))

		if Input.is_action_just_pressed("throw_item"):
			_carry_phase = CarryPhase.THROW_CHARGE
			_carry_timer = 0.0
			_throw_charge = 0.12
			_throw_released_prop = false
			GullyAudioManager.play_sfx("sfx_chotu_throw_charge_strain", global_position, true, 8.0)
			GullyEventBus.throw_charge_changed.emit(true, _throw_charge)
		elif Input.is_action_just_pressed("interact"):
			_carry_phase = CarryPhase.PUT_DOWN
			_carry_timer = 0.0
		return

	# Check dedicated HidingSpot press-and-hold [H] (also works with [E] if no closer interactable)
	var hide_spot := _get_nearest_hiding_spot()
	var nearest := _get_nearest_interactable()
	if hide_spot != null and _grabbed_prop == null:
		var holding_hide := Input.is_action_pressed("hide_cover") or (nearest == null and Input.is_action_pressed("interact"))
		var req_hold := maxf(hide_spot.hold_enter_duration, 0.25)
		if holding_hide:
			_hide_hold_timer += dt
			var pct := int(clampf((_hide_hold_timer / req_hold) * 100.0, 0.0, 100.0))
			GullyEventBus.interaction_hint_changed.emit(true, "HOLD_HIDE:Hide (%d%%)" % pct, hide_spot.global_position + Vector3(0.0, 0.92, 0.0))
			if _hide_hold_timer >= req_hold:
				_enter_hiding_spot(hide_spot)
			return
		else:
			_hide_hold_timer = maxf(0.0, _hide_hold_timer - dt * 2.5)
			if nearest == null:
				GullyEventBus.interaction_hint_changed.emit(true, "HOLD_HIDE:Hide", hide_spot.global_position + Vector3(0.0, 0.92, 0.0))
				return
	else:
		_hide_hold_timer = 0.0

	if nearest:
		var label := "Grab"
		if nearest.has_method("get_interact_label"):
			label = String(nearest.get_interact_label())
		if label.is_empty():
			GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
		else:
			GullyEventBus.interaction_hint_changed.emit(true, label, (nearest as Node3D).global_position + Vector3(0.0, 0.78, 0.0))
	else:
		GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)

	# Tap E to pick up CarryableProp
	if Input.is_action_just_pressed("interact") and _grabbed_prop == null and nearest is CarryableProp and not is_crouching:
		var cp := nearest as CarryableProp
		if cp.can_be_picked_up():
			_pending_carry_prop = cp
			var to_prop := _pending_carry_prop.global_position - global_position
			to_prop.y = 0.0
			if to_prop.length() > 0.05:
				facing_dir = to_prop.normalized()
				if absf(facing_dir.x) > 0.1:
					facing_sign = 1 if facing_dir.x > 0.0 else -1
				_target_visual_yaw = atan2(-facing_dir.z, facing_dir.x) if is_4d_movement_active else (0.0 if facing_sign > 0 else PI)
			_carry_phase = CarryPhase.PICKUP_DOWN
			_carry_timer = 0.0
			return

	if Input.is_action_pressed("interact"):
		if _grabbed_prop == null and nearest != null:
			if nearest is InteractableProp and not is_crouching:
				var prop := nearest as InteractableProp
				# Only grab from the side of the crate, never while standing on top of it!
				var crate_top_guard := prop.global_position.y + prop.get_half_height() - 0.14
				if global_position.y < crate_top_guard and absf(global_position.z - prop.global_position.z) < 0.75:
					_grabbed_prop = prop
					_grabbed_prop.begin_grab(self)
					_drag_crate_side = 1 if (_grabbed_prop.global_position.x >= global_position.x) else -1
					# If Chotu is already facing AWAY from the crate, start immediately in Drag-From-Back mode!
					_drag_from_back = (facing_sign == -_drag_crate_side)
					_pull_sustain_timer = 0.0
					facing_sign = (-_drag_crate_side) if _drag_from_back else _drag_crate_side
					facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
					_target_visual_yaw = 0.0 if facing_sign > 0 else PI
					_grab_offset_x = global_position.x - _grabbed_prop.global_position.x
					_trigger_particle(_vfx_grab_dust)
			elif nearest is ClimbableCable:
				is_climbing = true
				_active_cable = nearest as ClimbableCable
				_trigger_particle(_vfx_grab_dust)
			elif nearest.has_method("interact_hold"):
				if nearest is SteamValve:
					var sv := nearest as SteamValve
					if not sv.is_closed():
						if sv.needs_climb_for_player(global_position.y):
							# Start realistic pipe climb-up -> hang-and-crank -> drop-down sequence!
							_active_valve = sv
							_valve_phase = ValvePhase.CLIMB_UP
							_valve_timer = 0.0
							_valve_base_pos = sv.get_climb_base_pos(global_position.y)
							_valve_top_pos = sv.get_climb_top_pos()
							GullyAudioManager.play_sfx("sfx_chotu_ledge_grab_hoist", global_position, true, 9.0)
							_trigger_particle(_vfx_grab_dust)
						else:
							_is_turning_valve = true
							var to_v := sv.global_position - global_position
							to_v.y = 0.0
							if to_v.length_squared() > 0.01:
								_target_visual_yaw = atan2(-to_v.z, to_v.x)
							sv.interact_hold(self, get_physics_process_delta_time())
				elif Input.is_action_just_pressed("interact"):
					var can_do := true
					if nearest.has_method("can_interact"):
						can_do = bool(nearest.can_interact())
					if can_do:
						var is_switch := nearest.has_method("is_wall_switch") and bool(nearest.is_wall_switch())
						var is_knock := nearest.has_method("is_knock_prop") and bool(nearest.is_knock_prop())
						if is_switch:
							_action_anim_pose = ChotuProceduralAnimator.ActionPose.LEVER_PULL
							_action_anim_duration = LEVER_ANIM_SEC
							_interact_trigger_t = 0.48
						elif is_knock:
							_action_anim_pose = ChotuProceduralAnimator.ActionPose.KNOCK_CHECK
							_action_anim_duration = KNOCK_ANIM_SEC
							_interact_trigger_t = 0.36
						else:
							_action_anim_pose = ChotuProceduralAnimator.ActionPose.INSPECT_KNEEL
							_action_anim_duration = INSPECT_ANIM_SEC
							_interact_trigger_t = 0.44
						_action_anim_timer = _action_anim_duration
						_active_interact_target = nearest
						_interact_fired = false
						if nearest is Node3D:
							var to_n := (nearest as Node3D).global_position - global_position
							to_n.y = 0.0
							if to_n.length_squared() > 0.005:
								facing_dir = to_n.normalized()
								if absf(facing_dir.x) > 0.12:
									facing_sign = 1 if facing_dir.x > 0.0 else -1
								_target_visual_yaw = atan2(-facing_dir.z, facing_dir.x)
						GullyAudioManager.play_sfx("sfx_chotu_raincoat_rustle", global_position, true, 8.0)
	else:
		if _grabbed_prop != null:
			_release_grab()

func _release_grab() -> void:
	if _grabbed_prop:
		_grabbed_prop.end_grab()
		_grabbed_prop = null
	_drag_from_back = false
	_pull_sustain_timer = 0.0

func _get_nearest_interactable() -> Node:
	var best: Node = null
	var best_d := 999.0
	for item in _nearby_interactables:
		if is_instance_valid(item) and item is Node3D:
			var d := global_position.distance_to((item as Node3D).global_position)
			if d < best_d:
				best_d = d
				best = item
	return best

func _check_ledge_grab(move_mag: float) -> void:
	if velocity.y > 1.8 or move_mag < 0.2 or is_crouching:
		return
	if _ledge_chest_ray.is_colliding() and not _ledge_head_ray.is_colliding():
		_ledge_surface_ray.force_raycast_update()
		if not _ledge_surface_ray.is_colliding():
			return
		# Only hoist onto walkable top surfaces, never steep vertical faces
		if _ledge_surface_ray.get_collision_normal().y < 0.72:
			return
		var dir := facing_dir.normalized()
		if dir.length_squared() < 0.01:
			dir = Vector3(float(facing_sign), 0.0, 0.0)
		var top_y := _ledge_surface_ray.get_collision_point().y + 0.03
		var ledge_dy := top_y - global_position.y
		if ledge_dy < 0.22 or ledge_dy > 0.92:
			return
		var candidate_top := Vector3(global_position.x + dir.x * 0.44, top_y, global_position.z + dir.z * 0.44)
		# Verify standing headroom at destination so Chotu never hoists into solid geometry
		if test_move(Transform3D(Basis.IDENTITY, candidate_top), Vector3(0.0, 0.02, 0.0)):
			return
		is_hoisting_ledge = true
		_ledge_phase = LedgePhase.HANG
		_ledge_timer = 0.0
		_ledge_start_pos = global_position
		_ledge_hang_pos = Vector3(global_position.x + dir.x * 0.10, top_y - 0.56, global_position.z + dir.z * 0.10)
		_ledge_top_pos = candidate_top
		velocity = Vector3.ZERO
		GullyAudioManager.play_sfx("sfx_chotu_ledge_grab_hoist", global_position, true, 10.0)
		GullyEventBus.noise_emitted.emit(global_position, 0.25, 8.0, &"ledge_hoist")
		_trigger_particle(_vfx_ledge_dust)

func _apply_crouch_capsule(crouched: bool) -> void:
	var target_h := CROUCH_HEIGHT if crouched else STAND_HEIGHT
	if _capsule:
		_capsule.height = target_h
		_collision_shape.position.y = target_h * 0.5
	if _graybox_visuals:
		_graybox_visuals.scale.y = 0.58 if crouched else 1.0

func _trigger_particle(p: GPUParticles3D) -> void:
	if p:
		p.restart()
		p.emitting = true

func _emit_footstep() -> void:
	var noise := 0.20
	var ripple_strength := 0.36
	var sfx_id := "sfx_chotu_step_wet_cobble_walk"
	if is_in_puddle:
		if is_sprinting:
			sfx_id = "sfx_puddle_splash_step_sprint"
			noise = 0.95
			ripple_strength = 1.0
			_trigger_particle(_vfx_puddle_crown)
		elif is_crouching:
			sfx_id = "sfx_chotu_step_wet_cobble_crouch"
			noise = 0.08
			ripple_strength = 0.16
		else:
			sfx_id = "sfx_puddle_splash_step_walk"
			noise = 0.35
			ripple_strength = 0.72
			_trigger_particle(_vfx_sprint_spray)
	elif floor_surface_tag == &"mossy_stone":
		sfx_id = "sfx_chotu_step_mossy_stone"
		noise = 0.18
		ripple_strength = 0.22
		_trigger_particle(_vfx_micro_splash)
	elif is_crouching:
		sfx_id = "sfx_chotu_step_wet_cobble_crouch"
		noise = 0.05
		ripple_strength = 0.12
	elif is_sprinting:
		sfx_id = "sfx_chotu_step_wet_cobble_sprint"
		noise = 0.85
		ripple_strength = 0.82
		# Kick sprint spray backward opposite Chotu's 3D travel direction
		var pm := _vfx_sprint_spray.process_material as ParticleProcessMaterial
		if pm:
			pm.direction = Vector3(-facing_dir.x, 0.65, -facing_dir.z).normalized()
		_trigger_particle(_vfx_sprint_spray)
	else:
		_trigger_particle(_vfx_micro_splash)

	GullyEventBus.foot_ripple_requested.emit(global_position, ripple_strength)
	GullyAudioManager.play_sfx(sfx_id, global_position, true, 12.0)
	GullyEventBus.noise_emitted.emit(global_position, noise, 6.0 + noise * 12.0, &"footstep")

func _on_landed() -> void:
	var impact := clampf(absf(_last_air_vy) / 14.0, 0.15, 1.0)
	_last_air_vy = 0.0
	_air_fall_time = 0.0
	_squash_y = lerpf(0.88, 0.74, impact)
	_squash_vel = 0.0
	if impact >= 0.62 and _carried_prop == null and _grabbed_prop == null:
		_land_heavy_timer = LAND_HEAVY_SEC
		var settings_mgr := get_node_or_null("/root/GameSettingsManager")
		if settings_mgr and settings_mgr.has_method("rumble"):
			settings_mgr.rumble(0.28, 0.45, 0.16)
	elif _carried_prop == null and _grabbed_prop == null:
		_land_soft_timer = LAND_SOFT_SEC
	GullyAudioManager.play_sfx("sfx_chotu_land_wet_stone", global_position, true, 12.0)
	GullyEventBus.noise_emitted.emit(global_position, 0.35 + impact * 0.28, 8.0 + impact * 4.0, &"land")
	GullyEventBus.camera_trauma_requested.emit(0.04 + impact * 0.08, global_position)
	GullyEventBus.foot_ripple_requested.emit(global_position, clampf(0.55 + impact * 0.45, 0.0, 1.0))
	_trigger_particle(_vfx_land_spray)
	_current_logical_anim = ""

func _update_secondary_motion(delta: float, input_x: float, horiz_speed: float, yaw_rate: float) -> void:
	if _model_mount == null:
		return

	var spring_k := 135.0
	var damp := 17.5
	var force := (1.0 - _squash_y) * spring_k - _squash_vel * damp
	_squash_vel += force * delta
	_squash_y = clampf(_squash_y + _squash_vel * delta, 0.70, 1.24)

	var target_lean := 0.0
	var target_bank := clampf(-yaw_rate * 0.025, -0.18, 0.18)
	var bob_y := 0.0
	var breath_scale := 1.0

	if is_climbing:
		var climb_moving := velocity.length() > 0.15
		target_lean = -0.12
		target_bank = sin(_anim_time * 7.5) * (0.09 if climb_moving else 0.015)
		bob_y = sin(_anim_time * 15.0) * (0.025 if climb_moving else 0.0)
	elif is_hoisting_ledge:
		target_lean = -0.16 if _ledge_phase == LedgePhase.PULL_UP else -0.05
	elif _carry_phase == CarryPhase.PICKUP_DOWN or _carry_phase == CarryPhase.PUT_DOWN:
		target_lean = -0.12
		bob_y = -0.06
	elif _active_interact_target != null:
		var act_p := clampf(1.0 - (_action_anim_timer / maxf(_action_anim_duration, 0.01)), 0.0, 1.0)
		if _action_anim_pose == ChotuProceduralAnimator.ActionPose.LEVER_PULL:
			if act_p < 0.38:
				var reach_u := sin((act_p / 0.38) * PI * 0.5)
				target_lean = 0.08 * reach_u
				bob_y = 0.045 * reach_u
			elif act_p < 0.68:
				var yank_u := (act_p - 0.38) / 0.30
				target_lean = lerpf(0.08, -0.22, yank_u)
				bob_y = lerpf(0.045, -0.09, yank_u)
			else:
				var rec_u := sin(((act_p - 0.68) / 0.32) * PI)
				target_lean = 0.14 * rec_u
				bob_y = -0.03 * rec_u
		elif _action_anim_pose == ChotuProceduralAnimator.ActionPose.INSPECT_KNEEL:
			var kneel_u := sin(act_p * PI)
			target_lean = -0.14 * kneel_u
			bob_y = -0.085 * kneel_u
		elif _action_anim_pose == ChotuProceduralAnimator.ActionPose.KNOCK_CHECK:
			var knock_u := sin(act_p * PI * 3.0)
			target_lean = -0.08 - absf(knock_u) * 0.05
	elif not is_on_floor():
		target_lean = clampf(-velocity.y * 0.022, -0.16, 0.14)
	elif _grabbed_prop != null:
		if _drag_from_back:
			target_lean = -0.20 if absf(input_x) > 0.08 else -0.07
		else:
			var push_dir := input_x * float(_drag_crate_side)
			if push_dir > 0.08:
				target_lean = -0.22
			elif push_dir < -0.08:
				target_lean = 0.16
			else:
				target_lean = -0.06
	elif _carried_prop != null:
		target_lean = 0.05
		bob_y = absf(sin(_anim_time * 8.5)) * (0.016 if horiz_speed > 0.2 else 0.0)
	elif is_crouching:
		if horiz_speed > 0.2:
			target_lean = -0.10
			bob_y = absf(sin(_anim_time * 8.0)) * 0.018
		else:
			target_lean = -0.04
			breath_scale = 1.0 + sin(_anim_time * 3.1) * 0.018
	elif is_sprinting:
		target_lean = -0.17
		bob_y = absf(sin(_anim_time * 13.5)) * 0.024
	elif horiz_speed > 0.22:
		target_lean = -0.06
		bob_y = absf(sin(_anim_time * 9.0)) * 0.014
	elif _is_edge_teetering:
		target_lean = 0.09 + sin(_anim_time * 3.8) * 0.03
		breath_scale = 1.0 + sin(_anim_time * 4.5) * 0.012
	else:
		breath_scale = 1.0 + sin(_anim_time * 2.1) * 0.010

	_lean_pitch = lerpf(_lean_pitch, target_lean, clampf(delta * 10.5, 0.0, 1.0))
	_bank_roll = lerpf(_bank_roll, target_bank, clampf(delta * 11.0, 0.0, 1.0))

	var final_sy := _squash_y * breath_scale
	var final_sxz := 1.0 / sqrt(maxf(_squash_y, 0.5))
	_model_mount.scale = Vector3(final_sxz, final_sy, final_sxz)
	_model_mount.position.y = bob_y
	_model_mount.rotation = Vector3(_bank_roll, 0.0, _lean_pitch)

func _emit_exposure() -> void:
	var hidden := is_in_crawlspace or is_hidden_in_spot
	var exp_val := 0.75
	if hidden:
		exp_val = 0.0
	elif is_crouching:
		exp_val = 0.35
	elif is_sprinting:
		exp_val = 0.90
	GullyEventBus.exposure_changed.emit(exp_val, hidden)

func _compute_threat_look_yaw() -> float:
	var enemies := get_tree().get_nodes_in_group("enemy")
	var best_d := 14.0
	var best_node: Node3D = null
	for e in enemies:
		if e is Node3D and is_instance_valid(e):
			var d := global_position.distance_to((e as Node3D).global_position)
			if d < best_d:
				best_d = d
				best_node = e as Node3D
	if best_node == null:
		return 0.0
	var to_enemy := best_node.global_position - global_position
	to_enemy.y = 0.0
	if to_enemy.length_squared() < 0.01:
		return 0.0
	var enemy_yaw := atan2(-to_enemy.z, to_enemy.x)
	var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
	return clampf(angle_difference(cur_yaw, enemy_yaw), -0.85, 0.85)

func _compute_interest_look_yaw() -> float:
	if _current_tension >= 0.20:
		var t_yaw := _compute_threat_look_yaw()
		if absf(t_yaw) > 0.02:
			return t_yaw
	var nearest := _get_nearest_interactable()
	if nearest is Node3D and is_instance_valid(nearest):
		var to_obj := (nearest as Node3D).global_position - global_position
		if to_obj.length() <= 3.2:
			to_obj.y = 0.0
			if to_obj.length_squared() > 0.02:
				var obj_yaw := atan2(-to_obj.z, to_obj.x)
				var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
				return clampf(angle_difference(cur_yaw, obj_yaw), -0.55, 0.55)
	return 0.0

func _update_locomotion_anim(input_x: float, horiz_speed: float) -> void:
	var turn_look := 0.0
	if _visual_root:
		turn_look = clampf(angle_difference(_visual_root.rotation.y, _target_visual_yaw), -0.45, 0.45)
	var interest_look := _compute_interest_look_yaw()
	_is_edge_teetering = false

	if _is_turning_valve:
		_play_anim("idle", 0.12, 0.5)
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.VALVE_TURN, 0.0, 0.0)
		return

	if not is_on_floor():
		if _carried_prop != null:
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HOLD_IDLE, 0.0, turn_look, interest_look)
		elif _air_fall_time > 0.24:
			var fall_prog := clampf((_air_fall_time - 0.24) / 0.55, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.AIR_FALL_FLAIL, fall_prog, turn_look, 0.0)
		elif velocity.y > 0.6:
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.JUMP_RISE, 0.0, turn_look, interest_look)
		else:
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE, 0.0, turn_look, interest_look)
		if _anim_player == null:
			return
		if _current_logical_anim != "jump":
			_play_anim("jump", 0.08, 1.45, true)
		elif velocity.y < -1.5:
			_anim_player.speed_scale = 0.72
		return

	var moving := horiz_speed > 0.14

	# Crate Grabbing + Front Push / Front Pull / Back-Facing Drag (foot speed strictly synced to actual crate slide!)
	if _grabbed_prop != null:
		var drag_anim_spd := clampf(horiz_speed / ANIM_WALK_STRIDE_SPEED, 0.35, 1.05)
		if _drag_from_back:
			if moving:
				_play_anim("walk", 0.12, drag_anim_spd)
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.DRAG_BACK_PULL, 0.0, 0.0)
			else:
				_play_anim("idle", 0.14, 0.65)
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.DRAG_BACK_IDLE, 0.0, 0.0)
		else:
			var push_dot := input_x * float(_drag_crate_side)
			if moving:
				_play_anim("walk", 0.12, drag_anim_spd if push_dot >= 0.0 else -drag_anim_spd)
				if push_dot >= 0.0:
					_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.GRAB_PUSH_WALK, 0.0, 0.0)
				else:
					_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.GRAB_PULL_WALK, 0.0, 0.0)
			else:
				_play_anim("idle", 0.14, 0.65)
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.GRAB_IDLE, 0.0, 0.0)
		return

	# Carrying / Holding Prop Idle + Holding Walk (foot speed synced 1:1 with actual ground velocity!)
	if _carried_prop != null:
		if moving:
			_play_anim("walk", 0.12, clampf(horiz_speed / ANIM_WALK_STRIDE_SPEED, 0.45, 1.05))
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HOLD_WALK, 0.0, turn_look, interest_look)
		else:
			_play_anim("idle", 0.16, 0.80)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HOLD_IDLE, 0.0, turn_look, interest_look)
		return

	# Expressive haunted horror procedural overlays (including automatic FEAR_IDLE when no button pressed!)
	var overlay_pose := ChotuProceduralAnimator.ActionPose.NONE
	var overlay_prog := 0.0
	var giant_nearby := _is_giant_colossus_nearby()
	if _action_anim_timer > 0.0 and _action_anim_pose != ChotuProceduralAnimator.ActionPose.NONE:
		overlay_pose = _action_anim_pose
		overlay_prog = 1.0 - (_action_anim_timer / maxf(_action_anim_duration, 0.01))
	elif _flinch_timer > 0.0:
		overlay_pose = ChotuProceduralAnimator.ActionPose.FEAR_FLINCH
		overlay_prog = 1.0 - (_flinch_timer / FEAR_FLINCH_SEC)
	elif _skid_stop_timer > 0.0:
		overlay_pose = ChotuProceduralAnimator.ActionPose.SKID_STOP
		overlay_prog = 1.0 - (_skid_stop_timer / SKID_STOP_SEC)
	elif _land_heavy_timer > 0.0 and not moving:
		overlay_pose = ChotuProceduralAnimator.ActionPose.LAND_HEAVY
		overlay_prog = 1.0 - (_land_heavy_timer / LAND_HEAVY_SEC)
	elif _land_soft_timer > 0.0:
		overlay_pose = ChotuProceduralAnimator.ActionPose.LAND_SOFT
		overlay_prog = 1.0 - (_land_soft_timer / LAND_SOFT_SEC)
	elif is_sprinting and _current_tension >= 0.40:
		overlay_pose = ChotuProceduralAnimator.ActionPose.FEAR_FLEE
	elif is_in_crawlspace and not moving:
		overlay_pose = ChotuProceduralAnimator.ActionPose.COVER_HUDDLE
		overlay_prog = _current_tension
	elif is_crouching and _current_tension >= 0.30:
		overlay_pose = ChotuProceduralAnimator.ActionPose.FEAR_CREEP
	elif is_crouching and not moving and _ledge_chest_ray != null and _ledge_chest_ray.is_colliding():
		overlay_pose = ChotuProceduralAnimator.ActionPose.WALL_BRACE
	elif is_crouching and not moving:
		overlay_pose = ChotuProceduralAnimator.ActionPose.CROUCH_IDLE
	elif not moving and _tired_pant_timer > 0.0:
		overlay_pose = ChotuProceduralAnimator.ActionPose.TIRED_PANT
	elif not moving and not is_crouching and _edge_drop_ray != null and not _edge_drop_ray.is_colliding():
		overlay_pose = ChotuProceduralAnimator.ActionPose.EDGE_BALANCE
		_is_edge_teetering = true
	elif not is_in_crawlspace and (absf(_external_wind_x) > 0.8 or GullyChaosDirector.lightning_timer > 0.05):
		overlay_pose = ChotuProceduralAnimator.ActionPose.HOOD_WIND_SHIELD
	elif giant_nearby and not is_crouching and not is_sprinting:
		overlay_pose = ChotuProceduralAnimator.ActionPose.GIANT_AWE_LOOK
	elif not moving and (_no_input_timer >= IDLE_FEAR_DELAY_SEC or (_no_input_timer >= 1.1 and _current_tension >= 0.18)):
		overlay_pose = ChotuProceduralAnimator.ActionPose.FEAR_IDLE
	elif not moving and _idle_rain_timer >= 4.5:
		overlay_pose = ChotuProceduralAnimator.ActionPose.RAIN_SHIVER

	_proc_anim.set_pose_state(overlay_pose, overlay_prog, turn_look, interest_look)
	if _anim_player == null:
		return

	# Strictly velocity-matched playback rates so Chotu's feet NEVER glide on wet cobblestones!
	if is_crouching:
		if moving:
			var crouch_rate := clampf(horiz_speed / ANIM_CROUCH_STRIDE_SPEED, 0.35, 1.15)
			_play_anim("crouch_walk", 0.14, crouch_rate)
		else:
			if _current_logical_anim != "crouch_hold":
				var resolved := _resolve_anim("crouch_walk")
				if not resolved.is_empty():
					if _anim_player.current_animation != resolved:
						_anim_player.play(resolved, 0.14)
						_anim_player.seek(0.18, true)
					_anim_player.speed_scale = 0.0
					_current_logical_anim = "crouch_hold"
	elif is_sprinting:
		var sprint_rate := clampf(horiz_speed / ANIM_SPRINT_STRIDE_SPEED, 0.55, 1.15)
		_play_anim("sprint", 0.10, sprint_rate)
	elif moving:
		var walk_rate := clampf(horiz_speed / ANIM_WALK_STRIDE_SPEED, 0.40, 1.12)
		_play_anim("walk", 0.12, walk_rate)
	else:
		_play_anim("idle", 0.18, 0.92)

func _play_anim(logical_name: String, blend: float = 0.12, speed_scale: float = 1.0, force_restart: bool = false) -> void:
	if _anim_player == null:
		return
	var resolved := _resolve_anim(logical_name)
	if resolved.is_empty():
		return
	if force_restart or _current_logical_anim != logical_name or _anim_player.current_animation != resolved:
		_anim_player.play(resolved, blend)
		if force_restart:
			_anim_player.seek(0.0, true)
		_current_logical_anim = logical_name
	_anim_player.speed_scale = speed_scale

func _on_player_died(_cause: StringName, killer_pos: Vector3) -> void:
	is_dead = true
	is_hidden_in_spot = false
	if _active_hiding_spot != null and is_instance_valid(_active_hiding_spot):
		_active_hiding_spot.set_occupied(false)
	_active_hiding_spot = null
	_hide_hold_timer = 0.0
	_release_grab()
	GullyEventBus.throw_charge_changed.emit(false, 0.0)
	if _carried_prop != null and is_instance_valid(_carried_prop):
		_carried_prop.release_carry(global_position + Vector3(0.0, 0.25, 0.0), Vector3.ZERO)
		_carried_prop = null
	_carry_phase = CarryPhase.NONE
	_throw_charge = 0.0
	_ledge_phase = LedgePhase.NONE
	_is_stair_climbing = false
	_valve_phase = ValvePhase.NONE
	_active_valve = null
	_active_interact_target = null
	_interact_fired = false
	_action_anim_timer = 0.0
	_action_anim_pose = ChotuProceduralAnimator.ActionPose.NONE
	is_hoisting_ledge = false
	_death_collapse_progress = 0.0
	velocity = Vector3.ZERO

	# Drive genuine skeletal DEATH_COLLAPSE pose paired with slow grounded fall during B&W transition
	_play_anim("idle", 0.08, 0.12)
	_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.DEATH_COLLAPSE, 0.0, 0.0, 0.0)
	GullyAudioManager.play_sfx("sfx_player_death_collapse_oneshot")
	if _death_tween and _death_tween.is_running():
		_death_tween.kill()
	if _visual_root:
		var away_dir := -facing_sign
		if killer_pos != Vector3.ZERO and absf(killer_pos.x - global_position.x) > 0.05:
			away_dir = 1 if (global_position.x >= killer_pos.x) else -1
		_death_tween = create_tween().set_ignore_time_scale(true)
		# Beat 1: recoil stagger -> Beat 2: buckle to knees -> Beat 3: collapse onto cobbles
		_death_tween.tween_property(_visual_root, "position:y", -0.05, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_death_tween.parallel().tween_property(_visual_root, "rotation_degrees:z", -18.0 * float(away_dir), 0.42).set_trans(Tween.TRANS_SINE)
		_death_tween.tween_property(_visual_root, "position:y", -0.22, 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_death_tween.parallel().tween_property(_visual_root, "rotation_degrees:z", -74.0 * float(away_dir), 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if _model_mount:
			_death_tween.parallel().tween_property(_model_mount, "rotation", Vector3(0.24, 0.0, 0.0), 0.95).set_trans(Tween.TRANS_SINE)

func _is_giant_colossus_nearby() -> bool:
	var giants := get_tree().get_nodes_in_group("giant_boss")
	for g in giants:
		if g is Node3D and is_instance_valid(g):
			if absf((g as Node3D).global_position.x - global_position.x) <= 22.0:
				return true
	return false

func reset_after_respawn(spawn_pos: Vector3) -> void:
	if _death_tween and _death_tween.is_running():
		_death_tween.kill()
	global_position = spawn_pos
	velocity = Vector3.ZERO
	is_dead = false
	is_hidden_in_spot = false
	if _active_hiding_spot != null and is_instance_valid(_active_hiding_spot):
		_active_hiding_spot.set_occupied(false)
	_active_hiding_spot = null
	_hide_hold_timer = 0.0
	is_hoisting_ledge = false
	_is_stair_climbing = false
	_stair_timer = 0.0
	_ledge_phase = LedgePhase.NONE
	_valve_phase = ValvePhase.NONE
	_active_valve = null
	_carry_phase = CarryPhase.NONE
	_carried_prop = null
	_pending_carry_prop = null
	_throw_charge = 0.0
	GullyEventBus.throw_charge_changed.emit(false, 0.0)
	GullyEventBus.hide_state_changed.emit(false, "")
	is_climbing = false
	is_crouching = false
	_crouch_toggled_on = false
	_sprint_sustain_timer = 0.0
	_was_sprinting_last_frame = false
	_skid_stop_timer = 0.0
	_tired_pant_timer = 0.0
	_crawlspace_count = 0
	is_in_crawlspace = false
	_depth_zones.clear()
	_refresh_depth_zone_state()
	_last_air_vy = 0.0
	_air_fall_time = 0.0
	_is_edge_teetering = false
	_squash_y = 1.0
	_squash_vel = 0.0
	_lean_pitch = 0.0
	_bank_roll = 0.0
	_flinch_timer = 0.0
	_flinch_cooldown = 0.0
	_land_heavy_timer = 0.0
	_land_soft_timer = 0.0
	_idle_rain_timer = 0.0
	_no_input_timer = 0.0
	_death_collapse_progress = 0.0
	_action_anim_timer = 0.0
	_action_anim_pose = ChotuProceduralAnimator.ActionPose.NONE
	_active_interact_target = null
	_interact_fired = false
	_throw_released_prop = false
	_prev_tension = 0.0
	_apply_crouch_capsule(false)
	_active_cable = null
	_release_grab()
	_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
	_update_throw_aim_arc()
	if _visual_root:
		_visual_root.rotation_degrees.z = 0.0
		_visual_root.position = Vector3.ZERO
	if _model_mount:
		_model_mount.position = Vector3.ZERO
		_model_mount.rotation = Vector3.ZERO
		_model_mount.scale = Vector3.ONE
	_current_logical_anim = ""
	_play_anim("idle", 0.08, 1.0, true)
