class_name ChotuController25D
extends CharacterBody3D
## Hands-Free 2.5D / Contextual-4D Stealth-Horror Character Controller (GDD v2.0 & Level Design v4.1).
## - Default 2-Directional Walk (A/D along X; W/S disabled except while climbing)
## - Contextual 4-Directional Walk (W/A/S/D) inside DepthWalkZone plazas/courtyards with full 360-deg 3D facing!
## - Full 54-bone skeletal + procedural animation suite: idle, walk, sprint, crouch_walk, jump,
##   grab_idle, grab_push_walk, grab_pull_walk, pickup_down, lift_up, hold_idle, hold_walk, put_down,
##   ledge_hang, ledge_pull_up, ledge_settle_down, climb_hold, climb_up, climb_down, valve_turn.
## - Complete pooled Chotu VFXRig + live wet-cobble water ripple broadcaster.

# Atmospheric haunted stealth pacing — tuned 1:1 to tiny 0.66m Chotu's leg stride (ZERO sliding/gliding!)
const WALK_SPEED := 0.86
const CROUCH_SPEED := 0.50
const SPRINT_SPEED := 1.36
const GRAB_MOVE_SPEED := 0.52
const HOLD_WALK_SPEED := 0.68
const CLIMB_SPEED := 1.40

# Calibrated 1.0x animation ground coverage at 0.66m height (natural stride cadence, zero spin-wheel legs!)
const WALK_ANIM_STRIDE_SPEED := 0.78
const CROUCH_ANIM_STRIDE_SPEED := 0.48
const SPRINT_ANIM_STRIDE_SPEED := 1.38

const GROUND_ACCEL := 10.5
const GROUND_DECEL := 16.0
const AIR_ACCEL := 7.2

const GRAVITY := 22.5
const JUMP_VELOCITY := 4.55 # Small grounded child-sized hop (~0.46m apex, ~70% of Chotu's 0.64m height)
const JUMP_RELEASE_MULT := 0.52
const COYOTE_TIME := 0.14
const JUMP_BUFFER_TIME := 0.15

const LEDGE_HANG_SEC := 0.15
const LEDGE_PULL_UP_SEC := 0.26
const LEDGE_SETTLE_SEC := 0.15
const PICKUP_DOWN_SEC := 0.22
const LIFT_UP_SEC := 0.24
const PUT_DOWN_SEC := 0.24
const THROW_WINDUP_SEC := 0.16
const THROW_RELEASE_SEC := 0.24
const THROW_SPEED_HORIZ := 7.4
const THROW_SPEED_UP := 4.35
const INSPECT_ANIM_SEC := 0.85
const LEVER_ANIM_SEC := 0.95
const METER_SEQ_SEC := 2.95
const DEATH_ANIM_SEC := 1.15
const KNOCK_ANIM_SEC := 0.78
const FEAR_FLINCH_SEC := 0.48
const LAND_HEAVY_SEC := 0.30
const LAND_SOFT_SEC := 0.22
const HARD_LAND_ROLL_SEC := 0.36
const TURN_PIVOT_SEC := 0.24
const VALVE_CLIMB_UP_SEC := 0.42
const VALVE_DROP_DOWN_SEC := 0.26
const SKID_STOP_SEC := 0.26
const TIRED_PANT_SEC := 1.25

const STAND_HEIGHT := 0.64
const CROUCH_HEIGHT := 0.38
const CAPSULE_RADIUS := 0.145

const DEFAULT_CHARACTER_GLB := "res://assets/characters/chotu_front.glb"

enum LedgePhase { NONE, HANG, PULL_UP, SETTLE_DOWN }
enum CarryPhase { NONE, PICKUP_DOWN, LIFT_UP, HOLDING, PUT_DOWN, THROW_WINDUP, THROW_RELEASE }
enum ValvePhase { NONE, CLIMB_UP, CRANKING, DROP_DOWN }
enum HidePhase { NONE, APPROACH_OPENING, CRAWL_IN, HIDING, CRAWL_OUT }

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
var is_grabbed_by_giant: bool = false
var is_grabbed_by_cat: bool = false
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
var _is_turning_valve: bool = false
var _nearby_interactables: Array[Node] = []
var _nearby_hiding_spots: Array[HidingSpot] = []
var _active_hiding_spot: HidingSpot = null
var _hide_phase: HidePhase = HidePhase.NONE
var _hide_phase_timer: float = 0.0
var _hide_hold_timer: float = 0.0
var _hide_require_release: bool = false
var _hide_pre_pos: Vector3 = Vector3.ZERO
var _hide_approach_start: Vector3 = Vector3.ZERO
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
var _breath_timer: float = 6.5
var _coat_shake_timer: float = 4.2
var _current_tension: float = 0.0
var _prev_tension: float = 0.0
var _flinch_timer: float = 0.0
var _flinch_cooldown: float = 0.0
var _land_heavy_timer: float = 0.0
var _land_soft_timer: float = 0.0
var _idle_rain_timer: float = 0.0
var _action_anim_timer: float = 0.0
var _action_anim_duration: float = 0.45
var _action_anim_pose: ChotuProceduralAnimator.ActionPose = ChotuProceduralAnimator.ActionPose.NONE
var _active_interact_target: Node = null
var _interact_fired: bool = false
var _interact_trigger_t: float = 0.48
var _is_meter_seq: bool = false
var _meter_needs_climb: bool = false
var _meter_base_pos: Vector3 = Vector3.ZERO
var _meter_top_pos: Vector3 = Vector3.ZERO
var _meter_door_open_sfx_played: bool = false
var _meter_door_close_sfx_played: bool = false
var _death_anim_timer: float = 0.0
var _death_collapse_dir: float = 1.0
var _death_cause_tag: StringName = &""
var _wheel_weave_timer: float = 0.0
var _wheel_weave_dir_z: float = 1.0
var _throw_released_prop: bool = false
var _aim_arc_holder: Node3D = null
var _aim_ribbon: MeshInstance3D = null
var _aim_ribbon_mesh: ImmediateMesh = null
var _aim_landing_shadow: MeshInstance3D = null
var _aim_landing_ring: MeshInstance3D = null

# Realistic high steam valve climb -> hang-and-crank -> drop-down state
var _valve_phase: ValvePhase = ValvePhase.NONE
var _active_valve: SteamValve = null
var _valve_timer: float = 0.0
var _valve_base_pos: Vector3 = Vector3.ZERO
var _valve_top_pos: Vector3 = Vector3.ZERO

# Expressive locomotion state (sprint skid-stop, pivot lean, hard land roll, post-sprint pant, toggle-crouch)
var _sprint_sustain_timer: float = 0.0
var _was_sprinting_last_frame: bool = false
var _last_sprint_dir_x: float = 0.0
var _skid_stop_timer: float = 0.0
var _tired_pant_timer: float = 0.0
var _hard_land_roll_timer: float = 0.0
var _turn_pivot_timer: float = 0.0
var _prev_move_dir_2d: Vector2 = Vector2.ZERO
var _crouch_toggled_on: bool = false

# 3-phase ledge grab/hang/pull-up/down state
var _ledge_phase: LedgePhase = LedgePhase.NONE
var _ledge_timer: float = 0.0
var _ledge_start_pos: Vector3 = Vector3.ZERO
var _ledge_hang_pos: Vector3 = Vector3.ZERO
var _ledge_top_pos: Vector3 = Vector3.ZERO

var _collision_shape: CollisionShape3D
var _capsule: CapsuleShape3D
var _visual_root: Node3D
var _graybox_visuals: Node3D
var _model_mount: Node3D
var _mounted_model: Node3D
var _anim_player: AnimationPlayer
var _proc_anim: ChotuProceduralAnimator
var _rim_light: OmniLight3D

