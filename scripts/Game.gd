extends Node

const TILE := 16
const CHUNK_TILES := 32
const WORLD_DEPTH := 1400.0
const INV_SIZE := 24
const HOTBAR := 8
const FIRST_BOSS_TILES := 1800
const NEXT_BOSS_EVERY := 2200

const ITEMS := {
	"wood": {"name": "Drewno", "type": "resource", "color": Color(0.55, 0.32, 0.12)},
	"stone": {"name": "Kamień", "type": "resource", "color": Color(0.45, 0.45, 0.48)},
	"iron": {"name": "Żelazo", "type": "resource", "color": Color(0.72, 0.73, 0.78)},
	"leather": {"name": "Skóra", "type": "resource", "color": Color(0.62, 0.42, 0.22)},
	"dragon_scale": {"name": "Smocza łuska", "type": "resource", "color": Color(0.68, 0.19, 0.12)},
	"meat": {"name": "Mięso", "type": "food", "hunger": 28, "thirst": 0, "hp": 4, "color": Color(0.75, 0.22, 0.18)},
	"water": {"name": "Woda", "type": "drink", "hunger": 0, "thirst": 35, "hp": 2, "color": Color(0.25, 0.55, 0.95)},
	"herb": {"name": "Zioło", "type": "food", "hunger": 6, "thirst": 4, "hp": 18, "color": Color(0.25, 0.7, 0.28)},
	"potion": {"name": "Mikstura", "type": "food", "hunger": 0, "thirst": 8, "hp": 55, "color": Color(0.85, 0.2, 0.55)},
	"wood_sword": {"name": "Drewniany miecz", "type": "weapon", "ranged": false, "power": 8, "damage": 14, "color": Color(0.7, 0.5, 0.25)},
	"iron_sword": {"name": "Żelazny miecz", "type": "weapon", "ranged": false, "power": 20, "damage": 24, "color": Color(0.8, 0.82, 0.9)},
	"steel_sword": {"name": "Stalowy miecz", "type": "weapon", "ranged": false, "power": 34, "damage": 40, "color": Color(0.55, 0.6, 0.75)},
	"bow": {"name": "Łuk", "type": "weapon", "ranged": true, "power": 12, "damage": 12, "color": Color(0.6, 0.38, 0.18)},
	"iron_bow": {"name": "Żelazny łuk", "type": "weapon", "ranged": true, "power": 26, "damage": 22, "color": Color(0.7, 0.72, 0.8)},
	"leather_armor": {"name": "Skórzana zbroja", "type": "armor", "power": 7, "defense": 5, "color": Color(0.55, 0.35, 0.18)},
	"iron_armor": {"name": "Żelazna zbroja", "type": "armor", "power": 18, "defense": 12, "color": Color(0.65, 0.67, 0.75)},
	"steel_armor": {"name": "Stalowa zbroja", "type": "armor", "power": 30, "defense": 20, "color": Color(0.4, 0.45, 0.58)},
	"boss_blade": {"name": "Ostrze bossa", "type": "weapon", "ranged": false, "power": 55, "damage": 62, "color": Color(0.95, 0.35, 0.15)},
	"wood_block": {"name": "Drewniany blok", "type": "building", "color": Color(0.48, 0.29, 0.15)},
	"stone_block": {"name": "Kamienny blok", "type": "building", "color": Color(0.42, 0.44, 0.47)},
}

const RECIPES := [
	{"id": "wood_sword", "need": {"wood": 5}},
	{"id": "iron_sword", "need": {"wood": 3, "iron": 4}},
	{"id": "steel_sword", "need": {"wood": 2, "iron": 8, "stone": 3}},
	{"id": "bow", "need": {"wood": 4, "leather": 2}},
	{"id": "iron_bow", "need": {"wood": 3, "iron": 3, "leather": 2}},
	{"id": "leather_armor", "need": {"leather": 6}},
	{"id": "iron_armor", "need": {"leather": 4, "iron": 6}},
	{"id": "steel_armor", "need": {"leather": 4, "iron": 10, "stone": 2}},
	{"id": "potion", "need": {"herb": 2, "water": 1}},
	{"id": "wood_block", "need": {"wood": 2}},
	{"id": "stone_block", "need": {"stone": 2}},
]

