extends Node2D

var wheel_angle := 0.0


func _process(delta: float) -> void:
	var player := get_parent().get_parent() if get_parent() else null
	var speed := float(player.velocity.x) if player and player.get("velocity") != null else 0.0
	wheel_angle = fposmod(wheel_angle + speed * delta * 0.035, TAU)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-18, -13, 36, 8), Color(0.22, 0.25, 0.29))
	draw_rect(Rect2(-15, -17, 30, 5), Color(0.55, 0.30, 0.13))
	draw_line(Vector2(-14, -15), Vector2(14, -15), Color(0.82, 0.58, 0.28), 2.0)
	draw_line(Vector2(-16, -12), Vector2(-12, -3), Color(0.48, 0.53, 0.58), 2.0)
	draw_line(Vector2(16, -12), Vector2(12, -3), Color(0.48, 0.53, 0.58), 2.0)
	for wheel_x in [-11.0, 11.0]:
		var wheel_center := Vector2(wheel_x, -1.0)
		draw_circle(wheel_center, 5.0, Color(0.12, 0.14, 0.17))
		draw_arc(wheel_center, 4.0, 0.0, TAU, 12, Color(0.7, 0.73, 0.75), 1.2)
		var spoke := Vector2(cos(wheel_angle), sin(wheel_angle)) * 3.2
		draw_line(wheel_center - spoke, wheel_center + spoke, Color(0.78, 0.65, 0.42), 1.0)
	draw_rect(Rect2(-5, -12, 10, 2), Color(0.82, 0.67, 0.42))