var _stand_ceiling_cast: ShapeCast3D
var _ledge_chest_ray: RayCast3D
var _ledge_head_ray: RayCast3D
var _ledge_surface_ray: RayCast3D
var _edge_drop_ray: RayCast3D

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
	_setup_readability_rim_light()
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
	_edge_drop_ray.position = Vector3(0.30, 0.24, 0.0)
	_edge_drop_ray.target_position = Vector3(0.0, -1.15, 0.0)
	_edge_drop_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_edge_drop_ray)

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

	# Subtle occasional cold monsoon breath vapor from Chotu's hood
	_vfx_cold_breath = GPUParticles3D.new()
	_vfx_cold_breath.name = "VFX_ColdBreathVapor"
	_vfx_cold_breath.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vfx_cold_breath.position = Vector3(0.0, 0.54, 0.0)
	_vfx_cold_breath.one_shot = true
	_vfx_cold_breath.explosiveness = 0.72
	_vfx_cold_breath.amount = 3
	_vfx_cold_breath.lifetime = 0.85
	_vfx_cold_breath.emitting = false

	var bpm := ParticleProcessMaterial.new()
	bpm.direction = Vector3(1.0, 0.30, 0.0)
	bpm.spread = 20.0
	bpm.initial_velocity_min = 0.22
	bpm.initial_velocity_max = 0.42
	bpm.gravity = Vector3(0.0, 0.22, 0.0)
	bpm.scale_min = 0.12
	bpm.scale_max = 0.26
	bpm.color = Color(0.86, 0.92, 0.98, 0.15)
	_vfx_cold_breath.process_material = bpm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.20, 0.20)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(0.84, 0.92, 0.99))
		sh.set_shader_parameter("softness", 2.3)
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.86, 0.92, 0.98, 0.15)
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
	# AAA understated diegetic throw guide: whisper-thin translucent mist ribbon + grounded dark landing shadow disc
	# (replaces bright yellow floating spheres with realistic grounded impact telemetry).
	_aim_arc_holder = Node3D.new()
	_aim_arc_holder.name = "DiegeticThrowArc"
	_aim_arc_holder.top_level = true
	_aim_arc_holder.visible = false
	add_child(_aim_arc_holder)

	_aim_ribbon_mesh = ImmediateMesh.new()
	_aim_ribbon = MeshInstance3D.new()
	_aim_ribbon.name = "ThrowRibbon"
	_aim_ribbon.mesh = _aim_ribbon_mesh
	_aim_ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.vertex_color_use_as_albedo = true
	rmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rmat.no_depth_test = false
	_aim_ribbon.material_override = rmat
	_aim_arc_holder.add_child(_aim_ribbon)

	# Grounded soft dark contact shadow disc at the exact predicted landing point
	_aim_landing_shadow = MeshInstance3D.new()
	_aim_landing_shadow.name = "ThrowLandingShadow"
	_aim_landing_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sdisc := CylinderMesh.new()
	sdisc.top_radius = 0.24
	sdisc.bottom_radius = 0.28
	sdisc.height = 0.008
	sdisc.radial_segments = 24
	_aim_landing_shadow.mesh = sdisc
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.02, 0.03, 0.05, 0.56)
	_aim_landing_shadow.material_override = smat
	_aim_arc_holder.add_child(_aim_landing_shadow)

	# Whisper-thin subtle matte-ivory hairline perimeter ring hugging the landing shadow
	_aim_landing_ring = MeshInstance3D.new()
	_aim_landing_ring.name = "ThrowLandingRing"
	_aim_landing_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring_m := TorusMesh.new()
	ring_m.inner_radius = 0.255
	ring_m.outer_radius = 0.275
	ring_m.rings = 24
	ring_m.ring_segments = 8
	_aim_landing_ring.mesh = ring_m
	var rring_mat := StandardMaterial3D.new()
	rring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rring_mat.albedo_color = Color(0.86, 0.84, 0.78, 0.34)
	_aim_landing_ring.material_override = rring_mat
	_aim_arc_holder.add_child(_aim_landing_ring)

func _update_throw_aim_arc() -> void:
	if _aim_arc_holder == null or _aim_ribbon_mesh == null:
		return
	var show_arc := _carried_prop != null and is_instance_valid(_carried_prop) and (_carry_phase == CarryPhase.HOLDING or _carry_phase == CarryPhase.THROW_WINDUP)
	_aim_arc_holder.visible = show_arc
	if not show_arc:
		return

	var fwd := facing_dir.normalized()
	if fwd.length_squared() < 0.01:
		fwd = Vector3(float(facing_sign), 0.0, 0.0)
	var origin := global_position + fwd * 0.42 + Vector3(0.0, 0.42, 0.0)
	var spd_mult := _carried_prop.get_throw_speed_multiplier() if (_carried_prop != null and _carried_prop.has_method("get_throw_speed_multiplier")) else 1.0
	var up_mult := 0.74 if (_carried_prop != null and _carried_prop.has_method("is_heavy_object") and _carried_prop.is_heavy_object()) else 1.0
	var v0 := fwd * (THROW_SPEED_HORIZ * spd_mult) + Vector3(0.0, THROW_SPEED_UP * up_mult, 0.0)
	var g := ProjectSettings.get_setting("physics/3d/default_gravity", 9.8) as float

	var pts: Array[Vector3] = [origin]
	var hit_pos := origin + fwd * 2.5
	var hit_normal := Vector3.UP
	var found_hit := false
	var world := get_world_3d()
	var space := world.direct_space_state if world != null else null
	var step_dt := 0.045
	var max_steps := 18
	var prev_p := origin

	for i in range(1, max_steps + 1):
		var t := step_dt * float(i)
		var next_p := origin + v0 * t + Vector3(0.0, -0.5 * g * t * t, 0.0)
		if space != null:
			var q := PhysicsRayQueryParameters3D.create(prev_p, next_p, (1 << 0) | (1 << 3))
			q.exclude = [get_rid()]
			var res := space.intersect_ray(q)
			if not res.is_empty():
				hit_pos = res["position"]
				hit_normal = (res["normal"] as Vector3).normalized()
				pts.append(hit_pos)
				found_hit = true
				break
		pts.append(next_p)
		prev_p = next_p
		if next_p.y <= global_position.y - 4.0:
			break

	if not found_hit and pts.size() > 0:
		hit_pos = pts[pts.size() - 1]
		hit_pos.y = maxf(hit_pos.y, global_position.y + 0.015)

	# Render sleek tapered translucent ribbon curve facing camera Z
	_aim_ribbon_mesh.clear_surfaces()
	if pts.size() >= 2:
		_aim_ribbon_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var cam_side := Vector3(0.0, 0.0, 1.0)
		var total_f := float(pts.size() - 1)
		for i in range(pts.size()):
			var u := float(i) / maxf(total_f, 1.0)
			var tangent := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var perp := tangent.cross(cam_side)
			if perp.length_squared() < 0.001:
				perp = Vector3.UP
			else:
				perp = perp.normalized()
			var half_w := lerpf(0.014, 0.006, u)
			var alpha := lerpf(0.30, 0.10, u) * smoothstep(0.0, 0.14, u)
			var col := Color(0.88, 0.87, 0.84, alpha)
			_aim_ribbon_mesh.surface_set_color(col)
			_aim_ribbon_mesh.surface_add_vertex(pts[i] + perp * half_w)
			_aim_ribbon_mesh.surface_set_color(col)
			_aim_ribbon_mesh.surface_add_vertex(pts[i] - perp * half_w)
		_aim_ribbon_mesh.surface_end()

	# Align grounded contact shadow disc & subtle ring flush to the impact surface
	var surf_pos := hit_pos + hit_normal * 0.014
	var align_basis := Basis.IDENTITY
	if absf(hit_normal.dot(Vector3.UP)) < 0.995:
		var q_rot := Quaternion(Vector3.UP, hit_normal)
		align_basis = Basis(q_rot)
	var pulse := 1.0 + sin(_anim_time * 3.2) * 0.04
	if _aim_landing_shadow:
		_aim_landing_shadow.global_transform = Transform3D(align_basis.scaled(Vector3(pulse, 1.0, pulse)), surf_pos)
	if _aim_landing_ring:
		_aim_landing_ring.global_transform = Transform3D(align_basis.scaled(Vector3(pulse, 1.0, pulse)), surf_pos + hit_normal * 0.004)

func _setup_readability_rim_light() -> void:
	_rim_light = OmniLight3D.new()
	_rim_light.name = "ChotuReadabilityLight"
	_rim_light.position = Vector3(0.0, 0.62, 0.85)
	_rim_light.light_color = Color(0.62, 0.76, 0.96)
	_rim_light.light_energy = 0.46
	_rim_light.omni_range = 2.6
	_rim_light.omni_attenuation = 1.6
	_rim_light.shadow_enabled = false
	add_child(_rim_light)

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
	if spot != null and not _nearby_hiding_spots.has(spot):
		_nearby_hiding_spots.append(spot)

func unregister_hiding_spot(spot: HidingSpot) -> void:
	_nearby_hiding_spots.erase(spot)
	if not is_hidden_in_spot and _active_hiding_spot == spot:
		_active_hiding_spot = null
		_hide_hold_timer = 0.0

func _get_nearest_hiding_spot() -> HidingSpot:
	var best: HidingSpot = null
	var best_d := 2.65
	for i in range(_nearby_hiding_spots.size() - 1, -1, -1):
		var s := _nearby_hiding_spots[i]
		if not is_instance_valid(s):
			_nearby_hiding_spots.remove_at(i)
			continue
		var d := global_position.distance_to(s.global_position)
		if d < best_d:
			best_d = d
			best = s
	return best

