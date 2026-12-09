extends Node

const TILE := 16
const CHUNK_TILES := 32
const WORLD_DEPTH := 1400.0
const INV_SIZE := 24
const HOTBAR := 8
const FIRST_BOSS_TILES := 1800
const NEXT_BOSS_EVERY := 2200
const SAVE_PATH := "user://survival_save.json"
const SAVE_TEMP_PATH := "user://survival_save.tmp"
const SAVE_BACKUP_PATH := "user://survival_save.bak"
const SETTINGS_PATH := "user://settings.cfg"

const ITEMS := {
	"wood": {"name": "Drewno", "type": "resource", "color": Color(0.55, 0.32, 0.12)},
	"stone": {"name": "Kamień", "type": "resource", "color": Color(0.45, 0.45, 0.48)},
	"iron": {"name": "Żelazo", "type": "resource", "color": Color(0.72, 0.73, 0.78)},
	"leather": {"name": "Skóra", "type": "resource", "color": Color(0.62, 0.42, 0.22)},
	"dragon_scale": {"name": "Smocza łuska", "type": "resource", "color": Color(0.68, 0.19, 0.12)},
	"crystal_shard": {"name": "Kryształ", "type": "resource", "color": Color(0.31, 0.82, 0.96)},
	"moonstone": {"name": "Kamień księżycowy", "type": "resource", "color": Color(0.65, 0.55, 0.95)},
	"sakura_petal": {"name": "Płatek sakury", "type": "resource", "color": Color(0.98, 0.55, 0.72)},
	"fire_core": {"name": "Serce płomienia", "type": "resource", "color": Color(1.0, 0.31, 0.1)},
	"frost_heart": {"name": "Serce lodu", "type": "resource", "color": Color(0.42, 0.84, 1.0)},
	"storm_essence": {"name": "Esencja burzy", "type": "resource", "color": Color(1.0, 0.88, 0.24)},
	"venom_sac": {"name": "Gruczoł jadowy", "type": "resource", "color": Color(0.46, 0.83, 0.22)},
	"shadow_essence": {"name": "Esencja cienia", "type": "resource", "color": Color(0.58, 0.34, 0.86)},
	"ancient_coin": {"name": "Starożytna moneta", "type": "resource", "color": Color(0.94, 0.71, 0.25)},
	"meat": {"name": "Mięso", "type": "food", "hunger": 28, "thirst": 0, "hp": 4, "color": Color(0.75, 0.22, 0.18)},
	"cooked_meat": {"name": "Pieczone mięso", "type": "food", "hunger": 42, "thirst": 0, "hp": 10, "color": Color(0.69, 0.31, 0.16)},
	"cactus_fruit": {"name": "Owoc kaktusa", "type": "food", "hunger": 14, "thirst": 24, "hp": 5, "color": Color(0.91, 0.34, 0.19)},
	"mushroom_stew": {"name": "Zupa grzybowa", "type": "food", "hunger": 48, "thirst": 10, "hp": 34, "color": Color(0.76, 0.48, 0.23)},
	"water": {"name": "Woda", "type": "drink", "hunger": 0, "thirst": 35, "hp": 2, "color": Color(0.25, 0.55, 0.95)},
	"herb": {"name": "Zioło", "type": "food", "hunger": 6, "thirst": 4, "hp": 18, "color": Color(0.25, 0.7, 0.28)},
	"glow_mushroom": {"name": "Świecący grzyb", "type": "food", "hunger": 10, "thirst": 12, "hp": 14, "color": Color(0.35, 0.88, 0.72)},
	"berries": {"name": "Jagody", "type": "food", "hunger": 14, "thirst": 8, "hp": 2, "color": Color(0.76, 0.18, 0.4)},
	"potion": {"name": "Mikstura", "type": "food", "hunger": 0, "thirst": 8, "hp": 55, "color": Color(0.85, 0.2, 0.55)},
	"elixir": {"name": "Eliksir", "type": "food", "hunger": 0, "thirst": 18, "hp": 80, "color": Color(0.34, 0.78, 0.88)},
	"wood_sword": {"name": "Drewniany miecz", "type": "weapon", "ranged": false, "power": 8, "damage": 14, "color": Color(0.7, 0.5, 0.25)},
	"iron_axe": {"name": "Żelazny topór", "type": "weapon", "ranged": false, "power": 24, "damage": 28, "color": Color(0.66, 0.72, 0.8)},
	"iron_sword": {"name": "Żelazny miecz", "type": "weapon", "ranged": false, "power": 20, "damage": 24, "color": Color(0.8, 0.82, 0.9)},
	"steel_sword": {"name": "Stalowy miecz", "type": "weapon", "ranged": false, "power": 34, "damage": 40, "color": Color(0.55, 0.6, 0.75)},
	"fire_sword": {"name": "Miecz płomienia", "type": "weapon", "ranged": false, "power": 37, "damage": 39, "cooldown": 0.43, "attack_range": 48, "element": "fire", "rarity": "rare", "color": Color(1.0, 0.31, 0.1)},
	"ice_sword": {"name": "Miecz szronu", "type": "weapon", "ranged": false, "power": 35, "damage": 36, "cooldown": 0.39, "attack_range": 54, "element": "ice", "rarity": "rare", "color": Color(0.42, 0.84, 1.0)},
	"storm_sword": {"name": "Miecz burzy", "type": "weapon", "ranged": false, "power": 42, "damage": 34, "cooldown": 0.29, "attack_range": 50, "element": "storm", "rarity": "epic", "color": Color(1.0, 0.88, 0.24)},
	"venom_sword": {"name": "Miecz jadu", "type": "weapon", "ranged": false, "power": 38, "damage": 37, "cooldown": 0.36, "attack_range": 52, "element": "poison", "rarity": "rare", "color": Color(0.46, 0.83, 0.22)},
	"shadow_sword": {"name": "Miecz cienia", "type": "weapon", "ranged": false, "power": 48, "damage": 46, "cooldown": 0.34, "attack_range": 62, "element": "shadow", "rarity": "epic", "color": Color(0.58, 0.34, 0.86)},
	"crystal_sword": {"name": "Kryształowy miecz", "type": "weapon", "ranged": false, "power": 38, "damage": 45, "cooldown": 0.37, "attack_range": 58, "rarity": "epic", "color": Color(0.37, 0.86, 0.98)},
	"bow": {"name": "Łuk", "type": "weapon", "ranged": true, "power": 12, "damage": 12, "color": Color(0.6, 0.38, 0.18)},
	"iron_bow": {"name": "Żelazny łuk", "type": "weapon", "ranged": true, "power": 26, "damage": 22, "color": Color(0.7, 0.72, 0.8)},
	"leather_armor": {"name": "Skórzana zbroja", "type": "armor", "power": 7, "defense": 5, "color": Color(0.55, 0.35, 0.18)},
	"iron_armor": {"name": "Żelazna zbroja", "type": "armor", "power": 18, "defense": 12, "color": Color(0.65, 0.67, 0.75)},
	"steel_armor": {"name": "Stalowa zbroja", "type": "armor", "power": 30, "defense": 20, "color": Color(0.4, 0.45, 0.58)},
	"obsidian_armor": {"name": "Obsydianowa zbroja", "type": "armor", "power": 36, "defense": 25, "color": Color(0.28, 0.2, 0.42)},
	"ronin_armor": {"name": "Zbroja ronina", "type": "armor", "power": 35, "defense": 24, "color": Color(0.48, 0.12, 0.18)},
	"sakura_katana": {"name": "Katana sakury", "type": "weapon", "ranged": false, "power": 44, "damage": 52, "color": Color(0.94, 0.47, 0.63)},
	"boss_blade": {"name": "Ostrze bossa", "type": "weapon", "ranged": false, "power": 55, "damage": 62, "rarity": "legendary", "color": Color(0.95, 0.35, 0.15)},
	"mine_cart": {"name": "Wózek górniczy", "type": "vehicle", "color": Color(0.58, 0.64, 0.68)},
	"dragon_harness": {"name": "Uprząż smoczego jeźdźca", "type": "vehicle", "color": Color(0.76, 0.24, 0.16)},
	"biplane": {"name": "Dwupłatowiec", "type": "vehicle", "color": Color(0.76, 0.58, 0.28)},
	"wood_block": {"name": "Drewniany blok", "type": "building", "color": Color(0.48, 0.29, 0.15)},
	"stone_block": {"name": "Kamienny blok", "type": "building", "color": Color(0.42, 0.44, 0.47)},
	"mossy_block": {"name": "Omszały kamień", "type": "building", "color": Color(0.28, 0.42, 0.29)},
}

