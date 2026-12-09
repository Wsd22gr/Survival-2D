extends Control

var item_id := ""


func setup(id: String) -> void:
	item_id = id
	custom_minimum_size = Vector2(24, 24)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _draw() -> void:
	var center := Vector2(12, 12)
	if item_id == "":
		draw_rect(Rect2(4, 4, 16, 16), Color(0.52, 0.61, 0.61, 0.28), false, 1.5)
		return
	var definition := Game.item_def(item_id)
	var tint: Color = definition.get("color", Color.WHITE)
	draw_circle(center, 11.0, Color(tint.r, tint.g, tint.b, 0.22))
	match item_id:
		"wood", "wood_block":
			draw_rect(Rect2(5, 6, 14, 5), Color(0.49, 0.28, 0.13))
			draw_rect(Rect2(5, 14, 14, 5), Color(0.62, 0.39, 0.2))
			draw_line(Vector2(8, 7), Vector2(8, 10), Color(0.88, 0.64, 0.34), 1.0)
			draw_line(Vector2(15, 15), Vector2(15, 18), Color(0.88, 0.64, 0.34), 1.0)
		"stone", "stone_block", "mossy_block":
			_draw_gem(center, tint, 9.0)
			if item_id == "mossy_block":
				draw_circle(Vector2(8, 16), 2.0, Color(0.55, 0.77, 0.38))
		"iron":
			draw_colored_polygon(PackedVector2Array([Vector2(4, 9), Vector2(8, 5), Vector2(19, 5), Vector2(21, 14), Vector2(17, 19), Vector2(5, 17)]), tint)
			draw_line(Vector2(8, 8), Vector2(17, 7), Color(0.95, 0.97, 1.0), 1.2)
		"leather":
			draw_colored_polygon(PackedVector2Array([Vector2(5, 7), Vector2(17, 5), Vector2(20, 10), Vector2(17, 19), Vector2(7, 18), Vector2(4, 12)]), tint)
			draw_line(Vector2(8, 10), Vector2(16, 15), tint.lightened(0.35), 1.0)
		"dragon_scale":
			draw_colored_polygon(PackedVector2Array([Vector2(12, 3), Vector2(19, 8), Vector2(18, 15), Vector2(12, 21), Vector2(5, 16), Vector2(6, 8)]), tint)
			draw_line(Vector2(12, 5), Vector2(12, 18), tint.lightened(0.45), 1.0)
		"crystal_shard":
			_draw_crystal(center, tint)
		"fire_core", "frost_heart", "storm_essence", "venom_sac", "shadow_essence":
			_draw_crystal(center, tint)
			draw_circle(Vector2(15, 8), 2.2, tint.lightened(0.48))
			draw_line(Vector2(7, 17), Vector2(16, 7), tint.lightened(0.24), 1.0)
		"moonstone":
			_draw_crystal(center, tint)
			draw_arc(center, 9.0, -0.8, 2.4, 16, tint.lightened(0.35), 1.4)
		"sakura_petal":
			draw_colored_polygon(PackedVector2Array([Vector2(12, 3), Vector2(17, 7), Vector2(17, 12), Vector2(12, 10), Vector2(7, 13), Vector2(7, 8)]), tint)
			draw_circle(Vector2(12, 12), 2.0, Color(1.0, 0.86, 0.56))
		"ancient_coin":
			draw_circle(center, 8.0, tint)
			draw_circle(center, 5.5, Color(0.58, 0.34, 0.11))
			draw_circle(center, 4.0, tint.lightened(0.18))
			draw_line(Vector2(12, 8), Vector2(12, 16), Color(0.58, 0.34, 0.11), 2.0)
		"water", "potion", "elixir":
			var bottle_color := tint
			draw_rect(Rect2(9, 4, 6, 4), Color(0.72, 0.61, 0.42))
			draw_colored_polygon(PackedVector2Array([Vector2(8, 8), Vector2(16, 8), Vector2(18, 12), Vector2(17, 20), Vector2(7, 20), Vector2(6, 12)]), bottle_color)
			draw_line(Vector2(8, 12), Vector2(16, 12), bottle_color.lightened(0.5), 1.0)
		"herb", "glow_mushroom":
			if item_id == "glow_mushroom":
				draw_rect(Rect2(10, 12, 4, 8), Color(0.79, 0.75, 0.55))
				draw_circle(center, 7.0, Color(tint.r, tint.g, tint.b, 0.36))
				draw_colored_polygon(PackedVector2Array([Vector2(4, 13), Vector2(7, 6), Vector2(12, 4), Vector2(17, 6), Vector2(20, 13)]), tint)
				draw_circle(Vector2(8, 9), 1.0, Color.WHITE)
				draw_circle(Vector2(15, 7), 1.0, Color.WHITE)
			else:
				draw_line(Vector2(7, 19), Vector2(17, 5), Color(0.34, 0.67, 0.28), 2.0)
				draw_colored_polygon(PackedVector2Array([Vector2(7, 14), Vector2(4, 8), Vector2(10, 10)]), tint)
				draw_colored_polygon(PackedVector2Array([Vector2(12, 10), Vector2(16, 4), Vector2(17, 11)]), tint.lightened(0.18))
		"berries":
			for point in [Vector2(8, 9), Vector2(15, 8), Vector2(11, 15), Vector2(17, 16)]:
				draw_circle(point, 3.2, tint)
			draw_line(Vector2(9, 7), Vector2(13, 4), Color(0.28, 0.61, 0.25), 2.0)
		"meat", "cooked_meat":
			draw_colored_polygon(PackedVector2Array([Vector2(5, 7), Vector2(14, 5), Vector2(19, 9), Vector2(18, 16), Vector2(13, 20), Vector2(6, 16)]), tint)
			draw_circle(Vector2(18, 7), 2.4, Color(0.91, 0.85, 0.7))
			draw_circle(Vector2(21, 5), 1.5, Color(0.91, 0.85, 0.7))
			draw_circle(Vector2(10, 10), 2.0, tint.lightened(0.25))
		"cactus_fruit":
			draw_colored_polygon(PackedVector2Array([Vector2(7, 8), Vector2(13, 5), Vector2(18, 9), Vector2(18, 15), Vector2(13, 19), Vector2(7, 16), Vector2(5, 12)]), tint)
			draw_line(Vector2(9, 8), Vector2(8, 6), Color(0.32, 0.65, 0.25), 2.0)
			draw_line(Vector2(15, 8), Vector2(17, 6), Color(0.32, 0.65, 0.25), 2.0)
			draw_circle(Vector2(10, 11), 1.2, tint.lightened(0.42))
		"mushroom_stew":
			draw_colored_polygon(PackedVector2Array([Vector2(4, 10), Vector2(20, 10), Vector2(18, 18), Vector2(15, 21), Vector2(8, 21), Vector2(5, 18)]), Color(0.7, 0.72, 0.75))
			draw_arc(Vector2(12, 10), 8.0, 0.0, PI, 16, tint, 4.0)
			draw_circle(Vector2(9, 9), 2.0, Color(0.89, 0.72, 0.39))
			draw_circle(Vector2(15, 8), 1.8, Color(0.55, 0.79, 0.55))
		"leather_armor", "iron_armor", "steel_armor", "obsidian_armor", "ronin_armor":
			draw_colored_polygon(PackedVector2Array([Vector2(5, 6), Vector2(9, 4), Vector2(12, 7), Vector2(15, 4), Vector2(19, 6), Vector2(17, 12), Vector2(16, 20), Vector2(8, 20), Vector2(7, 12)]), tint)
			draw_line(Vector2(12, 8), Vector2(12, 18), tint.lightened(0.42), 1.2)
			if item_id == "obsidian_armor":
				draw_line(Vector2(7, 10), Vector2(17, 16), Color(0.71, 0.53, 0.96), 1.0)
			elif item_id == "ronin_armor":
				draw_line(Vector2(7, 10), Vector2(17, 16), Color(0.96, 0.68, 0.32), 1.0)
		"bow", "iron_bow":
			draw_line(Vector2(17, 4), Vector2(8, 12), tint.lightened(0.22), 2.0)
			draw_line(Vector2(8, 12), Vector2(17, 20), tint.lightened(0.22), 2.0)
			draw_line(Vector2(17, 4), Vector2(17, 20), Color(0.9, 0.84, 0.68), 1.0)
		"iron_axe":
			draw_line(Vector2(8, 20), Vector2(17, 5), Color(0.48, 0.29, 0.16), 3.0)
			draw_colored_polygon(PackedVector2Array([Vector2(12, 4), Vector2(21, 7), Vector2(20, 13), Vector2(15, 11), Vector2(11, 9)]), tint)
		"crystal_sword", "fire_sword", "ice_sword", "storm_sword", "venom_sword", "shadow_sword":
			draw_line(Vector2(8, 18), Vector2(15, 8), Color(0.32, 0.42, 0.5), 3.0)
			draw_colored_polygon(PackedVector2Array([Vector2(13, 10), Vector2(16, 3), Vector2(19, 8), Vector2(17, 13)]), tint)
			draw_line(Vector2(15, 5), Vector2(17, 10), tint.lightened(0.42), 1.2)
			draw_line(Vector2(5, 16), Vector2(12, 20), Color(0.87, 0.73, 0.42), 2.0)
			if item_id != "crystal_sword":
				draw_arc(Vector2(14, 10), 8.0, -0.5, 1.6, 8, Color(tint.r, tint.g, tint.b, 0.72), 1.3)
		"sakura_katana":
			draw_line(Vector2(7, 19), Vector2(17, 5), Color(0.42, 0.32, 0.27), 3.0)
			draw_line(Vector2(8, 16), Vector2(18, 3), tint.lightened(0.3), 2.0)
			draw_line(Vector2(6, 14), Vector2(12, 19), Color(0.89, 0.66, 0.3), 2.0)
			draw_circle(Vector2(18, 5), 1.7, Color(1.0, 0.86, 0.9))
		"mine_cart":
			draw_rect(Rect2(4, 10, 16, 7), tint.darkened(0.3))
			draw_rect(Rect2(6, 6, 12, 5), Color(0.56, 0.3, 0.14))
			draw_circle(Vector2(8, 19), 3.0, Color(0.15, 0.17, 0.2))
			draw_circle(Vector2(17, 19), 3.0, Color(0.15, 0.17, 0.2))
			draw_line(Vector2(4, 22), Vector2(21, 22), Color(0.7, 0.75, 0.79), 1.0)
		"dragon_harness":
			draw_colored_polygon(PackedVector2Array([
				Vector2(5, 6), Vector2(12, 4), Vector2(19, 7),
				Vector2(17, 18), Vector2(12, 21), Vector2(7, 17),
			]), tint.darkened(0.18))
			draw_line(Vector2(7, 8), Vector2(17, 16), Color(0.93, 0.73, 0.36), 2.0)
			draw_line(Vector2(17, 8), Vector2(7, 16), Color(0.93, 0.73, 0.36), 2.0)
			draw_rect(Rect2(10, 10, 5, 5), Color(0.9, 0.72, 0.31))
		"biplane":
			draw_colored_polygon(PackedVector2Array([
				Vector2(3, 11), Vector2(18, 11), Vector2(21, 13),
				Vector2(18, 15), Vector2(3, 15),
			]), tint.darkened(0.12))
			draw_line(Vector2(6, 7), Vector2(17, 7), tint.lightened(0.2), 3.0)
			draw_line(Vector2(6, 18), Vector2(17, 18), tint, 3.0)
			draw_line(Vector2(20, 8), Vector2(20, 18), Color(0.4, 0.46, 0.49), 1.5)
			draw_line(Vector2(18, 13), Vector2(22, 13), Color(0.4, 0.46, 0.49), 1.5)
		_:
			if str(definition.get("type", "")) == "weapon":
				draw_line(Vector2(7, 18), Vector2(17, 6), tint.lightened(0.28), 3.0)
				draw_line(Vector2(5, 16), Vector2(10, 20), Color(0.57, 0.36, 0.18), 2.0)
				draw_line(Vector2(6, 14), Vector2(11, 18), Color(0.91, 0.73, 0.39), 1.5)
			else:
				draw_circle(center, 7.0, tint)
				draw_circle(Vector2(9, 9), 2.0, tint.lightened(0.35))


func _draw_gem(center: Vector2, tint: Color, radius: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-radius, -2), center + Vector2(-radius * 0.35, -radius),
		center + Vector2(radius * 0.65, -radius * 0.7), center + Vector2(radius, 1),
		center + Vector2(radius * 0.35, radius * 0.8), center + Vector2(-radius * 0.7, radius),
	]), tint)
	draw_line(center + Vector2(-4, -2), center + Vector2(-1, -6), tint.lightened(0.42), 1.2)


func _draw_crystal(center: Vector2, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(5, 19), Vector2(8, 7), Vector2(12, 3), Vector2(15, 8), Vector2(18, 19)]), tint)
	draw_colored_polygon(PackedVector2Array([Vector2(12, 3), Vector2(15, 8), Vector2(13, 18), Vector2(10, 18)]), tint.lightened(0.36))
