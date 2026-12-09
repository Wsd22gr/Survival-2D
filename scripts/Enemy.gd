extends CharacterBody2D
class_name Enemy

signal died(enemy: Enemy, drops: Array, xp_amount: int)

var etype := "slime"
var max_hp := 30.0
var hp := 30.0
var power := 10
var damage := 8
var speed := 70.0
var xp_reward := 8
var is_boss := false
var boss_key := ""
var chunk_index := 0
var ent_ref: Dictionary = {}
var attack_cd := 0.0
var flash := 0.0
var facing := -1
var label: Label
var bar: ColorRect
var bar_bg: ColorRect
var vis: Node2D
var body: ColorRect
var walk_time := 0.0
var attack_tween: Tween
var wings: Array[Polygon2D] = []
var creature_tail: Line2D
var breath_cooldown := 0.0
var breath_visual: Node2D
var player_target: Node2D
var is_flashing := false
var status_effect := ""
var status_time := 0.0
var status_tick := 0.0


func setup(kind: String, cindex: int, ent: Dictionary, boss: bool) -> void:
	etype = kind
	chunk_index = cindex
	ent_ref = ent
	is_boss = boss
	boss_key = str(ent.get("boss_key", ""))
	collision_layer = 4
	collision_mask = 1
	_stats_from_type()
	_build()


func _ready() -> void:
	player_target = get_tree().get_first_node_in_group("player") as Node2D


func _stats_from_type() -> void:
	var dist := absi(chunk_index * Game.CHUNK_TILES)
	match etype:
		"slime":
			max_hp = 30 + dist / 360.0
			power = 10 + dist / 450
			damage = 8
			speed = 55
			xp_reward = 7
		"goblin":
			max_hp = 44 + dist / 250.0
			power = 17 + dist / 340
			damage = 11
			speed = 85
			xp_reward = 12
		"wolf":
			max_hp = 52 + dist / 225.0
			power = 22 + dist / 290
			damage = 14
			speed = 110
			xp_reward = 16
		"skeleton":
			max_hp = 68 + dist / 180.0
			power = 29 + dist / 235
			damage = 17
			speed = 80
			xp_reward = 20
		"brute":
			max_hp = 112 + dist / 145.0
			power = 39 + dist / 180
			damage = 22
			speed = 60
			xp_reward = 29
		"samurai":
			max_hp = 90 + dist / 200.0
			power = 31 + dist / 250
			damage = 18
			speed = 76
			xp_reward = 27
		"bat":
			max_hp = 32 + dist / 270.0
			power = 15 + dist / 360
			damage = 9
			speed = 92
			xp_reward = 10
		"boar":
			max_hp = 78 + dist / 215.0
			power = 25 + dist / 255
			damage = 18
			speed = 125
			xp_reward = 21
		"scorpion":
			max_hp = 62 + dist / 210.0
			power = 24 + dist / 255
			damage = 16
			speed = 72
			xp_reward = 19
		"wraith":
			max_hp = 60 + dist / 190.0
			power = 32 + dist / 200
			damage = 19
			speed = 88
			xp_reward = 25
		"dragon":
			max_hp = 180 + dist / 36.0
			power = 50 + dist / 80
			damage = 25
			speed = 62
			xp_reward = 55
		"boss":
			max_hp = 520 + dist / 36.0
			power = 95 + dist / 72
			damage = 34
			speed = 95
			xp_reward = 140
	hp = max_hp


