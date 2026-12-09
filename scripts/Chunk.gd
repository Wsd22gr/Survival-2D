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
	_add_cave_lights()
	z_index = -2
	queue_redraw()


func _build_collision() -> void:
	var run_start := 0
	for i in range(Game.CHUNK_TILES):
		var world_tile := index * Game.CHUNK_TILES + i
		if not Game.cave_entrance_at(world_tile):
			continue
		if run_start < i:
			_add_terrain_bands(run_start, i)
		run_start = i + 1
	if run_start < Game.CHUNK_TILES:
		_add_terrain_bands(run_start, Game.CHUNK_TILES)
	_build_ledge()


func _add_terrain_bands(start_tile: int, end_tile: int) -> void:
	_add_terrain_band(start_tile, end_tile, 0, 1)
	_add_terrain_band(start_tile, end_tile, 2, 3)
	_add_terrain_band(start_tile, end_tile, 4, 5)


func _add_terrain_band(start_tile: int, end_tile: int, top_layer: int, bottom_layer: int) -> void:
	var points := PackedVector2Array()
	for i in range(start_tile, end_tile + 1):
		points.append(Vector2(i * Game.TILE, _terrain_boundary(i, top_layer)))
	for i in range(end_tile, start_tile - 1, -1):
		points.append(Vector2(i * Game.TILE, _terrain_boundary(i, bottom_layer)))
	var polygon := CollisionPolygon2D.new()
	polygon.polygon = points
	add_child(polygon)


