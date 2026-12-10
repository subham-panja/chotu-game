extends Control
## Mobile Touch Overlay (chotu-mobile) — Virtual D-Pad + Jump, Crouch, Sprint, and Grab buttons.
## Dispatches directly into Godot's unified InputMap so ChotuController25D stays 100% platform-agnostic.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Left movement pad
	_make_touch_btn("LEFT", &"move_left", Vector2(40, -140), Vector2(96, 84), true)
	_make_touch_btn("RIGHT", &"move_right", Vector2(154, -140), Vector2(96, 84), true)
	_make_touch_btn("UP", &"move_in", Vector2(97, -234), Vector2(96, 76), true)

	# Right action cluster
	_make_touch_btn("JUMP", &"jump", Vector2(-140, -140), Vector2(104, 88), false)
	_make_touch_btn("CROUCH", &"crouch", Vector2(-260, -140), Vector2(104, 88), false)
	_make_touch_btn("GRAB", &"interact", Vector2(-140, -242), Vector2(104, 82), false)
	_make_touch_btn("SPRINT", &"sprint", Vector2(-260, -242), Vector2(104, 82), false)

func _make_touch_btn(text_label: String, action_name: StringName, offset_pos: Vector2, btn_size: Vector2, anchor_left_side: bool) -> void:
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
