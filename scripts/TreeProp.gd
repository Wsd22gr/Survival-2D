extends Node2D
class_name TreeProp


func _ready() -> void:
	var world_tile := int(floor(global_position.x / Game.TILE))
	var biome := Game.biome_at(world_tile)
	var colors: Dictionary = Game.biome_colors(biome)
	var foliage: Color = colors.get("foliage", Color(0.18, 0.52, 0.2))
	var trunk := ColorRect.new()
	trunk.size = Vector2(8, 36)
	trunk.position = Vector2(-4, -36)
	trunk.color = Color(0.30, 0.13, 0.19) if biome == "cherry_samurai" else Color(0.4, 0.25, 0.12)
	add_child(trunk)
	var leaves := ColorRect.new()
	leaves.size = Vector2(34, 24) if biome == "cherry_samurai" else Vector2(28, 22)
	leaves.position = Vector2(-17, -54)
	leaves.color = foliage.darkened(0.12)
	add_child(leaves)
	var leaves2 := ColorRect.new()
	leaves2.size = Vector2(24, 18) if biome == "cherry_samurai" else Vector2(20, 16)
	leaves2.position = Vector2(-12, -64)
	leaves2.color = foliage.lightened(0.08)
	add_child(leaves2)
	if biome == "cherry_samurai":
		for petal_position in [Vector2(-12, -52), Vector2(10, -59), Vector2(4, -72)]:
			var petal := ColorRect.new()
			petal.size = Vector2(5, 4)
			petal.position = petal_position
			petal.color = Color(1.0, 0.79, 0.86)
			add_child(petal)


func persist() -> void:
	pass