func _terrain_boundary(tile_boundary: int, layer: int) -> float:
	var world_tile := index * Game.CHUNK_TILES + tile_boundary
	match layer:
		0:
			return heights[tile_boundary]
		1:
			return Game.cave_roof(world_tile, 0)
		2:
			return Game.cave_floor(world_tile, 0)
		3:
			return Game.cave_roof(world_tile, 1)
		4:
			return Game.cave_floor(world_tile, 1)
		_:
			return Game.WORLD_DEPTH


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
	for layer in range(2):
		var center_tile := rng.randi_range(5, Game.CHUNK_TILES - 6)
		var world_tile := index * Game.CHUNK_TILES + center_tile
		platforms.append({
			"x": float(center_tile * Game.TILE + Game.TILE * 0.5),
			"y": Game.cave_floor(world_tile, layer) - rng.randf_range(34.0, 42.0),
			"width": float(rng.randi_range(4, 6) * Game.TILE),
			"layer": layer + 1,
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
		if Game.cave_entrance_at(world_tile):
			draw_rect(Rect2(x0, top, Game.TILE, 1400.0 - top), Color(0.035, 0.045, 0.065))
			draw_line(Vector2(x0 + 1, top), Vector2(x0 + 1, 1400), stone.lightened(0.12), 2.0)
			draw_line(Vector2(x0 + Game.TILE - 1, top), Vector2(x0 + Game.TILE - 1, 1400), stone.darkened(0.28), 2.0)
			draw_rect(Rect2(x0 - 1, top - 4, Game.TILE + 2, 5), stone.lightened(0.18))
			draw_circle(Vector2(x0 + 8, top + 12), 5.0, Color(0.25, 0.68, 0.86, 0.28))
			draw_circle(Vector2(x0 + 8, top + 12), 2.0, Color(0.55, 0.88, 1.0, 0.82))
		else:
			var upper_roof := Game.cave_roof(world_tile, 0)
			var upper_floor := Game.cave_floor(world_tile, 0)
			var lower_roof := Game.cave_roof(world_tile, 1)
			var lower_floor := Game.cave_floor(world_tile, 1)
			draw_rect(Rect2(x0, top + 18, Game.TILE, upper_roof - top - 18), stone.darkened(0.14))
			draw_rect(Rect2(x0, top, Game.TILE, 18), dirt.lightened(texture_shift))
			draw_rect(Rect2(x0, top, Game.TILE, 5), grass)
			draw_line(Vector2(x0, top + 7), Vector2(x0 + Game.TILE, top + 7), dirt.lightened(0.16), 1.0)
			draw_rect(Rect2(x0, upper_floor, Game.TILE, lower_roof - upper_floor), stone.darkened(0.14))
			draw_rect(Rect2(x0, lower_floor, Game.TILE, 1400.0 - lower_floor), stone.darkened(0.14))
			if posmod(world_tile + Game.seed_value, 7) == 0:
				draw_rect(Rect2(x0 + 4, top + 34, 3, 5), stone.lightened(0.2))
				draw_rect(Rect2(x0 + 10, top + 58, 4, 3), dirt.lightened(0.18))
			if posmod(world_tile + Game.seed_value, 11) == 0:
				draw_line(Vector2(x0 + 3, top + 86), Vector2(x0 + 8, top + 91), stone.lightened(0.16), 1.0)
				draw_line(Vector2(x0 + 8, top + 91), Vector2(x0 + 12, top + 89), stone.lightened(0.16), 1.0)
			_draw_cave_details(world_tile, x0, stone, 0)
			_draw_cave_details(world_tile, x0, stone, 1)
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
		var cave_layer := int(ledge.get("layer", 0))
		var platform_color := stone if cave_layer == 0 else stone.darkened(0.12)
		draw_rect(Rect2(x - width * 0.5, y - 5.0, width, 10.0), platform_color.darkened(0.18))
		draw_rect(Rect2(x - width * 0.5, y - 5.0, width, 3.0), platform_color.lightened(0.12))
		for seam in range(1, int(width / 24.0)):
			var seam_x := x - width * 0.5 + seam * 24.0
			draw_line(Vector2(seam_x, y - 2.0), Vector2(seam_x + 4.0, y + 4.0), platform_color.darkened(0.28), 1.0)
	if index == 0:
		draw_rect(Rect2(8, heights[1] - 52, 6, 52), Color(0.9, 0.2, 0.2))
		draw_rect(Rect2(8, heights[1] - 52, 28, 16), Color(0.85, 0.15, 0.15))


func _draw_cave_details(world_tile: int, x: float, stone: Color, layer: int) -> void:
	var roof := Game.cave_roof(world_tile, layer)
	var floor := Game.cave_floor(world_tile, layer)
	var cadence := posmod(world_tile + Game.seed_value + layer * 19, 17)
	draw_rect(Rect2(x, roof, Game.TILE, 5), stone.darkened(0.24))
	draw_rect(Rect2(x, floor - 5, Game.TILE, 5), stone.lightened(0.08))
	if posmod(world_tile + layer * 7, 5) == 0:
		var rock_tint := stone.darkened(0.28)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 1, roof + 9), Vector2(x + 5, roof + 6),
			Vector2(x + 13, roof + 10), Vector2(x + 15, roof + 14),
			Vector2(x + 7, roof + 13),
		]), rock_tint)
	if posmod(world_tile + layer * 11, 6) == 0:
		var crack_y := roof + 22 + posmod(world_tile * 7, 24)
		draw_line(Vector2(x + 3, crack_y), Vector2(x + 8, crack_y + 5), stone.darkened(0.38), 1.0)
		draw_line(Vector2(x + 8, crack_y + 5), Vector2(x + 6, crack_y + 10), stone.darkened(0.38), 1.0)
	if cadence == 0 or cadence == 9:
		var stalactite_height := 10.0 + float(posmod(world_tile, 13))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 3, roof + 4), Vector2(x + 11, roof + 4),
			Vector2(x + 7, roof + stalactite_height),
		]), stone.darkened(0.18))
		draw_line(Vector2(x + 7, roof + stalactite_height - 2), Vector2(x + 7, roof + 5), stone.lightened(0.12), 1.0)
	if cadence == 4 or cadence == 13:
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 3, floor - 4), Vector2(x + 12, floor - 4),
			Vector2(x + 8, floor - 14),
		]), stone.lightened(0.12))
	if cadence == 2 or cadence == 15:
		draw_circle(Vector2(x + 4, floor - 3), 2.2, stone.darkened(0.24))
		draw_circle(Vector2(x + 10, floor - 2), 1.4, stone.lightened(0.06))
	if cadence == 7:
		draw_colored_polygon(_ellipse_points(Vector2(x + 8, floor - 4), Vector2(6.5, 1.8)), Color(0.12, 0.43, 0.55, 0.62))
		draw_line(Vector2(x + 5, floor - 5), Vector2(x + 8, floor - 6), Color(0.64, 0.92, 0.96, 0.7), 1.0)
	if cadence == 11:
		var fungus := Color(0.37, 0.9, 0.73) if layer == 0 else Color(0.69, 0.53, 0.96)
		draw_circle(Vector2(x + 8, floor - 19), 9.0, Color(fungus.r, fungus.g, fungus.b, 0.13))
		draw_rect(Rect2(x + 7, floor - 18, 2, 9), Color(0.76, 0.76, 0.62))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 3, floor - 17), Vector2(x + 5, floor - 24),
			Vector2(x + 8, floor - 27), Vector2(x + 12, floor - 23),
			Vector2(x + 13, floor - 17),
		]), fungus)
		draw_circle(Vector2(x + 6, floor - 22), 1.0, Color(0.94, 1.0, 0.8))
	if cadence == 6:
		var crystal_color := Color(0.38, 0.82, 0.96) if layer == 0 else Color(0.72, 0.46, 0.96)
		if Game.biome_at(world_tile) == "volcanic":
			crystal_color = Color(1.0, 0.33, 0.12)
		draw_circle(Vector2(x + 8, floor - 18), 6.0, Color(crystal_color, 0.13))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 5, floor - 7), Vector2(x + 7, floor - 23),
			Vector2(x + 10, floor - 27), Vector2(x + 12, floor - 7),
		]), crystal_color)


