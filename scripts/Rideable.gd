extends Node2D

var kind := "dragon"
var animation_time := 0.0
var propeller_angle := 0.0


func setup(vehicle_kind: String) -> void:
	kind = vehicle_kind


func _process(delta: float) -> void:
	animation_time += delta
	propeller_angle = fposmod(propeller_angle + delta * 22.0, TAU)
	queue_redraw()


func _draw() -> void:
	if kind == "biplane":
		_draw_biplane()
	else:
		_draw_dragon()


func _draw_dragon() -> void:
	var scale_color := Color(0.58, 0.16, 0.11)
	var belly_color := Color(0.92, 0.52, 0.24)
	var flap := sin(animation_time * 7.0) * 7.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27, -17), Vector2(-43, -30 - flap), Vector2(-38, -9 - flap),
		Vector2(-24, -4), Vector2(-19, -10),
	]), scale_color.lightened(0.12))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9, -18), Vector2(-19, -31 + flap), Vector2(-15, -9 + flap),
		Vector2(-5, -4), Vector2(0, -11),
	]), scale_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-28, -10), Vector2(-18, -22), Vector2(8, -23),
		Vector2(24, -16), Vector2(19, -5), Vector2(-17, -4),
	]), scale_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, -8), Vector2(-6, -13), Vector2(16, -12),
		Vector2(12, -5), Vector2(-12, -4),
	]), belly_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(15, -18), Vector2(25, -27), Vector2(38, -24),
		Vector2(30, -15), Vector2(20, -12),
	]), scale_color.lightened(0.18))
	draw_colored_polygon(PackedVector2Array([
		Vector2(27, -23), Vector2(36, -21), Vector2(29, -17),
	]), belly_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(21, -25), Vector2(18, -31), Vector2(25, -26),
	]), Color(0.91, 0.78, 0.42))
	draw_circle(Vector2(30, -21), 1.5, Color(1.0, 0.86, 0.3))
	draw_line(Vector2(-18, -4), Vector2(-22, 1), scale_color.darkened(0.18), 3.0)
	draw_line(Vector2(8, -4), Vector2(11, 1), scale_color.darkened(0.18), 3.0)
	draw_line(Vector2(5, -20), Vector2(13, -20), Color(0.95, 0.75, 0.35), 2.0)
	draw_line(Vector2(2, -17), Vector2(16, -17), Color(0.34, 0.21, 0.13), 2.0)


func _draw_biplane() -> void:
	var wood := Color(0.67, 0.36, 0.16)
	var cloth := Color(0.91, 0.77, 0.49)
	var metal := Color(0.34, 0.4, 0.43)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-29, -9), Vector2(22, -9), Vector2(34, -5),
		Vector2(22, -1), Vector2(-29, -2),
	]), wood)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-19, -18), Vector2(13, -18), Vector2(21, -15),
		Vector2(15, -12), Vector2(-23, -12),
	]), cloth)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-20, -2), Vector2(14, -2), Vector2(22, 2),
		Vector2(15, 5), Vector2(-24, 4),
	]), cloth.darkened(0.06))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27, -9), Vector2(-34, -16), Vector2(-28, -15),
		Vector2(-20, -9), Vector2(-29, -3), Vector2(-35, -2),
	]), wood.darkened(0.1))
	draw_line(Vector2(-20, -12), Vector2(-16, -2), metal, 2.0)
	draw_line(Vector2(11, -12), Vector2(15, -2), metal, 2.0)
	draw_line(Vector2(31, -15), Vector2(31, 2), metal, 2.0)
	draw_circle(Vector2(31, -6), 2.0, Color(0.83, 0.75, 0.57))
	draw_circle(Vector2(0, -9), 4.0, Color(0.24, 0.33, 0.36))
	var propeller_end := Vector2(cos(propeller_angle), sin(propeller_angle)) * 12.0
	draw_line(Vector2(34, -5) - propeller_end, Vector2(34, -5) + propeller_end, metal, 2.0)