func enter_giant_grab() -> void:
	if is_dead:
		return
	is_grabbed_by_giant = true
	if is_hidden_in_spot:
		_exit_hiding_spot_immediately()
	_release_grab()
	if _carried_prop != null and is_instance_valid(_carried_prop):
		_carried_prop.release_carry(global_position + Vector3(0.0, 0.25, 0.0), Vector3.ZERO)
		_carried_prop = null
	_carry_phase = CarryPhase.NONE
	_ledge_phase = LedgePhase.NONE
	_valve_phase = ValvePhase.NONE
	is_climbing = false
	velocity = Vector3.ZERO
	if _collision_shape:
		_collision_shape.set_deferred("disabled", true)
	GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)

func enter_cat_grab(_cat: Node3D) -> void:
	if is_dead:
		return
	is_grabbed_by_cat = true
	if is_hidden_in_spot:
		_exit_hiding_spot_immediately()
	_release_grab()
	if _carried_prop != null and is_instance_valid(_carried_prop):
		_carried_prop.release_carry(global_position + Vector3(0.0, 0.25, 0.0), Vector3.ZERO)
		_carried_prop = null
	_carry_phase = CarryPhase.NONE
	_ledge_phase = LedgePhase.NONE
	_valve_phase = ValvePhase.NONE
	_active_interact_target = null
	_is_meter_seq = false
	is_climbing = false
	velocity = Vector3.ZERO
	if _collision_shape:
		_collision_shape.set_deferred("disabled", true)
	GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)

func _exit_hiding_spot_immediately() -> void:
	is_hidden_in_spot = false
	_hide_phase = HidePhase.NONE
	_hide_phase_timer = 0.0
	_hide_hold_timer = 0.0
	if _active_hiding_spot != null and is_instance_valid(_active_hiding_spot):
		_active_hiding_spot.set_occupied(false)
	_active_hiding_spot = null
	if _collision_shape:
		_collision_shape.disabled = false
	GullyEventBus.hide_state_changed.emit(false, "")
	_emit_exposure()

func _process_hiding_state(delta: float) -> void:
	velocity = Vector3.ZERO
	if _active_hiding_spot == null or not is_instance_valid(_active_hiding_spot):
		_exit_hiding_spot_immediately()
		return

	var hold_btn := Input.is_action_pressed("hide_cover") or Input.is_action_pressed("interact")
	if _hide_require_release and not hold_btn:
		_hide_require_release = false

	_apply_crouch_capsule(true)
	is_crouching = true

	var front_open_pos := _active_hiding_spot.get_entry_front_world_position()
	var inside_pos := _active_hiding_spot.get_hide_world_position()

	match _hide_phase:
		HidePhase.APPROACH_OPENING:
			# Step 1 (0.38s): Rounded X-then-Z crouch-walk into the crate opening without cutting through side corners!
			_hide_phase_timer += delta
			var t := clampf(_hide_phase_timer / 0.38, 0.0, 1.0)
			var ease_x := t * t * (3.0 - 2.0 * t)
			var ease_z := smoothstep(0.28, 1.0, t)
			global_position = Vector3(
				lerpf(_hide_approach_start.x, front_open_pos.x, ease_x),
				lerpf(_hide_approach_start.y, front_open_pos.y, ease_x),
				lerpf(_hide_approach_start.z, front_open_pos.z, ease_z)
			)
			_target_visual_yaw = lerp_angle(_target_visual_yaw, PI * 0.5, clampf(delta * 9.0, 0.0, 1.0))
			_play_anim("crouch_walk", 0.14, 0.58)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.CROUCH_PEEK, ease_x, 0.0, 0.0)
			GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
			if _hide_phase_timer >= 0.38:
				_hide_phase = HidePhase.CRAWL_IN
				_hide_phase_timer = 0.0
				if _collision_shape:
					_collision_shape.disabled = true
				_active_hiding_spot.set_occupied(true)
				GullyAudioManager.play_sfx("sfx_chotu_hide_enter", global_position, true, 8.0)
		HidePhase.CRAWL_IN:
			# Step 2 (0.52s): Continuous shoulder-tuck crawl inside with smooth arc turn toward the alley opening!
			_hide_phase_timer += delta
			var t := clampf(_hide_phase_timer / 0.52, 0.0, 1.0)
			var ease_t := t * t * (3.0 - 2.0 * t)
			global_position = front_open_pos.lerp(inside_pos, ease_t)
			if _visual_root:
				_visual_root.position.y = lerpf(0.0, -0.14, smoothstep(0.25, 0.95, ease_t))
			# Smooth continuous yaw arc from facing inward (+PI/2) around to peeking outward (-PI/2)
			var turn_t := smoothstep(0.38, 0.96, ease_t)
			_target_visual_yaw = lerp_angle(PI * 0.5, -PI * 0.5, turn_t)
			_play_anim("crouch_walk", 0.14, 0.50)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HIDE_CRAWL_ENTER, ease_t, 0.0, 0.0)
			GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
			if _hide_phase_timer >= 0.52:
				global_position = inside_pos
				_hide_phase = HidePhase.HIDING
				_hide_phase_timer = 0.0
				GullyEventBus.hide_state_changed.emit(true, _active_hiding_spot.spot_label)
				_emit_exposure()
		HidePhase.HIDING:
			global_position = global_position.lerp(inside_pos, clampf(delta * 8.0, 0.0, 1.0))
			# Lower Chotu's hips onto the wooden crate floor so he visibly SITS crouched inside!
			if _visual_root:
				_visual_root.position.y = lerpf(_visual_root.position.y, -0.14, clampf(delta * 8.0, 0.0, 1.0))
			_target_visual_yaw = lerp_angle(_target_visual_yaw, -PI * 0.5, clampf(delta * 6.0, 0.0, 1.0))
			_play_anim("idle", 0.18, 0.68)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.COVER_HUDDLE, clampf(_current_tension, 0.25, 1.0), 0.0, 0.0)

			var req := maxf(_active_hiding_spot.hold_exit_duration, 0.26)
			if hold_btn and not _hide_require_release:
				_hide_hold_timer += delta
				var pct := clampi(int(round((_hide_hold_timer / req) * 100.0)), 0, 100)
				GullyEventBus.interaction_hint_changed.emit(true, "Exiting Cover (%d%%)" % pct, global_position + Vector3(0.0, 0.72, 0.0))
				if _hide_hold_timer >= req:
					_hide_hold_timer = 0.0
					_hide_require_release = true
					_hide_phase = HidePhase.CRAWL_OUT
					_hide_phase_timer = 0.0
					GullyAudioManager.play_sfx("sfx_chotu_hide_exit", global_position, true, 8.0)
					GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
			else:
				_hide_hold_timer = maxf(0.0, _hide_hold_timer - delta * 2.8)
				GullyEventBus.interaction_hint_changed.emit(true, "Hold to Unhide", global_position + Vector3(0.0, 0.72, 0.0))
		HidePhase.CRAWL_OUT:
			# Step 3 (0.44s): Cautious outward peek first (0..0.24), then deliberate smooth step back onto cobbles!
			_hide_phase_timer += delta
			var t := clampf(_hide_phase_timer / 0.44, 0.0, 1.0)
			var step_t := clampf((t - 0.24) / 0.76, 0.0, 1.0)
			var ease_step := step_t * step_t * (3.0 - 2.0 * step_t)
			if _visual_root:
				_visual_root.position.y = lerpf(-0.14, 0.0, ease_step)
			var exit_raw := _active_hiding_spot.get_exit_world_position()
			var exit_pos := Vector3(exit_raw.x, maxf(exit_raw.y, _hide_pre_pos.y), track_z_center if not is_4d_movement_active else clampf(exit_raw.z, z_bound_min, z_bound_max))
			global_position = inside_pos.lerp(exit_pos, ease_step)
			var exit_yaw := 0.0 if facing_sign > 0 else PI
			_target_visual_yaw = lerp_angle(-PI * 0.5, exit_yaw, smoothstep(0.65, 1.0, t))
			_play_anim("crouch_walk", 0.14, 0.58 if step_t > 0.02 else 0.35)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HIDE_CRAWL_EXIT, t, 0.0, 0.0)
			GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
			if _hide_phase_timer >= 0.44:
				global_position = exit_pos
				if _visual_root:
					_visual_root.position.y = 0.0
				_active_hiding_spot.set_occupied(false)
				_active_hiding_spot = null
				is_hidden_in_spot = false
				_hide_phase = HidePhase.NONE
				_hide_phase_timer = 0.0
				_hide_hold_timer = 0.0
				_hide_require_release = true
				if _collision_shape:
					_collision_shape.disabled = false
				facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
				_target_visual_yaw = exit_yaw
				GullyEventBus.hide_state_changed.emit(false, "")
				GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)
				_emit_exposure()
		_:
			_hide_phase = HidePhase.HIDING

