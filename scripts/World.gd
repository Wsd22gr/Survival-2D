extends Node2D

const LOAD_RADIUS := 2
const UNLOAD_RADIUS := 4
const ChunkScript := preload("res://scripts/Chunk.gd")
const EnemyScript := preload("res://scripts/Enemy.gd")
const ChestScript := preload("res://scripts/Chest.gd")
const TrapScript := preload("res://scripts/Trap.gd")
const TreeScript := preload("res://scripts/TreeProp.gd")
const LootScript := preload("res://scripts/Loot.gd")
const CheckpointScript := preload("res://scripts/Checkpoint.gd")
const BuildBlockScript := preload("res://scripts/BuildBlock.gd")
const LadderScript := preload("res://scripts/Ladder.gd")
const ShrineScript := preload("res://scripts/Shrine.gd")

@onready var chunks_root: Node2D = $Chunks
@onready var entities_root: Node2D = $Entities
@onready var player: CharacterBody2D = $Player
@onready var sky: ColorRect = $Sky/Color

var loaded_chunks: Dictionary = {}
var save_timer := 0.0
var needs_timer := 0.0
var last_boss_check_tile := 2147483647


func _ready() -> void:
	add_to_group("world")
	_build_parallax_background()
	if Game.loaded_save:
		player.global_position = Vector2(Game.player_x, Game.player_y)
	else:
		var gy := Game.ground_height(0)
		player.global_position = Vector2(40, gy - 48)
	if Game.saved_vehicle_kind != "" and not player.restore_vehicle(Game.saved_vehicle_kind):
		Game.log_message.emit("Nie udało się odtworzyć pojazdu z zapisu.")
		Game.saved_vehicle_kind = ""
	Game.player_died.connect(_on_death)
	_stream_chunks(true)


func _build_parallax_background() -> void:
	var background := ParallaxBackground.new()
	background.layer = -1
	add_child(background)
	var far_layer := ParallaxLayer.new()
	far_layer.motion_scale = Vector2(0.12, 0.08)
	far_layer.motion_mirroring = Vector2(2560.0, 0.0)
	background.add_child(far_layer)
	var far_mountains := Polygon2D.new()
	far_mountains.polygon = PackedVector2Array([
		Vector2(0, 420), Vector2(180, 260), Vector2(360, 390),
		Vector2(590, 220), Vector2(830, 400), Vector2(1050, 290),
		Vector2(1280, 410), Vector2(1500, 245), Vector2(1760, 395),
		Vector2(2010, 275), Vector2(2280, 420), Vector2(2560, 300),
		Vector2(2560, 900), Vector2(0, 900),
	])
	far_mountains.color = Color(0.18, 0.29, 0.35, 0.56)
	far_layer.add_child(far_mountains)
	var near_layer := ParallaxLayer.new()
	near_layer.motion_scale = Vector2(0.28, 0.14)
	near_layer.motion_mirroring = Vector2(2560.0, 0.0)
	background.add_child(near_layer)
	var near_ridge := Polygon2D.new()
	near_ridge.polygon = PackedVector2Array([
		Vector2(0, 510), Vector2(230, 380), Vector2(440, 500),
		Vector2(730, 345), Vector2(930, 500), Vector2(1190, 395),
		Vector2(1430, 510), Vector2(1670, 350), Vector2(1920, 500),
		Vector2(2180, 390), Vector2(2400, 510), Vector2(2560, 425),
		Vector2(2560, 940), Vector2(0, 940),
	])
	near_ridge.color = Color(0.1, 0.21, 0.23, 0.58)
	near_layer.add_child(near_ridge)


func _process(delta: float) -> void:
	_stream_chunks(false)
	var world_tile := int(floor(player.global_position.x / Game.TILE))
	if world_tile != last_boss_check_tile:
		last_boss_check_tile = world_tile
		_check_bosses()
	var sky_color: Color = Game.biome_colors(Game.biome_at(world_tile)).sky
	sky.color = sky.color.lerp(sky_color, 1.0 - exp(-delta * 1.2))
	save_timer += delta
	needs_timer += delta
	if needs_timer >= 0.25:
		needs_timer = 0.0
		Game.tick_needs(0.25)
	if save_timer >= 20.0:
		save_timer = 0.0
		Game.save_game(player.global_position.x, player.global_position.y)


