class_name ThunderstormController
extends Node
## Choreography for monsoon lightning flashes, +1.2s thunderclaps, exposure spikes, and noise masking.

@export var moonlight_path: NodePath
@export var base_moonlight_energy: float = 0.85
@export var flash_peak_energy: float = 2.75
@export var auto_interval_min: float = 16.0
@export var auto_interval_max: float = 25.0
@export var enable_auto_storm: bool = true

var _moonlight: DirectionalLight3D
var _timer: float = 10.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	if not moonlight_path.is_empty():
		_moonlight = get_node_or_null(moonlight_path)
	if _moonlight:
		base_moonlight_energy = _moonlight.light_energy
	_timer = _rng.randf_range(9.0, 15.0)

func _process(delta: float) -> void:
	if not enable_auto_storm:
		return
	_timer -= delta
	if _timer <= 0.0:
		trigger_lightning()
		_timer = _rng.randf_range(auto_interval_min, auto_interval_max)

func trigger_lightning() -> void:
	GullyEventBus.lightning_flashed.emit(0.95, 1.0)
	GullyAudioManager.play_sfx("sfx_lightning_flash_crack_oneshot")

	if _moonlight:
		var tw := create_tween()
		tw.tween_property(_moonlight, "light_energy", flash_peak_energy, 0.045)
		tw.tween_property(_moonlight, "light_energy", base_moonlight_energy * 1.15, 0.055)
		tw.tween_property(_moonlight, "light_energy", flash_peak_energy * 0.90, 0.07)
		tw.tween_property(_moonlight, "light_energy", base_moonlight_energy, 0.42)

	# +1.2s thunder roll that masks player sprint/drag noise by 70% for 2.5s
	get_tree().create_timer(1.2, false).timeout.connect(func() -> void:
		if not is_inside_tree():
			return
		GullyAudioManager.play_sfx("amb_distant_thunder_roll_oneshot")
		GullyEventBus.thunder_rolled.emit(2.5, 0.30)
		GullyEventBus.camera_trauma_requested.emit(0.28, Vector3.ZERO)
	)
