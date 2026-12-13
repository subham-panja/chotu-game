extends Control
## AAA Minimal Main Menu — Still cinematic key art of Chotu gazing up at the monsoon sky,
## listening to his father's warning, paired with refined serif typography and clean navigation.

const HOME_STILL_PATH := "res://game/assets/ui/home_chotu_still.jpg"

var _settings_overlay: Control = null

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_still_backdrop()
	_build_menu_overlay()

func _make_display_font(weight: int = 600, italic: bool = false) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray([
		"Cinzel",
		"Cormorant Garamond",
		"Playfair Display",
		"Palatino Linotype",
		"Georgia",
		"Times New Roman",
		"serif",
	])
	f.font_weight = weight
	f.font_italic = italic
	f.antialiasing = TextServer.FONT_ANTIALIASING_LCD
	return f

func _make_ui_font(weight: int = 400) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray([
		"Segoe UI",
		"Inter",
		"Helvetica Neue",
		"Arial",
		"sans-serif",
	])
	f.font_weight = weight
	f.antialiasing = TextServer.FONT_ANTIALIASING_LCD
	return f

func _load_still_texture() -> Texture2D:
	if ResourceLoader.exists(HOME_STILL_PATH):
		var res := load(HOME_STILL_PATH)
		if res is Texture2D:
			return res as Texture2D
	var abs_path := ProjectSettings.globalize_path(HOME_STILL_PATH)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			return ImageTexture.create_from_image(img)
	return null

func _build_still_backdrop() -> void:
	var base_fill := ColorRect.new()
	base_fill.name = "DarkBaseFill"
	base_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	base_fill.color = Color(0.014, 0.020, 0.032, 1.0)
	base_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base_fill)

	var still_tex := _load_still_texture()
	if still_tex != null:
		var photo := TextureRect.new()
		photo.name = "HomeChotuKeyArt"
		photo.texture = still_tex
		photo.set_anchors_preset(Control.PRESET_FULL_RECT)
		photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(photo)

	# Lightweight animated monsoon rain streaks + soft breathing lantern ambiance over the 3D key art
	var rain_fx := ColorRect.new()
	rain_fx.name = "MenuMonsoonAtmosphere"
	rain_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	rain_fx.color = Color(1.0, 1.0, 1.0, 1.0)
	rain_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rain_shader := Shader.new()
	rain_shader.code = """
shader_type canvas_item;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float rain_layer(vec2 uv, float cols, float speed, float slant, float t) {
	vec2 p = vec2(uv.x + uv.y * slant, uv.y);
	p.x *= cols;
	float col_id = floor(p.x);
	float local_x = fract(p.x) - 0.5;
	float h = hash12(vec2(col_id, cols));
	float y = fract(p.y * (1.2 + h * 1.4) - t * speed * (0.75 + h * 0.55) + h * 7.3);
	float streak = smoothstep(0.18, 0.0, abs(local_x)) * smoothstep(0.0, 0.12, y) * smoothstep(0.46, 0.12, y);
	return streak * step(0.42, h);
}

void fragment() {
	float r1 = rain_layer(UV, 52.0, 1.35, 0.13, TIME);
	float r2 = rain_layer(UV, 86.0, 0.92, 0.11, TIME + 3.7) * 0.55;
	float rain = clamp(r1 + r2, 0.0, 1.0);
	float glow_pulse = 0.5 + 0.5 * sin(TIME * 1.65);
	float dist_lantern = length((UV - vec2(0.82, 0.36)) * vec2(1.4, 1.0));
	float warm_mist = exp(-dist_lantern * 3.2) * (0.045 + 0.025 * glow_pulse);
	vec3 col = vec3(0.76, 0.86, 0.96) * rain * 0.24 + vec3(1.0, 0.68, 0.28) * warm_mist;
	float alpha = clamp(rain * 0.24 + warm_mist, 0.0, 0.42);
	COLOR = vec4(col, alpha);
}
"""
	var rmat := ShaderMaterial.new()
	rmat.shader = rain_shader
	rain_fx.material = rmat
	add_child(rain_fx)

