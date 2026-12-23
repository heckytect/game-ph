extends Node2D
var main: Node   # main.gd

func _process(_delta: float) -> void:
	queue_redraw()

func _say(y: float, s: String, size: int, c := Color.WHITE, x := 480.0) -> void:
	var font := ThemeDB.fallback_font
	var at := Vector2(x - font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2, y)
	draw_string_outline(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, maxi(6, size / 5), Color("1d1512"))
	draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

func clock(s: float) -> String:
	return "%d:%04.1f" % [int(s) / 60, fmod(s, 60)]

func _draw() -> void:
	if main.state != main.State.TITLE:
		for i in 3:
			var c := Color("e8413a") if i < main.level.player.hp else Color(0, 0, 0, 0.4)
			var p := Vector2(30 + i * 32, 28)
			draw_circle(p + Vector2(-5, 0), 7, c)
			draw_circle(p + Vector2(5, 0), 7, c)
			draw_colored_polygon([p + Vector2(-11.5, 3), p + Vector2(11.5, 3), p + Vector2(0, 16)], c)
		_say(38, "₱ %d" % main.coins, 24, Color("ffd84a"), 170)
		_say(38, clock(main.time), 24, Color.WHITE, 890)
	if main.state == main.State.PLAY and not get_tree().paused:
		return
	draw_rect(Rect2(0, 0, 960, 540), Color(0.05, 0.04, 0.1, 0.55))
	var go := Color("ffd84a", 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.005))
	match main.state:
		main.State.TITLE:
			_say(190, "BILI NG SUKA", 84, Color("ffd84a"))
			_say(235, "One kid. One tsinelas. One errand for Lola.", 22)
			_say(330, "Run: A/D or arrows     Jump: SPACE     Throw: J or X", 18)
			_say(360, "Pause: P     Mute: M     Gamepads work too", 18)
			if main.best > 0:
				_say(405, "Best time  " + clock(main.best), 20, Color("9fe0ff"))
			_say(465, "Press SPACE to start", 26, go)
		main.State.CARD:
			_say(170, "Level %d" % (main.index + 1), 24, Color("9fe0ff"))
			_say(225, main.level.data.name, 52, Color("ffd84a"))
			_say(300, main.level.data.intro[0], 24)
			_say(335, main.level.data.intro[1], 20)
			_say(430, "Press SPACE", 24, go)
		main.State.WIN:
			_say(150, "Nakauwi ka na!", 56, Color("ffd84a"))
			_say(215, main.Levels.ENDING[0], 26)
			_say(248, main.Levels.ENDING[1], 18)
			_say(320, "Time %s     Pisos ₱%d" % [clock(main.time), main.coins], 26)
			_say(360, "New best time!" if main.new_best else "Best time " + clock(main.best), 20, Color("9fe0ff"))
			_say(450, "Press SPACE to play again", 24, go)
		main.State.PLAY:
			_say(260, "PAUSED", 60, Color("ffd84a"))
			_say(310, "P to resume", 22)
