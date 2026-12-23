extends Node2D
## Parallax background, drawn in screen space (960x540).
var theme := 0
var scroll := 0.0
var t := 0.0
const SKY := [["4aa8e8", "d3f0ff"], ["f07a3c", "ffe0a0"], ["0d1030", "2c2a5c"]]

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	var a := Color(SKY[theme][0])
	var b := Color(SKY[theme][1])
	draw_polygon([Vector2.ZERO, Vector2(960, 0), Vector2(960, 540), Vector2(0, 540)], [a, a, b, b])
	match theme:
		0: _barangay()
		1: _terraces()
		2: _forest()

## Calls f(x, index) for every repeated item on screen in a parallax layer.
func _repeat(factor: float, gap: float, f: Callable) -> void:
	var off := scroll * factor
	for i in range(int(floor(off / gap)) - 1, int((off + 960) / gap) + 2):
		f.call(i * gap - off, posmod(i * 7919, 101))

func _hills(factor: float, base: float, height: float, c: Color) -> void:
	var pts := PackedVector2Array([Vector2(0, 540)])
	for x in range(0, 961, 24):
		var w := (x + scroll * factor) * 0.006
		pts.append(Vector2(x, base - height * (0.5 + 0.35 * sin(w) + 0.15 * sin(w * 2.7))))
	pts.append(Vector2(960, 540))
	draw_colored_polygon(pts, c)

func _barangay() -> void:
	draw_circle(Vector2(790, 90), 40, Color("fff2a8"))
	_repeat(0.08, 330, func(x: float, r: int):
		for k in 3:
			draw_circle(Vector2(x + k * 28, 80 + r + (k % 2) * -10), 24, Color(1, 1, 1, 0.8)))
	_hills(0.15, 420, 130, Color("7cc3a0"))
	_repeat(0.3, 210, func(x: float, r: int):   # coconut trees
		var top := Vector2(x + 20, 250 + r * 0.6)
		draw_line(Vector2(x, 540), top, Color("8a6a4a"), 8)
		for k in 7:
			var ang := PI + k * PI / 6
			draw_line(top, top + Vector2(cos(ang) * 58, sin(ang) * 26 + 16), Color("3f9a55"), 7))
	_repeat(0.45, 170, func(x: float, r: int):   # houses
		var h := 120.0 + r
		var wall: Color = [Color("f3b8a2"), Color("f7dd8f"), Color("a8d8d0"), Color("d9b8e0")][r % 4]
		draw_rect(Rect2(x, 540 - h, 140, h), wall)
		draw_colored_polygon([Vector2(x - 10, 540 - h), Vector2(x + 150, 540 - h), Vector2(x + 128, 510 - h), Vector2(x + 12, 510 - h)], Color("b5563c") if r % 2 else Color("6f8791"))
		draw_rect(Rect2(x + 20, 560 - h, 36, 30), Color("5d7f93"))
		draw_rect(Rect2(x + 84, 560 - h, 36, 30), Color("5d7f93")))
	_repeat(0.55, 240, func(x: float, _r: int):   # banderitas
		for k in 12:
			var p := Vector2(x + k * 20, 60 + 34 * sin(PI * k / 12.0))
			draw_line(p, Vector2(x + (k + 1) * 20, 60 + 34 * sin(PI * (k + 1) / 12.0)), Color("ffffff"), 1.5)
			var c: Color = [Color("d8332e"), Color("f6c945"), Color("2456a6"), Color("3f9a55")][k % 4]
			draw_colored_polygon([p, p + Vector2(14, 0), p + Vector2(7 + sin(t * 3 + k) * 2, 20)], c))

func _terraces() -> void:
	draw_circle(Vector2(480, 250), 70, Color("fff0b8"))
	_hills(0.08, 340, 170, Color("c96a4a"))
	for i in 7:   # stacked paddies
		var k := i / 6.0
		_hills(0.14 + k * 0.3, 350 + i * 30, 110 - i * 8, Color("8a6a3a").lerp(Color("3f7a3a"), k))
		_hills(0.14 + k * 0.3, 357 + i * 30, 110 - i * 8, Color("d8b45a").lerp(Color("7fae4a"), k))

func _forest() -> void:
	draw_circle(Vector2(740, 100), 46, Color("f4efcf"))
	draw_circle(Vector2(724, 92), 8, Color("ddd6b0"))
	draw_circle(Vector2(752, 114), 11, Color("ddd6b0"))
	_repeat(0.03, 60, func(x: float, r: int): draw_circle(Vector2(x, r * 2.4), 1.2, Color(1, 1, 1, 0.7)))
	_hills(0.1, 440, 120, Color("1d2148"))
	for layer in 2:   # balete trees with hanging roots
		var c := Color("191b3c") if layer == 0 else Color("10122a")
		_repeat(0.25 + layer * 0.2, 230 + layer * 70, func(x: float, r: int):
			draw_rect(Rect2(x, 120, 34 + r * 0.2, 420), c)
			for k in 5:
				draw_circle(Vector2(x - 60 + k * 36, 110 + (k * r) % 40), 46, c)
				draw_line(Vector2(x - 56 + k * 32, 130), Vector2(x - 56 + k * 32 + sin(t + k) * 3, 220 + (k * r) % 90), c, 3))
	for i in 24:   # fireflies
		var p := Vector2(fposmod(i * 137.0 - scroll * 0.5 + sin(t + i) * 20, 960), 200 + (i * 71) % 280 + cos(t * 0.8 + i) * 14)
		draw_circle(p, 2.2, Color(0.9, 1, 0.4, 0.5 + 0.5 * sin(t * 2 + i * 1.7)))
