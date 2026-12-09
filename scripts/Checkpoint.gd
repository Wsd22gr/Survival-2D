extends Area2D
class_name Checkpoint

var active := false
var flame: Polygon2D
var activation_tween: Tween
var chime: AudioStreamPlayer2D


func _ready() -> void:
	add_to_group("checkpoints")
	collision_layer = 8
	collision_mask = 2
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30, 44)
	cs.shape = shape
	cs.position = Vector2(0, -22)
	add_child(cs)
	body_entered.connect(_on_body_entered)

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
	var glow_light := PointLight2D.new()
	glow_light.texture = _make_light_texture()
	glow_light.texture_scale = 1.8
	glow_light.energy = 0.55
	glow_light.color = Color(1.0, 0.48, 0.16)
	glow_light.position = Vector2(0, -16)
	add_child(glow_light)
	chime = AudioStreamPlayer2D.new()
	chime.bus = "SFX"
	chime.stream = _make_chime()
	add_child(chime)
	_update_active_visual()


func _process(_delta: float) -> void:
	flame.scale.y = 0.9 + sin(Time.get_ticks_msec() * 0.012) * 0.12
	if not active:
		var player := get_tree().get_first_node_in_group("player")
		if player and absf(player.global_position.x - global_position.x) < 24.0 and absf(player.global_position.y - global_position.y) < 44.0:
			_activate()


func interact() -> void:
	_activate()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_activate()


func _activate() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	if absf(Game.checkpoint_x - global_position.x) < 8.0:
		return
	Game.checkpoint_x = global_position.x
	Game.checkpoint_y = global_position.y - 28.0
	Game.player_x = player.global_position.x
	Game.player_y = player.global_position.y
	var saved := Game.save_game(Game.player_x, Game.player_y, true)
	for checkpoint in get_tree().get_nodes_in_group("checkpoints"):
		checkpoint._update_active_visual()
	if saved:
		Game.log_message.emit("Punkt kontrolny aktywowany i zapisany.")
	else:
		Game.log_message.emit("Checkpoint aktywny, ale zapis gry się nie powiódł.")
	if chime:
		chime.play()
	if activation_tween and activation_tween.is_valid():
		activation_tween.kill()
	scale = Vector2.ONE
	activation_tween = create_tween()
	activation_tween.tween_property(self, "scale", Vector2(1.16, 1.16), 0.14)
	activation_tween.tween_property(self, "scale", Vector2.ONE, 0.24)


func _update_active_visual() -> void:
	active = absf(Game.checkpoint_x - global_position.x) < 8.0
	if flame:
		flame.color = Color(1.0, 0.83, 0.34) if active else Color(0.88, 0.38, 0.14)


func _make_light_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(1, 1, 1, 0.65), Color(1, 1, 1, 0)])
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 64
	texture.height = 64
	texture.fill = GradientTexture2D.FILL_RADIAL
	return texture


func _make_chime() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var samples := PackedByteArray()
	for i in range(3308):
		var time := float(i) / float(stream.mix_rate)
		var envelope := exp(-time * 7.0)
		var sample := int(12000.0 * envelope * sin(TAU * (720.0 - 180.0 * time) * time))
		samples.append(sample & 0xff)
		samples.append((sample >> 8) & 0xff)
	stream.data = samples
	return stream
