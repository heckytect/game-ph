extends Node2D
## Builds one level from data, runs its rules and draws the terrain and pickups.
signal finished
signal sound(id: String)
signal coins_changed(delta: int)

const T := 32.0
const Player := preload("res://player.gd")
const Enemy := preload("res://enemy.gd")
const Mover := preload("res://mover.gd")
const Slipper := preload("res://slipper.gd")
const GROUND := [["7a5a44", "5aa846"], ["6e5230", "8fc04a"], ["2a2438", "3f6b52"]]

var data: Dictionary
var theme := 0
var player: Player
var camera := Camera2D.new()
var enemies: Array[Enemy] = []
var movers: Array[Mover] = []
var coins: Array[Vector2] = []
var tahos: Array[Vector2] = []
var spikes: Array[Rect2] = []
var parols: Array[Vector2] = []
var parol := -1        # last lit checkpoint
var slipper: Slipper
var goal: Vector2
var puffs := []        # [position, velocity, age, colour]
var shake := 0.0
var t := 0.0
var done := false

func setup(d: Dictionary, index: int) -> void:
	data = d
	theme = index
	goal = _px(d.goal)
	for g: Array in d.ground:
		_solid(Rect2(g[0] * T, g[2] * T, g[1] * T, (19 - g[2]) * T), false)
	for l: Array in d.ledges:
		_solid(Rect2(l[0] * T, l[2] * T, l[1] * T, 12), true)
	_solid(Rect2(-20, -1000, 20, 1700), false)
	_solid(Rect2(d.length * T, -1000, 20, 1700), false)
	for s: Array in d.spikes:
		spikes.append(Rect2(s[0] * T + 5, s[2] * T - 14, s[1] * T - 10, 14))
	for c: Array in d.coins:
		for i in int(c[1]):
			coins.append(Vector2(c[0] + i, c[2]) * T)
	for h: Array in d.taho:
		tahos.append(_px(h))
	for p: Array in d.parols:
		parols.append(_px(p))
	for m: Array in d.movers:
		var mover := Mover.new()
		mover.from_x = m[0] * T
		mover.to_x = m[1] * T
		mover.period = m[3]
		mover.skin = theme
		mover.position = Vector2(m[0], m[2]) * T
		add_child(mover)
		movers.append(mover)
	player = Player.new()
	player.position = Vector2(2 * T, d.ground[0][2] * T)
	player.sound.connect(sound.emit)
	player.threw.connect(_throw)
	add_child(player)
	for e: Array in d.enemies:
		var enemy := Enemy.new()
		enemy.kind = e[0]
		enemy.home = Vector2(e[1], e[2]) * T
		enemy.reach = e[3] * T
		enemy.player = player
		add_child(enemy)
		enemies.append(enemy)
	camera.limit_left = 0
	camera.limit_right = int(d.length * T)
	camera.limit_bottom = int(17 * T)
	camera.limit_top = -200
	camera.position = player.position
	add_child(camera)

func _px(a: Array) -> Vector2:
	return Vector2(a[0], a[1]) * T

func _solid(r: Rect2, one_way: bool) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = r.size
	shape.shape = box
	shape.one_way_collision = one_way
	body.position = r.get_center()
	body.add_child(shape)
	add_child(body)

func _throw() -> void:
	player.has_slipper = false
	slipper = Slipper.new()
	slipper.player = player
	slipper.dir = player.facing
	slipper.position = player.position + Vector2(player.facing * 10, -24)
	slipper.z_index = 6
	add_child(slipper)
	sound.emit("throw")

func _puff(at: Vector2, colour: Color, n := 8) -> void:
	for i in n:
		puffs.append([at, Vector2.from_angle(randf() * TAU) * randf_range(40, 160), 0.0, colour])

func _respawn() -> void:
	player.position = parols[parol] if parol >= 0 else Vector2(2 * T, data.ground[0][2] * T)
	player.velocity = Vector2.ZERO
	player.safe_ticks = 80
	if player.hp <= 0:
		player.hp = 3
		coins_changed.emit(-10)

