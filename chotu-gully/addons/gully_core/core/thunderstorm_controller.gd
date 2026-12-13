class_name ThunderstormController
extends Node
## Dramatic Monsoon Thunderstorm Choreography:
## - Frequent haunting forked lightning strikes with double/triple shadow-casting moonlight flashes
## - Storm sky illumination & rain surge
## - Delayed rolling thunderclap (0.65..1.25s) with subtle camera rumble & acoustic stealth masking

@export var moonlight_path: NodePath
@export var base_moonlight_energy: float = 0.72
@export var flash_peak_energy: float = 3.40
@export var auto_interval_min: float = 9.5
@export var auto_interval_max: float = 16.5
@export var enable_auto_storm: bool = true

var _moonlight: DirectionalLight3D
var _base_moon_color: Color = Color(0.52, 0.66, 0.90)
var _timer: float = 3.8
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	if not moonlight_path.is_empty():
		_moonlight = get_node_or_null(moonlight_path)
	if _moonlight:
		base_moonlight_energy = _moonlight.light_energy
		_base_moon_color = _moonlight.light_color
	# Opening storm strike shortly after stage entry so the monsoon thunderstorm is immediately felt
	_timer = _rng.randf_range(3.2, 5.0)

func _process(delta: float) -> void:
	if not enable_auto_storm:
		return
	_timer -= delta
	if _timer <= 0.0:
		trigger_lightning(_rng.randf_range(0.80, 1.0))
		_timer = _rng.randf_range(auto_interval_min, auto_interval_max)

func trigger_lightning(intensity: float = 1.0) -> void:
	var strike_power := clampf(intensity, 0.55, 1.0)
	var is_close_strike := strike_power > 0.86
	GullyEventBus.lightning_flashed.emit(1.10, strike_power)
	GullyAudioManager.play_sfx("sfx_lightning_flash_crack_oneshot")

	if _moonlight:
		var flash_col := Color(0.84, 0.92, 1.0)
		var peak := flash_peak_energy * strike_power
		var tw := create_tween()
		tw.tween_property(_moonlight, "light_color", flash_col, 0.03)
		tw.parallel().tween_property(_moonlight, "light_energy", peak, 0.04)
		tw.tween_property(_moonlight, "light_energy", base_moonlight_energy * 1.10, 0.065)
		tw.tween_property(_moonlight, "light_energy", peak * 0.92, 0.055)
		tw.tween_property(_moonlight, "light_energy", base_moonlight_energy * 1.25, 0.06)
		tw.tween_property(_moonlight, "light_energy", peak * 0.55, 0.05)
		tw.tween_property(_moonlight, "light_energy", base_moonlight_energy, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(_moonlight, "light_color", _base_moon_color, 0.48)

	# Delayed rolling thunderclap that rumbles the alley and masks footsteps for stealth
	var delay := _rng.randf_range(0.55, 0.95) if is_close_strike else _rng.randf_range(1.05, 1.55)
	get_tree().create_timer(delay, false).timeout.connect(func() -> void:
		if not is_inside_tree():
			return
		var sfx_id := "sfx_thunder_close_boom_oneshot" if is_close_strike else "amb_distant_thunder_roll_oneshot"
		GullyAudioManager.play_sfx(sfx_id)
		GullyEventBus.thunder_rolled.emit(2.8, 0.28)
		GullyEventBus.camera_trauma_requested.emit(0.36 if is_close_strike else 0.22, Vector3.ZERO)
	)
