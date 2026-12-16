extends Node
class_name GameSettingsManagerClass

signal settings_updated()
signal input_device_changed(is_gamepad: bool)

const SETTINGS_PATH := "user://chotu_settings.cfg"

const REBINDABLE_ACTIONS: Array[StringName] = [
	&"move_left",
	&"move_right",
	&"move_in",
	&"move_out",
	&"jump",
	&"crouch",
	&"hide_cover",
	&"sprint",
	&"interact",
	&"throw_item",
]

const ACTION_LABELS: Dictionary = {
	&"move_left": "Move Left",
	&"move_right": "Move Right",
	&"move_in": "Explore Alley Depth (W)",
	&"move_out": "Explore Toward Camera (S)",
	&"jump": "Jump / Climb Stairs",
	&"crouch": "Crouch / Crawl",
	&"hide_cover": "Hide / Unhide (Hold)",
	&"sprint": "Run",
	&"interact": "Grab / Climb / Interact",
	&"throw_item": "Charge Throw (Hold)",
}

const DEADZONE_ACTIONS: Array[StringName] = [
	&"move_left",
	&"move_right",
	&"move_in",
	&"move_out",
]

const QUALITY_NAMES: Array[String] = ["Low", "Medium", "High", "Ultra"]
const MSAA_NAMES: Array[String] = ["Off", "2x MSAA", "4x MSAA"]
const SHADOW_NAMES: Array[String] = ["Off", "Medium", "High"]
const RAIN_NAMES: Array[String] = ["Low", "Medium", "High"]

# --- Graphics Settings ---
var quality_preset: int = 2
var resolution_scale: float = 1.0
var msaa_mode: int = 2
var shadow_quality: int = 2
var rain_density: int = 2
var bloom_enabled: bool = true
var camera_shake_scale: float = 1.0
var fullscreen: bool = false
var vsync: bool = true

# --- Controller & Controls Settings ---
var deadzone: float = 0.22
var vibration_enabled: bool = true
var prompt_mode: String = "auto" # "auto", "keyboard", "gamepad"
var crouch_toggle: bool = false
var is_using_gamepad: bool = false

# --- Audio Settings ---
var master_volume: float = 1.0
var sfx_volume: float = 1.0
var ambient_volume: float = 1.0
var music_volume: float = 0.9

var _default_events: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_capture_default_bindings()
	load_settings()
	get_tree().node_added.connect(_on_node_added)
	apply_all(false)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		_set_active_device(true)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > maxf(deadzone, 0.28):
		_set_active_device(true)
	elif event is InputEventKey and event.pressed and not event.echo:
		_set_active_device(false)
	elif event is InputEventMouseButton and event.pressed:
		_set_active_device(false)


func _set_active_device(gamepad: bool) -> void:
	if is_using_gamepad == gamepad:
		return
	is_using_gamepad = gamepad
	input_device_changed.emit(is_using_gamepad)


func _capture_default_bindings() -> void:
	_default_events.clear()
	for action in REBINDABLE_ACTIONS:
		if not InputMap.has_action(action):
			continue
		var list: Array[InputEvent] = []
		for ev in InputMap.action_get_events(action):
			list.append(ev.duplicate())
		_default_events[action] = list


func should_show_gamepad_prompts() -> bool:
	if prompt_mode == "gamepad":
		return true
	if prompt_mode == "keyboard":
		return false
	return is_using_gamepad


func apply_preset(preset_idx: int) -> void:
	quality_preset = clampi(preset_idx, 0, 3)
	match quality_preset:
		0: # Low
			resolution_scale = 0.65
			msaa_mode = 0
			shadow_quality = 0
			rain_density = 0
			bloom_enabled = false
		1: # Medium
			resolution_scale = 0.90
			msaa_mode = 1
			shadow_quality = 1
			rain_density = 1
			bloom_enabled = true
		2: # High
			resolution_scale = 1.0
			msaa_mode = 2
			shadow_quality = 2
			rain_density = 2
			bloom_enabled = true
		3: # Ultra
			resolution_scale = 1.0
			msaa_mode = 2
			shadow_quality = 2
			rain_density = 2
			bloom_enabled = true
	apply_all(true)


