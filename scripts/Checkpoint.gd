extends Area2D
class_name Checkpoint

var active := false
var flame: Polygon2D


func _ready() -> void:
	add_to_group("checkpoints")
	collision_layer = 8
	collision_mask = 0
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30, 44)
	cs.shape = shape
	cs.position = Vector2(0, -22)
	add_child(cs)

	var log := Polygon2D.new()
	log.polygon = PackedVector2Array([Vector2(-12, -6), Vector2(12, -6), Vector2(9, 0), Vector2(-9, 0)])
	log.color = Color(0.28, 0.16, 0.1)
	add_child(log)
	var glow := Polygon2D.new()
	glow.polygon = PackedVector2Array([Vector2(-9, -5), Vector2(-5, -12), Vector2(5, -12), Vector2(9, -5)])
	glow.color = Color(0.95, 0.39, 0.12, 0.5)
	add_child(glow)
	flame = Polygon2D.new()
	flame.polygon = PackedVector2Array([Vector2(-5, -8), Vector2(-4, -18), Vector2(0, -27), Vector2(3, -18), Vector2(6, -8)])
	flame.color = Color(1.0, 0.72, 0.23)
	add_child(flame)
	_update_active_visual()


func _process(_delta: float) -> void:
	flame.scale.y = 0.9 + sin(Time.get_ticks_msec() * 0.012) * 0.12


func interact() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	Game.checkpoint_x = global_position.x
	Game.checkpoint_y = global_position.y - 28.0
	Game.player_x = player.global_position.x
	Game.player_y = player.global_position.y
	Game.save_game(Game.player_x, Game.player_y)
	for checkpoint in get_tree().get_nodes_in_group("checkpoints"):
		checkpoint._update_active_visual()
	Game.log_message.emit("Punkt kontrolny zapisany. Odpocznij przy ognisku.")


func _update_active_visual() -> void:
	active = absf(Game.checkpoint_x - global_position.x) < 8.0
	if flame:
		flame.color = Color(1.0, 0.83, 0.34) if active else Color(0.88, 0.38, 0.14)
