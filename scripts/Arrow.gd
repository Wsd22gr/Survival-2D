extends Area2D
class_name Arrow

var dir := 1
var dmg := 10
var powr := 10
var life := 1.6


func setup(facing: int, damage: int, attacker_power: int) -> void:
	dir = facing
	dmg = damage
	powr = attacker_power
	collision_layer = 0
	collision_mask = 4
	monitoring = true
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(26, 5)
	cs.shape = r
	add_child(cs)
	var vis := Node2D.new()
	vis.scale.x = float(dir)
	add_child(vis)
	var shaft := Line2D.new()
	shaft.points = PackedVector2Array([Vector2(-10, 0), Vector2(7, 0)])
	shaft.width = 2.2
	shaft.default_color = Color(0.62, 0.38, 0.19)
	vis.add_child(shaft)
	var head := Polygon2D.new()
	head.polygon = PackedVector2Array([Vector2(12, 0), Vector2(5, -4), Vector2(7, 0), Vector2(5, 4)])
	head.color = Color(0.78, 0.83, 0.86)
	vis.add_child(head)
	for feather_y in [-1.0, 1.0]:
		var feather := Line2D.new()
		feather.points = PackedVector2Array([Vector2(-9, 0), Vector2(-13, feather_y * 4.0)])
		feather.width = 1.5
		feather.default_color = Color(0.78, 0.24, 0.17)
		vis.add_child(feather)
	var glint := Line2D.new()
	glint.points = PackedVector2Array([Vector2(8, -1), Vector2(11, 0)])
	glint.width = 1.0
	glint.default_color = Color(0.98, 0.98, 0.86)
	vis.add_child(glint)
	body_entered.connect(_on_body)
	area_entered.connect(_on_area)


func _process(delta: float) -> void:
	position.x += dir * 420.0 * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _on_body(body: Node) -> void:
	if body is Enemy:
		body.hit(dmg, powr)
		queue_free()


func _on_area(area: Area2D) -> void:
	var p := area.get_parent()
	if p is Enemy:
		p.hit(dmg, powr)
		queue_free()
