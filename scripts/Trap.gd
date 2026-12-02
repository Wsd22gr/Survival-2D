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
	var plate := ColorRect.new()
	plate.size = Vector2(30, 6)
	plate.position = Vector2(-15, -6)
	plate.color = Color(0.20, 0.19, 0.17)
	add_child(plate)
	var rim := ColorRect.new()
	rim.size = Vector2(28, 2)
	rim.position = Vector2(-14, -7)
	rim.color = Color(0.63, 0.45, 0.21)
	add_child(rim)
	for stripe_index in range(3):
		var stripe := Line2D.new()
		var stripe_x := -9.0 + stripe_index * 9.0
		stripe.points = PackedVector2Array([Vector2(stripe_x, -5), Vector2(stripe_x + 4, -1)])
		stripe.width = 2.0
		stripe.default_color = Color(0.82, 0.62, 0.24)
		add_child(stripe)
	spikes = Node2D.new()
	spikes.position.y = -7
	add_child(spikes)
	for i in range(4):
		var spike := Polygon2D.new()
		var x := -11.0 + i * 7.0
		spike.polygon = PackedVector2Array([Vector2(x, 0), Vector2(x + 5, 0), Vector2(x + 2.5, -9)])
		spike.color = Color(0.72, 0.76, 0.78)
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