func reset_graphics_to_default() -> void:
	quality_preset = 2
	resolution_scale = 1.0
	msaa_mode = 2
	shadow_quality = 2
	rain_density = 2
	bloom_enabled = true
	camera_shake_scale = 1.0
	fullscreen = false
	vsync = true
	apply_all(true)


func reset_controls_to_default() -> void:
	deadzone = 0.22
	vibration_enabled = true
	prompt_mode = "auto"
	crouch_toggle = false
	master_volume = 1.0
	sfx_volume = 1.0
	ambient_volume = 1.0
	music_volume = 0.9
	reset_bindings_to_default()
	apply_all(true)


func reset_bindings_to_default() -> void:
	for action in REBINDABLE_ACTIONS:
		if not InputMap.has_action(action):
			continue
		InputMap.action_erase_events(action)
		var defaults: Array = _default_events.get(action, [])
		for ev in defaults:
			if ev is InputEvent:
				InputMap.action_add_event(action, ev.duplicate())


func reset_all_to_default() -> void:
	reset_graphics_to_default()
	reset_controls_to_default()


func rebind_action(action: StringName, new_event: InputEvent) -> void:
	if not InputMap.has_action(action) or new_event == null:
		return
	var is_pad := (new_event is InputEventJoypadButton) or (new_event is InputEventJoypadMotion)
	var is_kb := new_event is InputEventKey
	if not is_pad and not is_kb:
		return

	var preserved: Array[InputEvent] = []
	for existing in InputMap.action_get_events(action):
		var existing_is_pad := (existing is InputEventJoypadButton) or (existing is InputEventJoypadMotion)
		if existing_is_pad != is_pad:
			preserved.append(existing.duplicate())

	InputMap.action_erase_events(action)
	for ev in preserved:
		InputMap.action_add_event(action, ev)
	InputMap.action_add_event(action, new_event.duplicate())
	InputMap.action_set_deadzone(action, deadzone if action in DEADZONE_ACTIONS else 0.2)
	save_settings()
	_emit_changed()


func get_binding_label(action: StringName, for_gamepad: bool) -> String:
	if not InputMap.has_action(action):
		return "--"
	for ev in InputMap.action_get_events(action):
		if for_gamepad:
			if ev is InputEventJoypadButton:
				return _joy_button_name(ev.button_index)
			if ev is InputEventJoypadMotion:
				return _joy_axis_name(ev.axis, ev.axis_value)
		else:
			if ev is InputEventKey:
				var kc: Key = ev.physical_keycode if ev.physical_keycode != KEY_NONE else ev.keycode
				return _short_key_name(kc)
	return "UNBOUND"


func get_action_glyph(action: StringName) -> String:
	var pad := should_show_gamepad_prompts()
	var label := get_binding_label(action, pad)
	if label == "UNBOUND" or label == "--":
		label = get_binding_label(action, not pad)
	return label


func get_pause_glyph() -> String:
	return "START" if should_show_gamepad_prompts() else "ESC"


func rumble(weak: float, strong: float, duration: float = 0.14) -> void:
	if not vibration_enabled:
		return
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return
	Input.start_joy_vibration(
		pads[0],
		clampf(weak, 0.0, 1.0),
		clampf(strong, 0.0, 1.0),
		maxf(duration, 0.03)
	)


func apply_all(persist: bool = true) -> void:
	_apply_viewport_graphics()
	_apply_scene_graphics()
	_apply_deadzones()
	_apply_audio()
	if persist:
		save_settings()
	_emit_changed()


func _apply_viewport_graphics() -> void:
	var vp := get_viewport()
	if vp:
		vp.scaling_3d_scale = clampf(resolution_scale, 0.5, 1.0)
		# Never auto-decimate GLB mesh geometry into low-poly LODs at diorama camera distances
		vp.mesh_lod_threshold = 0.0
		vp.anisotropic_filtering_level = Viewport.ANISOTROPY_16X
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		match msaa_mode:
			0:
				vp.msaa_3d = Viewport.MSAA_DISABLED
			1:
				vp.msaa_3d = Viewport.MSAA_2X
			_:
				vp.msaa_3d = Viewport.MSAA_4X

	if DisplayServer.get_name() != "headless":
		var target_mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != target_mode:
			DisplayServer.window_set_mode(target_mode)
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
		)


