extends StaticBody2D
class_name WorldChunk

var index: int = 0
var heights: PackedFloat32Array = PackedFloat32Array()


func build(chunk_index: int) -> void:
	index = chunk_index
	position = Vector2(chunk_index * Game.CHUNK_TILES * Game.TILE, 0)
	heights.resize(Game.CHUNK_TILES + 1)
	for i in range(Game.CHUNK_TILES + 1):
		var wt := chunk_index * Game.CHUNK_TILES + i
		heights[i] = Game.ground_height(wt)
	_build_collision()
	z_index = -2
	queue_redraw()


func _build_collision() -> void:
	var poly := CollisionPolygon2D.new()
	var pts := PackedVector2Array()
	var w := Game.CHUNK_TILES * Game.TILE
	for i in range(Game.CHUNK_TILES + 1):
		pts.append(Vector2(i * Game.TILE, heights[i]))
	pts.append(Vector2(w, 1400))
	pts.append(Vector2(0, 1400))
	poly.polygon = pts
	add_child(poly)
	_build_ledge()


func _ledge_data() -> Array[Dictionary]:
	var rng := Game.rng_for_chunk(index + 9107)
	var platforms: Array[Dictionary] = []
	var lower_height := rng.randf_range(62.0, 78.0)
	for level in range(2):
		var center_tile := rng.randi_range(5, 12) if level == 0 else rng.randi_range(20, 27)
		var world_tile := index * Game.CHUNK_TILES + center_tile
		var ground := Game.ground_height(world_tile)
		var height_above_ground := lower_height if level == 0 else lower_height + rng.randf_range(58.0, 70.0)
		platforms.append({
			"x": float(center_tile * Game.TILE + Game.TILE * 0.5),
			"y": ground - height_above_ground,
			"width": float(rng.randi_range(5, 7) * Game.TILE),
		})
	return platforms


func _build_ledge() -> void:
	for data in _ledge_data():
		var ledge := StaticBody2D.new()
		ledge.position = Vector2(data.x, data.y)
		ledge.collision_layer = 1
		ledge.collision_mask = 2
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(data.width, 10.0)
		shape.shape = rect
		ledge.add_child(shape)
		add_child(ledge)


func _draw() -> void:
	var w := Game.CHUNK_TILES
	for i in range(w):
		var x0 := i * Game.TILE
		var y0: float = heights[i]
		var y1: float = heights[mini(i + 1, w)]
		var top: float = minf(y0, y1)
		var world_tile := index * w + i
		var colors: Dictionary = Game.biome_colors(Game.biome_at(world_tile))
		var dirt: Color = colors["dirt"]
		var stone: Color = colors["stone"]
		var grass: Color = colors["grass"]
		var texture_shift := 0.025 if posmod(world_tile, 2) == 0 else -0.025
		draw_rect(Rect2(x0, top + 18, Game.TILE, 1400 - top - 18), stone.darkened(0.14))
		draw_rect(Rect2(x0, top, Game.TILE, 18), dirt.lightened(texture_shift))
		draw_rect(Rect2(x0, top, Game.TILE, 5), grass)
		draw_line(Vector2(x0, top + 7), Vector2(x0 + Game.TILE, top + 7), dirt.lightened(0.16), 1.0)
		if posmod(world_tile + Game.seed_value, 7) == 0:
			draw_rect(Rect2(x0 + 4, top + 34, 3, 5), stone.lightened(0.2))
			draw_rect(Rect2(x0 + 10, top + 58, 4, 3), dirt.lightened(0.18))
	for i in range(w):
		var world_tile := index * w + i
		var x0 := i * Game.TILE
		var top := minf(heights[i], heights[mini(i + 1, w)])
		_draw_biome_detail(world_tile, x0, top, Game.biome_at(world_tile))
	for ledge in _ledge_data():
		var x := float(ledge.x)
		var y := float(ledge.y)
		var width := float(ledge.width)
		var biome := Game.biome_at(index * Game.CHUNK_TILES + int(x / Game.TILE))
		var colors: Dictionary = Game.biome_colors(biome)
		var stone: Color = colors.stone
		draw_rect(Rect2(x - width * 0.5, y - 5.0, width, 10.0), stone.darkened(0.18))
		draw_rect(Rect2(x - width * 0.5, y - 5.0, width, 3.0), stone.lightened(0.12))
		for seam in range(1, int(width / 24.0)):
			var seam_x := x - width * 0.5 + seam * 24.0
			draw_line(Vector2(seam_x, y - 2.0), Vector2(seam_x + 4.0, y + 4.0), stone.darkened(0.28), 1.0)
	if index == 0:
		draw_rect(Rect2(8, heights[1] - 52, 6, 52), Color(0.9, 0.2, 0.2))
		draw_rect(Rect2(8, heights[1] - 52, 28, 16), Color(0.85, 0.15, 0.15))


