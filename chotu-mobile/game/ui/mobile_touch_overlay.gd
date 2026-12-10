extends Control
## Mobile Touch Overlay (chotu-mobile) — Virtual D-Pad (with contextual UP/DOWN for 4-way zones & climbing)
## plus Jump, Crouch, Sprint, and Grab/Pick Up buttons.

var _up_btn: Button
var _down_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Left movement pad (2-way by default; UP/DOWN brighten inside 4-way courtyards)
	_make_touch_btn("LEFT", &"move_left", Vector2(36, -156), Vector2(92, 80), true)
	_make_touch_btn("RIGHT", &"move_right", Vector2(146, -156), Vector2(92, 80), true)
	_up_btn = _make_touch_btn("UP", &"move_in", Vector2(91, -244), Vector2(92, 74), true)
	_down_btn = _make_touch_btn("DOWN", &"move_out", Vector2(91, -72), Vector2(92, 62), true)
	_apply_depth_mode_visual(false)

	# Right action cluster
	_make_touch_btn("JUMP", &"jump", Vector2(-140, -140), Vector2(104, 88), false)
	_make_touch_btn("CROUCH", &"crouch", Vector2(-260, -140), Vector2(104, 88), false)
	_make_touch_btn("GRAB", &"interact", Vector2(-140, -242), Vector2(104, 82), false)
	_make_touch_btn("SPRINT", &"sprint", Vector2(-260, -242), Vector2(104, 82), false)

	GullyEventBus.movement_mode_changed.connect(_on_movement_mode_changed)

func _on_movement_mode_changed(is_4d: bool, _label: String) -> void:
	_apply_depth_mode_visual(is_4d)

func _apply_depth_mode_visual(is_4d: bool) -> void:
	if _up_btn:
		_up_btn.modulate = Color(1.0, 0.88, 0.56, 0.88) if is_4d else Color(0.75, 0.80, 0.88, 0.42)
	if _down_btn:
		_down_btn.modulate = Color(1.0, 0.88, 0.56, 0.88) if is_4d else Color(0.75, 0.80, 0.88, 0.34)

func _make_touch_btn(text_label: String, action_name: StringName, offset_pos: Vector2, btn_size: Vector2, anchor_left_side: bool) -> Button:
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
	b.modulate = Color(0.93, 0.89, 0.82, 0.72)
	b.button_down.connect(func() -> void: Input.action_press(action_name))
	b.button_up.connect(func() -> void: Input.action_release(action_name))
	add_child(b)
	return b
