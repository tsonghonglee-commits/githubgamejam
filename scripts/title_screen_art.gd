extends RefCounted
## Title-only presentation drawn in the HUD's 1280 × 720 coordinates.

const LOGO_WHITE := preload("res://assets/title_logo_white.png")
const LOGO_RED := preload("res://assets/title_logo_red.png")
const FOUNDRY := preload("res://assets/title_foundry.png")
const GATE_SHADER := preload("res://assets/title_gate_ps1.gdshader")
const LOGO_SIZE := Vector2(783.0, 718.0)
const LOGO_WHITE_OFFSET := Vector2(122.0, 0.0)
const LOGO_RED_OFFSET := Vector2(0.0, 121.0)
const RED := Color("ee3847")
const PAPER := Color("f7f5f4")
const SCREEN := Vector2(1280.0, 720.0)
const RAIL_TOP := 20.0
const RAIL_BOTTOM := 700.0
const CELL := 7.0
const GLYPHS := [
	[0b111111111, 0b110000000, 0b100111000, 0b100111010, 0b100000010, 0b101001111, 0b101000001, 0b111111001],
	[0b111111101, 0b000000101, 0b111110101, 0b100010101, 0b101010101, 0b101110101, 0b100000001, 0b111111111],
	[0b111111111, 0b100000000, 0b101111101, 0b101000101, 0b101010101, 0b101110100, 0b100000100, 0b111111111],
	[0b010101111, 0b010100001, 0b110101101, 0b100001101, 0b101100001, 0b100111001, 0b100000011, 0b111111111],
]