func _apply_scene_graphics() -> void:
	var root := get_tree().current_scene
	if root == null:
		return
	_apply_graphics_recursive(root)


func _apply_graphics_recursive(node: Node) -> void:
	_apply_graphics_to_node(node)
	for child in node.get_children():
		_apply_graphics_recursive(child)


func _on_node_added(node: Node) -> void:
	if node is WorldEnvironment or node is DirectionalLight3D or node is OmniLight3D:
		_apply_graphics_to_node.call_deferred(node)


func _apply_graphics_to_node(node: Node) -> void:
	if not is_instance_valid(node):
		return
	if node is WorldEnvironment and node.environment:
		var env: Environment = node.environment
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.glow_enabled = bloom_enabled
		env.ssao_enabled = (quality_preset >= 1)
		env.ssil_enabled = false
		env.ssr_enabled = false
		env.volumetric_fog_enabled = false
		env.fog_enabled = true
		env.fog_mode = Environment.FOG_MODE_DEPTH
		env.fog_depth_curve = 1.15
		match rain_density:
			0:
				env.fog_depth_begin = maxf(env.fog_depth_begin, 11.5)
				env.fog_depth_end = maxf(env.fog_depth_end, 40.0)
			1:
				env.fog_depth_begin = maxf(env.fog_depth_begin, 10.0)
				env.fog_depth_end = maxf(env.fog_depth_end, 34.0)
			_:
				env.fog_depth_begin = maxf(env.fog_depth_begin, 9.6)
				env.fog_depth_end = maxf(env.fog_depth_end, 31.0)
	elif node is DirectionalLight3D:
		match shadow_quality:
			0:
				node.shadow_enabled = false
			1:
				node.shadow_enabled = true
				node.shadow_blur = 1.6
			_:
				node.shadow_enabled = true
				node.shadow_blur = 0.85
	elif node is OmniLight3D:
		var omni := node as OmniLight3D
		if not omni.has_meta("base_shadow_enabled"):
			omni.set_meta("base_shadow_enabled", omni.shadow_enabled)
		var wants_shadow := bool(omni.get_meta("base_shadow_enabled"))
		if wants_shadow:
			omni.shadow_enabled = (shadow_quality >= 1)
			omni.shadow_blur = 1.5 if shadow_quality == 1 else 0.95


func _apply_deadzones() -> void:
	var dz := clampf(deadzone, 0.08, 0.50)
	for action in DEADZONE_ACTIONS:
		if InputMap.has_action(action):
			InputMap.action_set_deadzone(action, dz)


func _apply_audio() -> void:
	_set_bus_linear("Master", master_volume)
	_set_bus_linear("Foley_Player", sfx_volume)
	_set_bus_linear("Foley_World", sfx_volume)
	_set_bus_linear("Enemies", sfx_volume)
	_set_bus_linear("UI_Diegetic", sfx_volume)
	_set_bus_linear("Ambience_Exterior", ambient_volume)
	_set_bus_linear("Ambience_Interior", ambient_volume)
	_set_bus_linear("Music_Adaptive", music_volume)


func _set_bus_linear(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var clamped := clampf(linear_val, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.005)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.0001)))


func to_dict() -> Dictionary:
	return {
		"quality_preset": quality_preset,
		"resolution_scale": resolution_scale,
		"msaa_mode": msaa_mode,
		"shadow_quality": shadow_quality,
		"rain_density": rain_density,
		"bloom_enabled": bloom_enabled,
		"camera_shake_scale": camera_shake_scale,
		"fullscreen": fullscreen,
		"vsync": vsync,
		"deadzone": deadzone,
		"vibration_enabled": vibration_enabled,
		"prompt_mode": prompt_mode,
		"crouch_toggle": crouch_toggle,
		"master_volume": master_volume,
		"sfx_volume": sfx_volume,
		"ambient_volume": ambient_volume,
		"music_volume": music_volume,
	}