signal stats_changed
signal inventory_changed
signal log_message(text: String)
signal player_died

var seed_value: int = 0
var inventory: Array = []
var equipped_weapon: String = "wood_sword"
var equipped_armor: String = ""
var selected_hotbar: int = 0

var hp: float = 100.0
var max_hp: float = 100.0
var hunger: float = 100.0
var thirst: float = 100.0
var xp: int = 0
var level: int = 1
var player_x: float = 0.0
var player_y: float = 0.0
var checkpoint_x: float = 40.0
var checkpoint_y: float = 200.0

var chunk_states: Dictionary = {}
var spawned_bosses: Dictionary = {}
var structures: Dictionary = {}
var ui_inventory_open := false
var ui_craft_open := false
var ui_pause := false
var loaded_save := false


func _ready() -> void:
	_reset_inventory()
	if not load_game():
		seed_value = randi()
		checkpoint_y = ground_height(0) - 48.0
		add_item("wood_sword", 1)
		add_item("meat", 3)
		add_item("water", 3)
		add_item("wood", 8)


func _reset_inventory() -> void:
	inventory.clear()
	inventory.resize(INV_SIZE)
	for i in INV_SIZE:
		inventory[i] = null


func item_def(id: String) -> Dictionary:
	return ITEMS.get(id, {"name": id, "type": "resource", "color": Color.WHITE})