func _stream_chunks(force: bool) -> void:
	var cx := int(floor(player.global_position.x / float(Game.CHUNK_TILES * Game.TILE)))
	for i in range(cx - LOAD_RADIUS, cx + LOAD_RADIUS + 1):
		if not loaded_chunks.has(i):
			_load_chunk(i)
	if force:
		return
	var to_drop: Array = []
	for idx in loaded_chunks.keys():
		if absi(int(idx) - cx) > UNLOAD_RADIUS:
			to_drop.append(idx)
	for idx in to_drop:
		_unload_chunk(int(idx))


func _load_chunk(index: int) -> void:
	var state: Dictionary = Game.ensure_chunk_state(index)
	var chunk: Node = ChunkScript.new()
	chunks_root.add_child(chunk)
	chunk.build(index)
	loaded_chunks[index] = chunk
	_spawn_cave_ladders(index)
	for ent in state.entities:
		_spawn_entity(index, ent)
	for structure_key in Game.structures.keys():
		var coords := str(structure_key).split(":")
		if coords.size() != 2:
			continue
		var tx := int(coords[0])
		var ty := int(coords[1])
		if int(floor(float(tx) / Game.CHUNK_TILES)) == index:
			_spawn_structure(tx, ty, str(Game.structures[structure_key]), index)


func _unload_chunk(index: int) -> void:
	if not loaded_chunks.has(index):
		return
	var chunk: Node = loaded_chunks[index]
	if is_instance_valid(chunk):
		chunk.queue_free()
	loaded_chunks.erase(index)
	for child in entities_root.get_children():
		if child.get("is_boss"):
			continue
		if child.has_meta("chunk") and int(child.get_meta("chunk")) == index:
			if child.has_method("persist"):
				child.persist()
			child.queue_free()


func _spawn_entity(index: int, ent: Dictionary) -> void:
	var origin_x := index * Game.CHUNK_TILES * Game.TILE
	var tx := int(ent.get("tx", 0))
	var world_tile := index * Game.CHUNK_TILES + tx
	var wx := origin_x + tx * Game.TILE + Game.TILE * 0.5
	var cave_layer := int(ent.get("layer", 0))
	var gy := Game.ground_height(world_tile)
	if cave_layer > 0:
		gy = Game.cave_floor(world_tile, cave_layer - 1)
	match str(ent.get("kind", "")):
		"tree":
			var t: Node2D = TreeScript.new()
			t.position = Vector2(wx, gy)
			t.set_meta("chunk", index)
			entities_root.add_child(t)
		"checkpoint":
			var checkpoint: Area2D = CheckpointScript.new()
			checkpoint.position = Vector2(wx, gy)
			checkpoint.set_meta("chunk", index)
			entities_root.add_child(checkpoint)
		"chest":
			if bool(ent.get("opened", false)):
				return
			var c: Area2D = ChestScript.new()
			c.setup(index, ent)
			c.position = Vector2(wx, gy - 10)
			c.set_meta("chunk", index)
			entities_root.add_child(c)
		"trap":
			var tr: Area2D = TrapScript.new()
			tr.setup(index, ent)
			tr.position = Vector2(wx, gy - 6)
			tr.set_meta("chunk", index)
			entities_root.add_child(tr)
		"loot":
			if bool(ent.get("collected", false)):
				return
			var loot: Area2D = LootScript.new()
			loot.setup(str(ent.get("item_id", "wood")), int(ent.get("count", 1)), ent)
			loot.position = Vector2(wx, Game.ground_height_at(wx) - 12.0) if cave_layer == 0 else Vector2(wx, gy - 12.0)
			loot.set_meta("chunk", index)
			entities_root.add_child(loot)
		"shrine":
			if bool(ent.get("used", false)):
				return
			var shrine: Area2D = ShrineScript.new()
			shrine.setup(ent)
			shrine.position = Vector2(wx, gy)
			shrine.set_meta("chunk", index)
			entities_root.add_child(shrine)
		"mob":
			if not bool(ent.get("alive", true)):
				return
			var e = EnemyScript.new()
			e.setup(str(ent.get("etype", "slime")), index, ent, false)
			e.position = Vector2(wx, gy - 18)
			e.set_meta("chunk", index)
			e.died.connect(_on_mob_died)
			entities_root.add_child(e)


func _spawn_cave_ladders(index: int) -> void:
	var world_start := index * Game.CHUNK_TILES
	for local_tile in range(Game.CHUNK_TILES):
		var world_tile := world_start + local_tile
		if not Game.cave_entrance_at(world_tile) or Game.cave_entrance_at(world_tile - 1):
			continue
		var ladder: Area2D = LadderScript.new()
		ladder.setup(world_tile)
		ladder.position = Vector2(
			(world_tile + 1) * Game.TILE,
			(ladder.top_y + ladder.bottom_y) * 0.5
		)
		ladder.set_meta("chunk", index)
		entities_root.add_child(ladder)


