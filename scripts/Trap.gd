extends Area2D
class_name SpikeTrap

var chunk_index := 0
var ent_ref: Dictionary = {}
var damage := 16.0
var cd := 0.0
var spikes: Node2D


func setup(cindex: int, ent: Dictionary) -> void:
	chunk_index = cindex
	ent_ref = ent
	collision_layer = 16
	collision_mask = 2
	monitorable = true
	monitoring = true
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(24, 10)
	cs.shape = r
	cs.position = Vector2(0, -5)
	add_child(cs)
	spikes = Node2D.new()
	spikes.position.y = -7
	add_child(spikes)
	for i in range(4):
		var spike := Polygon2D.new()
		var x := -10.0 + i * 7.0
		spike.polygon = PackedVector2Array([Vector2(x, 0), Vector2(x + 5, 0), Vector2(x + 2.5, -9)])
		spike.color = Color(0.63, 0.68, 0.72)
		spikes.add_child(spike)
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	cd = maxf(0.0, cd - delta)


func _on_body(body: Node) -> void:
	if cd > 0.0:
		return
	if body.is_in_group("player"):
		cd = 0.8
		Game.take_damage(damage)
		Game.log_message.emit("Pułapka!")
		var tween := create_tween()
		tween.tween_property(spikes, "position:y", -2.0, 0.06)
		tween.tween_property(spikes, "position:y", -7.0, 0.18)


func persist() -> void:
	pass
