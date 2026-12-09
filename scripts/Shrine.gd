extends Area2D

var ent_ref: Dictionary = {}
var rune: Polygon2D
var pulse := 0.0


func setup(ent: Dictionary) -> void:
	ent_ref = ent
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(42, 48)
	shape.shape = rect
	shape.position = Vector2(0, -22)
	add_child(shape)

	var left_pillar := ColorRect.new()
	left_pillar.position = Vector2(-16, -40)
	left_pillar.size = Vector2(8, 40)
	left_pillar.color = Color(0.29, 0.31, 0.37)
	add_child(left_pillar)
	var right_pillar := left_pillar.duplicate() as ColorRect
	right_pillar.position.x = 8
	right_pillar.color = Color(0.38, 0.39, 0.45)
	add_child(right_pillar)
	var capstone := ColorRect.new()
	capstone.position = Vector2(-20, -45)
	capstone.size = Vector2(40, 8)
	capstone.color = Color(0.47, 0.45, 0.51)
	add_child(capstone)
	for band_y in [-30.0, -13.0]:
		var band := ColorRect.new()
		band.position = Vector2(-17, band_y)
		band.size = Vector2(34, 3)
		band.color = Color(0.72, 0.57, 0.86, 0.82)
		add_child(band)
	rune = Polygon2D.new()
	rune.polygon = PackedVector2Array([
		Vector2(0, -35), Vector2(7, -24), Vector2(0, -14),
		Vector2(-7, -24),
	])
	rune.color = Color(0.7, 0.55, 1.0, 0.92)
	add_child(rune)
	var base := ColorRect.new()
	base.position = Vector2(-22, -5)
	base.size = Vector2(44, 5)
	base.color = Color(0.23, 0.25, 0.3)
	add_child(base)


func _process(delta: float) -> void:
	pulse += delta
	if rune:
		rune.modulate.a = 0.68 + sin(pulse * 2.2) * 0.28


func interact() -> void:
	if bool(ent_ref.get("used", false)):
		return
	if not Game.add_item("moonstone", 1):
		Game.log_message.emit("Zwolnij miejsce w plecaku, aby odebrać dar kapliczki.")
		return
	ent_ref.used = true
	Game.add_xp(32)
	Game.heal(24.0)
	Game.play_tone(740.0, 0.22)
	Game.log_message.emit("Aktywowano pradawną kapliczkę: +32 XP i kamień księżycowy.")
	var glow := create_tween()
	glow.tween_property(rune, "scale", Vector2(1.7, 1.7), 0.18)
	glow.tween_property(rune, "scale", Vector2.ONE, 0.22)
	Game.save_current_game()
	queue_free()