func _on_tension_changed(tension: float, _tier: int) -> void:
	if tension - _prev_tension >= 0.32 and tension >= 0.55:
		_trigger_fear_flinch()
	_prev_tension = _current_tension
	_current_tension = tension

func _on_crow_alarm_flinch(alarm_pos: Vector3) -> void:
	if global_position.distance_to(alarm_pos) <= 18.0:
		_trigger_fear_flinch()

func _on_trauma_flinch(amount: float, source_pos: Vector3) -> void:
	# Only true heavy shocks/threats cause a physical flinch — NEVER routine [E] interactions!
	if amount >= 0.30 and source_pos != Vector3.ZERO and global_position.distance_to(source_pos) <= 18.0:
		_trigger_fear_flinch()

func _trigger_fear_flinch() -> void:
	if (
		is_dead
		or _flinch_cooldown > 0.0
		or _grabbed_prop != null
		or is_climbing
		or is_hoisting_ledge
		or is_hidden_in_spot
		or is_in_crawlspace
		or _active_interact_target != null
		or _valve_phase != ValvePhase.NONE
		or _carry_phase != CarryPhase.NONE
		or _hide_phase != HidePhase.NONE
	):
		return
	_flinch_timer = FEAR_FLINCH_SEC
	_flinch_cooldown = 2.8
	_trigger_particle(_vfx_raincoat_shake)

func _update_ledge_ray_directions() -> void:
	var dir := facing_dir.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector3(float(facing_sign), 0.0, 0.0)
	_ledge_chest_ray.target_position = dir * 0.38
	_ledge_head_ray.target_position = dir * 0.48
	_ledge_surface_ray.position = Vector3(dir.x * 0.42, 0.98, dir.z * 0.42)
	if _edge_drop_ray:
		_edge_drop_ray.position = Vector3(dir.x * 0.30, 0.24, dir.z * 0.30)

func _physics_process(delta: float) -> void:
	_anim_time += delta
	if is_dead:
		_update_throw_aim_arc()
		# Drive full multi-beat skeletal death collapse at smooth unscaled time (even in slow-motion death!)
		var real_dt := delta / maxf(Engine.time_scale, 0.08)
		_death_anim_timer = minf(_death_anim_timer + real_dt, DEATH_ANIM_SEC)
		var d_prog := clampf(_death_anim_timer / DEATH_ANIM_SEC, 0.0, 1.0)
		if _death_cause_tag != &"giant_devour":
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.DEATH_COLLAPSE, d_prog, 0.0, 0.0)
			if _visual_root:
				var buckle := smoothstep(0.24, 0.82, d_prog)
				_visual_root.position.y = lerpf(0.0, -0.23, buckle)
				_visual_root.rotation_degrees.z = lerpf(0.0, -44.0 * _death_collapse_dir, buckle)
		return

	# Completely extinguish Chotu's personal rim light when tucked under a rickshaw/crawlspace or hiding in a crate
	# so he stays authentically shrouded in dark monsoon shadow (matching demo_3.mp4!)
	if _rim_light:
		var in_dark_cover := is_in_crawlspace or is_hidden_in_spot
		var flash := clampf(GullyChaosDirector.lightning_timer * 2.0, 0.0, 1.0)
		var target_energy := 0.0 if in_dark_cover else (0.42 + flash * 0.80)
		_rim_light.light_energy = lerpf(_rim_light.light_energy, target_energy, clampf(delta * 12.0, 0.0, 1.0))
	if not is_hidden_in_spot and not is_dead and _visual_root and absf(_visual_root.position.y) > 0.002:
		_visual_root.position.y = lerpf(_visual_root.position.y, 0.0, clampf(delta * 12.0, 0.0, 1.0))

	# Cold breath vapor puffs in midnight monsoon air
	_process_ambient_body_vfx(delta)
	_update_throw_aim_arc()

	# Smoothly rotate visual root toward facing direction & track turn angular delta for banking + head look
	var prev_yaw := _visual_root.rotation.y if _visual_root else 0.0
	if _visual_root:
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, _target_visual_yaw, clampf(turn_lerp_speed * delta, 0.0, 1.0))

	# 0a. Grabbed & lifted by a hunting Giant Colossus — helpless flail until devoured!
	if is_grabbed_by_giant:
		velocity = Vector3.ZERO
		_play_anim("jump", 0.08, 1.35)
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.AIR_FALL_FLAIL, 1.0, 0.0, 0.0)
		return

	# 0a2. Caught in the Alley Cat's jaws — thrashing struggle as she lifts & devours Chotu!
	if is_grabbed_by_cat:
		velocity = Vector3.ZERO
		_play_anim("jump", 0.06, 1.15)
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.CAUGHT_STRUGGLE, 1.0, 0.0, 0.0)
		return

	# 0b. Safely tucked inside a HidingSpot alcove (invisible to Rats, Dogs, Giants, Cats, Bandars!)
	if is_hidden_in_spot:
		_process_hiding_state(delta)
		return

	# 1. Multi-phase Ledge Grab -> Hang -> Pull Body Up -> Settle Down!
	if _ledge_phase != LedgePhase.NONE:
		_process_ledge_hoist(delta)
		return

	# 2. Pick Up / Lift Up / Put Down / Throw Windup / Throw Release animation transitions!
	if _carry_phase == CarryPhase.PICKUP_DOWN or _carry_phase == CarryPhase.LIFT_UP or _carry_phase == CarryPhase.PUT_DOWN or _carry_phase == CarryPhase.THROW_WINDUP or _carry_phase == CarryPhase.THROW_RELEASE:
		_process_carry_transition(delta)
		return

	# 3. Realistic High Steam Valve Climb -> Hang & Crank -> Drop Down!
	if _valve_phase != ValvePhase.NONE:
		_process_valve_climb(delta)
		return

	# 4. Full-body physical interaction lock (Meter Box door->wire->door, Diya kneel, Stall/Rickshaw knock!)
	if _active_interact_target != null:
		_process_action_interaction(delta)
		return

	var input_x := Input.get_axis("move_left", "move_right")
	var raw_input_z := Input.get_axis("move_in", "move_out")
	# Allow W/S lateral depth steering inside contextual 4D zones EVEN when crouching under an auto-rickshaw so player can weave naturally around the solid front wheel!
	var input_z := raw_input_z if (is_4d_movement_active and _grabbed_prop == null) else 0.0
	_wheel_weave_timer = maxf(0.0, _wheel_weave_timer - delta)
	if _wheel_weave_timer > 0.0 and absf(input_x) > 0.12 and absf(input_z) < 0.15:
		input_z = _wheel_weave_dir_z * 0.85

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

	# Interact / Grab Crate / Pick Up & Put Down Prop / Valve / Cable / Clue
	_handle_interactions()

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

	# Horizontal speed (carrying heavy tin canister / concrete block feels noticeably heavier!)
	var move_speed := WALK_SPEED
	if _grabbed_prop != null:
		move_speed = GRAB_MOVE_SPEED
	elif _carried_prop != null:
		var carrying_heavy := _carried_prop.has_method("is_heavy_object") and _carried_prop.is_heavy_object()
		move_speed = HOLD_WALK_SPEED * (0.62 if carrying_heavy else 1.0)
	elif is_crouching:
		move_speed = CROUCH_SPEED
	elif is_sprinting:
		move_speed = SPRINT_SPEED

	# Tick fear flinch, landing crouch/roll, skid, pivot, pant, and interaction timers
	_flinch_timer = maxf(0.0, _flinch_timer - delta)
	_flinch_cooldown = maxf(0.0, _flinch_cooldown - delta)
	_land_heavy_timer = maxf(0.0, _land_heavy_timer - delta)
	_land_soft_timer = maxf(0.0, _land_soft_timer - delta)
	_hard_land_roll_timer = maxf(0.0, _hard_land_roll_timer - delta)
	_turn_pivot_timer = maxf(0.0, _turn_pivot_timer - delta)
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
		# Grounded physical acceleration & deceleration traction so feet never snap or ice-skate!
		var target_vx := move_2d.x * move_speed + _external_wind_x
		var accel_x := (GROUND_ACCEL if absf(move_2d.x) > 0.05 else GROUND_DECEL) if is_on_floor() else AIR_ACCEL
		velocity.x = move_toward(velocity.x, target_vx, accel_x * delta)

		# Detect sharp grounded direction reversal to trigger weighty Turn Pivot Lean animation
		if is_on_floor() and move_2d.length() > 0.25:
			var norm_in := move_2d.normalized()
			if _prev_move_dir_2d.length() > 0.25 and norm_in.dot(_prev_move_dir_2d) < -0.55 and Vector2(velocity.x, velocity.z).length() > 1.15 and not is_crouching and _carried_prop == null:
				_turn_pivot_timer = TURN_PIVOT_SEC
			_prev_move_dir_2d = norm_in
		elif move_2d.length() < 0.08:
			_prev_move_dir_2d = Vector2.ZERO

		if is_4d_movement_active:
			var target_vz := move_2d.y * move_speed
			var accel_z := (GROUND_ACCEL if absf(move_2d.y) > 0.05 else GROUND_DECEL) if is_on_floor() else AIR_ACCEL
			velocity.z = move_toward(velocity.z, target_vz, accel_z * delta)
		else:
			# Smoothly guide Chotu back onto the 2D track center when leaving a 4D courtyard
			var z_err := track_z_center - global_position.z
			velocity.z = clampf(z_err * 8.0, -3.5, 3.5) if absf(z_err) > 0.015 else 0.0

	# Gravity & Jump execution
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
		if Input.is_action_just_released("jump") and velocity.y > 0.0:
			velocity.y *= JUMP_RELEASE_MULT
		if _carried_prop == null and _grabbed_prop == null:
			_check_ledge_grab(move_2d.length())
	elif _jump_buffer_timer > 0.0 and _coyote_timer > 0.0 and not is_crouching and _grabbed_prop == null:
		var jump_mult := 0.84 if _carried_prop != null else 1.0
		velocity.y = JUMP_VELOCITY * jump_mult
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_squash_y = 1.15
		_squash_vel = 0.0
		GullyAudioManager.play_sfx("sfx_chotu_jump_takeoff", global_position, true, 10.0)
		GullyEventBus.noise_emitted.emit(global_position, 0.30, 8.0, &"jump")
		GullyEventBus.foot_ripple_requested.emit(global_position, 0.55)
		_trigger_particle(_vfx_micro_splash)
		_play_anim("jump", 0.08, 1.65, true)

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

	# Human lateral sidestep assist when Chotu bumps into a solid Auto-Rickshaw wheel:
	# keeps solid tire collision 100% intact (ZERO ghosting!) while naturally stepping left/right around the wheel!
	if absf(input_x) > 0.12 and _grabbed_prop == null:
		for ci in range(get_slide_collision_count()):
			var col_info := get_slide_collision(ci)
			var collider := col_info.get_collider()
			if collider is Node and (collider as Node).is_in_group("vehicle_wheel"):
				var wheel_node := collider as Node3D
				var dz := global_position.z - wheel_node.global_position.z
				if absf(dz) < 0.05:
					_wheel_weave_dir_z = 1.0 if (z_bound_max - global_position.z) >= (global_position.z - z_bound_min) else -1.0
				else:
					_wheel_weave_dir_z = 1.0 if dz >= 0.0 else -1.0
				_wheel_weave_timer = 0.40
				break

	# Keep Chotu cleanly clamped within active Z bounds
	if is_4d_movement_active:
		global_position.z = clampf(global_position.z, z_bound_min, z_bound_max)
	elif _wheel_weave_timer > 0.0:
		global_position.z = clampf(global_position.z, track_z_center - 0.88, track_z_center + 0.88)
	else:
		if absf(global_position.z - track_z_center) < 0.02:
			global_position.z = track_z_center

	# Keep carried object anchored to Chotu's hands
	if _carried_prop != null and is_instance_valid(_carried_prop):
		var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
		_carried_prop.update_carry_pose(global_position, cur_yaw)

	# Footstep cadence tightly matched to 0.66m Chotu stride length so steps align with animation footfalls
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and horiz_speed > 0.20:
		_step_distance_acc += horiz_speed * delta
		var stride := 0.38 if is_crouching else (0.66 if is_sprinting else 0.48)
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
	# Realistic occasional cold monsoon breath vapor — rare soft exhale, slightly more frequent only when panting or tense
	_breath_timer -= delta
	if _breath_timer <= 0.0 and _vfx_cold_breath:
		if _tired_pant_timer > 0.0 or _current_tension > 0.65:
			_breath_timer = randf_range(4.5, 7.5)
		else:
			_breath_timer = randf_range(9.5, 15.0)
		var bpm := _vfx_cold_breath.process_material as ParticleProcessMaterial
		if bpm:
			bpm.direction = Vector3(facing_dir.x, 0.30, facing_dir.z).normalized()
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