func _build() -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	var w := 22.0 if not is_boss else 78.0
	var h := 22.0 if not is_boss else 100.0
	match etype:
		"slime":
			w = 24.0
			h = 19.0
		"goblin":
			w = 26.0
			h = 30.0
		"wolf", "boar", "scorpion":
			w = 34.0
			h = 25.0
		"skeleton", "samurai", "wraith":
			w = 27.0
			h = 36.0
		"brute":
			w = 38.0
			h = 38.0
		"dragon":
			w = 56.0
			h = 42.0
	rect.size = Vector2(w, h)
	shape.shape = rect
	shape.position = Vector2(0, -h * 0.5)
	add_child(shape)

	vis = Node2D.new()
	add_child(vis)
	var outline := ColorRect.new()
	outline.size = Vector2(w + 4.0, h + 4.0)
	outline.position = Vector2(-w * 0.5 - 2.0, -h - 2.0)
	outline.color = _color().darkened(0.48)
	vis.add_child(outline)
	body = ColorRect.new()
	body.name = "Body"
	body.size = Vector2(w, h)
	body.position = Vector2(-w * 0.5, -h)
	body.color = _color()
	vis.add_child(body)
	if is_boss:
		_build_boss_visual()
	elif etype == "samurai":
		_build_samurai_visual(h)
	elif etype == "dragon":
		_build_dragon_visual()
	else:
		_build_creature_visual(w, h)

	var hitbox := Area2D.new()
	hitbox.collision_layer = 4
	hitbox.collision_mask = 2
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = Vector2(w + 4, h)
	hs.shape = hr
	hs.position = Vector2(0, -h * 0.5)
	hitbox.add_child(hs)
	hitbox.body_entered.connect(_on_touch_player)
	add_child(hitbox)

	bar_bg = ColorRect.new()
	bar_bg.size = Vector2(36 if not is_boss else 96, 7)
	bar_bg.color = Color(0.1, 0.1, 0.1, 0.8)
	bar_bg.position = Vector2(-bar_bg.size.x * 0.5, -h - 24)
	add_child(bar_bg)
	bar = ColorRect.new()
	bar.size = bar_bg.size
	bar.color = Color(0.85, 0.15, 0.12)
	bar.position = bar_bg.position
	add_child(bar)
	label = Label.new()
	label.position = Vector2(-58 if is_boss else -28, -h - 44)
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(1, 0.92, 0.35))
	add_child(label)
	_refresh_bars()


func _build_boss_visual() -> void:
	var shoulder_left := ColorRect.new()
	shoulder_left.size = Vector2(22, 28)
	shoulder_left.position = Vector2(-48, -68)
	shoulder_left.color = Color(0.35, 0.045, 0.08)
	vis.add_child(shoulder_left)
	var shoulder_right := shoulder_left.duplicate() as ColorRect
	shoulder_right.position.x = 26
	vis.add_child(shoulder_right)
	var chest := ColorRect.new()
	chest.size = Vector2(54, 37)
	chest.position = Vector2(-27, -66)
	chest.color = Color(0.34, 0.055, 0.09)
	vis.add_child(chest)
	var chest_trim := ColorRect.new()
	chest_trim.size = Vector2(48, 5)
	chest_trim.position = Vector2(-24, -61)
	chest_trim.color = Color(0.91, 0.64, 0.22)
	vis.add_child(chest_trim)
	var sash := ColorRect.new()
	sash.size = Vector2(52, 5)
	sash.position = Vector2(-26, -40)
	sash.color = Color(0.87, 0.18, 0.15)
	vis.add_child(sash)
	var face := ColorRect.new()
	face.size = Vector2(38, 27)
	face.position = Vector2(-19, -96)
	face.color = Color(0.70, 0.28, 0.19)
	vis.add_child(face)
	var eyes := ColorRect.new()
	eyes.size = Vector2(30, 4)
	eyes.position = Vector2(-15, -84)
	eyes.color = Color(1.0, 0.78, 0.22)
	vis.add_child(eyes)
	_add_boss_polygon(PackedVector2Array([Vector2(-34, -96), Vector2(-25, -108), Vector2(-18, -96), Vector2(-24, -92)]), Color(0.95, 0.66, 0.18))
	_add_boss_polygon(PackedVector2Array([Vector2(34, -96), Vector2(25, -108), Vector2(18, -96), Vector2(24, -92)]), Color(0.95, 0.66, 0.18))
	var helmet := ColorRect.new()
	helmet.size = Vector2(58, 9)
	helmet.position = Vector2(-29, -104)
	helmet.color = Color(0.22, 0.035, 0.08)
	vis.add_child(helmet)
	var crest := ColorRect.new()
	crest.size = Vector2(20, 5)
	crest.position = Vector2(-10, -110)
	crest.color = Color(0.98, 0.68, 0.18)
	vis.add_child(crest)
	var katana := Line2D.new()
	katana.points = PackedVector2Array([Vector2(0, 0), Vector2(12, -30), Vector2(27, -62)])
	katana.position = Vector2(42, -38)
	katana.width = 5.0
	katana.default_color = Color(0.78, 0.91, 1.0)
	vis.add_child(katana)
	var hilt := Line2D.new()
	hilt.points = PackedVector2Array([Vector2(-5, 3), Vector2(6, -2)])
	hilt.position = Vector2(41, -38)
	hilt.width = 5.0
	hilt.default_color = Color(0.96, 0.69, 0.2)
	vis.add_child(hilt)


