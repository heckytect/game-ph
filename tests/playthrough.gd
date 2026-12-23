extends SceneTree
## A bot plays the whole game with real inputs, which proves every level can be finished.
## godot --headless --fixed-fps 60 --path . --script res://tests/playthrough.gd
## Add `-- --level=2` to play one level only; run 1, 2 and 3 in parallel for a faster full check.
## Add `-- --shots=/some/dir` (without --headless) to save screenshots.
const T := 32.0
var main: Node
var shots := ""
var only := 0
var held := 0   # ticks jump has been held while grounded

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.trim_prefix("--shots=")
		if a.begins_with("--level="):
			only = int(a.trim_prefix("--level="))
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await wait(5)
	main.best = 0.001   # never overwrite the player's real best time
	await shot("title")
	var ok := true
	if only > 1:
		main.load_level(only - 1)
		main.state = main.State.CARD
	else:
		ok = await jump_height()
	for i in ([only - 1] if only else range(3)):
		ok = await play(i) and ok
	if only == 0 or only == 3:
		ok = ok and main.state == main.State.WIN
	await wait(5)
	await shot("win")
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)

func wait(n: int) -> void:
	for i in n:
		await physics_frame

func tap(a: String) -> void:
	Input.action_press(a)
	await wait(2)
	Input.action_release(a)
	await wait(2)

func shot(id: String) -> void:
	if shots:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [shots, id])

func jump_height() -> bool:
	await tap("jump")
	await shot("card")
	await tap("jump")
	await wait(20)
	var p: Node = main.level.player
	var y0: float = p.position.y
	var top := y0
	Input.action_press("jump")
	for i in 60:
		await physics_frame
		top = minf(top, p.position.y)
	Input.action_release("jump")
	var tiles := (y0 - top) / T
	print("jump height %.2f tiles" % tiles)
	return tiles > 3.3 and tiles < 3.8

func play(i: int) -> bool:
	if i > 0:
		await wait(5)
		await tap("jump")
	var level: Node = main.level
	var p: Node = level.player
	var falls := 0
	var hits := 0
	var last_hp: int = p.hp
	var frames := 0
	var furthest := 0.0
	var idle := 0          # give up after 25 s without progress
	while idle < 60 * 25 and main.index == i and main.state == main.State.PLAY and frames < 60 * 120:
		frames += 1
		think(level, p)
		await physics_frame
		if not is_instance_valid(p):
			break
		if p.hp < last_hp:
			hits += 1
		last_hp = p.hp
		idle = 0 if p.position.x > furthest else idle + 1
		furthest = maxf(furthest, p.position.x)
		if p.position.y > 18.8 * T:
			falls += 1
			print("  fell at tile %.1f" % (p.position.x / T))
		if frames % 240 == 0:
			await shot("level%d_%02d" % [i + 1, frames / 240])
	for a: String in ["move_right", "jump", "throw"]:
		Input.action_release(a)
	var ok: bool = main.index > i or main.state == main.State.WIN
	print("level %d %s in %.1f s, hits %d, falls %d%s" % [i + 1, "finished" if ok else "STUCK", frames / 60.0, hits, falls, "" if ok else " at tile %.1f" % (p.position.x / T)])
	return ok

func hold(a: String, on: bool) -> void:
	if on and not Input.is_action_pressed(a):
		Input.action_press(a)
	elif not on and Input.is_action_pressed(a):
		Input.action_release(a)

## Is there something to stand on at x, at or below the feet?
func floor_at(level: Node, x: float, feet: float) -> bool:
	for g: Array in level.data.ground + level.data.ledges:
		if x >= g[0] * T and x <= (g[0] + g[1]) * T and g[2] * T >= feet - 4:
			return true
	return false

## Same, but no more than a tile down.
func floor_near(level: Node, x: float, feet: float) -> bool:
	for g: Array in level.data.ground + level.data.ledges:
		if x >= g[0] * T and x <= (g[0] + g[1]) * T and absf(g[2] * T - feet) <= T:
			return true
	return false

func think(level: Node, p: Node) -> void:
	held = held + 1 if Input.is_action_pressed("jump") and p.is_on_floor() else 0
	var x: float = p.position.x
	var y: float = p.position.y
	var right := true
	var jump := false
	if p.is_on_floor():
		var riding: Node = null
		for m: Node in level.movers:
			if absf(y - m.position.y) < 6 and x > m.position.x - 12 and x < m.position.x + 140:
				riding = m
		var edge := false
		if riding:
			edge = x + 16 > riding.position.x + 128
		else:
			edge = not floor_at(level, x + 14, y) or (not floor_near(level, x + 14, y) and not floor_at(level, x + 2 * T, y))
		if edge:
			var land := not riding and floor_at(level, x + 14, y)   # a drop, not a pit
			for d: float in [2.0, 3.0, 4.0, 4.5]:   # static landing up to 3 tiles higher
				land = land or floor_at(level, x + d * T, y - 3 * T)
			if not riding:
				for m: Node in level.movers:
					land = land or (m.position.x > x - 60 and m.position.x < x + 2.2 * T)
			jump = land
			right = land
		for g: Array in level.data.ground:   # wall
			if g[0] * T > x and g[0] * T < x + 40 and g[2] * T < y - 4 and not riding:
				jump = true
		for s: Rect2 in level.spikes:
			if s.position.x > x and s.position.x < x + 44 and absf(s.end.y - y) < 8:
				jump = true
		if held > 3:          # still grounded: the press was not taken, so let go and retry
			hold("jump", false)
		elif jump:
			hold("jump", true)
	else:
		hold("jump", p.velocity.y < 0)
		for m: Node in level.movers:   # brake in the air to land on a platform
			if x > m.position.x + 50 and x < m.position.x + 128 and y < m.position.y + 4 and not floor_at(level, x + 2 * T, y):
				right = false
	var throw := false
	for e in level.enemies:
		if is_instance_valid(e) and e.hp > 0 and e.position.x > x and e.position.x < x + 210 and absf(e.rect().get_center().y - (y - 24)) < 34:
			throw = true
			if p.is_on_floor() and not jump and not p.has_slipper and e.position.x < x + 90:
				right = false
	hold("throw", throw and p.has_slipper and not Input.is_action_pressed("throw"))
	hold("move_right", right)