func _draw_biome_detail(world_tile: int, x: float, top: float, biome: String) -> void:
	var cadence := posmod(world_tile + Game.seed_value, 37)
	match biome:
		"cherry_samurai":
			var blossom: Color = Game.biome_colors(biome).foliage
			if cadence == 0:
				var trunk := Color(0.30, 0.13, 0.19)
				draw_rect(Rect2(x + 6, top - 58, 5, 58), trunk)
				draw_line(Vector2(x + 8, top - 39), Vector2(x + 1, top - 54), trunk, 4.0)
				draw_line(Vector2(x + 9, top - 44), Vector2(x + 16, top - 58), trunk, 4.0)
				draw_circle(Vector2(x + 3, top - 61), 13.0, blossom.darkened(0.12))
				draw_circle(Vector2(x + 12, top - 68), 14.0, blossom)
				draw_circle(Vector2(x + 19, top - 59), 12.0, blossom.lightened(0.1))
				draw_circle(Vector2(x + 9, top - 59), 3.0, Color(1.0, 0.84, 0.65))
			elif cadence == 9:
				var gate := Color(0.48, 0.09, 0.13)
				draw_rect(Rect2(x + 1, top - 64, 5, 64), gate)
				draw_rect(Rect2(x + 11, top - 64, 5, 64), gate)
				draw_rect(Rect2(x - 5, top - 70, 27, 7), gate)
				draw_rect(Rect2(x - 2, top - 76, 21, 5), Color(0.79, 0.55, 0.22))
			else:
				draw_circle(Vector2(x + 4, top - 3), 1.5, blossom.lightened(0.2))
				draw_circle(Vector2(x + 13, top - 1), 1.2, blossom)
		"desert":
			if cadence == 0:
				draw_rect(Rect2(x + 6, top - 28, 5, 28), Color(0.25, 0.48, 0.25))
				draw_rect(Rect2(x + 2, top - 20, 5, 4), Color(0.25, 0.48, 0.25))
				draw_rect(Rect2(x + 11, top - 14, 5, 4), Color(0.25, 0.48, 0.25))
		"volcanic":
			if cadence == 0:
				draw_line(Vector2(x + 3, top + 26), Vector2(x + 8, top + 42), Color(0.88, 0.22, 0.08), 2.0)
				draw_line(Vector2(x + 8, top + 42), Vector2(x + 5, top + 55), Color(1.0, 0.47, 0.12), 1.0)
			elif cadence == 11:
				draw_circle(Vector2(x + 7, top - 3), 2.0, Color(0.96, 0.34, 0.12))
		"snow":
			if cadence == 0:
				var pine := Color(0.13, 0.34, 0.34)
				draw_colored_polygon(PackedVector2Array([Vector2(x + 8, top - 58), Vector2(x - 1, top - 36), Vector2(x + 17, top - 36)]), pine)
				draw_colored_polygon(PackedVector2Array([Vector2(x + 8, top - 43), Vector2(x - 2, top - 20), Vector2(x + 18, top - 20)]), pine.lightened(0.08))
				draw_rect(Rect2(x + 6, top - 20, 4, 20), Color(0.35, 0.24, 0.16))
		"swamp":
			if cadence == 0:
				draw_rect(Rect2(x + 5, top - 24, 2, 24), Color(0.55, 0.62, 0.31))
				draw_rect(Rect2(x + 11, top - 18, 2, 18), Color(0.43, 0.55, 0.28))
		"plains":
			if cadence == 0:
				draw_line(Vector2(x + 8, top), Vector2(x + 8, top - 9), Color(0.24, 0.48, 0.22), 2.0)
				draw_circle(Vector2(x + 8, top - 10), 3.0, Color(0.98, 0.79, 0.25))
		"forest":
			if cadence == 0:
				var canopy := Color(0.12, 0.38, 0.19)
				draw_rect(Rect2(x + 6, top - 43, 5, 43), Color(0.31, 0.18, 0.10))
				draw_circle(Vector2(x + 8, top - 49), 13.0, canopy)
				draw_circle(Vector2(x + 2, top - 43), 9.0, canopy.lightened(0.12))