func _build_samurai_visual(body_height: float) -> void:
	var helmet := ColorRect.new()
	helmet.size = Vector2(30, 6)
	helmet.position = Vector2(-15, -body_height - 4)
	helmet.color = Color(0.25, 0.035, 0.07)
	vis.add_child(helmet)
	var crest := ColorRect.new()
	crest.size = Vector2(14, 3)
	crest.position = Vector2(-7, -body_height - 8)
	crest.color = Color(0.92, 0.62, 0.2)
	vis.add_child(crest)
	var katana := Line2D.new()
	katana.points = PackedVector2Array([Vector2(0, 0), Vector2(5, -15), Vector2(12, -28)])
	katana.position = Vector2(14, -18)
	katana.width = 2.5
	katana.default_color = Color(0.82, 0.9, 0.95)
	vis.add_child(katana)


func _add_boss_polygon(points: PackedVector2Array, tint: Color) -> void:
	var shape := Polygon2D.new()
	shape.polygon = points
	shape.color = tint
	vis.add_child(shape)


func _color() -> Color:
	match etype:
		"slime":
			return Color(0.35, 0.85, 0.3)
		"goblin":
			return Color(0.25, 0.55, 0.22)
		"wolf":
			return Color(0.45, 0.45, 0.5)
		"skeleton":
			return Color(0.9, 0.88, 0.8)
		"brute":
			return Color(0.55, 0.2, 0.18)
		"samurai":
			return Color(0.48, 0.08, 0.12)
		"bat":
			return Color(0.28, 0.22, 0.35)
		"boar":
			return Color(0.42, 0.25, 0.16)
		"scorpion":
			return Color(0.76, 0.43, 0.14)
		"wraith":
			return Color(0.48, 0.72, 0.77)
		"dragon":
			return Color(0.62, 0.16, 0.10)
		"boss":
			return Color(0.58, 0.06, 0.12)
	return Color.WHITE


