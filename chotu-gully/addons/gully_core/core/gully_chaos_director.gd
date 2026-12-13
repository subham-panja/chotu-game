extends Node
## GullyChaosDirector Autoload — Real-Time Deterministic Tension Index Engine.
## Formula: T_target = clamp(0.35*N + 0.25*E + 0.15*H + 0.25*P, 0.0, 1.0)

const W_NOISE := 0.35
const W_EXPOSURE := 0.25
const W_HESITATION := 0.15
const W_PROXIMITY := 0.25

const K_UP := 1.8
const K_DOWN := 0.35
const NOISE_DECAY_RATE := 0.65
const HESITATION_GRACE_SEC := 12.0

var tension_index: float = 0.0
var noise_footprint: float = 0.0
var visual_exposure: float = 0.35
var hesitation_factor: float = 0.0
var predator_proximity: float = 0.0

var in_crawlspace: bool = false
var thunder_mask_timer: float = 0.0
var thunder_damping: float = 0.30
var lightning_timer: float = 0.0
var _crawlspace_camp_time: float = 0.0
var _active_predator_pressures: Dictionary = {}
var _last_tier: int = 0

func _ready() -> void:
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)
	GullyEventBus.exposure_changed.connect(_on_exposure_changed)
	GullyEventBus.lightning_flashed.connect(_on_lightning_flashed)
	GullyEventBus.thunder_rolled.connect(_on_thunder_rolled)
	GullyEventBus.crow_alarm_triggered.connect(_on_crow_alarm)
	GullyEventBus.player_respawned.connect(_on_player_respawned)

func _physics_process(delta: float) -> void:
	# Exponential decay on Noise Footprint N
	noise_footprint = maxf(0.0, noise_footprint * exp(-NOISE_DECAY_RATE * delta))

	if thunder_mask_timer > 0.0:
		thunder_mask_timer = maxf(0.0, thunder_mask_timer - delta)
	if lightning_timer > 0.0:
		lightning_timer = maxf(0.0, lightning_timer - delta)

	# Compute maximum active predator pressure P
	var max_p := 0.0
	for p_val in _active_predator_pressures.values():
		max_p = maxf(max_p, float(p_val))
	predator_proximity = clampf(max_p, 0.0, 1.0)

	# Hesitation camping factor H rises after >12s motionless in crawlspace near predator
	if in_crawlspace and predator_proximity > 0.25:
		_crawlspace_camp_time += delta
		if _crawlspace_camp_time > HESITATION_GRACE_SEC:
			hesitation_factor = clampf((_crawlspace_camp_time - HESITATION_GRACE_SEC) / 10.0, 0.0, 1.0)
	else:
		_crawlspace_camp_time = maxf(0.0, _crawlspace_camp_time - delta * 2.0)
		hesitation_factor = maxf(0.0, hesitation_factor - delta * 0.5)

	var effective_exposure := visual_exposure
	if lightning_timer > 0.0 and not in_crawlspace:
		effective_exposure = 1.0

	var target_t := clampf(
		W_NOISE * noise_footprint
		+ W_EXPOSURE * effective_exposure
		+ W_HESITATION * hesitation_factor
		+ W_PROXIMITY * predator_proximity,
		0.0,
		1.0
	)

	var rate := K_UP if target_t > tension_index else K_DOWN
	tension_index = clampf(lerpf(tension_index, target_t, clampf(rate * delta, 0.0, 1.0)), 0.0, 1.0)

	var tier := get_tension_tier()
	if tier != _last_tier or absf(target_t - tension_index) > 0.005:
		_last_tier = tier
		GullyEventBus.tension_changed.emit(tension_index, tier)

func get_tension_tier() -> int:
	if tension_index >= 0.85:
		return 3 # Pursuit / Panic
	if tension_index >= 0.65:
		return 2 # Imminent Threat
	if tension_index >= 0.30:
		return 1 # Suspicion
	return 0 # Calm Dread

func register_predator_pressure(enemy_id: int, pressure: float) -> void:
	if pressure <= 0.001:
		_active_predator_pressures.erase(enemy_id)
	else:
		_active_predator_pressures[enemy_id] = clampf(pressure, 0.0, 1.0)

func bump_tension(min_value: float) -> void:
	tension_index = maxf(tension_index, clampf(min_value, 0.0, 1.0))
	GullyEventBus.tension_changed.emit(tension_index, get_tension_tier())

func get_effective_noise(raw_intensity: float) -> float:
	if thunder_mask_timer > 0.0:
		return raw_intensity * thunder_damping
	return raw_intensity

func _on_noise_emitted(_pos: Vector3, intensity: float, _radius: float, _tag: StringName) -> void:
	var eff := get_effective_noise(intensity)
	noise_footprint = clampf(maxf(noise_footprint, eff), 0.0, 1.0)

func _on_exposure_changed(exposure: float, crawl: bool) -> void:
	visual_exposure = clampf(exposure, 0.0, 1.0)
	in_crawlspace = crawl

func _on_lightning_flashed(duration: float, _intensity: float) -> void:
	lightning_timer = maxf(lightning_timer, duration)

func _on_thunder_rolled(mask_duration: float, damping_factor: float) -> void:
	thunder_mask_timer = maxf(thunder_mask_timer, mask_duration)
	thunder_damping = clampf(damping_factor, 0.05, 1.0)

func _on_crow_alarm(_pos: Vector3) -> void:
	bump_tension(0.90)

func _on_player_respawned(_pos: Vector3) -> void:
	tension_index = 0.0
	noise_footprint = 0.0
	hesitation_factor = 0.0
	_crawlspace_camp_time = 0.0
	_active_predator_pressures.clear()
	GullyEventBus.tension_changed.emit(0.0, 0)
