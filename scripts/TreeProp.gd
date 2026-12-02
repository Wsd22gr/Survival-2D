extends Node2D
class_name TreeProp

var canopy_root: Node2D
var sway_phase := 0.0
var sway_strength := 0.025


func _ready() -> void:
	var world_tile := int(floor(global_position.x / Game.TILE))
	var biome := Game.biome_at(world_tile)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([Game.seed_value, world_tile, "tree"])
	sway_phase = rng.randf_range(0.0, TAU)
	var height := rng.randf_range(42.0, 60.0)
	var bark := Color(0.33, 0.20, 0.12)
	if biome == "cherry_samurai":
		bark = Color(0.30, 0.13, 0.19)
	elif biome == "volcanic":
		bark = Color(0.19, 0.13, 0.12)

	var shadow := Polygon2D.new()
	shadow.polygon = _ellipse_points(13.0, 3.5, 10)
	shadow.position.y = -1.0
	shadow.color = Color(0.04, 0.06, 0.04, 0.24)
	add_child(shadow)

	match biome:
		"desert":
			_build_cactus()
		"snow":
			_build_pine(height, bark)
		"swamp", "volcanic":
			_build_dead_tree(height, bark, biome == "swamp")
		_:
			_build_broadleaf(height, bark, Game.biome_colors(biome).get("foliage", Color(0.16, 0.48, 0.2)), biome == "cherry_samurai", rng)


func _process(_delta: float) -> void:
	if canopy_root:
		canopy_root.rotation = sin(Time.get_ticks_msec() * 0.0014 + sway_phase) * sway_strength


func _build_broadleaf(height: float, bark: Color, foliage: Color, blossoms: bool, rng: RandomNumberGenerator) -> void:
	_add_trunk(height, bark)
	canopy_root = Node2D.new()
	canopy_root.position = Vector2(0, -height + 5.0)
	add_child(canopy_root)
	sway_strength = 0.035
	var leaf_color := Color(0.94, 0.48, 0.65) if blossoms else foliage
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		var radius := rng.randf_range(9.0, 14.0)
		var offset := Vector2(cos(angle) * 11.0, sin(angle) * 8.0)
		_add_leaf_cluster(canopy_root, offset, radius, leaf_color.darkened(0.08 if i % 2 == 0 else 0.0))
	_add_leaf_cluster(canopy_root, Vector2(-1, -6), 13.0, leaf_color.lightened(0.08))
	for i in range(4):
		var twig := Line2D.new()
		twig.points = PackedVector2Array([Vector2(0, 0), Vector2(-13 + i * 8, -16 - (i % 2) * 4)])
		twig.position.y = -height + 12.0
		twig.width = 3.0
		twig.default_color = bark.darkened(0.08)
		add_child(twig)
	if blossoms:
		for i in range(8):
			var petal := Polygon2D.new()
			petal.polygon = _ellipse_points(2.0, 1.4, 6)
			petal.position = Vector2(rng.randf_range(-18.0, 18.0), rng.randf_range(-18.0, 10.0))
			petal.color = Color(1.0, 0.82, 0.88)
			canopy_root.add_child(petal)
	elif rng.randf() < 0.5:
		for i in range(3):
			var fruit := Polygon2D.new()
			fruit.polygon = _ellipse_points(2.2, 2.8, 7)
			fruit.position = Vector2(rng.randf_range(-15.0, 15.0), rng.randf_range(-12.0, 10.0))
			fruit.color = Color(0.83, 0.24, 0.13)
			canopy_root.add_child(fruit)