func _physics_process(delta: float) -> void:
	if not is_inside_tree():
		return
	if not is_instance_valid(player_target):
		return
	var player := player_target
	if not is_boss and absf(player.global_position.x - global_position.x) > 900.0:
		return
	_tick_status_effect(delta)
	if hp <= 0.0:
		return
	if etype in ["bat", "wraith", "dragon"]:
		var hover_height := 62.0 if etype == "bat" else 88.0 if etype == "dragon" else 38.0
		velocity.y = clampf((player.global_position.y - hover_height) - global_position.y, -120.0, 120.0)
	elif not is_on_floor():
		velocity.y += 980.0 * delta
	var to_p: float = player.global_position.x - global_position.x
	var preferred_distance := 112.0 if etype == "dragon" else 8.0
	if absf(to_p) > preferred_distance:
		facing = 1 if to_p > 0.0 else -1
		var slow_factor := 0.58 if status_effect == "ice" and status_time > 0.0 else 1.0
		velocity.x = signf(to_p) * speed * slow_factor
	else:
		velocity.x = 0.0
	if etype in ["bat", "wraith"]:
		velocity.y += sin(Time.get_ticks_msec() * 0.004 + float(get_instance_id() % 100)) * 14.0
	elif is_on_wall() and is_on_floor():
		velocity.y = -320.0
	move_and_slide()
	walk_time += delta * (5.0 + absf(velocity.x) * 0.035)
	vis.position.y = sin(walk_time) * (2.0 if absf(velocity.x) > 5.0 else 0.8)
	vis.scale.x = float(facing)
	for i in wings.size():
		wings[i].rotation = sin(walk_time * 2.4) * 0.55 * (-1.0 if i == 0 else 1.0)
	if creature_tail:
		creature_tail.rotation = sin(walk_time * 1.7) * 0.18
	if etype == "dragon" and breath_cooldown <= 0.0 and absf(to_p) < 230.0 and absf(player.global_position.y - global_position.y) < 115.0:
		_breathe_fire(player)
	attack_cd = maxf(0.0, attack_cd - delta)
	breath_cooldown = maxf(0.0, breath_cooldown - delta)
	flash = maxf(0.0, flash - delta)
	if is_flashing and flash <= 0.0:
		body.color = _status_color()
		is_flashing = false
	if absf(global_position.x - player.global_position.x) < (48.0 if is_boss else 20.0) and absf(global_position.y - player.global_position.y) < 40.0:
		_hit_player()


func _hit_player() -> void:
	if attack_cd > 0.0:
		return
	attack_cd = 0.85 if is_boss else 1.05
	if attack_tween and attack_tween.is_valid():
		attack_tween.kill()
	vis.scale = Vector2(float(facing), 0.82)
	attack_tween = create_tween()
	attack_tween.tween_property(vis, "scale:y", 1.12, 0.09)
	attack_tween.tween_property(vis, "scale:y", 1.0, 0.12)
	Game.take_damage(float(damage) * (1.0 + power * 0.01))


func _on_touch_player(body: Node) -> void:
	if body.is_in_group("player"):
		_hit_player()


func hit(raw_damage: int, attacker_power: int, element: String = "") -> void:
	var dmg := maxf(1.0, float(raw_damage) * (1.0 + attacker_power * 0.015) - float(power) * 0.08)
	if element == "storm":
		dmg *= 1.2
	elif element == "shadow":
		dmg *= 1.12
	hp -= dmg
	flash = 0.12
	is_flashing = true
	body.color = Color.WHITE
	_apply_element(element)
	if element == "shadow":
		Game.heal(2.0)
	_refresh_bars()
	if hp <= 0.0:
		_die()


func _apply_element(element: String) -> void:
	match element:
		"fire", "poison", "ice":
			status_effect = element
			status_time = maxf(status_time, 3.2 if element == "fire" else 3.8 if element == "poison" else 2.4)
			body.color = _status_color()
		"storm":
			body.color = Color(1.0, 0.94, 0.48)
		"shadow":
			body.color = Color(0.73, 0.48, 0.95)


func _tick_status_effect(delta: float) -> void:
	if status_time <= 0.0:
		return
	status_time = maxf(0.0, status_time - delta)
	if status_effect in ["fire", "poison"]:
		status_tick -= delta
		if status_tick <= 0.0:
			status_tick = 0.8 if status_effect == "fire" else 0.95
			hp -= 5.0 if status_effect == "fire" else 4.0
			_refresh_bars()
			if hp <= 0.0:
				_die()
				return
	if status_time <= 0.0:
		status_effect = ""
		if not is_flashing:
			body.color = _status_color()


func _status_color() -> Color:
	match status_effect:
		"fire":
			return Color(1.0, 0.53, 0.2)
		"poison":
			return Color(0.65, 0.95, 0.3)
		"ice":
			return Color(0.62, 0.91, 1.0)
	return _color()


func _refresh_bars() -> void:
	if label:
		label.text = "ONI SHOGUN · MOC %d" % power if is_boss else "MOC %d" % power
	if bar and bar_bg:
		var t := clampf(hp / max_hp, 0.0, 1.0)
		bar.size.x = bar_bg.size.x * t


