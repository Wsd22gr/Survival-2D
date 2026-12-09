extends StaticBody2D
class_name BuildBlock

var item_id := "wood_block"


func setup(id: String) -> void:
	item_id = id
	collision_layer = 1
	collision_mask = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(Game.TILE, Game.TILE)
	shape.shape = rect
	add_child(shape)


func _draw() -> void:
	var color: Color = Game.item_def(item_id).color
	draw_rect(Rect2(-8, -8, 16, 16), color)
	draw_rect(Rect2(-7, -7, 14, 14), color.lightened(0.12), false, 1.0)
	if item_id == "wood_block":
		draw_line(Vector2(-6, -2), Vector2(6, -2), color.darkened(0.18), 1.0)
		draw_line(Vector2(-6, 3), Vector2(6, 3), color.darkened(0.18), 1.0)
	elif item_id == "mossy_block":
		draw_line(Vector2(-5, -4), Vector2(4, -4), color.lightened(0.2), 1.0)
		draw_circle(Vector2(-4, 3), 2.0, Color(0.45, 0.68, 0.34))
		draw_circle(Vector2(4, -1), 1.5, Color(0.38, 0.61, 0.28))
	else:
		draw_line(Vector2(-5, -4), Vector2(4, -4), color.lightened(0.2), 1.0)