const RECIPES := [
	{"id": "sakura_katana", "need": {"iron": 4, "leather": 1, "sakura_petal": 2}},
	{"id": "ronin_armor", "need": {"iron": 4, "leather": 3, "sakura_petal": 3}},
	{"id": "fire_sword", "need": {"steel_sword": 1, "fire_core": 2, "dragon_scale": 1}},
	{"id": "ice_sword", "need": {"steel_sword": 1, "frost_heart": 2, "crystal_shard": 1}},
	{"id": "storm_sword", "need": {"steel_sword": 1, "storm_essence": 3, "moonstone": 1}},
	{"id": "venom_sword", "need": {"iron_sword": 1, "venom_sac": 3, "herb": 2}},
	{"id": "shadow_sword", "need": {"crystal_sword": 1, "shadow_essence": 3, "ancient_coin": 2}},
	{"id": "wood_sword", "need": {"wood": 5}},
	{"id": "iron_sword", "need": {"wood": 3, "iron": 4}},
	{"id": "iron_axe", "need": {"wood": 3, "iron": 5}},
	{"id": "steel_sword", "need": {"wood": 2, "iron": 8, "stone": 3}},
	{"id": "crystal_sword", "need": {"iron": 5, "crystal_shard": 4, "moonstone": 1}},
	{"id": "bow", "need": {"wood": 4, "leather": 2}},
	{"id": "iron_bow", "need": {"wood": 3, "iron": 3, "leather": 2}},
	{"id": "leather_armor", "need": {"leather": 6}},
	{"id": "iron_armor", "need": {"leather": 4, "iron": 6}},
	{"id": "steel_armor", "need": {"leather": 4, "iron": 10, "stone": 2}},
	{"id": "obsidian_armor", "need": {"iron": 8, "crystal_shard": 4, "dragon_scale": 3}},
	{"id": "mine_cart", "need": {"wood": 8, "iron": 6, "stone": 4}},
	{"id": "dragon_harness", "need": {"dragon_scale": 3, "leather": 4, "iron": 2}},
	{"id": "biplane", "need": {"wood": 14, "iron": 8, "leather": 5}},
	{"id": "potion", "need": {"herb": 2, "water": 1}},
	{"id": "elixir", "need": {"glow_mushroom": 2, "crystal_shard": 1, "water": 1}},
	{"id": "cooked_meat", "need": {"meat": 2, "wood": 1}},
	{"id": "mushroom_stew", "need": {"glow_mushroom": 2, "cooked_meat": 1, "water": 1}},
	{"id": "mossy_block", "need": {"stone": 2, "herb": 1}},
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
var dragon_tamed := false
var saved_vehicle_kind := ""

var chunk_states: Dictionary = {}
var spawned_bosses: Dictionary = {}
var structures: Dictionary = {}
var ui_inventory_open := false
var ui_craft_open := false
var ui_pause := false
var loaded_save := false
var last_saved_at := ""
var audio_settings := {"Master": 1.0, "Music": 1.0, "SFX": 1.0}
var _cave_light_texture: GradientTexture2D


func _ready() -> void:
	_load_audio_settings()
	_reset_inventory()
	if not load_game():
		seed_value = randi()
		checkpoint_y = ground_height(0) - 48.0
		add_item("wood_sword", 1)
		add_item("meat", 3)
		add_item("water", 3)
		add_item("wood", 8)


func audio_volume(bus_name: String) -> float:
	return float(audio_settings.get(bus_name, 1.0))


func set_audio_volume(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		push_error("Nie znaleziono magistrali audio: %s" % bus_name)
		return
	var volume := clampf(value, 0.0, 1.0)
	audio_settings[bus_name] = volume
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume, 0.001)))
	var config := ConfigFile.new()
	for bus in audio_settings:
		config.set_value("audio", str(bus), float(audio_settings[bus]))
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Nie można zapisać ustawień dźwięku: %s" % error_string(error))


