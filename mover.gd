extends AnimatableBody2D
## Moving platform, 128 px wide. Origin is the top left corner. skin: 0 jeepney, 1 kalabaw, 2 bangka.
var from_x := 0.0
var to_x := 0.0
var period := 6.0
var skin := 0
var t := 0.0

func _ready() -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(128, 12)
	shape.shape = box
	shape.position = Vector2(64, 6)
	shape.one_way_collision = true
	add_child(shape)

func _physics_process(delta: float) -> void:
	t += delta
	position.x = lerpf(from_x, to_x, 0.5 - 0.5 * cos(TAU * t / period))

func _draw() -> void:
	match skin:
		0:
			draw_rect(Rect2(0, 0, 128, 7), Color("e8e8ee"))
			draw_rect(Rect2(4, 7, 104, 34), Color("d8332e"))
			draw_rect(Rect2(104, 22, 24, 19), Color("c9ced8"))
			for i in 4:
				draw_rect(Rect2(10 + i * 23, 11, 18, 11), Color("bfe6ff"))
			draw_rect(Rect2(4, 26, 104, 4), Color("f6c945"))
			draw_rect(Rect2(4, 33, 104, 4), Color("2456a6"))
			draw_circle(Vector2(125, 28), 4, Color("fff3a8"))
			for x: float in [26.0, 102.0]:
				draw_circle(Vector2(x, 43), 10, Color("1c1c22"))
				draw_circle(Vector2(x, 43), 4, Color("c9ced8"))
		1:
			var hide := Color("4b4650")
			for x: float in [18.0, 32.0, 84.0, 98.0]:
				draw_rect(Rect2(x, 26, 9, 26), hide.darkened(0.15))
			draw_rect(Rect2(10, 3, 100, 32), hide)
			draw_circle(Vector2(12, 19), 16, hide)
			draw_circle(Vector2(112, 18), 14, hide)
			draw_rect(Rect2(112, 14, 18, 14), hide.lightened(0.1))
			draw_circle(Vector2(116, 14), 2.5, Color.WHITE)
			draw_arc(Vector2(106, -4), 13, -0.6, 2.2, 12, Color("d9d2c0"), 4)
			draw_rect(Rect2(22, 0, 74, 7), Color("d8332e"))
			draw_rect(Rect2(22, 5, 74, 3), Color("f6c945"))
		2:
			draw_colored_polygon([Vector2(-8, 0), Vector2(136, 0), Vector2(112, 20), Vector2(16, 20)], Color("8a5a34"))
			draw_rect(Rect2(-4, 0, 136, 5), Color("c98d54"))
			draw_line(Vector2(6, 26), Vector2(122, 26), Color("d9b36c"), 5)
			draw_line(Vector2(30, 4), Vector2(30, 26), Color("d9b36c"), 3)
			draw_line(Vector2(98, 4), Vector2(98, 26), Color("d9b36c"), 3)