func _process_ledge_hoist(delta: float) -> void:
	_ledge_timer += delta
	velocity = Vector3.ZERO
	match _ledge_phase:
		LedgePhase.HANG:
			var t := clampf(_ledge_timer / LEDGE_HANG_SEC, 0.0, 1.0)
			global_position = _ledge_start_pos.lerp(_ledge_hang_pos, t)
			_play_anim("idle", 0.08, 0.2)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.LEDGE_HANG, t, 0.0)
			# Allow player to drop down cleanly if pressing crouch during hang!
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
	_update_secondary_motion(delta, 0.0, 0.0, 0.0)

func _process_carry_transition(delta: float) -> void:
	_carry_timer += delta
	velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 14.0, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 14.0, 0.0, 1.0))
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	move_and_slide()
	_play_anim("idle", 0.12, 0.4)

	match _carry_phase:
		CarryPhase.PICKUP_DOWN:
			var is_heavy_pick := _pending_carry_prop != null and is_instance_valid(_pending_carry_prop) and _pending_carry_prop.has_method("is_heavy_object") and _pending_carry_prop.is_heavy_object()
			var down_dur := 0.54 if is_heavy_pick else PICKUP_DOWN_SEC
			var t := clampf(_carry_timer / down_dur, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.PICKUP_DOWN, t, 0.0)
			if _carry_timer >= down_dur:
				if _pending_carry_prop != null and is_instance_valid(_pending_carry_prop):
					_carried_prop = _pending_carry_prop
					_pending_carry_prop = null
					_carried_prop.begin_carry(self)
					_trigger_particle(_vfx_grab_dust)
					GullyAudioManager.play_sfx("sfx_chotu_raincoat_rustle", global_position, true, 8.0)
					if is_heavy_pick:
						GullyEventBus.camera_trauma_requested.emit(0.08, global_position)
					_carry_phase = CarryPhase.LIFT_UP
					_carry_timer = 0.0
				else:
					_carry_phase = CarryPhase.NONE
					_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
		CarryPhase.LIFT_UP:
			var is_heavy_lift := _carried_prop != null and is_instance_valid(_carried_prop) and _carried_prop.has_method("is_heavy_object") and _carried_prop.is_heavy_object()
			var lift_dur := 0.46 if is_heavy_lift else LIFT_UP_SEC
			var t := clampf(_carry_timer / lift_dur, 0.0, 1.0)
			var ease_lift := t * t * (3.0 - 2.0 * t)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.LIFT_UP, ease_lift, 0.0)
			if _carried_prop != null and is_instance_valid(_carried_prop):
				var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
				var lift_y := lerpf(0.14, _carried_prop.hold_offset_local.y, ease_lift)
				var fwd := Vector3(cos(cur_yaw), 0.0, -sin(cur_yaw))
				_carried_prop.global_position = global_position + fwd * _carried_prop.hold_offset_local.x + Vector3(0.0, lift_y, 0.0)
			if _carry_timer >= lift_dur:
				_carry_phase = CarryPhase.HOLDING
				_carry_timer = 0.0
		CarryPhase.PUT_DOWN:
			var is_heavy_put := _carried_prop != null and is_instance_valid(_carried_prop) and _carried_prop.has_method("is_heavy_object") and _carried_prop.is_heavy_object()
			var put_dur := 0.44 if is_heavy_put else PUT_DOWN_SEC
			var t := clampf(_carry_timer / put_dur, 0.0, 1.0)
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
			if _carry_timer >= put_dur:
				_carry_phase = CarryPhase.NONE
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)
		CarryPhase.THROW_WINDUP:
			var is_heavy := _carried_prop != null and is_instance_valid(_carried_prop) and _carried_prop.has_method("is_heavy_object") and _carried_prop.is_heavy_object()
			var windup_dur := 0.52 if is_heavy else THROW_WINDUP_SEC
			var t := clampf(_carry_timer / windup_dur, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HEAVY_THROW_WINDUP if is_heavy else ChotuProceduralAnimator.ActionPose.THROW_WINDUP, t, 0.0)
			if _carried_prop != null and is_instance_valid(_carried_prop):
				var cur_yaw := _visual_root.rotation.y if _visual_root else _target_visual_yaw
				var fwd := Vector3(cos(cur_yaw), 0.0, -sin(cur_yaw))
				var wind_back := lerpf(_carried_prop.hold_offset_local.x, 0.04 if is_heavy else -0.14, t)
				var wind_y := lerpf(_carried_prop.hold_offset_local.y, 0.19 if is_heavy else 0.54, t)
				_carried_prop.global_position = global_position + fwd * wind_back + Vector3(0.0, wind_y, 0.0)
			if _carry_timer >= windup_dur:
				_carry_phase = CarryPhase.THROW_RELEASE
				_carry_timer = 0.0
				_throw_released_prop = false
		CarryPhase.THROW_RELEASE:
			var is_heavy := _carried_prop != null and is_instance_valid(_carried_prop) and _carried_prop.has_method("is_heavy_object") and _carried_prop.is_heavy_object()
			var rel_dur := 0.42 if is_heavy else THROW_RELEASE_SEC
			var t := clampf(_carry_timer / rel_dur, 0.0, 1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HEAVY_THROW_RELEASE if is_heavy else ChotuProceduralAnimator.ActionPose.THROW_RELEASE, t, 0.0)
			if not _throw_released_prop and t >= (0.38 if is_heavy else 0.28) and _carried_prop != null and is_instance_valid(_carried_prop):
				_throw_released_prop = true
				var fwd := facing_dir.normalized()
				if fwd.length_squared() < 0.01:
					fwd = Vector3(float(facing_sign), 0.0, 0.0)
				var spd_mult := _carried_prop.get_throw_speed_multiplier() if _carried_prop.has_method("get_throw_speed_multiplier") else 1.0
				var up_mult := 0.74 if is_heavy else 1.0
				var release_pos := _safe_forward_point(fwd, 0.44, 0.42)
				var impulse := fwd * (THROW_SPEED_HORIZ * spd_mult) + Vector3(0.0, THROW_SPEED_UP * up_mult, 0.0)
				_carried_prop.release_carry(release_pos, impulse)
				_carried_prop = null
				_squash_y = 1.05 if is_heavy else 1.12
				if is_heavy:
					GullyEventBus.camera_trauma_requested.emit(0.11, global_position)
				_trigger_particle(_vfx_grab_dust)
			if _carry_timer >= rel_dur:
				_carry_phase = CarryPhase.NONE
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)

	_update_secondary_motion(delta, 0.0, 0.0, 0.0)