func play_tone(frequency: float, duration: float = 0.1) -> void:
	var player := AudioStreamPlayer.new()
	player.bus = "SFX"
	player.stream = _make_tone(frequency, duration)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


func _make_tone(frequency: float, duration: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var sample_count := int(float(stream.mix_rate) * duration)
	var samples := PackedByteArray()
	for i in sample_count:
		var time := float(i) / float(stream.mix_rate)
		var envelope := exp(-time * 12.0)
		var sample := int(4800.0 * envelope * sin(TAU * frequency * time))
		samples.append(sample & 0xff)
		samples.append((sample >> 8) & 0xff)
	stream.data = samples
	return stream


func _load_audio_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Nie można wczytać ustawień dźwięku: %s" % error_string(error))
	for bus_name in audio_settings:
		var volume := clampf(float(config.get_value("audio", bus_name, audio_settings[bus_name])), 0.0, 1.0)
		audio_settings[bus_name] = volume
		var bus_index := AudioServer.get_bus_index(bus_name)
		if bus_index >= 0:
			AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume, 0.001)))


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
		"vehicle":
			var player := get_tree().get_first_node_in_group("player")
			var world: Node = player.get_parent() if player else null
			if world and world.has_method("deploy_vehicle"):
				var already_tamed := dragon_tamed
				if world.deploy_vehicle(str(slot.id)):
					match str(slot.id):
						"mine_cart":
							log_message.emit("Wsiadłeś do wózka. E, aby wysiąść.")
						"dragon_harness":
							if already_tamed:
								log_message.emit("Dosiadłeś smoka. W/S: wysokość, A/D: lot, E: lądowanie.")
							else:
								log_message.emit("Oswojono smoka! Użyj uprzęży ponownie, aby dosiąść.")
						"biplane":
							log_message.emit("Wsiadłeś do dwupłatowca. W/S: wysokość, A/D: lot, E: lądowanie.")
			else:
				log_message.emit("Pojazd można uruchomić tylko w świecie gry.")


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