func _emit_changed() -> void:
	settings_updated.emit()
	if has_node("/root/GullyEventBus"):
		var bus := get_node("/root/GullyEventBus")
		if bus.has_signal("settings_changed"):
			bus.settings_changed.emit(to_dict())


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "quality_preset", quality_preset)
	cfg.set_value("graphics", "resolution_scale", resolution_scale)
	cfg.set_value("graphics", "msaa_mode", msaa_mode)
	cfg.set_value("graphics", "shadow_quality", shadow_quality)
	cfg.set_value("graphics", "rain_density", rain_density)
	cfg.set_value("graphics", "bloom_enabled", bloom_enabled)
	cfg.set_value("graphics", "camera_shake_scale", camera_shake_scale)
	cfg.set_value("graphics", "fullscreen", fullscreen)
	cfg.set_value("graphics", "vsync", vsync)

	cfg.set_value("controls", "deadzone", deadzone)
	cfg.set_value("controls", "vibration_enabled", vibration_enabled)
	cfg.set_value("controls", "prompt_mode", prompt_mode)
	cfg.set_value("controls", "crouch_toggle", crouch_toggle)

	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "ambient_volume", ambient_volume)
	cfg.set_value("audio", "music_volume", music_volume)

	for action in REBINDABLE_ACTIONS:
		if not InputMap.has_action(action):
			continue
		var serialized: Array = []
		for ev in InputMap.action_get_events(action):
			var d := _serialize_event(ev)
			if not d.is_empty():
				serialized.append(d)
		cfg.set_value("bindings", String(action), serialized)

	cfg.save(SETTINGS_PATH)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return

	quality_preset = clampi(int(cfg.get_value("graphics", "quality_preset", quality_preset)), 0, 3)
	resolution_scale = clampf(float(cfg.get_value("graphics", "resolution_scale", resolution_scale)), 0.5, 1.0)
	msaa_mode = clampi(int(cfg.get_value("graphics", "msaa_mode", msaa_mode)), 0, 2)
	shadow_quality = clampi(int(cfg.get_value("graphics", "shadow_quality", shadow_quality)), 0, 2)
	rain_density = clampi(int(cfg.get_value("graphics", "rain_density", rain_density)), 0, 2)
	bloom_enabled = bool(cfg.get_value("graphics", "bloom_enabled", bloom_enabled))
	camera_shake_scale = clampf(float(cfg.get_value("graphics", "camera_shake_scale", camera_shake_scale)), 0.0, 1.0)
	fullscreen = bool(cfg.get_value("graphics", "fullscreen", fullscreen))
	vsync = bool(cfg.get_value("graphics", "vsync", vsync))

	deadzone = clampf(float(cfg.get_value("controls", "deadzone", deadzone)), 0.08, 0.50)
	vibration_enabled = bool(cfg.get_value("controls", "vibration_enabled", vibration_enabled))
	var pm := String(cfg.get_value("controls", "prompt_mode", prompt_mode))
	prompt_mode = pm if pm in ["auto", "keyboard", "gamepad"] else "auto"
	crouch_toggle = bool(cfg.get_value("controls", "crouch_toggle", crouch_toggle))

	master_volume = clampf(float(cfg.get_value("audio", "master_volume", master_volume)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", sfx_volume)), 0.0, 1.0)
	ambient_volume = clampf(float(cfg.get_value("audio", "ambient_volume", ambient_volume)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("audio", "music_volume", music_volume)), 0.0, 1.0)

	for action in REBINDABLE_ACTIONS:
		var key := String(action)
		if not cfg.has_section_key("bindings", key) or not InputMap.has_action(action):
			continue
		var raw_list = cfg.get_value("bindings", key, [])
		if not (raw_list is Array) or raw_list.is_empty():
			continue
		var decoded: Array[InputEvent] = []
		for item in raw_list:
			if item is Dictionary:
				var ev := _deserialize_event(item)
				if ev != null:
					decoded.append(ev)
		if not decoded.is_empty():
			InputMap.action_erase_events(action)
			for ev in decoded:
				InputMap.action_add_event(action, ev)


func _serialize_event(ev: InputEvent) -> Dictionary:
	if ev is InputEventKey:
		return {
			"type": "key",
			"keycode": int(ev.keycode),
			"physical_keycode": int(ev.physical_keycode),
		}
	if ev is InputEventJoypadButton:
		return {
			"type": "joy_btn",
			"button_index": int(ev.button_index),
		}
	if ev is InputEventJoypadMotion:
		return {
			"type": "joy_axis",
			"axis": int(ev.axis),
			"axis_value": float(ev.axis_value),
		}
	return {}


func _deserialize_event(d: Dictionary) -> InputEvent:
	var t := String(d.get("type", ""))
	match t:
		"key":
			var k := InputEventKey.new()
			k.keycode = int(d.get("keycode", 0)) as Key
			k.physical_keycode = int(d.get("physical_keycode", 0)) as Key
			return k
		"joy_btn":
			var jb := InputEventJoypadButton.new()
			jb.button_index = int(d.get("button_index", 0)) as JoyButton
			return jb
		"joy_axis":
			var jm := InputEventJoypadMotion.new()
			jm.axis = int(d.get("axis", 0)) as JoyAxis
			jm.axis_value = float(d.get("axis_value", 0.0))
			return jm
	return null


func _short_key_name(kc: Key) -> String:
	match kc:
		KEY_SPACE:
			return "SPACE"
		KEY_SHIFT:
			return "SHIFT"
		KEY_CTRL:
			return "CTRL"
		KEY_ALT:
			return "ALT"
		KEY_ESCAPE:
			return "ESC"
		KEY_ENTER, KEY_KP_ENTER:
			return "ENTER"
		KEY_TAB:
			return "TAB"
		KEY_LEFT:
			return "LEFT"
		KEY_RIGHT:
			return "RIGHT"
		KEY_UP:
			return "UP"
		KEY_DOWN:
			return "DOWN"
		_:
			var s := OS.get_keycode_string(kc)
			return s.to_upper() if not s.is_empty() else "KEY"


func _joy_button_name(idx: JoyButton) -> String:
	match idx:
		JOY_BUTTON_A:
			return "A / CROSS"
		JOY_BUTTON_B:
			return "B / CIRCLE"
		JOY_BUTTON_X:
			return "X / SQUARE"
		JOY_BUTTON_Y:
			return "Y / TRI"
		JOY_BUTTON_LEFT_SHOULDER:
			return "LB / L1"
		JOY_BUTTON_RIGHT_SHOULDER:
			return "RB / R1"
		JOY_BUTTON_LEFT_STICK:
			return "L3"
		JOY_BUTTON_RIGHT_STICK:
			return "R3"
		JOY_BUTTON_START:
			return "START"
		JOY_BUTTON_BACK:
			return "SELECT"
		JOY_BUTTON_DPAD_UP:
			return "D-UP"
		JOY_BUTTON_DPAD_DOWN:
			return "D-DOWN"
		JOY_BUTTON_DPAD_LEFT:
			return "D-LEFT"
		JOY_BUTTON_DPAD_RIGHT:
			return "D-RIGHT"
		_:
			return "BTN %d" % int(idx)


func _joy_axis_name(axis: JoyAxis, val: float) -> String:
	var sign_str := "+" if val >= 0.0 else "-"
	match axis:
		JOY_AXIS_LEFT_X:
			return "LS RIGHT" if val > 0.0 else "LS LEFT"
		JOY_AXIS_LEFT_Y:
			return "LS DOWN" if val > 0.0 else "LS UP"
		JOY_AXIS_RIGHT_X:
			return "RS RIGHT" if val > 0.0 else "RS LEFT"
		JOY_AXIS_RIGHT_Y:
			return "RS DOWN" if val > 0.0 else "RS UP"
		JOY_AXIS_TRIGGER_LEFT:
			return "LT / L2"
		JOY_AXIS_TRIGGER_RIGHT:
			return "RT / R2"
		_:
			return "AXIS %d%s" % [int(axis), sign_str]