func _process_action_interaction(delta: float) -> void:
	# Smoothly plant Chotu facing the meter box / clue / shutter while performing the full-body action animation,
	# firing interact_hold() on the EXACT contact frame!
	_action_anim_timer = maxf(0.0, _action_anim_timer - delta)
	var prog := clampf(1.0 - (_action_anim_timer / maxf(_action_anim_duration, 0.01)), 0.0, 1.0)

	if _is_meter_seq and _active_interact_target != null and is_instance_valid(_active_interact_target):
		# Synchronized 5-Beat Wooden Ladder + Hand-Grabbed GLB Meter Door Sequence:
		# Beat 1 (0.00..0.22): Climb UP wooden ladder rungs to meter height
		# Beat 2 (0.22..0.46): Left hand grabs latch FIRST (0.0..0.32), THEN pulls real GLB door open (0.32..1.0)!
		# Beat 3 (0.46..0.68): Reach inside wiring bay & cut live wire (fires interact_hold at 0.56!)
		# Beat 4 (0.68..0.84): Right hand catches open door (0.0..0.22), THEN pushes real GLB door shut (0.22..1.0)!
		# Beat 5 (0.84..1.00): Climb / drop cleanly back down wooden ladder to ground!
		velocity = Vector3.ZERO
		facing_dir = Vector3(0.0, 0.0, -1.0)
		_target_visual_yaw = PI * 0.5
		_play_anim("idle", 0.10, 0.30)
		if prog < 0.22:
			var u := prog / 0.22
			var ease_u := u * u * (3.0 - 2.0 * u)
			global_position = _meter_base_pos.lerp(_meter_top_pos, ease_u)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.VALVE_CLIMB_UP, ease_u, 0.0, 0.0)
		elif prog < 0.46:
			var u := (prog - 0.22) / 0.24
			# Door remains shut while Chotu's hand reaches onto the latch (u < 0.32), then swings open 1:1 with hand pull!
			var pull_u := clampf((u - 0.32) / 0.68, 0.0, 1.0)
			var door_t := pull_u * pull_u * (3.0 - 2.0 * pull_u)
			global_position = global_position.lerp(_meter_top_pos, clampf(delta * 14.0, 0.0, 1.0))
			if pull_u > 0.02 and not _meter_door_open_sfx_played and _active_interact_target.has_method("play_meter_door_sfx"):
				_meter_door_open_sfx_played = true
				_active_interact_target.play_meter_door_sfx(true)
			if _active_interact_target.has_method("set_meter_door_open"):
				_active_interact_target.set_meter_door_open(door_t)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.METER_OPEN_DOOR, u, 0.0, 0.0)
		elif prog < 0.68:
			var u := (prog - 0.46) / 0.22
			global_position = global_position.lerp(_meter_top_pos, clampf(delta * 14.0, 0.0, 1.0))
			if _active_interact_target.has_method("set_meter_door_open"):
				_active_interact_target.set_meter_door_open(1.0)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.METER_CUT_WIRE, u, 0.0, 0.0)
		elif prog < 0.84:
			var u := (prog - 0.68) / 0.16
			var push_u := clampf((u - 0.22) / 0.78, 0.0, 1.0)
			var door_t := 1.0 - (push_u * push_u * (3.0 - 2.0 * push_u))
			global_position = global_position.lerp(_meter_top_pos, clampf(delta * 14.0, 0.0, 1.0))
			if push_u > 0.05 and not _meter_door_close_sfx_played and _active_interact_target.has_method("play_meter_door_sfx"):
				_meter_door_close_sfx_played = true
				_active_interact_target.play_meter_door_sfx(false)
			if _active_interact_target.has_method("set_meter_door_open"):
				_active_interact_target.set_meter_door_open(door_t)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.METER_CLOSE_DOOR, u, 0.0, 0.0)
		else:
			var u := (prog - 0.84) / 0.16
			var drop_u := u * u
			if _active_interact_target.has_method("set_meter_door_open"):
				_active_interact_target.set_meter_door_open(0.0)
			global_position = _meter_top_pos.lerp(_meter_base_pos, drop_u)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.VALVE_DROP_DOWN, u, 0.0, 0.0)
	else:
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
		_play_anim("idle", 0.10, 0.30)
		_proc_anim.set_pose_state(_action_anim_pose, prog, 0.0, 0.0)

	# Fire the world effect right at physical hand contact!
	if not _interact_fired and prog >= _interact_trigger_t:
		_interact_fired = true
		if _active_interact_target != null and is_instance_valid(_active_interact_target) and _active_interact_target.has_method("interact_hold"):
			_active_interact_target.interact_hold(self, delta)
		if _is_meter_seq or _action_anim_pose == ChotuProceduralAnimator.ActionPose.LEVER_PULL:
			_squash_y = 0.84
			_squash_vel = -1.0
			_trigger_particle(_vfx_raincoat_shake)
		elif _action_anim_pose == ChotuProceduralAnimator.ActionPose.KNOCK_CHECK:
			_squash_y = 0.92
			_trigger_particle(_vfx_grab_dust)

	_update_secondary_motion(delta, 0.0, 0.0, 0.0)

	if _action_anim_timer <= 0.0:
		if _is_meter_seq:
			if _active_interact_target != null and is_instance_valid(_active_interact_target) and _active_interact_target.has_method("set_meter_door_open"):
				_active_interact_target.set_meter_door_open(0.0)
			global_position = _meter_base_pos
			_squash_y = 0.84
			_land_soft_timer = LAND_SOFT_SEC
			facing_dir = Vector3(float(facing_sign), 0.0, 0.0)
			_target_visual_yaw = 0.0 if facing_sign > 0 else PI
			GullyAudioManager.play_sfx("sfx_chotu_land_wet_stone", global_position, true, 10.0)
			GullyEventBus.foot_ripple_requested.emit(global_position, 0.55)
			_trigger_particle(_vfx_land_spray)
		_active_interact_target = null
		_interact_fired = false
		_is_meter_seq = false
		_meter_needs_climb = false
		_meter_door_open_sfx_played = false
		_meter_door_close_sfx_played = false
		_action_anim_pose = ChotuProceduralAnimator.ActionPose.NONE
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE)

func _process_valve_climb(delta: float) -> void:
	# Realistic 3-phase high steam valve sequence:
	# 1) CLIMB_UP: scramble hand-over-hand up the copper pipe rungs to reach the overhead red wheel!
	# 2) CRANKING: brace feet on pipe rungs and crank the valve wheel in 1:1 ratcheted lockstep with SteamValve!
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
				_active_valve.reset_crank_cycle()
				_trigger_particle(_vfx_grab_dust)
		ValvePhase.CRANKING:
			global_position = global_position.lerp(_valve_top_pos, clampf(delta * 16.0, 0.0, 1.0))
			_active_valve.interact_hold(self, delta)
			_proc_anim.set_valve_sync(_active_valve.get_crank_angle(), _active_valve.get_crank_phase(), _active_valve.is_crank_heaving())
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.VALVE_HANG_TURN, _active_valve.get_progress_ratio(), 0.0, 0.0)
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