func _die() -> void:
	if ent_ref.has("alive"):
		ent_ref.alive = false
	var drops := _roll_drops()
	died.emit(self, drops, xp_reward)
	queue_free()


func persist() -> void:
	pass


func _roll_drops() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var out: Array = []
	if etype == "samurai":
		out.append({"id": "sakura_petal", "count": rng.randi_range(1, 2)})
	match etype:
		"slime":
			if rng.randf() < 0.7:
				out.append({"id": "herb", "count": rng.randi_range(1, 2)})
			if rng.randf() < 0.4:
				out.append({"id": "water", "count": 1})
		"goblin":
			out.append({"id": "wood", "count": rng.randi_range(1, 3)})
			if rng.randf() < 0.5:
				out.append({"id": "iron", "count": 1})
			if rng.randf() < 0.25:
				out.append({"id": "wood_sword", "count": 1})
		"wolf":
			out.append({"id": "leather", "count": rng.randi_range(1, 3)})
			out.append({"id": "meat", "count": rng.randi_range(1, 2)})
		"skeleton":
			out.append({"id": "iron", "count": rng.randi_range(1, 3)})
			if rng.randf() < 0.3:
				out.append({"id": "bow", "count": 1})
			if rng.randf() < 0.2:
				out.append({"id": "iron_sword", "count": 1})
		"brute":
			out.append({"id": "iron", "count": rng.randi_range(2, 5)})
			out.append({"id": "stone", "count": rng.randi_range(2, 4)})
			if rng.randf() < 0.2:
				out.append({"id": "iron_armor", "count": 1})
		"samurai":
			out.append({"id": "iron", "count": rng.randi_range(1, 3)})
			out.append({"id": "leather", "count": rng.randi_range(1, 2)})
			if rng.randf() < 0.42:
				out.append({"id": "iron_sword", "count": 1})
			if rng.randf() < 0.4:
				out.append({"id": "sakura_katana", "count": 1})
			if rng.randf() < 0.18:
				out.append({"id": "ronin_armor", "count": 1})
		"bat":
			out.append({"id": "leather", "count": 1})
			if rng.randf() < 0.35:
				out.append({"id": "herb", "count": 1})
			if rng.randf() < 0.18:
				out.append({"id": "storm_essence", "count": 1})
		"boar":
			out.append({"id": "meat", "count": rng.randi_range(2, 4)})
			out.append({"id": "leather", "count": rng.randi_range(1, 2)})
		"scorpion":
			out.append({"id": "stone", "count": rng.randi_range(1, 3)})
			if rng.randf() < 0.35:
				out.append({"id": "venom_sac", "count": 1})
			if rng.randf() < 0.35:
				out.append({"id": "crystal_shard", "count": 1})
			if rng.randf() < 0.12:
				out.append({"id": "moonstone", "count": 1})
			if rng.randf() < 0.35:
				out.append({"id": "potion", "count": 1})
		"wraith":
			out.append({"id": "herb", "count": rng.randi_range(1, 2)})
			out.append({"id": "iron", "count": rng.randi_range(1, 3)})
			if rng.randf() < 0.4:
				out.append({"id": "crystal_shard", "count": 1})
			if rng.randf() < 0.18:
				out.append({"id": "moonstone", "count": 1})
			if rng.randf() < 0.25:
				out.append({"id": "shadow_essence", "count": 1})
			if rng.randf() < 0.16:
				out.append({"id": "frost_heart", "count": 1})
		"dragon":
			out.append({"id": "dragon_scale", "count": rng.randi_range(1, 3)})
			out.append({"id": "meat", "count": rng.randi_range(2, 4)})
			if rng.randf() < 0.35:
				out.append({"id": "fire_core", "count": 1})
		"boss":
			out.append({"id": "boss_blade", "count": 1})
			out.append({"id": "potion", "count": 3})
			out.append({"id": "iron", "count": 12})
			out.append({"id": "steel_armor", "count": 1})
	if rng.randf() < 0.15:
		out.append({"id": "stone", "count": rng.randi_range(1, 2)})
	return out


