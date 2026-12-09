extends Area2D
class_name Chest

var chunk_index := 0
var ent_ref: Dictionary = {}
var lid_root: Node2D


func setup(cindex: int, ent: Dictionary) -> void:
	chunk_index = cindex
	ent_ref = ent
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(22, 18)
	cs.shape = r
	add_child(cs)
	var box := ColorRect.new()
	box.size = Vector2(22, 16)
	box.position = Vector2(-11, -16)
	box.color = Color(0.55, 0.32, 0.1)
	add_child(box)
	var trim := ColorRect.new()
	trim.size = Vector2(22, 2)
	trim.position = Vector2(-11, -13)
	trim.color = Color(0.82, 0.56, 0.2)
	add_child(trim)
	lid_root = Node2D.new()
	lid_root.position = Vector2(0, -17)
	add_child(lid_root)
	var lid := ColorRect.new()
	lid.size = Vector2(22, 6)
	lid.position = Vector2(-11, -4)
	lid.color = Color(0.7, 0.45, 0.12)
	lid_root.add_child(lid)
	var lock := ColorRect.new()
	lock.size = Vector2(4, 4)
	lock.position = Vector2(-2, -2)
	lock.color = Color(0.9, 0.75, 0.2)
	lid_root.add_child(lock)
	for side in [-1, 1]:
		var rivet := ColorRect.new()
		rivet.size = Vector2(2, 2)
		rivet.position = Vector2(side * 7 - 1, -8)
		rivet.color = Color(0.35, 0.21, 0.09)
		add_child(rivet)


func interact() -> void:
	if bool(ent_ref.get("opened", false)):
		return
	ent_ref.opened = true
	Game.play_tone(640.0, 0.11)
	var tween := create_tween()
	tween.tween_property(lid_root, "rotation", -0.75, 0.18)
	await tween.finished
	if not is_inside_tree():
		return
	var rng := Game.rng_for_chunk(chunk_index)
	rng.randf()
	var pool := ["wood", "stone", "iron", "leather", "meat", "water", "herb", "berries", "bow", "cactus_fruit", "potion", "venom_sac"]
	if int(ent_ref.get("layer", 0)) > 0:
		pool.append_array(["glow_mushroom", "crystal_shard", "moonstone", "mushroom_stew", "fire_core", "frost_heart", "storm_essence", "shadow_essence"])
	if Game.biome_at(chunk_index * Game.CHUNK_TILES + int(ent_ref.get("tx", 0))) == "cherry_samurai":
		pool.append_array(["sakura_petal", "sakura_katana", "ronin_armor"])
	var n := rng.randi_range(2, 4)
	for _i in n:
		var id: String = pool[rng.randi_range(0, pool.size() - 1)]
		var c := rng.randi_range(1, 3)
		Game.add_item(id, c)
		Game.log_message.emit("Skrzynia: %s x%d" % [Game.item_def(id).name, c])
	if rng.randf() < 0.12:
		Game.add_item("iron_sword", 1)
		Game.log_message.emit("Skrzynia: Żelazny miecz!")
	if rng.randf() < 0.07:
		Game.add_item("ancient_coin", 1)
		Game.log_message.emit("Odkryto starożytną monetę!")
	if int(ent_ref.get("layer", 0)) > 0 and rng.randf() < 0.06:
		Game.add_item("crystal_sword", 1)
		Game.log_message.emit("Skrzynia: Kryształowy miecz!")
	if rng.randf() < 0.08 and int(ent_ref.get("layer", 0)) > 0:
		var elemental_swords := ["fire_sword", "ice_sword", "storm_sword", "venom_sword", "shadow_sword"]
		var sword_id: String = elemental_swords[rng.randi_range(0, elemental_swords.size() - 1)]
		Game.add_item(sword_id, 1)
		Game.log_message.emit("Rzadki łup: %s!" % Game.item_def(sword_id).name)
	Game.save_current_game()
	queue_free()


func persist() -> void:
	pass
