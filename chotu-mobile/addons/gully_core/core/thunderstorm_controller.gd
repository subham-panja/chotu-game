class_name ThunderstormController
extends Node
## Choreography for monsoon lightning flashes, +1.2s thunderclaps, exposure spikes, and noise masking.

@export var moonlight_path: NodePath
@export var base_moonlight_energy: float = 0.65
@export var flash_peak_energy: float = 2.40
@export var auto_interval_min: float = 18.0
@export var auto_interval_max: float = 28.0
@export var enable_auto_storm: bool = true

var _moonlight: DirectionalLight3D
var _timer: float = 14.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	if not moonlight_path.is_empty():
		_moonlight = get_node_or_null(moonlight_path)
	_timer = _rng.randf_range(auto_interval_min, auto_interval_max)

func _process(delta: float) -> void:
	if not enable_auto_storm:
		return
	_timer -= delta
	if _timer <= 0.0:
		trigger_lightning()
		_timer = _rng.randf_range(auto_interval_min, auto_interval_max)

func trigger_lightning() -> void:
	GullyEventBus.lightning_flashed.emit(1.0, 1.0)
	GullyAudioManager.play_sfx("sfx_lightning_flash_crack_oneshot")

	if _moonlight:
		var tw := create_tween()
		tw.tween_property(_moonlight, "light_energy", flash_peak_energy, 0.05)
		tw.tween_property(_moonlight, "light_energy", base_moonlight_energy * 1.15, 0.06)
		tw.tween_property(_moonlight, "light_energy", flash_peak_energy * 0.85, 0.07)
		tw.tween_property(_moonlight, "light_energy", base_moonlight_energy, 0.37)

	# +1.2s thunder roll that masks player sprint/drag noise by 70% for 2.5s
	get_tree().create_timer(1.2, false).timeout.connect(func() -> void:
		GullyAudioManager.play_sfx("amb_distant_thunder_roll_oneshot")
		GullyEventBus.thunder_rolled.emit(2.5, 0.30)
		GullyEventBus.camera_trauma_requested.emit(0.28, Vector3.ZERO)
	)