func _build_menu_overlay() -> void:
	# Subtle left-side scrim so the title and minimal navigation remain crisp over the still artwork
	var left_grad := Gradient.new()
	left_grad.colors = PackedColorArray([
		Color(0.010, 0.015, 0.026, 0.86),
		Color(0.010, 0.015, 0.026, 0.48),
		Color(0.010, 0.015, 0.026, 0.0)
	])
	left_grad.offsets = PackedFloat32Array([0.0, 0.30, 0.56])
	var left_gtex := GradientTexture2D.new()
	left_gtex.gradient = left_grad
	left_gtex.fill_from = Vector2(0.0, 0.5)
	left_gtex.fill_to = Vector2(1.0, 0.5)

	var left_scrim := TextureRect.new()
	left_scrim.name = "LeftGradientScrim"
	left_scrim.texture = left_gtex
	left_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	left_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	left_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	left_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(left_scrim)

	# Gentle bottom vignette feather to cradle the Father's narration quote
	var bot_grad := Gradient.new()
	bot_grad.colors = PackedColorArray([
		Color(0.008, 0.012, 0.020, 0.0),
		Color(0.008, 0.012, 0.020, 0.72)
	])
	bot_grad.offsets = PackedFloat32Array([0.0, 1.0])
	var bot_gtex := GradientTexture2D.new()
	bot_gtex.gradient = bot_grad
	bot_gtex.fill_from = Vector2(0.5, 0.68)
	bot_gtex.fill_to = Vector2(0.5, 1.0)

	var bot_scrim := TextureRect.new()
	bot_scrim.name = "BottomGradientScrim"
	bot_scrim.texture = bot_gtex
	bot_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	bot_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bot_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	bot_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bot_scrim)

	var title_font := _make_display_font(600, false)
	var quote_font := _make_display_font(400, true)
	var menu_font := _make_ui_font(500)

	var left_col := VBoxContainer.new()
	left_col.name = "MainMenuColumn"
	left_col.anchor_left = 0.068
	left_col.anchor_top = 0.16
	left_col.anchor_right = 0.38
	left_col.anchor_bottom = 0.76
	left_col.add_theme_constant_override("separation", 10)
	add_child(left_col)

	var title := Label.new()
	title.name = "GameTitleLabel"
	title.text = "CHOTU"
	title.add_theme_font_override("font", title_font)
	title.add_theme_color_override("font_color", Color(0.97, 0.93, 0.85, 0.98))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 4)
	title.add_theme_constant_override("outline_size", 1)
	title.add_theme_color_override("font_outline_color", Color(0.96, 0.76, 0.38, 0.24))
	title.add_theme_font_size_override("font_size", 82)
	left_col.add_child(title)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(168, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule.color = Color(0.95, 0.73, 0.34, 0.62)
	left_col.add_child(rule)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 32)
	left_col.add_child(spacer)

	var continue_sid := StageProgressManager.get_continue_stage_id()
	var first_btn := _add_btn(left_col, "Continue", menu_font, func() -> void:
		StageProgressManager.load_stage(continue_sid)
	)
	_add_btn(left_col, "Chapters", menu_font, func() -> void:
		get_tree().change_scene_to_file("res://game/ui/stage_select.tscn")
	)
	_add_btn(left_col, "Settings", menu_font, func() -> void:
		_open_settings_overlay()
	)
	_add_btn(left_col, "Quit", menu_font, func() -> void:
		get_tree().quit()
	)

	# Father's haunting words echoing in the monsoon rain as Chotu gazes up at the sky
	var narration_box := VBoxContainer.new()
	narration_box.name = "FatherNarrationPanel"
	narration_box.anchor_left = 0.068
	narration_box.anchor_top = 0.77
	narration_box.anchor_right = 0.56
	narration_box.anchor_bottom = 0.945
	narration_box.alignment = BoxContainer.ALIGNMENT_END
	narration_box.add_theme_constant_override("separation", 6)
	narration_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(narration_box)

	var quote_lbl := Label.new()
	quote_lbl.name = "FatherNarrationQuote"
	quote_lbl.text = "\"Never hurt the small, Chotu... never crush what cannot fight back.\nFor one day, God will make you small too — and let the world walk over you.\""
	quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote_lbl.add_theme_font_override("font", quote_font)
	quote_lbl.add_theme_color_override("font_color", Color(0.92, 0.88, 0.80, 0.86))
	quote_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	quote_lbl.add_theme_constant_override("shadow_offset_y", 2)
	quote_lbl.add_theme_font_size_override("font_size", 17)
	quote_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	narration_box.add_child(quote_lbl)

	var attrib_lbl := Label.new()
	attrib_lbl.name = "FatherNarrationAttrib"
	attrib_lbl.text = "— Father"
	attrib_lbl.add_theme_font_override("font", title_font)
	attrib_lbl.add_theme_color_override("font_color", Color(0.95, 0.74, 0.36, 0.78))
	attrib_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
	attrib_lbl.add_theme_constant_override("shadow_offset_y", 1)
	attrib_lbl.add_theme_font_size_override("font_size", 13)
	attrib_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	narration_box.add_child(attrib_lbl)

	if first_btn:
		first_btn.grab_focus()

func _add_btn(parent: Control, label_text: String, font_res: Font, cb: Callable) -> Button:
	var b := Button.new()
	b.text = label_text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(260, 44)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb_norm.border_color = Color(0.95, 0.72, 0.30, 0.0)
	sb_norm.border_width_left = 2
	sb_norm.content_margin_left = 12
	sb_norm.content_margin_right = 16
	sb_norm.content_margin_top = 8
	sb_norm.content_margin_bottom = 8
	b.add_theme_stylebox_override("normal", sb_norm)

	var sb_hover := sb_norm.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.96, 0.72, 0.30, 0.13)
	sb_hover.border_color = Color(0.98, 0.76, 0.34, 0.98)
	sb_hover.content_margin_left = 18
	b.add_theme_stylebox_override("hover", sb_hover)
	b.add_theme_stylebox_override("focus", sb_hover)

	var sb_pressed := sb_hover.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = Color(0.96, 0.72, 0.30, 0.24)
	b.add_theme_stylebox_override("pressed", sb_pressed)

	b.add_theme_font_override("font", font_res)
	b.add_theme_color_override("font_color", Color(0.86, 0.82, 0.75, 0.88))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.88, 1.0))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.84, 0.48, 1.0))
	b.add_theme_font_size_override("font_size", 19)
	b.mouse_entered.connect(func() -> void: GullyAudioManager.play_ui("sfx_ui_menu_hover_oneshot"))
	b.pressed.connect(func() -> void:
		GullyAudioManager.play_ui("sfx_ui_menu_select_oneshot")
		cb.call()
	)
	parent.add_child(b)
	return b

func _open_settings_overlay() -> void:
	if _settings_overlay == null and ResourceLoader.exists("res://game/ui/pause_menu.tscn"):
		var p_scene := load("res://game/ui/pause_menu.tscn") as PackedScene
		if p_scene:
			_settings_overlay = p_scene.instantiate() as Control
			add_child(_settings_overlay)
	if _settings_overlay and _settings_overlay.has_method("open_settings_overlay"):
		_settings_overlay.open_settings_overlay("graphics", true)