func _check_bosses() -> void:
	var tiles := int(player.global_position.x / Game.TILE)
	var dist := absi(tiles)
	if dist < Game.FIRST_BOSS_TILES:
		return
	var milestone := Game.boss_tile_for_distance(dist)
	for sign_dir in [-1, 1]:
		var key := "%d" % (sign_dir * milestone)
		if Game.spawned_bosses.get(key, "") == "dead":
			continue
		if sign_dir < 0 and tiles > -milestone + 80:
			continue
		if sign_dir > 0 and tiles < milestone - 80:
			continue
		if _boss_exists(key):
			continue
		_spawn_boss(sign_dir * milestone, key)


func _boss_exists(key: String) -> bool:
	for child in entities_root.get_children():
		if child.get("boss_key") == key and is_instance_valid(child):
			return true
	return false


func _spawn_boss(tile_x: int, key: String) -> void:
	Game.spawned_bosses[key] = "alive"
	var wx := tile_x * Game.TILE
	var gy := Game.ground_height(tile_x)
	var e = EnemyScript.new()
	var fake := {"kind": "mob", "tx": 0, "alive": true, "etype": "boss", "boss_key": key}
	e.setup("boss", int(floor(float(tile_x) / Game.CHUNK_TILES)), fake, true)
	e.position = Vector2(wx, gy - 40)
	e.set_meta("chunk", int(floor(float(tile_x) / Game.CHUNK_TILES)))
	e.died.connect(_on_mob_died)
	entities_root.add_child(e)
	Game.log_message.emit("BOSS pojawia się na kratce %d!" % tile_x)


func _on_mob_died(enemy, drops: Array, xp_amount: int) -> void:
	Game.add_xp(xp_amount)
	for d in drops:
		Game.add_item(d.id, int(d.count))
	if enemy.is_boss and enemy.boss_key != "":
		Game.spawned_bosses[enemy.boss_key] = "dead"
		Game.log_message.emit("Boss pokonany! Świat idzie dalej — kolejny boss za 10000 kratek.")
	Game.log_message.emit("Łup: %s  (+%d XP)" % [_fmt_drops(drops), xp_amount])
	Game.save_current_game()


func _fmt_drops(drops: Array) -> String:
	if drops.is_empty():
		return "nic"
	var parts: PackedStringArray = []
	for d in drops:
		parts.append("%s x%d" % [Game.item_def(d.id).name, int(d.count)])
	return ", ".join(parts)


func _on_death() -> void:
	player.restore_vehicle("")
	player.global_position = Vector2(Game.checkpoint_x, Game.checkpoint_y)
	player.velocity = Vector2.ZERO
	Game.hp = Game.max_hp * 0.5
	Game.hunger = maxf(Game.hunger, 35.0)
	Game.thirst = maxf(Game.thirst, 35.0)
	Game.log_message.emit("Omdlenie... budzisz się przy ostatnim punkcie kontrolnym.")
	Game.stats_changed.emit()
	Game.save_current_game()
	player.respawn_effect()


func restore_saved_world() -> void:
	var restore_kind := Game.saved_vehicle_kind
	for child in chunks_root.get_children():
		child.free()
	for child in entities_root.get_children():
		child.free()
	loaded_chunks.clear()
	player.global_position = Vector2(Game.player_x, Game.player_y)
	player.velocity = Vector2.ZERO
	if not player.restore_vehicle(restore_kind):
		Game.log_message.emit("Nie udało się odtworzyć pojazdu z zapisu.")
	_stream_chunks(true)
	_check_bosses()


func spawn_loot(world_pos: Vector2, item_id: String, count: int) -> void:
	var l: Area2D = LootScript.new()
	l.setup(item_id, count)
	l.global_position = world_pos
	entities_root.add_child(l)


