extends Area2D
class_name LootDrop

var item_id := "wood"
var count := 1
var ent_ref: Dictionary = {}
var icon_root: Node2D


func setup(id: String, n: int, ent: Dictionary = {}) -> void:
	item_id = id
	count = n
	ent_ref = ent
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	var cs := CollisionShape2D.new()
	var r := CircleShape2D.new()
	r.radius = 10
	cs.shape = r
	add_child(cs)
	icon_root = Node2D.new()
	add_child(icon_root)
	var aura := Polygon2D.new()
	aura.polygon = _circle_points(13.0, 12)
	aura.color = Color(Game.item_def(id).color, 0.18)
	icon_root.add_child(aura)
	var icon := Polygon2D.new()
	icon.polygon = _icon_points(id)
	icon.color = Game.item_def(id).color
	icon_root.add_child(icon)
	var glint := ColorRect.new()
	glint.size = Vector2(3, 3)
	glint.position = Vector2(-3, -5)
	glint.color = Game.item_def(id).color.lightened(0.62)
	icon_root.add_child(glint)
	if id in ["crystal_shard", "moonstone", "dragon_scale", "ancient_coin"]:
		var sparkle := Polygon2D.new()
		sparkle.polygon = PackedVector2Array([
			Vector2(0, -5), Vector2(1.5, -1.5), Vector2(5, 0),
			Vector2(1.5, 1.5), Vector2(0, 5), Vector2(-1.5, 1.5),
			Vector2(-5, 0), Vector2(-1.5, -1.5),
		])
		sparkle.position = Vector2(9, -8)
		sparkle.color = Color(0.95, 0.9, 0.66, 0.82)
		icon_root.add_child(sparkle)
	body_entered.connect(_on_body)


func _process(_delta: float) -> void:
	if icon_root:
		icon_root.position.y = sin(Time.get_ticks_msec() * 0.004 + float(get_instance_id() % 100)) * 2.0
		icon_root.rotation = sin(Time.get_ticks_msec() * 0.002 + float(get_instance_id() % 50)) * 0.08


func _on_body(body: Node) -> void:
	if body.is_in_group("player") and not bool(ent_ref.get("collected", false)):
		if not Game.add_item(item_id, count):
			return
		if not ent_ref.is_empty():
			ent_ref.collected = true
		Game.play_tone(880.0, 0.06)
		Game.log_message.emit("+ %s x%d" % [Game.item_def(item_id).name, count])
		Game.save_current_game()
		queue_free()


func _icon_points(id: String) -> PackedVector2Array:
	match id:
		"ancient_coin":
			return _circle_points(6.0, 10)
		"moonstone":
			return PackedVector2Array([
				Vector2(0, -9), Vector2(6, -3), Vector2(4, 5),
				Vector2(0, 8), Vector2(-5, 4), Vector2(-6, -4),
			])
		"herb", "glow_mushroom":
			return PackedVector2Array([
				Vector2(0, 7), Vector2(-4, 2), Vector2(-5, -3),
				Vector2(-1, -6), Vector2(2, -2), Vector2(6, -5),
				Vector2(5, 1), Vector2(2, 4),
			])
		"berries":
			return PackedVector2Array([
				Vector2(-7, -2), Vector2(-4, -6), Vector2(1, -5),
				Vector2(6, -2), Vector2(6, 3), Vector2(2, 7),
				Vector2(-4, 6), Vector2(-7, 2),
			])
		"cactus_fruit":
			return PackedVector2Array([
				Vector2(-6, -5), Vector2(0, -8), Vector2(6, -4),
				Vector2(7, 3), Vector2(2, 7), Vector2(-4, 6), Vector2(-7, 1),
			])
		"mushroom_stew":
			return PackedVector2Array([
				Vector2(-8, -3), Vector2(8, -3), Vector2(6, 5),
				Vector2(3, 8), Vector2(-4, 8), Vector2(-7, 5),
			])
	return PackedVector2Array([
		Vector2(0, -8), Vector2(6, -3), Vector2(5, 4),
		Vector2(0, 8), Vector2(-6, 4), Vector2(-5, -3),
	])


func _circle_points(radius: float, steps: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(steps):
		var angle := TAU * float(index) / float(steps)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points
