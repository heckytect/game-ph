extends CharacterBody2D
## Origin is at the feet.
signal sound(id: String)
signal threw

# Jump: 3.5 tiles high, 0.36 s to the apex.
const SPEED := 256.0
const ACCEL := 3000.0
const RISE_G := 1728.0
const FALL_G := 3000.0
const JUMP_V := -636.0
const MAX_FALL := 700.0
const COYOTE := 6   # physics ticks
const BUFFER := 7
const NEVER := -100000

var hp := 3
var facing := 1.0
var safe_ticks := 0     # invulnerable while > 0
var has_slipper := true
var tick := 0
var last_ground := NEVER
var last_press := NEVER
var run_phase := 0.0
var squash := 1.0

func _ready() -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(20, 44)
	shape.shape = box
	shape.position.y = -22
	add_child(shape)
	floor_snap_length = 4
	z_index = 5

func rect() -> Rect2:
	return Rect2(position + Vector2(-10, -44), Vector2(20, 44))

func _physics_process(delta: float) -> void:
	tick += 1
	safe_ticks = maxi(0, safe_ticks - 1)
	var dir := signf(Input.get_axis("move_left", "move_right"))
	if dir:
		facing = dir
	var grounded := is_on_floor()
	velocity.x = move_toward(velocity.x, dir * SPEED, ACCEL * (1.0 if grounded else 0.65) * delta)
	if grounded and velocity.y >= 0:
		last_ground = tick
	if Input.is_action_just_pressed("jump"):
		last_press = tick
	if tick - last_press <= BUFFER and tick - last_ground <= COYOTE:
		velocity.y = JUMP_V if Input.is_action_pressed("jump") else JUMP_V * 0.5
		last_press = NEVER
		last_ground = NEVER
		squash = 1.25
		sound.emit("jump")
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.5
	velocity.y = minf(velocity.y + (FALL_G if velocity.y > 0 else RISE_G) * delta, MAX_FALL)
	if Input.is_action_just_pressed("throw") and has_slipper:
		threw.emit()
	move_and_slide()
	if is_on_floor() and not grounded:
		squash = 0.75
	squash = move_toward(squash, 1.0, delta * 2.5)
	run_phase += absf(velocity.x) * delta * 0.06
	queue_redraw()

func bounce() -> void:
	velocity.y = JUMP_V * (0.95 if Input.is_action_pressed("jump") else 0.6)

## Returns true if the hit counted.
func hurt(from_x: float) -> bool:
	if safe_ticks > 0:
		return false
	hp -= 1
	safe_ticks = 80
	velocity = Vector2(220 * (1.0 if position.x >= from_x else -1.0), -320)
	sound.emit("hurt")
	return true

func _draw() -> void:
	if safe_ticks > 0 and (tick / 4) % 2:
		return
	draw_set_transform(Vector2.ZERO, 0, Vector2(facing * (2.0 - squash), squash))
	var skin := Color("b9774a")
	var swing := sin(run_phase) * 9.0 if absf(velocity.x) > 10 else 0.0
	if not is_on_floor():
		swing = 8.0
	for s: float in [-1.0, 1.0]:   # legs and slippers
		var foot := Vector2(swing * s + s * 3, -3 - maxf(0, swing * s) * 0.4)
		draw_line(Vector2(s * 3, -16), foot, skin, 5)
		if s < 0 or has_slipper:
			draw_rect(Rect2(foot + Vector2(-4, 0), Vector2(11, 3)), Color("f6c945"))
	draw_line(Vector2(-4, -27), Vector2(-7 - swing * 0.6, -18), skin, 4)
	draw_rect(Rect2(-8, -20, 16, 8), Color("2456a6"))
	draw_rect(Rect2(-8, -31, 16, 13), Color("d8332e"))
	draw_circle(Vector2(1, -25), 3, Color("f6c945"))
	draw_line(Vector2(5, -28), Vector2(9 + swing * 0.6, -19), skin, 4)
	draw_circle(Vector2(1, -39), 9, skin)
	draw_circle(Vector2(-1, -43), 8, Color("1d1512"))
	draw_rect(Rect2(-8, -42, 5, 7), Color("1d1512"))
	draw_rect(Rect2(-2, -42, 11, 5), skin)
	draw_circle(Vector2(6, -39), 1.7, Color("1d1512"))
	draw_line(Vector2(4, -34.5), Vector2(8, -35), Color("6b2f1c"), 1.5)