func _physics_process(delta: float) -> void:
	t += delta
	shake = move_toward(shake, 0, delta * 30)
	for p: Array in puffs:
		p[2] += delta
		p[0] += p[1] * delta
	puffs = puffs.filter(func(p): return p[2] < 0.4)
	camera.position = camera.position.lerp(player.position + Vector2(player.facing * 70, -60), minf(1, delta * 6))
	camera.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	if not done:
		_rules()
	queue_redraw()

func _rules() -> void:
	var body := player.rect()
	for i in range(coins.size() - 1, -1, -1):
		if body.grow(10).has_point(coins[i]):
			_puff(coins[i], Color("ffe27a"), 5)
			coins.remove_at(i)
			coins_changed.emit(1)
			sound.emit("coin")
	for i in range(tahos.size() - 1, -1, -1):
		if player.hp < 3 and body.grow(8).has_point(tahos[i]):
			tahos.remove_at(i)
			player.hp += 1
			sound.emit("heal")
	for i in parols.size():
		if i > parol and body.has_point(parols[i] + Vector2(0, -20)):
			parol = i
			_puff(parols[i] + Vector2(0, -70), Color("ffd84a"), 16)
			sound.emit("check")
	for e in enemies:
		if not is_instance_valid(e) or e.hp <= 0:
			continue
		if is_instance_valid(slipper) and not slipper.struck.has(e) and slipper.rect().intersects(e.rect()):
			slipper.struck.append(e)
			_strike(e)
		elif body.intersects(e.rect()):
			var er := e.rect()
			if player.velocity.y > 60 and player.position.y < er.position.y + er.size.y * 0.6:
				_strike(e)
				player.bounce()
			elif player.hurt(e.position.x):
				shake = 7
	for s in spikes:
		if body.intersects(s) and player.hurt(s.get_center().x):
			shake = 7
	if player.position.y > 19 * T:
		if player.hp > 0:
			player.hp -= 1
		shake = 7
		sound.emit("hurt")
		_respawn()
	elif player.hp <= 0:
		_respawn()
	if player.is_on_floor() and absf(player.position.x - goal.x) < 40:
		done = true
		finished.emit()

func _strike(e: Enemy) -> void:
	e.hit()
	shake = 3
	_puff(e.rect().get_center(), Color.WHITE)
	sound.emit("hit")

func _text(at: Vector2, s: String, size := 15) -> void:
	var font := ThemeDB.fallback_font
	at.x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2
	draw_string_outline(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(0, 0, 0, 0.75))
	draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)

