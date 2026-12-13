extends Node
## PlatformBridge Autoload — Unified PC & Mobile (Android/iOS) abstraction.

const SETTINGS_PATH := "user://chotu_settings.json"

var settings: Dictionary = {
	"window_mode": 0,
	"vsync": true,
	"dof_enabled": true,
	"gamma": 1.0,
	"master_volume": 1.0,
	"sfx_volume": 1.0,
	"music_volume": 0.9,
	"crouch_toggle": false,
	"grab_toggle": false,
	"visual_sound_cues": true,
	"force_touch_controls": false,
}

func _ready() -> void:
	load_settings()
	apply_settings()

func is_mobile_platform() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios") or bool(settings.get("force_touch_controls", false))

func trigger_haptic(duration_ms: int = 40, amplitude: float = 0.5) -> void:
	if OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios"):
		Input.vibrate_handheld(duration_ms, clampf(amplitude, 0.0, 1.0))

func save_settings() -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(settings, "\t"))
		file.close()

func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		for k in parsed.keys():
			settings[k] = parsed[k]

func apply_settings() -> void:
	if not OS.has_feature("mobile"):
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED if bool(settings["vsync"]) else DisplayServer.VSYNC_DISABLED
		)
	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0:
		AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(0.001, float(settings["master_volume"]))))
	var music_idx := AudioServer.get_bus_index("Music_Adaptive")
	if music_idx >= 0:
		AudioServer.set_bus_volume_db(music_idx, linear_to_db(maxf(0.001, float(settings["music_volume"]))))
	GullyEventBus.settings_changed.emit(settings)