func _build_pine(height: float, bark: Color) -> void:
	_add_trunk(height, bark)
	canopy_root = Node2D.new()
	canopy_root.position.y = -height + 12.0
	add_child(canopy_root)
	sway_strength = 0.018
	var pine := Color(0.11, 0.30, 0.28)
	for level in range(4):
		var y := float(level * 11)
		var half_width := 13.0 - level * 2.0
		var bough := Polygon2D.new()
		bough.polygon = PackedVector2Array([
			Vector2(0, y - 18), Vector2(-half_width, y + 5),
			Vector2(-half_width + 4, y + 3), Vector2(0, y + 8),
			Vector2(half_width - 4, y + 3), Vector2(half_width, y + 5),
		])
		bough.color = pine.lightened(float(level) * 0.035)
		canopy_root.add_child(bough)
		var snow_cap := Polygon2D.new()
		snow_cap.polygon = PackedVector2Array([
			Vector2(0, y - 17), Vector2(-half_width * 0.48, y - 7),
			Vector2(0, y - 10), Vector2(half_width * 0.38, y - 5),
		])
		snow_cap.color = Color(0.85, 0.92, 0.95, 0.86)
		canopy_root.add_child(snow_cap)


func _build_dead_tree(height: float, bark: Color, swamp: bool) -> void:
	_add_trunk(height, bark)
	var branch_color := bark.lightened(0.12)
	for side in [-1, 1]:
		var branch := Line2D.new()
		branch.points = PackedVector2Array([
			Vector2(0, -height * 0.58), Vector2(side * 8, -height * 0.76),
			Vector2(side * 15, -height * 0.72), Vector2(side * 21, -height * 0.89),
		])
		branch.width = 4.0
		branch.default_color = branch_color
		add_child(branch)
	if swamp:
		for x in [-12.0, 8.0, 16.0]:
			var moss := Line2D.new()
			moss.points = PackedVector2Array([Vector2(x, -height * 0.7), Vector2(x + 2.0, -height * 0.43), Vector2(x, -height * 0.37)])
			moss.width = 2.0
			moss.default_color = Color(0.48, 0.61, 0.29)
			add_child(moss)
	else:
		for x in [-11.0, 10.0]:
			var ember := Polygon2D.new()
			ember.polygon = _ellipse_points(2.0, 3.0, 6)
			ember.position = Vector2(x, -height * 0.56)
			ember.color = Color(0.95, 0.29, 0.08, 0.8)
			add_child(ember)


func _build_cactus() -> void:
	var green := Color(0.22, 0.43, 0.25)
	var cactus := Polygon2D.new()
	cactus.polygon = PackedVector2Array([
		Vector2(-5, 0), Vector2(-5, -29), Vector2(-10, -29),
		Vector2(-10, -39), Vector2(-5, -39), Vector2(-5, -33),
		Vector2(-2, -33), Vector2(-2, -51), Vector2(4, -51),
		Vector2(4, -24), Vector2(7, -24), Vector2(7, -31),
		Vector2(12, -31), Vector2(12, -21), Vector2(4, -17),
		Vector2(4, 0),
	])
	cactus.color = green
	add_child(cactus)
	for x in [-3.0, 3.0, 8.0]:
		var spine := Line2D.new()
		spine.points = PackedVector2Array([Vector2(x, -12), Vector2(x + 2.0, -14)])
		spine.width = 1.2
		spine.default_color = Color(0.85, 0.83, 0.65)
		add_child(spine)


func _add_trunk(height: float, bark: Color) -> void:
	var trunk := Polygon2D.new()
	trunk.polygon = PackedVector2Array([
		Vector2(-5, 0), Vector2(-4, -height), Vector2(3, -height - 2),
		Vector2(5, 0),
	])
	trunk.color = bark
	add_child(trunk)
	var highlight := Line2D.new()
	highlight.points = PackedVector2Array([Vector2(-1, -3), Vector2(-2, -height + 5)])
	highlight.width = 1.5
	highlight.default_color = bark.lightened(0.18)
	add_child(highlight)


func _add_leaf_cluster(parent: Node2D, offset: Vector2, radius: float, tint: Color) -> void:
	var leaf := Polygon2D.new()
	leaf.polygon = _ellipse_points(radius, radius * 0.78, 9)
	leaf.position = offset
	leaf.color = tint
	parent.add_child(leaf)


func _ellipse_points(width: float, height: float, steps: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(steps):
		var angle := TAU * float(i) / float(steps)
		points.append(Vector2(cos(angle) * width, sin(angle) * height))
	return points


func persist() -> void:
	pass
