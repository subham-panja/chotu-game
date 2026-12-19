extends Control
## Mobile Touch Overlay (chotu-mobile) — Translucent wet-slate & aged-brass tactile buttons
## with directional D-Pad (UP/DOWN brighten inside 4-way courtyards) and right action cluster.

var _up_btn: Button
var _down_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Left movement pad (2-way by default; UP/DOWN brighten inside 4-way courtyards)
	_make_touch_btn("◄", &"move_left", Vector2(36, -156), Vector2(92, 80), true, false)
	_make_touch_btn("►", &"move_right", Vector2(146, -156), Vector2(92, 80), true, false)
	_up_btn = _make_touch_btn("▲", &"move_in", Vector2(91, -244), Vector2(92, 74), true, false)
	_down_btn = _make_touch_btn("▼", &"move_out", Vector2(91, -72), Vector2(92, 62), true, false)
	_apply_depth_mode_visual(false)

	# Right action cluster
	_make_touch_btn("JUMP", &"jump", Vector2(-140, -140), Vector2(104, 88), false, true)
	_make_touch_btn("CROUCH", &"crouch", Vector2(-260, -140), Vector2(104, 88), false, false)
	_make_touch_btn("GRAB", &"interact", Vector2(-140, -242), Vector2(104, 82), false, true)
	_make_touch_btn("SPRINT", &"sprint", Vector2(-260, -242), Vector2(104, 82), false, false)

	GullyEventBus.movement_mode_changed.connect(_on_movement_mode_changed)

func _on_movement_mode_changed(is_4d: bool, _label: String) -> void:
	_apply_depth_mode_visual(is_4d)

func _apply_depth_mode_visual(is_4d: bool) -> void:
	if _up_btn:
		_up_btn.modulate = Color(1.0, 0.90, 0.62, 0.92) if is_4d else Color(0.75, 0.80, 0.88, 0.44)
	if _down_btn:
		_down_btn.modulate = Color(1.0, 0.90, 0.62, 0.92) if is_4d else Color(0.75, 0.80, 0.88, 0.36)

func _make_touch_btn(text_label: String, action_name: StringName, offset_pos: Vector2, btn_size: Vector2, anchor_left_side: bool, accent: bool) -> Button:
	var b := Button.new()
	b.text = text_label
	b.focus_mode = Control.FOCUS_NONE
	b.anchor_top = 1.0
	b.anchor_bottom = 1.0
	if anchor_left_side:
		b.anchor_left = 0.0
		b.anchor_right = 0.0
	else:
		b.anchor_left = 1.0
		b.anchor_right = 1.0
	b.offset_left = offset_pos.x
	b.offset_top = offset_pos.y
	b.offset_right = offset_pos.x + btn_size.x
	b.offset_bottom = offset_pos.y + btn_size.y

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.11, 0.088, 0.056, 0.64) if accent else Color(0.032, 0.044, 0.072, 0.62)
	sb_norm.border_color = Color(0.96, 0.74, 0.34, 0.62) if accent else Color(0.78, 0.72, 0.58, 0.38)
	sb_norm.border_width_left = 1
	sb_norm.border_width_top = 1
	sb_norm.border_width_right = 1
	sb_norm.border_width_bottom = 2
	sb_norm.set_corner_radius_all(8)
	sb_norm.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb_norm.shadow_size = 6
	sb_norm.shadow_offset = Vector2(0, 2)
	b.add_theme_stylebox_override("normal", sb_norm)

	var sb_pressed := sb_norm.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.34)
	sb_pressed.border_color = Color(1.0, 0.84, 0.46, 0.96)
	sb_pressed.border_width_top = 2
	sb_pressed.border_width_bottom = 1
	sb_pressed.shadow_size = 2
	b.add_theme_stylebox_override("pressed", sb_pressed)
	b.add_theme_stylebox_override("hover", sb_norm)

	b.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72, 0.92) if accent else Color(0.92, 0.89, 0.82, 0.88))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.98, 0.90, 1.0))
	b.add_theme_font_size_override("font_size", 14 if text_label.length() > 1 else 20)
	b.button_down.connect(func() -> void: Input.action_press(action_name))
	b.button_up.connect(func() -> void: Input.action_release(action_name))
	add_child(b)
	return b
