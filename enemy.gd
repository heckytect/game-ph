extends Node2D
## Walkers (manok, duwende, tiyanak) have their origin at the feet; flyers (ipis, manananggal) at the centre.
var kind := "manok"
var home := Vector2.ZERO
var reach := 64.0
var hp := 1
var t := 0.0
var dir := -1.0
var flash := 0.0
var fall := 0.0   # fall speed once beaten
var player: Node2D

func _ready() -> void:
	position = home
	t = fmod(home.x * 0.013, TAU)
	if kind == "manananggal":
		hp = 2

func flies() -> bool:
	return kind == "ipis" or kind == "manananggal"

func rect() -> Rect2:
	match kind:
		"ipis": return Rect2(position - Vector2(13, 9), Vector2(26, 18))
		"manananggal": return Rect2(position - Vector2(18, 20), Vector2(36, 36))
	return Rect2(position + Vector2(-12, -28), Vector2(24, 28))

func hit() -> void:
	hp -= 1
	flash = 0.15
	if hp <= 0:
		fall = -260.0
		z_index = 6

func _physics_process(delta: float) -> void:
	t += delta
	flash = maxf(0, flash - delta)
	if hp <= 0:
		fall += 1400 * delta
		position.y += fall * delta
		rotation += 9 * delta
		if position.y > 700:
			queue_free()
	elif flies():
		var old := position.x
		position.x = home.x + sin(t * 1.3) * reach
		dir = signf(position.x - old)
		var y := home.y
		if kind == "manananggal" and absf(player.position.x - position.x) < 260:
			y = clampf(player.position.y - 30, home.y - 40, home.y + 90)
		position.y = move_toward(position.y, y + sin(t * 4) * 12, 90 * delta)
	else:
		position.x += dir * (95.0 if kind == "tiyanak" else 60.0) * delta
		if absf(position.x - home.x) > reach:
			position.x = clampf(position.x, home.x - reach, home.x + reach)
			dir = -dir
		if kind == "tiyanak":
			position.y = home.y - absf(sin(t * 4)) * 26
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(dir if dir else 1.0, 1))
	var step := sin(t * 12) * 4
	var flap := sin(t * (30 if kind == "ipis" else 10))
	var dark := Color("1d1512")
	match kind:
		"manok":
			draw_line(Vector2(-3, -10), Vector2(-3 + step, 0), Color("e8a33a"), 3)
			draw_line(Vector2(3, -10), Vector2(3 - step, 0), Color("e8a33a"), 3)
			for i in 3:
				draw_line(Vector2(-8, -16), Vector2(-17 + i * 2, -29 + i * 6), Color("1f6b52"), 4)
			draw_circle(Vector2(-1, -15), 10, Color("b5521f"))
			draw_circle(Vector2(8, -25), 6, Color("e07b2c"))
			draw_circle(Vector2(7, -31), 3, Color("d8332e"))
			draw_circle(Vector2(10, -30), 2.5, Color("d8332e"))
			draw_colored_polygon([Vector2(13, -27), Vector2(19, -24), Vector2(13, -22)], Color("f6c945"))
			draw_circle(Vector2(9.5, -26), 1.5, dark)
		"duwende":
			draw_line(Vector2(-4, -8), Vector2(-4 + step, 0), dark, 4)
			draw_line(Vector2(4, -8), Vector2(4 - step, 0), dark, 4)
			draw_rect(Rect2(-8, -17, 16, 11), Color("3f7d3a"))
			draw_circle(Vector2(1, -19), 8, Color("a9764c"))
			draw_circle(Vector2(1, -13), 6, Color("efe9dc"))
			draw_circle(Vector2(8, -19), 3, Color("c98a5e"))
			draw_circle(Vector2(4, -22), 1.6, dark)
			draw_colored_polygon([Vector2(-11, -23), Vector2(12, -23), Vector2(-3, -42)], Color("d8332e"))
		"tiyanak":
			draw_line(Vector2(-4, -8), Vector2(-7, 0), Color("8fa88a"), 5)
			draw_line(Vector2(4, -8), Vector2(7, 0), Color("8fa88a"), 5)
			draw_circle(Vector2(0, -10), 8, Color("e9e4d4"))
			draw_circle(Vector2(1, -21), 10, Color("9fbb98"))
			draw_circle(Vector2(5, -23), 3, Color("ff3b2f"))
			draw_circle(Vector2(-2, -23), 2.5, Color("ff3b2f"))
			draw_rect(Rect2(-2, -17, 10, 3), dark)
			draw_rect(Rect2(0, -17, 2, 3), Color.WHITE)
			draw_rect(Rect2(5, -17, 2, 3), Color.WHITE)
		"ipis":
			draw_colored_polygon([Vector2(4, -3), Vector2(-16, -10 - flap * 6), Vector2(-10, 0)], Color("c98d54", 0.8))
			for i in 3:
				draw_line(Vector2(-6 + i * 5, 3), Vector2(-8 + i * 6, 9), dark, 1.5)
			draw_circle(Vector2(-5, 0), 6, Color("6b3417"))
			draw_circle(Vector2(3, 0), 6, Color("7d3f1d"))
			draw_circle(Vector2(10, 0), 4, Color("4a2410"))
			draw_line(Vector2(12, -2), Vector2(21, -8), dark, 1.5)
			draw_line(Vector2(12, -1), Vector2(22, -3), dark, 1.5)
		"manananggal":
			var wing := Color("4a2347")
			for s: float in [-1.0, 1.0]:
				draw_colored_polygon([Vector2(s * 5, -6), Vector2(s * 40, -18 - flap * 14), Vector2(s * 30, 2 - flap * 6), Vector2(s * 18, 4)], wing)
			draw_rect(Rect2(-8, -8, 16, 18), Color("e9e4d4"))
			for i in 3:
				draw_line(Vector2(-5 + i * 5, 9), Vector2(-5 + i * 5 + step * 0.5, 18), Color("a8201a"), 3)
			draw_circle(Vector2(-2, -16), 12, dark)
			draw_rect(Rect2(-13, -16, 9, 20), dark)
			draw_circle(Vector2(2, -15), 8, Color("cdb9a0"))
			draw_circle(Vector2(5, -17), 2, Color("ff3b2f"))
			draw_circle(Vector2(-1, -17), 2, Color("ff3b2f"))
			draw_line(Vector2(0, -10), Vector2(6, -10), Color("a8201a"), 2)
	if flash > 0:
		draw_circle(Vector2(0, 0 if flies() else -15), 18, Color(1, 1, 1, 0.7))
