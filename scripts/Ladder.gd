extends Area2D
class_name CaveLadder

var world_tile := 0
var top_y := 0.0
var bottom_y := 0.0
var ladder_height := 0.0


func setup(surface_tile: int) -> void:
	world_tile = surface_tile
	top_y = Game.ground_height(world_tile)
	bottom_y = Game.cave_floor(world_tile + 1, 1) - 2.0
	ladder_height = bottom_y - top_y
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	monitorable = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(26.0, ladder_height)
	shape.shape = rect
	add_child(shape)

	var rail_left := ColorRect.new()
	rail_left.size = Vector2(4, ladder_height)
	rail_left.position = Vector2(-9, -ladder_height * 0.5)
	rail_left.color = Color(0.30, 0.19, 0.12)
	add_child(rail_left)
	var rail_highlight := ColorRect.new()
	rail_highlight.size = Vector2(1.5, ladder_height)
	rail_highlight.position = Vector2(-8, -ladder_height * 0.5)
	rail_highlight.color = Color(0.58, 0.39, 0.22, 0.82)
	add_child(rail_highlight)
	var rail_right := rail_left.duplicate() as ColorRect
	rail_right.position.x = 5
	rail_right.color = Color(0.35, 0.22, 0.13)
	add_child(rail_right)
	for rung_index in range(int(ladder_height / 26.0) + 1):
		var rung := ColorRect.new()
		rung.size = Vector2(14, 3)
		rung.position = Vector2(-7, -ladder_height * 0.5 + rung_index * 26.0)
		rung.color = Color(0.67, 0.48, 0.29) if rung_index % 2 == 0 else Color(0.55, 0.37, 0.22)
		add_child(rung)
	var surface_sign := _make_sign("POWIERZCHNIA  ↑")
	surface_sign.position = Vector2(14, -ladder_height * 0.5 - 24.0)
	add_child(surface_sign)
	var deep_sign := _make_sign("TUNELE  ↓")
	deep_sign.position = Vector2(14, ladder_height * 0.5 + 6.0)
	add_child(deep_sign)
	z_index = 2


func _make_sign(text: String) -> Label:
	var sign := Label.new()
	sign.text = text
	sign.add_theme_font_size_override("font_size", 10)
	sign.add_theme_color_override("font_color", Color(0.72, 0.91, 0.95))
	sign.add_theme_color_override("font_outline_color", Color(0.025, 0.045, 0.06, 0.95))
	sign.add_theme_constant_override("outline_size", 3)
	return sign


func interact() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("start_climbing"):
		player.start_climbing(self)
		Game.log_message.emit("W/S lub ↑/↓: wspinaj się po drabinie.")


func exit_to_surface(player: Node2D) -> void:
	var landing_x := global_position.x + 24.0
	var landing_tile := int(floor(landing_x / Game.TILE))
	player.global_position = Vector2(landing_x, Game.ground_height(landing_tile) - 1.0)