func deploy_vehicle(item_id: String) -> bool:
	if player.mounted_vehicle != null:
		Game.log_message.emit("Najpierw wyląduj lub wysiądź z obecnego pojazdu.")
		return false
	var surface_y := Game.ground_height_at(player.global_position.x)
	match item_id:
		"mine_cart":
			if player.global_position.y <= surface_y + 80.0:
				Game.log_message.emit("Wózek można rozłożyć tylko w tunelu.")
				return false
			return player.mount_mine_cart()
		"dragon_harness":
			if Game.dragon_tamed:
				if player.global_position.y > surface_y + 24.0:
					Game.log_message.emit("Smok może wystartować tylko na powierzchni.")
					return false
				return player.mount_dragon()
			var nearby_dragon: Node2D
			var nearest_distance := 104.0
			for entity in entities_root.get_children():
				if not (entity is CharacterBody2D) or str(entity.get("etype")) != "dragon":
					continue
				var candidate := entity as Node2D
				var distance := player.global_position.distance_to(candidate.global_position)
				if distance < nearest_distance:
					nearby_dragon = candidate
					nearest_distance = distance
			if nearby_dragon == null:
				Game.log_message.emit("Podejdź do smoka, który został osłabiony, aby oswoić go.")
				return false
			if float(nearby_dragon.get("hp")) > float(nearby_dragon.get("max_hp")) * 0.35:
				Game.log_message.emit("Smok jest zbyt silny. Osłab go, a potem użyj uprzęży ponownie.")
				return false
			var dragon_record: Dictionary = nearby_dragon.get("ent_ref")
			dragon_record["alive"] = false
			nearby_dragon.queue_free()
			Game.dragon_tamed = true
			Game.save_current_game()
			return true
		"biplane":
			if player.global_position.y > surface_y + 24.0:
				Game.log_message.emit("Dwupłatowiec można uruchomić tylko na powierzchni.")
				return false
			return player.mount_biplane()
	return false


func return_to_surface(target: CharacterBody2D) -> void:
	var nearest_ladder: Node2D
	var nearest_distance := INF
	for entity in entities_root.get_children():
		if not entity.has_method("exit_to_surface"):
			continue
		var distance := absf(entity.global_position.x - target.global_position.x)
		if distance < nearest_distance:
			nearest_ladder = entity
			nearest_distance = distance
	if nearest_ladder:
		nearest_ladder.exit_to_surface(target)
	else:
		var current_tile := int(floor(target.global_position.x / Game.TILE))
		var entrance_start := current_tile
		var found_entrance := false
		for offset in range(113):
			var candidates: Array[int] = [current_tile - offset, current_tile + offset]
			for candidate in candidates:
				if Game.cave_entrance_at(candidate) and not Game.cave_entrance_at(candidate - 1):
					entrance_start = candidate
					found_entrance = true
					break
			if found_entrance:
				break
		if not found_entrance:
			push_error("Nie znaleziono wyjścia z jaskini dla pozycji %s." % target.global_position)
			return
		var landing_x := float(entrance_start + 3) * Game.TILE + 4.0
		target.global_position = Vector2(landing_x, Game.ground_height_at(landing_x) - 1.0)
	target.velocity = Vector2.ZERO
	if target.has_method("finish_cave_exit"):
		target.finish_cave_exit()
	Game.log_message.emit("Wrócono na powierzchnię.")
	Game.save_current_game()


func place_block(tile_x: int, tile_y: int, item_id: String) -> bool:
	var player_position := player.global_position
	var block_position := Vector2(tile_x * Game.TILE + Game.TILE * 0.5, tile_y * Game.TILE + Game.TILE * 0.5)
	if absf(player_position.x - block_position.x) < 24.0 and absf(player_position.y - block_position.y) < 40.0:
		Game.log_message.emit("Nie możesz budować wewnątrz swojej postaci.")
		return false
	var key := "%d:%d" % [tile_x, tile_y]
	if Game.structures.has(key):
		Game.log_message.emit("To miejsce jest już zajęte.")
		return false
	if not Game.remove_item(item_id, 1):
		Game.log_message.emit("Brak materiału do budowy.")
		return false
	var chunk_index := int(floor(float(tile_x) / Game.CHUNK_TILES))
	Game.structures[key] = item_id
	_spawn_structure(tile_x, tile_y, item_id, chunk_index)
	Game.log_message.emit("Postawiono: %s" % Game.item_def(item_id).name)
	Game.save_current_game()
	return true


func _spawn_structure(tile_x: int, tile_y: int, item_id: String, chunk_index: int) -> void:
	var block: StaticBody2D = BuildBlockScript.new()
	block.setup(item_id)
	block.position = Vector2(tile_x * Game.TILE + Game.TILE * 0.5, tile_y * Game.TILE + Game.TILE * 0.5)
	block.set_meta("chunk", chunk_index)
	entities_root.add_child(block)