func player_attack_cooldown() -> float:
	if equipped_weapon == "":
		return 0.48
	return float(item_def(equipped_weapon).get("cooldown", 0.38))


func player_attack_range() -> float:
	if equipped_weapon == "":
		return 38.0
	return float(item_def(equipped_weapon).get("attack_range", 38.0))


func player_attack_element() -> String:
	if equipped_weapon == "":
		return ""
	return str(item_def(equipped_weapon).get("element", ""))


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


func ground_height_at(world_x: float) -> float:
	var tile_x := int(floor(world_x / TILE))
	var tile_offset := fposmod(world_x, float(TILE)) / float(TILE)
	return lerpf(ground_height(tile_x), ground_height(tile_x + 1), tile_offset)


func get_cave_light_texture() -> GradientTexture2D:
	if _cave_light_texture == null:
		var gradient := Gradient.new()
		gradient.colors = PackedColorArray([Color(1, 1, 1, 0.68), Color(1, 1, 1, 0)])
		gradient.offsets = PackedFloat32Array([0.0, 1.0])
		_cave_light_texture = GradientTexture2D.new()
		_cave_light_texture.gradient = gradient
		_cave_light_texture.width = 64
		_cave_light_texture.height = 64
		_cave_light_texture.fill = GradientTexture2D.FILL_RADIAL
	return _cave_light_texture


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
		_ensure_chunk_pickups(index, saved_state)
		_ensure_chunk_shrine(index, saved_state)
		return saved_state
	if chunk_states.has(index):
		var legacy_state: Dictionary = chunk_states[index]
		_ensure_chunk_checkpoints(index, legacy_state)
		_ensure_chunk_pickups(index, legacy_state)
		_ensure_chunk_shrine(index, legacy_state)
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
	_ensure_chunk_pickups(index, state)
	_ensure_chunk_shrine(index, state)
	chunk_states[key] = state
	return state