func _breathe_fire(player: Node2D) -> void:
	breath_cooldown = 3.2
	if breath_visual:
		breath_visual.visible = true
		breath_visual.scale = Vector2(0.72, 0.82)
		var flame_tween := create_tween()
		flame_tween.tween_property(breath_visual, "scale", Vector2.ONE, 0.12)
		flame_tween.tween_interval(0.3)
		flame_tween.tween_callback(func() -> void:
			if is_instance_valid(breath_visual):
				breath_visual.visible = false
		)
	if absf(player.global_position.x - global_position.x) < 190.0:
		Game.take_damage(float(damage) * 1.15)


func _build_dragon_visual() -> void:
	var wing_near := Polygon2D.new()
	wing_near.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(-10, -18), Vector2(-37, -31),
		Vector2(-31, -8), Vector2(-17, 7),
	])
	wing_near.position = Vector2(-13, -28)
	wing_near.color = Color(0.36, 0.075, 0.055)
	vis.add_child(wing_near)
	wings.append(wing_near)
	var wing_far := Polygon2D.new()
	wing_far.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(10, -18), Vector2(37, -31),
		Vector2(31, -8), Vector2(17, 7),
	])
	wing_far.position = Vector2(13, -28)
	wing_far.color = Color(0.78, 0.22, 0.10)
	vis.add_child(wing_far)
	wings.append(wing_far)

	creature_tail = Line2D.new()
	creature_tail.points = PackedVector2Array([
		Vector2(-19, -12), Vector2(-32, -6), Vector2(-45, -13), Vector2(-53, -7),
	])
	creature_tail.width = 6.0
	creature_tail.default_color = Color(0.43, 0.09, 0.055)
	vis.add_child(creature_tail)
	var tail_spike := Polygon2D.new()
	tail_spike.polygon = PackedVector2Array([Vector2(0, 0), Vector2(-10, -4), Vector2(-5, 5)])
	tail_spike.position = Vector2(-52, -7)
	tail_spike.color = Color(0.88, 0.35, 0.12)
	vis.add_child(tail_spike)

	for side in [-1, 1]:
		var horn := Polygon2D.new()
		horn.polygon = PackedVector2Array([Vector2(0, 0), Vector2(side * 4, -11), Vector2(side * 8, -3)])
		horn.position = Vector2(side * 17, -38)
		horn.color = Color(0.87, 0.55, 0.24)
		vis.add_child(horn)
		var leg := Polygon2D.new()
		leg.polygon = PackedVector2Array([
			Vector2(-4, -13), Vector2(4, -13), Vector2(6, -2),
			Vector2(3, 0), Vector2(-5, 0),
		])
		leg.position = Vector2(side * 14, -3)
		leg.color = Color(0.38, 0.075, 0.05)
		vis.add_child(leg)
	var muzzle := Polygon2D.new()
	muzzle.polygon = PackedVector2Array([
		Vector2(15, -33), Vector2(28, -29), Vector2(25, -22),
		Vector2(14, -23), Vector2(9, -28),
	])
	muzzle.color = Color(0.72, 0.23, 0.11)
	vis.add_child(muzzle)
	var eye := ColorRect.new()
	eye.size = Vector2(4, 3)
	eye.position = Vector2(13, -34)
	eye.color = Color(1.0, 0.84, 0.2)
	vis.add_child(eye)
	for spike_index in range(4):
		var spike := Polygon2D.new()
		spike.polygon = PackedVector2Array([Vector2(0, 0), Vector2(4, -8), Vector2(8, 0)])
		spike.position = Vector2(-10.0 + spike_index * 7.0, -41)
		spike.color = Color(0.86, 0.35, 0.12)
		vis.add_child(spike)

	breath_visual = Node2D.new()
	breath_visual.position = Vector2(24, -25)
	breath_visual.visible = false
	var flame_core := Polygon2D.new()
	flame_core.polygon = PackedVector2Array([
		Vector2(0, -4), Vector2(28, -10), Vector2(63, 0),
		Vector2(36, 10), Vector2(7, 5),
	])
	flame_core.color = Color(1.0, 0.28, 0.035, 0.84)
	breath_visual.add_child(flame_core)
	var flame_light := Polygon2D.new()
	flame_light.polygon = PackedVector2Array([
		Vector2(4, -2), Vector2(27, -5), Vector2(48, 0),
		Vector2(26, 5), Vector2(8, 3),
	])
	flame_light.color = Color(1.0, 0.82, 0.22, 0.9)
	breath_visual.add_child(flame_light)
	vis.add_child(breath_visual)