func _handle_interactions() -> void:
	_is_turning_valve = false

	# Carrying a throwable decoy: [F] / RMB throws with full windup + shatter arc, [E] places gently
	if _carried_prop != null and is_instance_valid(_carried_prop):
		GullyEventBus.interaction_hint_changed.emit(true, "HOLDING_DECOY", global_position + Vector3(0.0, 0.88, 0.0))
		var wants_throw := Input.is_action_just_pressed("throw_item") or (Input.is_action_pressed("sprint") and Input.is_action_just_pressed("interact"))
		if wants_throw:
			_carry_phase = CarryPhase.THROW_WINDUP
			_carry_timer = 0.0
			_throw_released_prop = false
		elif Input.is_action_just_pressed("interact"):
			_carry_phase = CarryPhase.PUT_DOWN
			_carry_timer = 0.0
		return

	# Dedicated Press-and-Hold Hiding Spot check (works with [E] Interact or [H] Hide!)
	# Requires button release after completing hide/unhide so holding E never loops infinitely!
	var hold_hide_raw := Input.is_action_pressed("hide_cover") or Input.is_action_pressed("interact")
	if _hide_require_release and not hold_hide_raw:
		_hide_require_release = false

	var hide_spot := _get_nearest_hiding_spot()
	if hide_spot != null and _grabbed_prop == null and _carried_prop == null and not is_climbing:
		var req_enter := maxf(hide_spot.hold_enter_duration, 0.26)
		if hold_hide_raw and not _hide_require_release:
			_hide_hold_timer += get_physics_process_delta_time()
			var pct := clampi(int(round((_hide_hold_timer / req_enter) * 100.0)), 0, 100)
			GullyEventBus.interaction_hint_changed.emit(true, "Hiding in %s (%d%%)" % [hide_spot.spot_label, pct], hide_spot.global_position + Vector3(0.0, 0.85, 0.0))
			if _hide_hold_timer >= req_enter:
				_hide_pre_pos = global_position
				_hide_approach_start = global_position
				_active_hiding_spot = hide_spot
				is_hidden_in_spot = true
				_hide_phase = HidePhase.APPROACH_OPENING
				_hide_phase_timer = 0.0
				_hide_hold_timer = 0.0
				_hide_require_release = true
				velocity = Vector3.ZERO
			return
		else:
			_hide_hold_timer = maxf(0.0, _hide_hold_timer - get_physics_process_delta_time() * 2.8)
			GullyEventBus.interaction_hint_changed.emit(true, "Hold to Hide — %s" % hide_spot.spot_label, hide_spot.global_position + Vector3(0.0, 0.85, 0.0))
			return
	else:
		_hide_hold_timer = 0.0

	var nearest := _get_nearest_interactable()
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
							_proc_anim.set_valve_sync(sv.get_crank_angle(), sv.get_crank_phase(), sv.is_crank_heaving())
				elif Input.is_action_just_pressed("interact"):
					var can_do := true
					if nearest.has_method("can_interact"):
						can_do = bool(nearest.can_interact())
					if can_do:
						var is_switch := nearest.has_method("is_wall_switch") and bool(nearest.is_wall_switch())
						var is_knock := nearest.has_method("is_knock_prop") and bool(nearest.is_knock_prop())
						var is_kettle := nearest.has_method("is_tipping_kettle") and bool(nearest.is_tipping_kettle())
						if is_switch:
							_is_meter_seq = true
							_meter_needs_climb = nearest.has_method("needs_climb_for_player") and bool(nearest.needs_climb_for_player(global_position.y))
							if nearest.has_method("get_ladder_base_pos") and nearest.has_method("get_ladder_top_pos"):
								_meter_base_pos = nearest.get_ladder_base_pos(global_position.y)
								_meter_top_pos = nearest.get_ladder_top_pos()
							else:
								_meter_base_pos = global_position
								_meter_top_pos = nearest.get_meter_stand_world_pos() if nearest.has_method("get_meter_stand_world_pos") else global_position
							_meter_door_open_sfx_played = false
							_meter_door_close_sfx_played = false
							_action_anim_pose = ChotuProceduralAnimator.ActionPose.VALVE_CLIMB_UP
							_action_anim_duration = METER_SEQ_SEC
							_interact_trigger_t = 0.56
							GullyAudioManager.play_sfx("sfx_chotu_ledge_grab_hoist", global_position, true, 9.0)
						elif is_kettle:
							_is_meter_seq = false
							_action_anim_pose = ChotuProceduralAnimator.ActionPose.GRAB_PULL_WALK
							_action_anim_duration = 0.78
							_interact_trigger_t = 0.22
						elif is_knock:
							_is_meter_seq = false
							_action_anim_pose = ChotuProceduralAnimator.ActionPose.KNOCK_CHECK
							_action_anim_duration = KNOCK_ANIM_SEC
							_interact_trigger_t = 0.36
						else:
							_is_meter_seq = false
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
	var raw_vy := _last_air_vy
	var impact := clampf(absf(raw_vy) / 14.0, 0.15, 1.0)
	_last_air_vy = 0.0
	_air_fall_time = 0.0
	_squash_y = lerpf(0.88, 0.74, impact)
	_squash_vel = 0.0
	if raw_vy < -10.2 and absf(velocity.x) > 1.25 and _carried_prop == null and _grabbed_prop == null:
		_hard_land_roll_timer = HARD_LAND_ROLL_SEC
		var settings_mgr := get_node_or_null("/root/GameSettingsManager")
		if settings_mgr and settings_mgr.has_method("rumble"):
			settings_mgr.rumble(0.32, 0.48, 0.18)
	elif impact >= 0.62 and _carried_prop == null and _grabbed_prop == null:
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
		bob_y = -absf(sin(_anim_time * 7.2)) * (0.007 if horiz_speed > 0.2 else 0.0)
	elif is_crouching:
		if horiz_speed > 0.2:
			target_lean = -0.04
			bob_y = -absf(sin(_anim_time * 6.8)) * 0.007
		else:
			target_lean = -0.02
			breath_scale = 1.0 + sin(_anim_time * 3.1) * 0.014
	elif is_sprinting:
		target_lean = -0.045
		# Strictly downward knee-compression dip (<= 0.0) so Chotu's boots NEVER hover off the floor!
		bob_y = -absf(sin(_anim_time * 9.2)) * 0.008
	elif horiz_speed > 0.20:
		target_lean = -0.025
		bob_y = -absf(sin(_anim_time * 7.2)) * 0.005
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
	# Clamp grounded locomotion mount Y <= 0.0 so boots remain solidly planted on wet stone
	_model_mount.position.y = minf(bob_y, 0.0) if (is_on_floor() and _active_interact_target == null and not is_climbing and not is_hoisting_ledge) else bob_y
	_model_mount.rotation = Vector3(_bank_roll, 0.0, _lean_pitch)

