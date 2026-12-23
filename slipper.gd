extends Node2D
## Boomerang tsinelas: flies out, then homes back to the player.
var player: Node2D
var dir := 1.0
var age := 0.0
var struck := []   # enemies already hit by this throw

func _physics_process(delta: float) -> void:
	age += delta
	if age < 0.38:
		position.x += dir * 560 * delta
	else:
		position = position.move_toward(player.position + Vector2(0, -22), 700 * delta)
		if position.distance_to(player.position + Vector2(0, -22)) < 14:
			player.has_slipper = true
			queue_free()
	rotation += dir * 22 * delta

func rect() -> Rect2:
	return Rect2(position - Vector2(12, 12), Vector2(24, 24))

func _draw() -> void:
	draw_circle(Vector2(-6, 0), 6, Color("f6c945"))
	draw_circle(Vector2(7, 0), 7, Color("f6c945"))
	draw_rect(Rect2(-6, -6, 13, 12), Color("f6c945"))
	draw_polyline([Vector2(-2, -6), Vector2(9, 0), Vector2(-2, 6)], Color("d8332e"), 3)