func _ensure_chunk_pickups(index: int, state: Dictionary) -> void:
	if not (state.get("entities", []) is Array):
		state["entities"] = []
	var entities: Array = state["entities"]
	var rng := rng_for_chunk(index + 31103)
	var world_start := index * CHUNK_TILES
	for layer in range(3):
		var target_count := rng.randi_range(4, 6) if layer == 0 else rng.randi_range(2, 3)
		var existing_count := 0
		var occupied: Dictionary = {}
		for entity in entities:
			if int(entity.get("layer", 0)) != layer:
				continue
			occupied[int(entity.get("tx", -1))] = true
			if str(entity.get("kind", "")) == "loot":
				existing_count += 1
		var attempts := 0
		while existing_count < target_count and attempts < target_count * 16:
			attempts += 1
			var tx := rng.randi_range(2, CHUNK_TILES - 3)
			if occupied.has(tx):
				continue
			var world_tile := world_start + tx
			if layer == 0 and cave_entrance_at(world_tile):
				continue
			var item_id := _pick_map_item(rng, world_tile, layer)
			entities.append({
				"kind": "loot",
				"tx": tx,
				"item_id": item_id,
				"count": rng.randi_range(1, 2),
				"layer": layer,
				"collected": false,
			})
			occupied[tx] = true
			existing_count += 1
	state["entities"] = entities


func _pick_map_item(rng: RandomNumberGenerator, world_tile: int, layer: int) -> String:
	var biome := biome_at(world_tile)
	if layer > 0:
		if rng.randf() < 0.035:
			return "ancient_coin"
		if rng.randf() < 0.07:
			return "moonstone"
		if rng.randf() < 0.12:
			return ["fire_core", "frost_heart", "storm_essence", "venom_sac", "shadow_essence"][rng.randi_range(0, 4)]
		return ["stone", "iron", "glow_mushroom", "crystal_shard", "herb"][rng.randi_range(0, 4)]
	if biome == "volcanic" and rng.randf() < 0.025:
		return "dragon_scale"
	match biome:
		"forest":
			return ["wood", "berries", "herb", "meat"][rng.randi_range(0, 3)]
		"desert":
			if rng.randf() < 0.035:
				return "ancient_coin"
			return ["stone", "water", "herb", "cactus_fruit"][rng.randi_range(0, 3)]
		"swamp":
			return ["herb", "glow_mushroom", "water", "berries"][rng.randi_range(0, 3)]
		"snow":
			return ["iron", "meat", "crystal_shard", "water"][rng.randi_range(0, 3)]
		"cherry_samurai":
			return ["berries", "sakura_petal", "sakura_petal", "herb", "ancient_coin"][rng.randi_range(0, 4)]
		"volcanic":
			return ["stone", "iron", "crystal_shard", "glow_mushroom"][rng.randi_range(0, 3)]
	return ["wood", "stone", "herb", "berries", "water"][rng.randi_range(0, 4)]


func _ensure_chunk_shrine(index: int, state: Dictionary) -> void:
	if not (state.get("entities", []) is Array):
		state["entities"] = []
	var entities: Array = state["entities"]
	for entity in entities:
		if str(entity.get("kind", "")) == "shrine":
			return
	var rng := rng_for_chunk(index + 91733)
	if rng.randf() >= 0.16:
		return
	var world_start := index * CHUNK_TILES
	var occupied: Dictionary = {}
	for entity in entities:
		if int(entity.get("layer", 0)) > 0:
			occupied[int(entity.get("tx", -1))] = true
	for _attempt in 12:
		var tx := rng.randi_range(5, CHUNK_TILES - 6)
		if occupied.has(tx) or cave_entrance_at(world_start + tx):
			continue
		entities.append({
			"kind": "shrine",
			"tx": tx,
			"layer": rng.randi_range(1, 2),
			"used": false,
		})
		state["entities"] = entities
		return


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