func _star(at: Vector2, r: float, c: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		pts.append(at + Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, c)

func _draw() -> void:
	var soil := Color(GROUND[theme][0])
	var grass := Color(GROUND[theme][1])
	for g: Array in data.ground:
		var r := Rect2(g[0] * T, g[2] * T, g[1] * T, (19 - g[2]) * T)
		draw_rect(r, soil)
		for i in int(g[1] * 1.5):   # stones
			draw_rect(Rect2(r.position.x + 6 + fmod(i * 67.0, r.size.x - 24), r.position.y + 26 + fmod(i * 41.0, 90), 14, 6), soil.lightened(0.12))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 10)), grass)
		draw_rect(Rect2(r.position + Vector2(0, 10), Vector2(r.size.x, 4)), grass.darkened(0.3))
		for i in int(g[1] * 2):
			var x := r.position.x + 8 + i * 16
			var h := 14.0 if theme == 1 else 6.0
			draw_line(Vector2(x, r.position.y + 1), Vector2(x + sin(t * 2 + x) * 2, r.position.y - h), grass.lightened(0.15), 2)
	for l: Array in data.ledges:
		var p := Vector2(l[0], l[2]) * T
		var w: float = l[1] * T
		if theme == 0:   # striped store awning
			for i in int(w / 16):
				draw_rect(Rect2(p.x + i * 16, p.y, 16, 14), Color("d8332e") if i % 2 else Color("f7f2e6"))
			draw_rect(Rect2(p, Vector2(w, 4)), Color("9a6b43"))
		else:            # bamboo or branch
			var c := Color("c9a24e") if theme == 1 else Color("5a4636")
			draw_rect(Rect2(p, Vector2(w, 12)), c)
			draw_rect(Rect2(p, Vector2(w, 4)), c.lightened(0.25))
			for i in range(1, int(l[1])):
				draw_line(p + Vector2(i * T, 0), p + Vector2(i * T, 12), c.darkened(0.3), 2)
	for s in spikes:
		var x := s.position.x - 5
		while x < s.end.x:
			draw_colored_polygon([Vector2(x, s.end.y), Vector2(x + 12, s.end.y), Vector2(x + 6, s.end.y - 20)], Color("e6d6a0"))
			draw_line(Vector2(x + 6, s.end.y - 20), Vector2(x + 9, s.end.y), Color("9c8a4e"), 2)
			x += 12
	for i in parols.size():
		var p := parols[i]
		var lit := i <= parol
		draw_line(p, p + Vector2(0, -90), Color("9a6b43"), 4)
		var at := p + Vector2(0, -78)
		if lit:
			draw_circle(at, 30 + sin(t * 4) * 3, Color(1, 0.85, 0.3, 0.25))
		_star(at, 20, Color("ffd84a") if lit else Color("77707c"))
		_star(at, 11, Color("d8332e") if lit else Color("9a93a0"))
	for sign_: Array in data.signs:
		_text(Vector2(sign_[0] * T + 16, sign_[1] * T - 96), sign_[2])
	for c in coins:
		var w := absf(cos(t * 4 + c.x * 0.02)) * 8 + 1.5
		draw_set_transform(c, 0, Vector2(w / 9, 1))
		draw_circle(Vector2.ZERO, 9, Color("c98a1e"))
		draw_circle(Vector2.ZERO, 7, Color("ffd84a"))
		draw_set_transform(Vector2.ZERO)
	for h in tahos:
		var p := h + Vector2(0, sin(t * 3) * 3)
		draw_rect(Rect2(p + Vector2(-7, -9), Vector2(14, 18)), Color("f7f2e6"))
		draw_rect(Rect2(p + Vector2(-7, -9), Vector2(14, 7)), Color("8a4a1e"))
		draw_circle(p + Vector2(-2, -7), 2.5, Color("f2d9d0"))
		draw_circle(p + Vector2(3, -6), 2.5, Color("f2d9d0"))
	_draw_goal()
	for p: Array in puffs:
		draw_circle(p[0], 4 * (1 - p[2] / 0.4), p[3])

func _draw_goal() -> void:
	var g := goal
	if theme == 2:   # Lola's bahay kubo
		for x: float in [-50.0, 50.0]:
			draw_line(g + Vector2(x, 0), g + Vector2(x, -40), Color("9a6b43"), 8)
		draw_rect(Rect2(g + Vector2(-60, -100), Vector2(120, 66)), Color("d9b36c"))
		draw_rect(Rect2(g + Vector2(-18, -90), Vector2(36, 56)), Color("ffdf80"))
		draw_colored_polygon([g + Vector2(-84, -96), g + Vector2(84, -96), g + Vector2(34, -160), g + Vector2(-34, -160)], Color("a8803c"))
		_text(g + Vector2(0, -172), "Bahay ni Lola")
		return
	draw_rect(Rect2(g + Vector2(-70, -110), Vector2(140, 110)), Color("6fb3a8"))
	draw_rect(Rect2(g + Vector2(-54, -80), Vector2(108, 44)), Color("3a2b24"))
	for i in 7:
		draw_rect(Rect2(g + Vector2(-50 + i * 15, -76 + (i % 2) * 6), Vector2(9, 14)), [Color("d8332e"), Color("f6c945"), Color("5ab0e8")][i % 3])
		draw_line(g + Vector2(-54 + i * 18, -80), g + Vector2(-54 + i * 18, -36), Color("c9ced8"), 1.5)
	for i in 10:
		draw_rect(Rect2(g + Vector2(-80 + i * 16, -112), Vector2(16, 20)), Color("d8332e") if i % 2 else Color("f7f2e6"))
	_text(g + Vector2(0, -122), "Sari-Sari Store")