var _embers := PackedVector4Array()
var _glyph_rects: Array = []
var _gate_background: TextureRect


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3180547
	for index in range(53):
		_embers.append(Vector4(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	for glyph in GLYPHS:
		var blocks: Array[Rect2] = []
		for row in range(glyph.size()):
			var column := 0
			while column < 9:
				if (int(glyph[row]) & (1 << (8 - column))) == 0:
					column += 1
					continue
				var start := column
				while column < 9 and (int(glyph[row]) & (1 << (8 - column))) != 0:
					column += 1
				blocks.append(Rect2(start * CELL, row * CELL, (column - start) * CELL, CELL))
		_glyph_rects.append(blocks)


func attach_gate_background(canvas: Control) -> void:
	_gate_background = TextureRect.new()
	_gate_background.name = "TitleGateBackground"
	_gate_background.texture = FOUNDRY
	_gate_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gate_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gate_background.show_behind_parent = true
	_gate_background.hide()
	var material := ShaderMaterial.new()
	material.shader = GATE_SHADER
	_gate_background.material = material
	canvas.add_child(_gate_background)
	_gate_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func update_gate_background(active: bool, menu_reveal: float) -> void:
	var opacity := 1.0 - menu_reveal if active else 0.0
	_gate_background.visible = opacity > 0.0
	if _gate_background.visible:
		_gate_background.self_modulate.a = opacity


func draw_title(canvas: CanvasItem, time: float, menu_reveal: float) -> void:
	var cover := 1.0 - menu_reveal
	if cover > 0.0:
		_gradient(canvas, Rect2(0, 575, SCREEN.x, 145), Color(0, 0, 0, 0.0), Color(0.022, 0.020, 0.020, 0.98 * cover), true)
	if menu_reveal > 0.0:
		canvas.draw_rect(Rect2(0, 0, 425, SCREEN.y), Color(0.022, 0.020, 0.020, 0.91 * menu_reveal))
		_gradient(canvas, Rect2(425, 0, 257, SCREEN.y), Color(0.022, 0.020, 0.020, 0.91 * menu_reveal), Color(0, 0, 0, 0.0), false)
		_gradient(canvas, Rect2(0, 645, SCREEN.x, 75), Color(0, 0, 0, 0.0), Color(0.020, 0.018, 0.018, 0.81 * menu_reveal), true)
	_draw_embers(canvas, time, menu_reveal)
	_draw_rails(canvas, time, menu_reveal)
	_draw_logo(canvas, time, menu_reveal)


func _draw_logo(canvas: CanvasItem, time: float, menu_reveal: float) -> void:
	var scale := lerpf(528.0, 256.0, menu_reveal) / LOGO_SIZE.x
	var origin := Vector2(376.0, 101.0).lerp(Vector2(119.0, 38.0), menu_reveal)
	var motion := 1.0 - menu_reveal
	var transition := sin(PI * menu_reveal)
	var red_enter := smoothstep(0.18, 0.85, time)
	var red_position := origin + LOGO_RED_OFFSET * scale
	red_position += (Vector2(-46.0, 29.0) * (1.0 - red_enter) + Vector2(0.0, sin(time * 1.8) * 2.2)) * motion
	red_position += Vector2(23.0, 5.0) * transition
	var red_size := LOGO_RED.get_size() * scale
	var red_alpha := lerpf(red_enter * (0.89 + 0.11 * sin(time * 2.5)), 1.0, menu_reveal)
	canvas.draw_texture_rect(LOGO_RED, Rect2(red_position, red_size), false, Color(1.0, 1.0, 1.0, red_alpha))

	var white_enter := smoothstep(0.02, 0.48, time)
	var white_position := origin + LOGO_WHITE_OFFSET * scale
	white_position += (Vector2(94.0, -60.0) * (1.0 - white_enter) + Vector2(0.0, sin(time * 1.2) * 1.3)) * motion
	white_position += Vector2(-14.0, -9.0) * transition
	var white_size := LOGO_WHITE.get_size() * scale
	var white_alpha := lerpf(white_enter, 1.0, menu_reveal)
	var stamp_echo := smoothstep(0.05, 0.25, time) * (1.0 - smoothstep(0.25, 0.55, time)) * motion
	if stamp_echo > 0.01:
		canvas.draw_texture_rect(LOGO_WHITE, Rect2(white_position + Vector2(19.0, -11.0), white_size), false, Color(RED, stamp_echo * 0.41))
	canvas.draw_texture_rect(LOGO_WHITE, Rect2(white_position, white_size), false, Color(1.0, 1.0, 1.0, white_alpha))


func _draw_rails(canvas: CanvasItem, time: float, menu_reveal: float) -> void:
	for side in range(2):
		var x := 18.0 if side == 0 else 1189.0
		canvas.draw_rect(Rect2(x - 5.0, 0, 83.0, SCREEN.y), Color(0.012, 0.011, 0.012, 0.91))
		canvas.draw_rect(Rect2(x - 7.0, 0, 1.0, SCREEN.y), Color(PAPER, 0.34))
		canvas.draw_rect(Rect2(x + 77.0, 0, 1.0, SCREEN.y), Color(RED, 0.24))
		canvas.draw_rect(Rect2(x + 30.0, 6.0, 32.0, 2.0), Color(RED, 0.86))
		canvas.draw_rect(Rect2(x + 30.0, 712.0, 32.0, 2.0), Color(RED, 0.86))
		var speed := 33.0 if side == 0 else -44.0
		var loop := floorf(fposmod(time * speed, 70.0 * GLYPHS.size()))
		for index in range(-5, 11):
			var y := RAIL_TOP + index * 70.0 + loop
			if y > RAIL_BOTTOM or y + 8.0 * CELL < RAIL_TOP:
				continue
			var wave := 0.57 + 0.43 * pow(maxf(0.0, cos(y * 0.019 - time * 1.6)), 6.0)
			var tint := Color(RED, wave * lerpf(0.87, 0.67, menu_reveal))
			var blocks: Array = _glyph_rects[posmod(index + side * 2, GLYPHS.size())]
			for block: Rect2 in blocks:
				var rect := Rect2(block.position + Vector2(x, y), block.size)
				if side != 0:
					rect.position.x = x + 9.0 * CELL - block.end.x
				rect = rect.intersection(Rect2(x, RAIL_TOP, 9.0 * CELL, RAIL_BOTTOM - RAIL_TOP))
				if rect.has_area():
					canvas.draw_rect(rect, tint)


func _draw_embers(canvas: CanvasItem, time: float, menu_reveal: float) -> void:
	for seed in _embers:
		var life := fposmod(seed.x + time * lerpf(0.16, 0.42, seed.y), 1.0)
		var anchor := lerpf(128.0, 1149.0, seed.z)
		var x := lerpf(anchor, 530.0 + (anchor - 128.0) * 0.59, menu_reveal)
		x += life * lerpf(-25.0, 39.0, seed.y) + sin(life * 5.0 + seed.x * TAU) * 14.0
		var rise := lerpf(130.0, 480.0, seed.w)
		var y := 695.0 - life * rise - seed.z * 28.0
		var hot := (1.0 - life) * (0.78 + 0.22 * sin(17.0 * time + 27.0 * seed.x))
		var fade := smoothstep(0.0, 0.11, life) * (1.0 - smoothstep(0.46, 1.0, life))
		var size := lerpf(2.2, 10.0, seed.w * seed.w) * (1.0 - life * 0.51)
		var turn := 0.44 + 0.41 * sin(seed.y * TAU + life * TAU)
		var point := Vector2(x, y)
		var corner := Vector2(size, 0.0)
		var depth := Vector2(maxf(0.8, size * turn), -size * 0.55)
		var tint := Color("a3081e").lerp(Color("ffb39e"), hot)
		if seed.w > 0.79:
			canvas.draw_rect(Rect2(point - Vector2(3, 5), Vector2(size + 10, size + 10)), Color(RED, fade * 0.11))
		canvas.draw_rect(Rect2(point, Vector2(size, size)), Color(tint, fade * 0.84))
		canvas.draw_colored_polygon(PackedVector2Array([point, point + depth, point + depth + corner, point + corner]), Color(tint.lightened(0.28), fade * 0.85))
		canvas.draw_colored_polygon(PackedVector2Array([point + corner, point + corner + depth, point + corner + depth + Vector2.DOWN * size, point + corner + Vector2.DOWN * size]), Color(tint.darkened(0.45), fade * 0.88))


func _gradient(canvas: CanvasItem, rect: Rect2, start: Color, end: Color, vertical: bool) -> void:
	if not rect.has_area():
		return
	canvas.draw_polygon(PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]),
		PackedColorArray([start, start if vertical else end, end, end if vertical else start]))