func _add_cave_lights() -> void:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(1, 1, 1, 0.68), Color(1, 1, 1, 0)])
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	var light_texture := GradientTexture2D.new()
	light_texture.gradient = gradient
	light_texture.width = 64
	light_texture.height = 64
	light_texture.fill = GradientTexture2D.FILL_RADIAL
	for layer in range(2):
		for local_tile in range(Game.CHUNK_TILES):
			var world_tile := index * Game.CHUNK_TILES + local_tile
			if posmod(world_tile + Game.seed_value + layer * 7, 13) != 4:
				continue
			var light := PointLight2D.new()
			light.texture = light_texture
			light.texture_scale = 1.2
			light.energy = 0.38 if layer == 0 else 0.48
			light.position = Vector2(
				local_tile * Game.TILE + Game.TILE * 0.5,
				Game.cave_floor(world_tile, layer) - 24.0
			)
			light.color = Color(0.35, 0.83, 0.91) if layer == 0 else Color(0.72, 0.48, 0.94)
			add_child(light)


func _ellipse_points(center: Vector2, radii: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(12):
		var angle := TAU * float(i) / 12.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points


func _draw_biome_detail(world_tile: int, x: float, top: float, biome: String) -> void:
	var cadence := posmod(world_tile + Game.seed_value, 29)
	if cadence == 6:
		draw_circle(Vector2(x + 4, top - 2), 2.5, Color(0.32, 0.31, 0.29))
		draw_circle(Vector2(x + 11, top - 1), 1.8, Color(0.58, 0.55, 0.48))
	elif cadence == 14:
		_draw_bench(x, top, biome)
	elif cadence == 23:
		var log_color: Color = Game.biome_colors(biome).dirt.darkened(0.18)
		draw_line(Vector2(x + 2, top - 2), Vector2(x + 14, top - 6), log_color, 4.0)
		draw_line(Vector2(x + 4, top - 2), Vector2(x + 14, top - 5), log_color.lightened(0.18), 1.0)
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


func _draw_bench(x: float, top: float, biome: String) -> void:
	var wood := Color(0.36, 0.21, 0.12)
	if biome == "snow":
		wood = Color(0.42, 0.30, 0.22)
	elif biome == "volcanic":
		wood = Color(0.24, 0.13, 0.11)
	draw_rect(Rect2(x + 1, top - 21, 2, 10), wood.darkened(0.1))
	draw_rect(Rect2(x + 13, top - 21, 2, 10), wood.darkened(0.1))
	draw_rect(Rect2(x + 1, top - 23, 14, 3), wood.lightened(0.14))
	draw_rect(Rect2(x + 2, top - 12, 2, 11), wood.darkened(0.18))
	draw_rect(Rect2(x + 12, top - 12, 2, 11), wood.darkened(0.18))
	draw_rect(Rect2(x, top - 13, 16, 3), wood.lightened(0.08))
	draw_line(Vector2(x + 3, top - 12), Vector2(x + 13, top - 12), Color(0.75, 0.56, 0.34), 1.0)
