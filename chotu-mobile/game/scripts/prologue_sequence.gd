extends Control
## Seamless 5-Beat Prologue Sequence (Golden-hour Chandni Chowk -> Beetle Stomp -> Father Warning -> Stormy Bedroom -> Stage 01).

const BEATS: Array[Dictionary] = [
	{"dur": 5.0, "title": "Beat 1 — Golden Hour in Chandni Chowk", "line": "In the narrow lanes of Old Delhi... lived a boy named Chotu. He never once looked down to see who shared the ground beneath his feet.", "bg": Color(0.24, 0.16, 0.09)},
	{"dur": 5.0, "title": "Beat 2 — The Careless Stomp", "line": "Until one afternoon... he saw a tiny glossy beetle crossing his path. It took less than a heartbeat to end a whole little life.", "bg": Color(0.18, 0.12, 0.09)},
	{"dur": 6.0, "title": "Beat 3 — The Father's Warning", "line": "\"Never hurt the small, Chotu... never crush what cannot fight back. For one day, God will make you small too.\"", "bg": Color(0.10, 0.13, 0.19)},
	{"dur": 5.0, "title": "Beat 4 — Monsoon Nightfall", "line": "That night, the monsoon broke over Delhi... the walls grew taller, the shadows grew hungry, and Chotu began to shrink.", "bg": Color(0.05, 0.08, 0.14)},
	{"dur": 4.0, "title": "Beat 5 — Wake Up, Chotu", "line": "\"...God will make you small too... Wake up, Chotu. Survive the night.\"", "bg": Color(0.03, 0.05, 0.09)},
]

var _idx: int = 0
var _timer: float = 0.0
var _bg: ColorRect
var _title: Label
var _body: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg = ColorRect.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(900, 260)
	vbox.offset_left = -450
	vbox.offset_right = 450
	vbox.offset_top = -130
	vbox.offset_bottom = 130
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(vbox)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_color_override("font_color", Color(0.95, 0.68, 0.28))
	_title.add_theme_font_size_override("font_size", 22)
	vbox.add_child(_title)

	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD
	_body.add_theme_color_override("font_color", Color(0.93, 0.89, 0.82))
	_body.add_theme_font_size_override("font_size", 30)
	vbox.add_child(_body)

	var skip := Button.new()
	skip.text = "Skip Prologue [Enter]"
	skip.anchor_left = 0.82
	skip.anchor_top = 0.88
	skip.pressed.connect(func() -> void: StageProgressManager.load_stage(1))
	add_child(skip)

	_show_beat(0)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("ui_accept"):
		StageProgressManager.load_stage(1)
		return
	_timer -= delta
	if _timer <= 0.0:
		_idx += 1
		if _idx >= BEATS.size():
			StageProgressManager.load_stage(1)
		else:
			_show_beat(_idx)

func _show_beat(i: int) -> void:
	var b: Dictionary = BEATS[i]
	_timer = float(b["dur"])
	_bg.color = b["bg"]
	_title.text = String(b["title"])
	_body.text = String(b["line"])
	if i == 3:
		GullyAudioManager.play_sfx("sfx_lightning_flash_crack_oneshot")
	elif i == 4:
		GullyAudioManager.play_sfx("sfx_s1_distant_dog_bark_foreshadow")