func add_item(id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return false
	for i in INV_SIZE:
		var s = inventory[i]
		if s != null and s.id == id:
			s.count += amount
			inventory_changed.emit()
			return true
	for i in INV_SIZE:
		if inventory[i] == null:
			inventory[i] = {"id": id, "count": amount}
			inventory_changed.emit()
			return true
	log_message.emit("Ekwipunek pełny!")
	return false


func count_item(id: String) -> int:
	var n := 0
	for s in inventory:
		if s != null and s.id == id:
			n += int(s.count)
	return n


func remove_item(id: String, amount: int) -> bool:
	if count_item(id) < amount:
		return false
	_remove_item_stacks(id, amount)
	inventory_changed.emit()
	return true


func _remove_item_stacks(id: String, amount: int) -> void:
	var left := amount
	for i in INV_SIZE:
		var s = inventory[i]
		if s == null or s.id != id:
			continue
		var take: int = mini(left, int(s.count))
		s.count -= take
		left -= take
		if s.count <= 0:
			inventory[i] = null
		if left <= 0:
			break


func can_craft(recipe: Dictionary) -> bool:
	for k in recipe.need.keys():
		if count_item(k) < int(recipe.need[k]):
			return false
	return _has_space_after_crafting(str(recipe.id), recipe.need)


func _has_space_after_crafting(item_id: String, ingredients: Dictionary) -> bool:
	for s in inventory:
		if s == null:
			return true
		var remaining := int(s.count) - int(ingredients.get(str(s.id), 0))
		if str(s.id) == item_id and remaining > 0:
			return true
		if remaining <= 0:
			return true
	return false


func craft(recipe: Dictionary) -> bool:
	if not can_craft(recipe):
		log_message.emit("Brak surowców lub miejsca w ekwipunku.")
		return false
	for k in recipe.need.keys():
		_remove_item_stacks(str(k), int(recipe.need[k]))
	add_item(recipe.id, 1)
	log_message.emit("Wytworzono: %s" % item_def(recipe.id).name)
	return true


func use_selected() -> void:
	use_item_at(selected_hotbar)


func select_item_at(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= INV_SIZE:
		return
	selected_hotbar = slot_index
	inventory_changed.emit()


func click_item_at(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= INV_SIZE:
		return
	select_item_at(slot_index)
	var slot = inventory[slot_index]
	if slot != null and item_def(str(slot.id)).type == "weapon":
		use_item_at(slot_index)


func use_item_at(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= INV_SIZE:
		return
	var slot = inventory[slot_index]
	if slot == null:
		return
	var def: Dictionary = item_def(slot.id)
	match def.type:
		"food", "drink":
			hunger = mini(100.0, hunger + float(def.get("hunger", 0)))
			thirst = mini(100.0, thirst + float(def.get("thirst", 0)))
			heal(float(def.get("hp", 0)))
			remove_item(slot.id, 1)
			log_message.emit("Użyto: %s" % def.name)
		"weapon":
			equipped_weapon = slot.id
			log_message.emit("Założono: %s" % def.name)
			stats_changed.emit()
			inventory_changed.emit()
		"armor":
			equipped_armor = slot.id
			log_message.emit("Założono: %s" % def.name)
			stats_changed.emit()
			inventory_changed.emit()


func is_item_equipped(id: String) -> bool:
	return equipped_weapon == id or equipped_armor == id


func heal(amount: float) -> void:
	hp = clampf(hp + amount, 0.0, max_hp)
	stats_changed.emit()


func take_damage(amount: float) -> void:
	if hp <= 0.0:
		return
	var def := player_defense()
	var dmg := maxf(1.0, amount - def * 0.35)
	hp = maxf(0.0, hp - dmg)
	stats_changed.emit()
	if hp <= 0.0:
		player_died.emit()


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_level():
		xp -= xp_to_level()
		level += 1
		max_hp = 100.0 + (level - 1) * 8.0
		hp = max_hp
		log_message.emit("Poziom %d!" % level)
	stats_changed.emit()


func xp_to_level() -> int:
	return 18 + level * 12


func player_power() -> int:
	var p := 10 + (level - 1) * 5
	if equipped_weapon != "":
		p += int(item_def(equipped_weapon).get("power", 0))
	if equipped_armor != "":
		p += int(item_def(equipped_armor).get("power", 0))
	return p


func player_damage() -> int:
	var d := 8
	if equipped_weapon != "":
		d = int(item_def(equipped_weapon).get("damage", 8))
	return d + level


func player_defense() -> int:
	if equipped_armor == "":
		return 0
	return int(item_def(equipped_armor).get("defense", 0))


func weapon_is_ranged() -> bool:
	if equipped_weapon == "":
		return false
	return bool(item_def(equipped_weapon).get("ranged", false))


func biome_at(world_tile_x: int) -> String:
	var distance := absi(world_tile_x)
	if distance >= 384 and distance < 896:
		return "cherry_samurai"
	if distance >= 1100 and distance < 1450 and _hnoise(world_tile_x, 0.014, seed_value + 73) < -0.45:
		return "volcanic"
	var n := _hnoise(world_tile_x, 0.0017, seed_value + 17)
	if n > 0.42:
		return "desert"
	if n > 0.10:
		return "plains"
	if n > -0.18:
		return "forest"
	if n > -0.48:
		return "swamp"
	return "snow"


func biome_colors(biome: String) -> Dictionary:
	match biome:
		"desert":
			return {
				"grass": Color(0.86, 0.74, 0.38),
				"dirt": Color(0.78, 0.62, 0.32),
				"stone": Color(0.62, 0.52, 0.36),
				"sky": Color(0.55, 0.78, 0.95),
			}
		"forest":
			return {
				"grass": Color(0.18, 0.52, 0.16),
				"dirt": Color(0.36, 0.22, 0.12),
				"stone": Color(0.28, 0.28, 0.30),
				"sky": Color(0.32, 0.58, 0.88),
			}
		"swamp":
			return {
				"grass": Color(0.28, 0.42, 0.18),
				"dirt": Color(0.28, 0.24, 0.14),
				"stone": Color(0.22, 0.26, 0.22),
				"sky": Color(0.30, 0.42, 0.48),
			}
		"snow":
			return {
				"grass": Color(0.92, 0.95, 0.98),
				"dirt": Color(0.55, 0.50, 0.48),
				"stone": Color(0.45, 0.50, 0.58),
				"sky": Color(0.62, 0.74, 0.88),
			}
		"cherry_samurai":
			return {
				"grass": Color(0.78, 0.48, 0.62),
				"dirt": Color(0.42, 0.25, 0.30),
				"stone": Color(0.34, 0.30, 0.38),
				"sky": Color(0.78, 0.61, 0.78),
				"foliage": Color(0.96, 0.48, 0.68),
			}
		"volcanic":
			return {
				"grass": Color(0.48, 0.19, 0.12),
				"dirt": Color(0.28, 0.16, 0.15),
				"stone": Color(0.20, 0.20, 0.24),
				"sky": Color(0.38, 0.27, 0.34),
			}
		_:
			return {
				"grass": Color(0.32, 0.68, 0.24),
				"dirt": Color(0.48, 0.30, 0.16),
				"stone": Color(0.38, 0.36, 0.35),
				"sky": Color(0.38, 0.66, 0.94),
			}


func ground_height(world_tile_x: int) -> float:
	var n1 := _hnoise(world_tile_x, 0.035, seed_value)
	var n2 := _hnoise(world_tile_x, 0.008, seed_value + 91)
	var n3 := _hnoise(world_tile_x, 0.09, seed_value + 4)
	var h := 360.0 + n1 * 78.0 + n2 * 46.0 + n3 * 10.0
	match biome_at(world_tile_x):
		"desert":
			h = 390.0 + n1 * 28.0 + n2 * 18.0
		"swamp":
			h = 430.0 + n1 * 14.0 + n2 * 8.0
		"snow":
			h = 340.0 + n1 * 95.0 + n2 * 55.0
		"forest":
			h = 350.0 + n1 * 70.0 + n2 * 40.0
		"cherry_samurai":
			h = 352.0 + n1 * 48.0 + n2 * 26.0 + n3 * 8.0
		"volcanic":
			h = 370.0 + n1 * 54.0 + n2 * 34.0
		"plains":
			h = 380.0 + n1 * 36.0 + n2 * 16.0
	return h


func cave_center(world_tile_x: int, layer: int) -> float:
	var base := 680.0 if layer == 0 else 1030.0
	var frequency := 0.023 if layer == 0 else 0.018
	return base + _hnoise(world_tile_x, frequency, seed_value + 701 + layer * 137) * 28.0


func cave_roof(world_tile_x: int, layer: int) -> float:
	return cave_center(world_tile_x, layer) - 52.0


func cave_floor(world_tile_x: int, layer: int) -> float:
	return cave_center(world_tile_x, layer) + 52.0


func cave_entrance_at(world_tile_x: int) -> bool:
	return posmod(world_tile_x - posmod(seed_value, 112), 112) < 2


func _hnoise(x: int, freq: float, s: int) -> float:
	return sin(float(x) * freq + float(s % 1000) * 0.01) * 0.55 + sin(float(x) * freq * 2.17 + 1.7) * 0.28 + sin(float(x) * freq * 5.3 + 4.2) * 0.17


func rng_for_chunk(index: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, index])
	return rng


func boss_tile_for_distance(dist_tiles: int) -> int:
	if dist_tiles < FIRST_BOSS_TILES:
		return FIRST_BOSS_TILES
	return FIRST_BOSS_TILES + int((dist_tiles - FIRST_BOSS_TILES) / NEXT_BOSS_EVERY) * NEXT_BOSS_EVERY


func next_boss_tiles(player_tiles: int) -> int:
	var d := absi(player_tiles)
	if d < FIRST_BOSS_TILES:
		return FIRST_BOSS_TILES - d
	var passed := FIRST_BOSS_TILES + int((d - FIRST_BOSS_TILES) / NEXT_BOSS_EVERY) * NEXT_BOSS_EVERY
	return (passed + NEXT_BOSS_EVERY) - d


func ensure_chunk_state(index: int) -> Dictionary:
	var key := str(index)
	if chunk_states.has(key):
		var saved_state: Dictionary = chunk_states[key]
		_ensure_chunk_checkpoints(index, saved_state)
		return saved_state
	if chunk_states.has(index):
		var legacy_state: Dictionary = chunk_states[index]
		_ensure_chunk_checkpoints(index, legacy_state)
		return legacy_state
	var rng := rng_for_chunk(index)
	var entities: Array = []
	var dist := absi(index * CHUNK_TILES)
	var world_start := index * CHUNK_TILES
	var danger := 1.0 + dist / 1800.0
	if rng.randf() < 0.42:
		entities.append({"kind": "chest", "tx": rng.randi_range(4, CHUNK_TILES - 5), "opened": false})
	if rng.randf() < 0.28:
		entities.append({"kind": "trap", "tx": rng.randi_range(3, CHUNK_TILES - 4)})
	var mob_n := rng.randi_range(1, mini(5, 2 + int(danger)))
	for _i in mob_n:
		var mob_tile := world_start + rng.randi_range(2, CHUNK_TILES - 3)
		entities.append({
			"kind": "mob",
			"tx": mob_tile - world_start,
			"alive": true,
			"etype": _pick_mob(rng, dist, mob_tile),
		})
	for cave_layer in range(2):
		if rng.randf() < 0.72:
			var cave_tile := world_start + rng.randi_range(4, CHUNK_TILES - 5)
			entities.append({
				"kind": "mob",
				"tx": cave_tile - world_start,
				"alive": true,
				"etype": _pick_mob(rng, dist, cave_tile),
				"layer": cave_layer + 1,
			})
		if rng.randf() < 0.28:
			entities.append({
				"kind": "chest",
				"tx": rng.randi_range(4, CHUNK_TILES - 5),
				"opened": false,
				"layer": cave_layer + 1,
			})
	var tree_count := rng.randi_range(1, 3) if rng.randf() < 0.72 else 0
	for _tree in tree_count:
		var tree_tile := rng.randi_range(2, CHUNK_TILES - 3)
		if not cave_entrance_at(world_start + tree_tile):
			entities.append({"kind": "tree", "tx": tree_tile})
	for world_tile in range(world_start, world_start + CHUNK_TILES):
		if world_tile != 0 and posmod(absi(world_tile), 100) == 0:
			entities.append({"kind": "checkpoint", "tx": world_tile - world_start})
	var state := {"entities": entities}
	chunk_states[key] = state
	return state


func _ensure_chunk_checkpoints(index: int, state: Dictionary) -> void:
	if not (state.get("entities", []) is Array):
		state["entities"] = []
	var entities: Array = state["entities"]
	var world_start := index * CHUNK_TILES
	for world_tile in range(world_start, world_start + CHUNK_TILES):
		if world_tile == 0 or posmod(absi(world_tile), 100) != 0:
			continue
		var found := false
		for entity in entities:
			if str(entity.get("kind", "")) == "checkpoint" and int(entity.get("tx", -1)) == world_tile - world_start:
				found = true
				break
		if not found:
			entities.append({"kind": "checkpoint", "tx": world_tile - world_start})


func _pick_mob(rng: RandomNumberGenerator, dist: int, world_tile: int) -> String:
	if biome_at(world_tile) == "cherry_samurai" and rng.randf() < 0.65:
		return "samurai"
	if biome_at(world_tile) == "volcanic":
		if rng.randf() < 0.16:
			return "dragon"
		return ["scorpion", "wraith", "brute"][rng.randi_range(0, 2)]
	if biome_at(world_tile) == "desert" and rng.randf() < 0.4:
		return "scorpion"
	if biome_at(world_tile) == "snow" and rng.randf() < 0.35:
		return "wraith"
	if biome_at(world_tile) == "forest" and rng.randf() < 0.35:
		return "boar"
	if rng.randf() < 0.12:
		return "bat"
	if dist > 8000:
		return ["skeleton", "wolf", "goblin", "brute", "wraith"][rng.randi_range(0, 4)]
	if dist > 3000:
		return ["goblin", "wolf", "slime"][rng.randi_range(0, 2)]
	return ["slime", "goblin"][rng.randi_range(0, 1)]


func tick_needs(delta: float) -> void:
	hunger = maxf(0.0, hunger - delta * 0.16)
	thirst = maxf(0.0, thirst - delta * 0.20)
	if hunger <= 0.0 or thirst <= 0.0:
		take_damage(delta * 4.0)
	stats_changed.emit()


func save_game(px: float, py: float) -> void:
	player_x = px
	player_y = py
	var data := {
		"seed": seed_value,
		"hp": hp,
		"max_hp": max_hp,
		"hunger": hunger,
		"thirst": thirst,
		"xp": xp,
		"level": level,
		"px": px,
		"py": py,
		"weapon": equipped_weapon,
		"armor": equipped_armor,
		"hotbar": selected_hotbar,
		"inventory": inventory,
		"chunks": chunk_states,
		"bosses": spawned_bosses,
		"checkpoint_x": checkpoint_x,
		"checkpoint_y": checkpoint_y,
		"structures": structures,
	}
	var f := FileAccess.open("user://survival_save.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func load_game() -> bool:
	if not FileAccess.file_exists("user://survival_save.json"):
		return false
	var f := FileAccess.open("user://survival_save.json", FileAccess.READ)
	if f == null:
		return false
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	seed_value = int(parsed.get("seed", randi()))
	hp = float(parsed.get("hp", 100))
	max_hp = float(parsed.get("max_hp", 100))
	hunger = float(parsed.get("hunger", 100))
	thirst = float(parsed.get("thirst", 100))
	xp = int(parsed.get("xp", 0))
	level = int(parsed.get("level", 1))
	player_x = float(parsed.get("px", 0))
	player_y = float(parsed.get("py", 200))
	equipped_weapon = str(parsed.get("weapon", "wood_sword"))
	equipped_armor = str(parsed.get("armor", ""))
	selected_hotbar = clampi(int(parsed.get("hotbar", 0)), 0, INV_SIZE - 1)
	var inv = parsed.get("inventory", [])
	_reset_inventory()
	if inv is Array:
		for i in mini(INV_SIZE, inv.size()):
			inventory[i] = inv[i]
	chunk_states = parsed.get("chunks", {})
	spawned_bosses = parsed.get("bosses", {})
	checkpoint_x = float(parsed.get("checkpoint_x", 40.0))
	checkpoint_y = float(parsed.get("checkpoint_y", ground_height(0) - 48.0))
	structures = parsed.get("structures", {})
	inventory_changed.emit()
	stats_changed.emit()
	loaded_save = true
	return true


func new_game() -> void:
	if FileAccess.file_exists("user://survival_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://survival_save.json"))
	_reset_inventory()
	seed_value = randi()
	hp = 100
	max_hp = 100
	hunger = 100
	thirst = 100
	xp = 0
	level = 1
	player_x = 0
	player_y = 200
	checkpoint_x = 40
	checkpoint_y = ground_height(0) - 48.0
	selected_hotbar = 0
	equipped_weapon = "wood_sword"
	equipped_armor = ""
	chunk_states.clear()
	spawned_bosses.clear()
	structures.clear()
	add_item("wood_sword", 1)
	add_item("meat", 3)
	add_item("water", 3)
	add_item("wood", 8)
	stats_changed.emit()
	inventory_changed.emit()
