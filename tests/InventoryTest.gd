extends SceneTree

var failures := 0
var game: Variant
var death_count := 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	game = load("res://scripts/Game.gd").new()
	root.add_child(game)
	game.player_died.connect(_count_death)
	var original_inventory: Array = game.inventory.duplicate(true)
	var original_weapon: String = game.equipped_weapon
	var original_armor: String = game.equipped_armor
	var original_selected_hotbar: int = game.selected_hotbar
	var original_hp: float = game.hp
	var original_max_hp: float = game.max_hp
	var original_xp: int = game.xp
	var original_level: int = game.level
	var original_hunger: float = game.hunger
	var original_thirst: float = game.thirst
	var original_dragon_tamed: bool = game.dragon_tamed
	var original_vehicle_kind: String = game.saved_vehicle_kind

	game._reset_inventory()
	game.inventory[0] = {"id": "wood_sword", "count": 1}
	game.inventory[1] = {"id": "meat", "count": 3}
	game.equipped_weapon = "wood_sword"
	game.selected_hotbar = 0
	var damage_before: int = game.player_damage()
	_check(game.has_method("select_item_at"), "Powinna istnieć akcja wyboru przedmiotu bez jego użycia.")
	if game.has_method("select_item_at"):
		game.select_item_at(1)
		_check(game.selected_hotbar == 1, "Kliknięcie mięsa powinno wybrać jego slot.")
		_check(game.count_item("meat") == 3, "Samo wybranie mięsa nie może go zużyć.")
		_check(game.equipped_weapon == "wood_sword", "Wybranie mięsa nie może zmienić wyposażonych statystyk broni.")
		_check(game.player_damage() == damage_before, "Wybranie mięsa nie może zmienić obrażeń broni.")
		game.use_selected()
		_check(game.count_item("meat") == 2, "Q powinno zużyć dokładnie jedną sztukę wybranego mięsa.")
	game.inventory[2] = {"id": "iron_sword", "count": 1}
	game.inventory[3] = {"id": "steel_armor", "count": 1}
	game.equipped_armor = ""
	game.click_item_at(2)
	_check(game.equipped_weapon == "iron_sword", "Kliknięcie broni powinno od razu ją założyć.")
	game.click_item_at(3)
	_check(game.equipped_armor == "", "Kliknięcie zbroi nie powinno zakładać jej automatycznie.")
	game.use_selected()
	_check(game.equipped_armor == "steel_armor", "Q powinno nadal pozwalać założyć wybraną zbroję.")
	game.inventory[12] = {"id": "water", "count": 1}
	game.select_item_at(12)
	_check(game.selected_hotbar == 12, "Przedmiot poza hotbarem powinien być możliwy do wybrania.")

	game.hunger = 100.0
	game.thirst = 100.0
	var hunger_before: float = game.hunger
	var thirst_before: float = game.thirst
	game.tick_needs(10.0)
	_check(is_equal_approx(game.hunger, hunger_before - 1.6), "Głód powinien spadać wolniej.")
	_check(is_equal_approx(game.thirst, thirst_before - 2.0), "Pragnienie powinno spadać wolniej.")
	game.seed_value = 41
	for item_id in ["moonstone", "sakura_petal", "fire_core", "frost_heart", "storm_essence", "venom_sac", "shadow_essence", "cactus_fruit", "mushroom_stew", "crystal_sword", "fire_sword", "ice_sword", "storm_sword", "venom_sword", "shadow_sword", "obsidian_armor", "sakura_katana", "ronin_armor", "mine_cart", "dragon_harness", "biplane"]:
		_check(game.ITEMS.has(item_id), "%s powinien istnieć jako przedmiot w grze." % item_id)
	_check(game.item_def("crystal_sword").damage > game.item_def("steel_sword").damage, "Kryształowy miecz powinien być ulepszeniem stalowego.")
	_check(game.item_def("obsidian_armor").defense > game.item_def("steel_armor").defense, "Obsydianowa zbroja powinna zapewniać lepszą ochronę niż stalowa.")
	_check(game.item_def("sakura_katana").damage > game.item_def("steel_sword").damage, "Katana sakury powinna być silną bronią późniejszego etapu.")
	var elemental_recipe_ids: Array[String] = []
	var new_recipe_ids: Array[String] = []
	for recipe_data in game.RECIPES:
		new_recipe_ids.append(str(recipe_data.id))
		if str(recipe_data.id) in ["fire_sword", "ice_sword", "storm_sword", "venom_sword", "shadow_sword"]:
			elemental_recipe_ids.append(str(recipe_data.id))
	_check(new_recipe_ids.has("crystal_sword") and new_recipe_ids.has("obsidian_armor") and new_recipe_ids.has("mushroom_stew") and new_recipe_ids.has("mine_cart") and new_recipe_ids.has("sakura_katana") and new_recipe_ids.has("ronin_armor"), "Nowe przedmioty powinny mieć receptury craftingu.")
	_check(elemental_recipe_ids.size() == 5, "Każdy miecz żywiołów powinien mieć działającą recepturę craftingu.")
	_check(new_recipe_ids.has("dragon_harness") and new_recipe_ids.has("biplane"), "Uprząż smoka i dwupłatowiec powinny mieć przepisy craftingu.")
	game.equipped_weapon = "storm_sword"
	_check(game.player_attack_element() == "storm" and game.player_attack_range() == 50.0 and game.player_attack_cooldown() < 0.38, "Miecz burzy powinien zmieniać żywioł, zasięg i szybkość ataku.")
	game.equipped_weapon = "wood_sword"
	var katana_recipe: Dictionary = {}
	for recipe_data in game.RECIPES:
		if str(recipe_data.id) == "sakura_katana":
			katana_recipe = recipe_data
			break
	_check(not katana_recipe.is_empty(), "Receptura katany powinna być dostępna.")
	game._reset_inventory()
	game.inventory[0] = {"id": "iron", "count": 4}
	game.inventory[1] = {"id": "leather", "count": 1}
	game.inventory[2] = {"id": "sakura_petal", "count": 2}
	_check(game.can_craft(katana_recipe), "Wymagane składniki powinny odblokować crafting katany.")
	_check(game.craft(katana_recipe), "Kliknięcie receptury z kompletem składników powinno wytworzyć katanę.")
	_check(game.count_item("sakura_katana") == 1, "Wytworzona katana powinna trafić do ekwipunku.")
	game._reset_inventory()
	game.inventory[0] = {"id": "cactus_fruit", "count": 1}
	game.selected_hotbar = 0
	game.hunger = 30.0
	game.thirst = 30.0
	game.use_selected()
	_check(game.hunger == 44.0 and game.thirst == 54.0, "Owoc kaktusa powinien zaspokajać głód i pragnienie.")
	var found_shrine: Dictionary = {}
	for chunk_index in range(20):
		for entity in game.ensure_chunk_state(chunk_index).entities:
			if str(entity.get("kind", "")) == "shrine":
				found_shrine = entity
				break
		if not found_shrine.is_empty():
			break
	_check(not found_shrine.is_empty(), "Eksploracja powinna odkrywać rzadkie kapliczki w podziemiach.")
	_check(game.biome_at(500) == "cherry_samurai", "Przed startem walk z bossami powinien być dostępny biom sakury.")
	_check(game.biome_colors("cherry_samurai").has("foliage"), "Biom sakury powinien definiować kolor kwitnących drzew.")
	_check(game.FIRST_BOSS_TILES < 12000 and game.NEXT_BOSS_EVERY < 10000, "Bossy powinny pojawiać się częściej niż wcześniej.")
	_check(game.boss_tile_for_distance(4000) == 4000, "Drugi boss powinien pojawić się po kolejnym stałym dystansie.")
	_check(game.next_boss_tiles(1800) == 2200, "HUD powinien poprawnie pokazywać dystans do kolejnego bossa.")
	var samurai_rng := RandomNumberGenerator.new()
	samurai_rng.seed = 7
	var found_samurai := false
	for _attempt in 100:
		if game._pick_mob(samurai_rng, 500, 500) == "samurai":
			found_samurai = true
			break
	_check(found_samurai, "W biomie sakury powinny pojawiać się samuraje.")
	var samurai: Variant = load("res://scripts/Enemy.gd").new()
	samurai.setup("samurai", 20, {}, false)
	var samurai_drops: Array = samurai._roll_drops()
	var drops_petals := false
	for drop in samurai_drops:
		if str(drop.get("id", "")) == "sakura_petal":
			drops_petals = true
			break
	_check(drops_petals, "Samuraje powinni zawsze upuszczać płatki potrzebne do katany.")
	samurai.free()
	var boss: Variant = load("res://scripts/Enemy.gd").new()
	boss.setup("boss", 56, {}, true)
	_check(boss.max_hp >= 520.0 and boss.damage >= 34, "Boss powinien mieć podwyższoną wytrzymałość i obrażenia.")
	_check(boss.bar_bg.size.x >= 96, "Boss powinien mieć większy pasek zdrowia.")
	_check(boss.vis.get_child_count() >= 14, "Boss powinien zbudować zbroję, hełm i katanę.")
	boss.free()
	var elemental_enemy: Variant = load("res://scripts/Enemy.gd").new()
	elemental_enemy.setup("slime", 0, {}, false)
	root.add_child(elemental_enemy)
	var hp_before_element: float = float(elemental_enemy.hp)
	elemental_enemy.hit(18, 30, "ice")
	_check(elemental_enemy.status_effect == "ice" and elemental_enemy.status_time > 0.0, "Miecz lodu powinien nakładać spowolnienie.")
	elemental_enemy._tick_status_effect(3.0)
	_check(elemental_enemy.status_effect == "", "Spowolnienie powinno wygasać po określonym czasie.")
	elemental_enemy.hit(18, 30, "fire")
	var hp_before_burn: float = float(elemental_enemy.hp)
	elemental_enemy._tick_status_effect(0.9)
	_check(elemental_enemy.hp < hp_before_burn and elemental_enemy.hp < hp_before_element, "Miecz ognia powinien podpalać i zadawać obrażenia w czasie.")
	elemental_enemy.free()
	var volcanic_tile := -1
	for tile in range(1100, 1450):
		if game.biome_at(tile) == "volcanic":
			volcanic_tile = tile
			break
	_check(volcanic_tile >= 0, "Świat powinien generować biom wulkaniczny.")
	if volcanic_tile >= 0:
		var volcanic_rng := RandomNumberGenerator.new()
		volcanic_rng.seed = 9
		var found_dragon := false
		for _attempt in 100:
			if game._pick_mob(volcanic_rng, 1200, volcanic_tile) == "dragon":
				found_dragon = true
				break
		_check(found_dragon, "W biomie wulkanicznym powinny pojawiać się smoki.")
		var dragon: Variant = load("res://scripts/Enemy.gd").new()
		dragon.setup("dragon", 38, {}, false)
		_check(dragon.max_hp >= 180.0 and dragon.damage >= 25 and dragon.wings.size() >= 2, "Smok powinien mieć wysoką wytrzymałość, silny atak i animowane skrzydła.")
		_check(dragon.breath_visual != null and dragon.breath_visual.get_child_count() >= 2, "Smok powinien mieć wizualny atak ogniem.")
		dragon.free()
	var checkpoint_state: Dictionary = game.ensure_chunk_state(3)
	var has_checkpoint := false
	for entity in checkpoint_state.entities:
		if str(entity.get("kind", "")) == "checkpoint" and int(entity.get("tx", -1)) + 3 * game.CHUNK_TILES == 100:
			has_checkpoint = true
			break
	_check(has_checkpoint, "Punkt kontrolny powinien pojawiać się dokładnie co 100 kratek.")
	game.chunk_states["6"] = {"entities": []}
	var migrated_state: Dictionary = game.ensure_chunk_state(6)
	var migrated_checkpoint := false
	for entity in migrated_state.entities:
		if str(entity.get("kind", "")) == "checkpoint" and int(entity.get("tx", -1)) + 6 * game.CHUNK_TILES == 200:
			migrated_checkpoint = true
			break
	_check(migrated_checkpoint, "Starszy zapis świata powinien otrzymać brakujący punkt kontrolny.")
	var surface_mobs := 0
	for entity in checkpoint_state.entities:
		if str(entity.get("kind", "")) == "mob" and int(entity.get("layer", 0)) == 0:
			surface_mobs += 1
	_check(surface_mobs >= 1, "Każdy wygenerowany fragment powinien mieć co najmniej jednego potwora na powierzchni.")
	_check(game.cave_floor(400, 0) > game.cave_roof(400, 0), "Tunele powinny mieć przechodnią przestrzeń między stropem a podłogą.")
	var entrance_found := false
	for tile in range(0, 112):
		if game.cave_entrance_at(tile):
			entrance_found = true
			break
	_check(entrance_found, "W proceduralnym świecie powinny generować się wejścia do jaskiń.")
	var cave_mob_found := false
	for chunk_index in range(20):
		for entity in game.ensure_chunk_state(chunk_index).entities:
			if str(entity.get("kind", "")) == "mob" and int(entity.get("layer", 0)) > 0:
				cave_mob_found = true
				break
		if cave_mob_found:
			break
	_check(cave_mob_found, "Podziemne poziomy powinny generować własne potwory.")
	var chunk: Variant = load("res://scripts/Chunk.gd").new()
	chunk.build(1)
	_check(chunk._ledge_data().size() == 4, "Fragment świata powinien mieć półki na powierzchni i w obu poziomach jaskiń.")
	_check(chunk.ledge_cache.size() == 4, "Geometria półek powinna być obliczana raz i współdzielona przez rysowanie oraz kolizje.")
	_check(game.get_cave_light_texture() == game.get_cave_light_texture(), "Światła jaskiń powinny współdzielić jedną teksturę.")
	var terrain_bands := 0
	for child in chunk.get_children():
		if child is CollisionPolygon2D:
			terrain_bands += 1
	_check(terrain_bands >= 3, "Teren powinien używać gładkich kolizji z wyciętymi przejściami do tuneli.")
	chunk.free()
	var ladder: Variant = load("res://scripts/Ladder.gd").new()
	ladder.setup(41)
	_check(ladder.bottom_y > ladder.top_y and ladder.get_child_count() > 20, "Drabina powinna łączyć powierzchnię z dolnym tunelem i mieć widoczne szczeble.")
	ladder.free()
	var builder_ids := []
	for recipe_data in game.RECIPES:
		builder_ids.append(str(recipe_data.id))
	_check(builder_ids.has("wood_block") and builder_ids.has("stone_block"), "Rzemiosło powinno udostępniać oba materiały budowlane.")
	for kind in ["bat", "boar", "scorpion", "wraith"]:
		var creature: Variant = load("res://scripts/Enemy.gd").new()
		creature.setup(kind, 1, {}, false)
		_check(creature.max_hp > 0.0 and creature.vis.get_child_count() > 1, "%s powinien mieć statystyki i własny wygląd." % kind)
		creature.free()
	game.hp = 10.0
	death_count = 0
	game.take_damage(999.0)
	game.take_damage(1.0)
	_check(death_count == 1, "Śmierć powinna być zgłaszana tylko raz, dopóki gracz nie odrodzi się.")

	game._reset_inventory()
	game.inventory[0] = {"id": "wood", "count": 6}
	for i in range(1, game.INV_SIZE):
		game.inventory[i] = {"id": "filler_%d" % i, "count": 1}
	var recipe: Dictionary = {}
	for recipe_data in game.RECIPES:
		if str(recipe_data.id) == "wood_sword":
			recipe = recipe_data
			break
	_check(not recipe.is_empty(), "Podstawowa receptura drewnianego miecza powinna być dostępna.")
	_check(not game.can_craft(recipe), "Crafting powinien być zablokowany bez miejsca na wynik.")
	_check(not game.craft(recipe), "Crafting przy pełnym plecaku nie powinien się udać.")
	_check(game.count_item("wood") == 6, "Nieudany crafting nie może zużyć składników.")
	_check(game.count_item("wood_sword") == 0, "Nieudany crafting nie może dodać przedmiotu.")

	game._reset_inventory()
	game.inventory[0] = {"id": "wood", "count": 5}
	_check(game.craft(recipe), "Crafting powinien działać, gdy jest miejsce na wynik.")
	_check(game.count_item("wood") == 0, "Udany crafting powinien zużyć wymagane drewno.")
	_check(game.count_item("wood_sword") == 1, "Udany crafting powinien dodać jeden miecz.")

	game.seed_value = 9182
	game.inventory[5] = {"id": "crystal_shard", "count": 3}
	game.chunk_states["12"] = {"entities": [{"kind": "chest", "opened": true}]}
	game.structures["7:9"] = "mossy_block"
	game.checkpoint_x = 1600.0
	game.checkpoint_y = 300.0
	game.hp = 67.0
	game.dragon_tamed = true
	game.saved_vehicle_kind = "dragon"
	_check(game.save_game(3210.0, 420.0), "Zapis powinien zostać utworzony.")
	game.hp = 1.0
	game.dragon_tamed = false
	game.saved_vehicle_kind = ""
	game.inventory[5] = null
	game.chunk_states.clear()
	game.structures.clear()
	_check(game.load_game(), "Poprawny zapis powinien zostać wczytany.")
	_check(game.player_x == 3210.0 and game.player_y == 420.0, "Zapis powinien przywracać pozycję gracza.")
	_check(is_equal_approx(game.hp, 67.0), "Zapis powinien przywracać zdrowie.")
	_check(game.count_item("crystal_shard") == 3, "Zapis powinien przywracać ekwipunek.")
	_check(game.chunk_states.has("12") and game.structures.get("7:9") == "mossy_block", "Zapis powinien przywracać stan mapy i konstrukcje.")
	_check(game.checkpoint_x == 1600.0 and game.checkpoint_y == 300.0, "Zapis powinien przywracać checkpoint.")
	_check(game.dragon_tamed and game.saved_vehicle_kind == "dragon", "Zapis powinien zachować oswojenie smoka i aktywny wierzchowiec.")
	_check(game.last_saved_at != "", "Zapis powinien przechowywać datę i godzinę.")
	game.save_game(game.player_x, game.player_y)
	var corrupt_save := FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	corrupt_save.store_string("{uszkodzony zapis")
	corrupt_save = null
	game.hp = 1.0
	_check(game.load_game(), "Uszkodzony zapis główny powinien uruchomić odzyskiwanie z kopii.")
	_check(is_equal_approx(game.hp, 67.0), "Kopia zapasowa powinna przywracać ostatni poprawny stan.")
	var item_icon: Control = load("res://scripts/ItemIcon.gd").new()
	root.add_child(item_icon)
	for item_id in ["moonstone", "sakura_petal", "cactus_fruit", "mushroom_stew", "crystal_sword", "obsidian_armor", "sakura_katana", "ronin_armor", "mine_cart", "dragon_harness", "biplane"]:
		item_icon.setup(item_id)
		await process_frame
	await process_frame
	_check(item_icon.custom_minimum_size == Vector2(24, 24), "Przedmioty powinny mieć własną ikonę graficzną.")
	item_icon.queue_free()

	game.inventory = original_inventory
	game.equipped_weapon = original_weapon
	game.equipped_armor = original_armor
	game.selected_hotbar = original_selected_hotbar
	game.hp = original_hp
	game.max_hp = original_max_hp
	game.xp = original_xp
	game.level = original_level
	game.hunger = original_hunger
	game.thirst = original_thirst
	game.dragon_tamed = original_dragon_tamed
	game.saved_vehicle_kind = original_vehicle_kind
	if failures > 0:
		quit(1)
	else:
		print("Inventory tests passed.")
		quit(0)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	failures += 1
	push_error(message)


func _count_death() -> void:
	death_count += 1