func _emit_exposure() -> void:
	var exp_val := 0.75
	if is_in_crawlspace:
		exp_val = 0.0
	elif is_crouching:
		exp_val = 0.35
	elif is_sprinting:
		exp_val = 0.90
	GullyEventBus.exposure_changed.emit(exp_val, is_in_crawlspace)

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
		elif velocity.y > 2.4:
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.JUMP_RISE, 0.0, turn_look, interest_look)
		elif velocity.y > -2.4:
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.JUMP_APEX_TUCK, 0.0, turn_look, interest_look)
		else:
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.NONE, 0.0, turn_look, interest_look)
		if _anim_player == null:
			return
		if _current_logical_anim != "jump":
			_play_anim("jump", 0.08, 1.45, true)
		elif velocity.y < -1.5:
			_anim_player.speed_scale = 0.75
		return

	var moving := horiz_speed > 0.18

	# Crate Grabbing + Front Push / Front Pull / Back-Facing Drag!
	if _grabbed_prop != null:
		var push_spd := clampf(absf(velocity.x) / 0.40, 0.65, 1.55)
		if _drag_from_back:
			if absf(input_x) > 0.08:
				_play_anim("walk", 0.12, push_spd)
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.DRAG_BACK_PULL, 0.0, 0.0)
			else:
				_play_anim("idle", 0.14, 0.65)
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.DRAG_BACK_IDLE, 0.0, 0.0)
		else:
			var push_dot := input_x * float(_drag_crate_side)
			if absf(input_x) > 0.08:
				_play_anim("walk", 0.12, push_spd if push_dot >= 0.0 else -push_spd * 0.92)
				if push_dot >= 0.0:
					_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.GRAB_PUSH_WALK, 0.0, 0.0)
				else:
					_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.GRAB_PULL_WALK, 0.0, 0.0)
			else:
				_play_anim("idle", 0.14, 0.65)
				_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.GRAB_IDLE, 0.0, 0.0)
		return

	# Carrying / Holding Prop Idle + Holding Walk (distinct strained two-handed pose for heavy tin/blocks!)
	if _carried_prop != null:
		var is_heavy := _carried_prop.has_method("is_heavy_object") and _carried_prop.is_heavy_object()
		if moving:
			_play_anim("walk", 0.12, clampf(horiz_speed / WALK_ANIM_STRIDE_SPEED, 0.56 if is_heavy else 0.72, 0.92 if is_heavy else 1.16))
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HEAVY_HOLD_WALK if is_heavy else ChotuProceduralAnimator.ActionPose.HOLD_WALK, 0.0, turn_look, interest_look)
		else:
			_play_anim("idle", 0.16, 0.78 if is_heavy else 0.85)
			_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.HEAVY_HOLD_IDLE if is_heavy else ChotuProceduralAnimator.ActionPose.HOLD_IDLE, 0.0, turn_look, interest_look)
		return

	# Expressive Little Nightmares procedural overlays:
	# Kneel, Lever, Knock, Flinch, Skid Stop, Land, Flee, Cover Huddle, Wall Brace, Crouch Idle,
	# Tired Pant, Edge Balance, Hood Wind Shield, Giant Awe Look, Fear, Sidestep Weave, Rain Shiver!
	var overlay_pose := ChotuProceduralAnimator.ActionPose.NONE
	var overlay_prog := 0.0
	var giant_nearby := _is_giant_colossus_nearby()
	if _action_anim_timer > 0.0 and _action_anim_pose != ChotuProceduralAnimator.ActionPose.NONE:
		overlay_pose = _action_anim_pose
		overlay_prog = 1.0 - (_action_anim_timer / maxf(_action_anim_duration, 0.01))
	elif _flinch_timer > 0.0:
		overlay_pose = ChotuProceduralAnimator.ActionPose.FEAR_FLINCH
		overlay_prog = 1.0 - (_flinch_timer / FEAR_FLINCH_SEC)
	elif _hard_land_roll_timer > 0.0:
		overlay_pose = ChotuProceduralAnimator.ActionPose.HARD_LAND_ROLL
		overlay_prog = 1.0 - (_hard_land_roll_timer / HARD_LAND_ROLL_SEC)
	elif _skid_stop_timer > 0.0:
		overlay_pose = ChotuProceduralAnimator.ActionPose.SKID_STOP
		overlay_prog = 1.0 - (_skid_stop_timer / SKID_STOP_SEC)
	elif _wheel_weave_timer > 0.0 and moving:
		overlay_pose = ChotuProceduralAnimator.ActionPose.SIDESTEP_WEAVE
	elif _turn_pivot_timer > 0.0 and moving and not is_crouching:
		overlay_pose = ChotuProceduralAnimator.ActionPose.TURN_PIVOT_LEAN
		overlay_prog = 1.0 - (_turn_pivot_timer / TURN_PIVOT_SEC)
	elif _land_heavy_timer > 0.0 and not moving:
		overlay_pose = ChotuProceduralAnimator.ActionPose.LAND_HEAVY
		overlay_prog = 1.0 - (_land_heavy_timer / LAND_HEAVY_SEC)
	elif _land_soft_timer > 0.0:
		overlay_pose = ChotuProceduralAnimator.ActionPose.LAND_SOFT
		overlay_prog = 1.0 - (_land_soft_timer / LAND_SOFT_SEC)
	elif is_sprinting and _current_tension >= 0.45:
		overlay_pose = ChotuProceduralAnimator.ActionPose.FEAR_FLEE
	elif is_in_crawlspace and not moving:
		overlay_pose = ChotuProceduralAnimator.ActionPose.COVER_HUDDLE
		overlay_prog = _current_tension
	elif is_crouching and _current_tension >= 0.34:
		overlay_pose = ChotuProceduralAnimator.ActionPose.FEAR_CREEP
	elif is_crouching and not moving and _current_tension >= 0.16:
		overlay_pose = ChotuProceduralAnimator.ActionPose.CROUCH_PEEK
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
	elif is_in_puddle and moving and not is_sprinting and not is_crouching:
		overlay_pose = ChotuProceduralAnimator.ActionPose.PUDDLE_STEP_HIGH
	elif not moving and _current_tension >= 0.40:
		overlay_pose = ChotuProceduralAnimator.ActionPose.FEAR_IDLE
	elif not moving and _idle_rain_timer >= 8.5:
		overlay_pose = ChotuProceduralAnimator.ActionPose.RAIN_SHIVER

	_proc_anim.set_pose_state(overlay_pose, overlay_prog, turn_look, interest_look)
	if _anim_player == null:
		return

	# Calibrated natural locomotion cadence (ZERO spin-wheel running legs!)
	if is_crouching:
		if moving:
			var crouch_rate := clampf(horiz_speed / CROUCH_ANIM_STRIDE_SPEED, 0.68, 1.14)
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
		var sprint_rate := clampf(horiz_speed / SPRINT_ANIM_STRIDE_SPEED, 0.78, 1.26)
		_play_anim("sprint", 0.12, sprint_rate)
	elif moving:
		var walk_rate := clampf(horiz_speed / WALK_ANIM_STRIDE_SPEED, 0.70, 1.18)
		_play_anim("walk", 0.14, walk_rate)
	else:
		_play_anim("idle", 0.18, 1.0)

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

func _on_player_died(cause: StringName, killer_pos: Vector3) -> void:
	is_dead = true
	is_grabbed_by_giant = false
	is_grabbed_by_cat = false
	_death_cause_tag = cause
	_death_anim_timer = 0.0
	if is_hidden_in_spot:
		_exit_hiding_spot_immediately()
	_release_grab()
	if _carried_prop != null and is_instance_valid(_carried_prop):
		_carried_prop.release_carry(global_position + Vector3(0.0, 0.25, 0.0), Vector3.ZERO)
		_carried_prop = null
	_carry_phase = CarryPhase.NONE
	_ledge_phase = LedgePhase.NONE
	_valve_phase = ValvePhase.NONE
	_active_valve = null
	_active_interact_target = null
	_interact_fired = false
	_is_meter_seq = false
	_action_anim_timer = 0.0
	_action_anim_pose = ChotuProceduralAnimator.ActionPose.NONE
	is_hoisting_ledge = false
	velocity = Vector3.ZERO
	if _death_tween and _death_tween.is_running():
		_death_tween.kill()
	# Determine natural collapse direction away from hazard/predator and trigger multi-beat skeletal DEATH_COLLAPSE!
	var away_dir := -facing_sign
	if killer_pos != Vector3.ZERO and absf(killer_pos.x - global_position.x) > 0.05:
		away_dir = 1 if (global_position.x >= killer_pos.x) else -1
	_death_collapse_dir = float(away_dir)
	_play_anim("idle", 0.08, 0.0)
	if cause != &"giant_devour" and cause != &"alley_cat":
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.DEATH_COLLAPSE, 0.0, 0.0, 0.0)
	else:
		_proc_anim.set_pose_state(ChotuProceduralAnimator.ActionPose.CAUGHT_STRUGGLE if cause == &"alley_cat" else ChotuProceduralAnimator.ActionPose.NONE)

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
	rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	is_dead = false
	is_grabbed_by_giant = false
	is_grabbed_by_cat = false
	_hide_require_release = false
	_exit_hiding_spot_immediately()
	_nearby_hiding_spots.clear()
	if _collision_shape:
		_collision_shape.disabled = false
	is_hoisting_ledge = false
	_ledge_phase = LedgePhase.NONE
	_valve_phase = ValvePhase.NONE
	_active_valve = null
	_carry_phase = CarryPhase.NONE
	_carried_prop = null
	_pending_carry_prop = null
	is_climbing = false
	is_crouching = false
	_crouch_toggled_on = false
	_sprint_sustain_timer = 0.0
	_was_sprinting_last_frame = false
	_skid_stop_timer = 0.0
	_tired_pant_timer = 0.0
	_hard_land_roll_timer = 0.0
	_turn_pivot_timer = 0.0
	_prev_move_dir_2d = Vector2.ZERO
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
	_action_anim_timer = 0.0
	_action_anim_pose = ChotuProceduralAnimator.ActionPose.NONE
	_active_interact_target = null
	_interact_fired = false
	_is_meter_seq = false
	_meter_needs_climb = false
	_meter_door_open_sfx_played = false
	_meter_door_close_sfx_played = false
	_death_anim_timer = 0.0
	_death_cause_tag = &""
	_wheel_weave_timer = 0.0
	_throw_released_prop = false
	_prev_tension = 0.0
	_breath_timer = 6.5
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