func save_game(px: float, py: float, notify := false) -> bool:
	player_x = px
	player_y = py
	last_saved_at = Time.get_datetime_string_from_system()
	var data := {
		"version": 2,
		"scene": "res://World.tscn",
		"saved_at": last_saved_at,
		"explored_chunks": chunk_states.keys(),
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
		"dragon_tamed": dragon_tamed,
		"vehicle_kind": _active_vehicle_kind(),
		"hotbar": selected_hotbar,
		"inventory": inventory,
		"chunks": chunk_states,
		"bosses": spawned_bosses,
		"checkpoint_x": checkpoint_x,
		"checkpoint_y": checkpoint_y,
		"structures": structures,
	}
	var file := FileAccess.open(SAVE_TEMP_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Nie można utworzyć tymczasowego zapisu gry: %s" % error_string(FileAccess.get_open_error()))
		log_message.emit("Nie udało się zapisać gry.")
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	file = null
	var save_absolute := ProjectSettings.globalize_path(SAVE_PATH)
	var temp_absolute := ProjectSettings.globalize_path(SAVE_TEMP_PATH)
	var backup_absolute := ProjectSettings.globalize_path(SAVE_BACKUP_PATH)
	var had_save := FileAccess.file_exists(SAVE_PATH)
	if had_save:
		var existing_save := _read_save(SAVE_PATH)
		if not existing_save.is_empty():
			if FileAccess.file_exists(SAVE_BACKUP_PATH):
				DirAccess.remove_absolute(backup_absolute)
			var backup_error := DirAccess.copy_absolute(save_absolute, backup_absolute)
			if backup_error != OK:
				push_error("Nie można zabezpieczyć poprzedniego zapisu: %s" % error_string(backup_error))
				log_message.emit("Nie udało się zabezpieczyć poprzedniego zapisu.")
				DirAccess.remove_absolute(temp_absolute)
				return false
		var remove_error := DirAccess.remove_absolute(save_absolute)
		if remove_error != OK:
			push_error("Nie można zastąpić poprzedniego zapisu: %s" % error_string(remove_error))
			log_message.emit("Nie udało się zastąpić poprzedniego zapisu.")
			DirAccess.remove_absolute(temp_absolute)
			return false
	var rename_error := DirAccess.rename_absolute(temp_absolute, save_absolute)
	if rename_error != OK:
		push_error("Nie można zatwierdzić zapisu gry: %s" % error_string(rename_error))
		if had_save:
			DirAccess.copy_absolute(backup_absolute, save_absolute)
		log_message.emit("Nie udało się zapisać gry.")
		return false
	if notify:
		log_message.emit("Gra zapisana · %s · poziom %d" % [last_saved_at, level])
	loaded_save = true
	return true


func save_current_game(notify := false) -> bool:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return false
	return save_game(player.global_position.x, player.global_position.y, notify)


func _active_vehicle_kind() -> String:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return saved_vehicle_kind
	var current_kind: Variant = player.get("vehicle_kind")
	if current_kind != null and str(current_kind) != "":
		return str(current_kind)
	return saved_vehicle_kind


func load_game() -> bool:
	var parsed := _read_save(SAVE_PATH)
	var loaded_backup := false
	if parsed.is_empty():
		parsed = _read_save(SAVE_BACKUP_PATH)
		loaded_backup = not parsed.is_empty()
	if parsed.is_empty():
		if FileAccess.file_exists(SAVE_PATH):
			push_error("Zapis gry jest uszkodzony, a kopia zapasowa jest niedostępna.")
			log_message.emit("Zapis jest uszkodzony. Rozpoczynam nową grę; plik pozostaje nienaruszony.")
		return false
	last_saved_at = str(parsed.get("saved_at", ""))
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
	dragon_tamed = bool(parsed.get("dragon_tamed", false))
	saved_vehicle_kind = str(parsed.get("vehicle_kind", ""))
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
	if loaded_backup:
		if FileAccess.file_exists(SAVE_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		var recovery_error := DirAccess.copy_absolute(
			ProjectSettings.globalize_path(SAVE_BACKUP_PATH),
			ProjectSettings.globalize_path(SAVE_PATH)
		)
		if recovery_error != OK:
			push_warning("Wczytano kopię zapasową, ale nie udało się odtworzyć pliku głównego: %s" % error_string(recovery_error))
	inventory_changed.emit()
	stats_changed.emit()
	loaded_save = true
	return true


func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Nie można odczytać zapisu %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return {}
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	if parse_error != OK:
		push_warning("Pominięto zapis z błędnym JSON-em (%s, linia %d): %s" % [
			path, parser.get_error_line(), parser.get_error_message()
		])
		return {}
	var parsed: Variant = parser.data
	if not (parsed is Dictionary):
		push_warning("Pominięto nieprawidłowy plik zapisu: %s" % path)
		return {}
	if not parsed.has("seed") or not (parsed.get("inventory", []) is Array):
		push_warning("Pominięto niekompletny plik zapisu: %s" % path)
		return {}
	for key in ["seed", "hp", "max_hp", "hunger", "thirst", "xp", "level", "px", "py", "checkpoint_x", "checkpoint_y"]:
		if parsed.has(key) and typeof(parsed[key]) not in [TYPE_INT, TYPE_FLOAT]:
			push_warning("Pominięto zapis z nieprawidłowym polem %s: %s" % [key, path])
			return {}
	var inventory_data: Array = parsed.get("inventory", [])
	for slot in inventory_data:
		if slot == null:
			continue
		if not (slot is Dictionary) or not slot.has("id") or not slot.has("count"):
			push_warning("Pominięto zapis z nieprawidłowym slotem ekwipunku: %s" % path)
			return {}
		var count: Variant = slot.get("count")
		if not (slot.get("id") is String) or typeof(count) not in [TYPE_INT, TYPE_FLOAT] or int(count) < 1 or not is_equal_approx(float(count), roundf(float(count))):
			push_warning("Pominięto zapis z nieprawidłowym przedmiotem: %s" % path)
			return {}
	for key in ["chunks", "bosses", "structures"]:
		if parsed.has(key) and not (parsed[key] is Dictionary):
			push_warning("Pominięto zapis z nieprawidłowym polem %s: %s" % [key, path])
			return {}
	var chunks_data: Dictionary = parsed.get("chunks", {})
	for chunk_key in chunks_data:
		var chunk_state: Variant = chunks_data[chunk_key]
		if not (chunk_state is Dictionary) or not (chunk_state.get("entities", []) is Array):
			push_warning("Pominięto zapis z nieprawidłowym fragmentem świata: %s" % path)
			return {}
		for entity in chunk_state.get("entities", []):
			if not (entity is Dictionary):
				push_warning("Pominięto zapis z nieprawidłowym obiektem świata: %s" % path)
				return {}
	return parsed


func new_game() -> bool:
	for path in [SAVE_PATH, SAVE_TEMP_PATH, SAVE_BACKUP_PATH]:
		if FileAccess.file_exists(path):
			var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if remove_error != OK:
				push_error("Nie można usunąć poprzedniego zapisu %s: %s" % [path, error_string(remove_error)])
				log_message.emit("Nie można rozpocząć nowej gry — poprzedni zapis nie został usunięty.")
				return false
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
	dragon_tamed = false
	saved_vehicle_kind = ""
	chunk_states.clear()
	spawned_bosses.clear()
	structures.clear()
	last_saved_at = ""
	loaded_save = false
	add_item("wood_sword", 1)
	add_item("meat", 3)
	add_item("water", 3)
	add_item("wood", 8)
	stats_changed.emit()
	inventory_changed.emit()
	return true