func _build_creature_visual(width: float, height: float) -> void:
	match etype:
		"slime":
			var shine := Polygon2D.new()
			shine.polygon = PackedVector2Array([Vector2(-7, -height + 5), Vector2(-2, -height + 2), Vector2(0, -height + 7)])
			shine.color = Color(0.82, 1.0, 0.67, 0.85)
			vis.add_child(shine)
			var bubble := Polygon2D.new()
			bubble.polygon = _circle_points(2.5, 7)
			bubble.position = Vector2(width * 0.25, -height * 0.7)
			bubble.color = Color(0.72, 1.0, 0.55, 0.7)
			vis.add_child(bubble)
		"goblin":
			for side in [-1, 1]:
				var ear := Polygon2D.new()
				ear.polygon = PackedVector2Array([Vector2(0, 0), Vector2(side * 10, -4), Vector2(side * 7, 5)])
				ear.position = Vector2(side * width * 0.38, -height + 12)
				ear.color = _color().lightened(0.16)
				vis.add_child(ear)
			var vest := Polygon2D.new()
			vest.polygon = PackedVector2Array([Vector2(-width * 0.36, -height * 0.58), Vector2(0, -height * 0.72), Vector2(width * 0.36, -height * 0.58), Vector2(width * 0.28, -5), Vector2(-width * 0.28, -5)])
			vest.color = Color(0.34, 0.24, 0.12)
			vis.add_child(vest)
			var dagger := Line2D.new()
			dagger.points = PackedVector2Array([Vector2(0, 0), Vector2(5, -12), Vector2(9, -18)])
			dagger.position = Vector2(width * 0.42, -height * 0.2)
			dagger.width = 2.0
			dagger.default_color = Color(0.78, 0.82, 0.84)
			vis.add_child(dagger)
		"wolf":
			for side in [-1, 1]:
				var ear := Polygon2D.new()
				ear.polygon = PackedVector2Array([Vector2(0, 0), Vector2(2, -10), Vector2(8, -2)])
				ear.position = Vector2(side * 5, -height + 4)
				ear.color = _color().lightened(0.18)
				vis.add_child(ear)
			var muzzle := Polygon2D.new()
			muzzle.polygon = PackedVector2Array([Vector2(4, -height * 0.7), Vector2(15, -height * 0.62), Vector2(8, -height * 0.43), Vector2(0, -height * 0.55)])
			muzzle.color = Color(0.66, 0.64, 0.62)
			vis.add_child(muzzle)
			creature_tail = Line2D.new()
			creature_tail.points = PackedVector2Array([Vector2(-width * 0.35, -height * 0.54), Vector2(-width * 0.56, -height * 0.82), Vector2(-width * 0.72, -height * 0.65)])
			creature_tail.width = 4.0
			creature_tail.default_color = _color().darkened(0.14)
			vis.add_child(creature_tail)
		"skeleton":
			var spine := Line2D.new()
			spine.points = PackedVector2Array([Vector2(0, -height * 0.74), Vector2(0, -height * 0.2)])
			spine.width = 3.0
			spine.default_color = Color(0.76, 0.72, 0.62)
			vis.add_child(spine)
			for rib in range(3):
				var bone := Line2D.new()
				var y := -height * 0.65 + rib * 6.0
				bone.points = PackedVector2Array([Vector2(-7, y), Vector2(0, y + 2), Vector2(7, y)])
				bone.width = 2.0
				bone.default_color = Color(0.95, 0.91, 0.8)
				vis.add_child(bone)
			for side in [-1, 1]:
				var leg_bone := Line2D.new()
				leg_bone.points = PackedVector2Array([Vector2(0, -6), Vector2(side * 5, -2), Vector2(side * 6, 0)])
				leg_bone.width = 3.0
				leg_bone.default_color = Color(0.85, 0.82, 0.73)
				vis.add_child(leg_bone)
		"brute":
			for side in [-1, 1]:
				var plate := Polygon2D.new()
				plate.polygon = PackedVector2Array([Vector2(0, 0), Vector2(side * 13, -3), Vector2(side * 10, 7), Vector2(side * 2, 9)])
				plate.position = Vector2(side * width * 0.28, -height * 0.6)
				plate.color = Color(0.33, 0.16, 0.13)
				vis.add_child(plate)
				var horn := Polygon2D.new()
				horn.polygon = PackedVector2Array([Vector2(0, 0), Vector2(side * 7, -4), Vector2(side * 4, -12)])
				horn.position = Vector2(side * width * 0.3, -height + 8)
				horn.color = Color(0.82, 0.72, 0.53)
				vis.add_child(horn)
		"bat":
			for side in [-1, 1]:
				var wing := Polygon2D.new()
				wing.polygon = PackedVector2Array([
					Vector2(0, -height * 0.45), Vector2(side * 20, -height * 0.8),
					Vector2(side * 15, 0), Vector2(side * 8, -height * 0.2)
				])
				wing.color = _color().darkened(0.2)
				vis.add_child(wing)
				wings.append(wing)
		"boar":
			var snout := ColorRect.new()
			snout.size = Vector2(8, 7)
			snout.position = Vector2(width * 0.2, -height * 0.65)
			snout.color = Color(0.72, 0.43, 0.35)
			vis.add_child(snout)
			for side in [-1, 1]:
				var tusk := Polygon2D.new()
				tusk.polygon = PackedVector2Array([Vector2(0, 0), Vector2(6, -2), Vector2(3, -9)])
				tusk.position = Vector2(side * width * 0.4, -height * 0.15)
				tusk.color = Color(0.92, 0.82, 0.62)
				vis.add_child(tusk)
		"scorpion":
			creature_tail = Line2D.new()
			creature_tail.points = PackedVector2Array([Vector2(-width * 0.25, -height * 0.6), Vector2(-width * 0.45, -height), Vector2(-width * 0.65, -height * 0.75)])
			creature_tail.width = 3.0
			creature_tail.default_color = _color().lightened(0.2)
			vis.add_child(creature_tail)
			for side in [-1, 1]:
				var claw := Polygon2D.new()
				claw.polygon = PackedVector2Array([Vector2(0, 0), Vector2(side * 12, 0), Vector2(side * 15, -7), Vector2(side * 7, -4)])
				claw.position = Vector2(side * width * 0.25, -height * 0.35)
				claw.color = _color().darkened(0.15)
				vis.add_child(claw)
		"wraith":
			for offset in [-8.0, 0.0, 8.0]:
				var wisp := Polygon2D.new()
				wisp.polygon = PackedVector2Array([Vector2(0, 0), Vector2(4, 9), Vector2(8, 0)])
				wisp.position = Vector2(offset - 4.0, -2)
				wisp.color = _color().lightened(0.2)
				vis.add_child(wisp)
	if etype in ["bat", "wraith"]:
		body.modulate.a = 0.82
	var eyes := ColorRect.new()
	eyes.size = Vector2(7, 3)
	eyes.position = Vector2(2, -height + 5)
	eyes.color = Color(1.0, 0.84, 0.35) if etype in ["bat", "wraith", "scorpion", "skeleton"] else Color(0.95, 0.2, 0.12)
	vis.add_child(eyes)


func _circle_points(radius: float, steps: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(steps):
		var angle := TAU * float(i) / float(steps)
		points.append(Vector2(cos(angle) * radius, sin(angle) * radius))
	return points
