extends SceneTree

var failures := 0
var game: Node
var owns_game := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	game = root.get_node_or_null("Game")
	if game == null:
		game = load("res://scripts/Game.gd").new()
		game.name = "Game"
		root.add_child(game)
		owns_game = true
	game.seed_value = 41
	game.loaded_save = false
	var world: Node = load("res://World.tscn").instantiate()
	root.add_child(world)
	await process_frame
	world.set_process(false)
	var player := world.get_node("Player") as CharacterBody2D
	player.global_position = Vector2(40.0, float(game.call("ground_height", 0)) - 1.0)
	player.velocity = Vector2.ZERO
	var craft_event := InputEventKey.new()
	craft_event.physical_keycode = KEY_C
	craft_event.pressed = true
	_check(InputMap.event_is_action(craft_event, "craft"), "Klawisz C powinien być przypisany do craftingu.")
	player._unhandled_input(craft_event)
	_check(game.ui_craft_open, "Klawisz C powinien otworzyć listę receptur.")
	var craft_list := world.get_node("HUD/Root/CraftPanel/Scroll/List") as VBoxContainer
	_check(craft_list.get_child_count() > 0, "Panel C powinien pokazywać gotowe receptury.")
	if craft_list.get_child_count() > 0:
		_check((craft_list.get_child(0) as Button).text.begins_with("Katana sakury"), "Katana powinna być widoczna na początku listy craftingu.")
	player._unhandled_input(craft_event)
	_check(not game.ui_craft_open, "Klawisz C powinien zamknąć listę receptur.")
	for _frame in 3:
		await physics_frame
	var pause_menu := world.get_node("PauseMenu")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	pause_menu._input(escape)
	_check(paused, "ESC menu powinno wstrzymywać drzewo scen.")
	var paused_position := player.global_position
	Input.action_press("move_right")
	for _frame in 3:
		await physics_frame
	Input.action_release("move_right")
	_check(player.global_position.is_equal_approx(paused_position), "Postać nie powinna ruszać się podczas pauzy.")
	pause_menu._show_page("settings")
	pause_menu._input(escape)
	_check(paused and pause_menu.page == "pause", "ESC z ustawień powinno wracać do menu pauzy.")
	pause_menu._input(escape)
	_check(not paused, "Wznowienie powinno przywrócić rozgrywkę.")
	player.attack_cd = 0.0
	player._try_attack()
	for _frame in 2:
		await physics_frame
	_check(is_equal_approx(player.slash_collision.position.x, player.slash_shape.size.x * 0.5), "Hitbox ataku powinien ustawić pozycję CollisionShape2D, a nie RectangleShape2D.")
	_check(is_equal_approx(player.slash.position.x, 0.0), "Pozycja głównego obszaru ataku powinna pozostać bez przesunięcia.")
	var start_x := player.global_position.x
	Input.action_press("move_right")
	for _frame in 90:
		await physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x > start_x + 150.0, "Gracz powinien przejść po nierównym terenie bez blokowania się.")
	var generated_pickups := 0
	for entity in game.ensure_chunk_state(0).entities:
		if str(entity.get("kind", "")) == "loot":
			generated_pickups += 1
	_check(generated_pickups >= 8, "Odkrywane przedmioty powinny pojawiać się na powierzchni i w jaskiniach.")
	var shrine_entry: Dictionary = {}
	for chunk_index in range(20):
		for entity in game.ensure_chunk_state(chunk_index).entities:
			if str(entity.get("kind", "")) == "shrine":
				shrine_entry = entity
				break
		if not shrine_entry.is_empty():
			break
	_check(not shrine_entry.is_empty(), "Proceduralne fragmenty świata powinny zawierać rzadkie kapliczki.")
	if not shrine_entry.is_empty():
		var shrine: Area2D = load("res://scripts/Shrine.gd").new()
		shrine.setup(shrine_entry)
		world.get_node("Entities").add_child(shrine)
		var moonstone_count: int = game.count_item("moonstone")
		shrine.interact()
		_check(bool(shrine_entry.get("used", false)), "Kapliczka powinna zapisać aktywację.")
		_check(game.count_item("moonstone") == moonstone_count + 1, "Kapliczka powinna nagrodzić gracza kamieniem księżycowym.")
	var obstacle := StaticBody2D.new()
	obstacle.collision_layer = 1
	obstacle.collision_mask = 0
	var obstacle_shape := CollisionShape2D.new()
	var obstacle_rect := RectangleShape2D.new()
	obstacle_rect.size = Vector2(8.0, 8.0)
	obstacle_shape.shape = obstacle_rect
	obstacle_shape.position = Vector2(0.0, -4.0)
	obstacle.add_child(obstacle_shape)
	var obstacle_x := player.global_position.x + 36.0
	obstacle.global_position = Vector2(obstacle_x, game.ground_height_at(obstacle_x))
	world.get_node("Entities").add_child(obstacle)
	Input.action_press("move_right")
	for _frame in 75:
		await physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x > obstacle_x + 12.0, "Ruch powinien samoczynnie odzyskać kontrolę po niskiej przeszkodzie.")
	obstacle.queue_free()
	var checkpoint_script: Script = load("res://scripts/Checkpoint.gd")
	var checkpoint: Area2D = checkpoint_script.new()
	checkpoint.position = player.global_position
	game.checkpoint_x = -9999.0
	world.get_node("Entities").add_child(checkpoint)
	for _frame in 3:
		await physics_frame
	_check(is_equal_approx(game.checkpoint_x, checkpoint.global_position.x), "Dotknięcie checkpointu powinno aktywować go automatycznie.")
	game.save_current_game()
	var saved_position := Vector2(game.player_x, game.player_y)
	game.player_x = -5000.0
	game.chunk_states.clear()
	game.structures.clear()
	_check(game.load_game(), "Zapis checkpointu powinien dać się wczytać w świecie.")
	world.restore_saved_world()
	_check(player.global_position.is_equal_approx(saved_position), "Wczytanie powinno przywrócić pozycję zapisanego świata.")
	_check(world.loaded_chunks.size() > 0 and game.chunk_states.size() > 0, "Wczytanie powinno odtworzyć odwiedzone fragmenty świata.")

	var ladder: Area2D
	for entity in world.get_node("Entities").get_children():
		if entity.has_method("exit_to_surface"):
			ladder = entity
			break
	_check(ladder != null, "Wygenerowane zejście powinno mieć drabinę.")
	if ladder:
		player.global_position = Vector2(ladder.global_position.x, ladder.bottom_y - 1.0)
		player.velocity = Vector2.ZERO
		player.start_climbing(ladder)
		Input.action_press("climb_up")
		for _frame in 330:
			await physics_frame
		Input.action_release("climb_up")
		_check(not player.climbing, "Drabina powinna wyprowadzić gracza na powierzchnię.")
		_check(player.global_position.y < 500.0, "Po wspinaczce gracz powinien znaleźć się nad tunelem.")
		var surface_y: float = game.ground_height_at(player.global_position.x) - 1.0
		_check(absf(player.global_position.y - surface_y) < 2.0, "Wyjście powinno ustawiać postać przy powierzchni (gracz %.2f, teren %.2f)." % [player.global_position.y, surface_y])
		player.global_position = Vector2(ladder.global_position.x, ladder.bottom_y - 1.0)
		player.start_climbing(ladder)
		player._try_interact()
		_check(not player.climbing and player.global_position.y < 500.0, "Interakcja podczas wspinaczki powinna umożliwić awaryjny powrót na powierzchnię.")
		player.global_position = Vector2(ladder.global_position.x + 120.0, ladder.bottom_y - 1.0)
		player.velocity = Vector2.ZERO
		player._try_interact()
		_check(player.global_position.y < 500.0, "E poza zasięgiem drabiny powinno zapewnić awaryjne wyjście z jaskini.")
		player.global_position = Vector2(ladder.global_position.x, ladder.bottom_y - 1.0)
		_check(world.deploy_vehicle("mine_cart"), "Wózek górniczy powinien dać się rozłożyć w tunelu.")
		_check(player.mounted_vehicle != null, "Po rozłożeniu wózka postać powinna wsiąść.")
		player._try_interact()
		_check(player.mounted_vehicle == null, "E powinno pozwolić wysiąść z wózka.")
		player.invuln = 100.0
		for entity in world.get_node("Entities").get_children():
			if entity is CharacterBody2D and entity != player:
				entity.set_physics_process(false)
				entity.collision_layer = 0
				for child in entity.get_children():
					if child is Area2D:
						child.monitoring = false
		game.hp = game.max_hp
		player.global_position = Vector2(player.global_position.x, game.ground_height_at(player.global_position.x) - 1.0)
		player.velocity = Vector2.ZERO
		var dragon_record := {"alive": true}
		var dragon: Variant = load("res://scripts/Enemy.gd").new()
		dragon.setup("dragon", 10, dragon_record, false)
		dragon.position = player.global_position + Vector2(30.0, 0.0)
		dragon.set_physics_process(false)
		world.get_node("Entities").add_child(dragon)
		await process_frame
		dragon.hp = dragon.max_hp * 0.3
		_check(world.deploy_vehicle("dragon_harness"), "Uprząż powinna oswoić bliskiego, osłabionego smoka.")
		_check(game.dragon_tamed and not bool(dragon_record.alive), "Oswojenie powinno odblokować smoka i zapisać jego usunięcie ze świata.")
		_check(world.deploy_vehicle("dragon_harness"), "Po oswojeniu uprząż powinna pozwolić dosiąść smoka.")
		_check(player.vehicle_kind == "dragon" and player.flight_mode, "Oswojony smok powinien działać jako latający wierzchowiec.")
		var takeoff_y := player.global_position.y
		var takeoff_x := player.global_position.x
		Input.action_press("climb_up")
		Input.action_press("move_right")
		for _frame in 45:
			await physics_frame
		Input.action_release("climb_up")
		Input.action_release("move_right")
		_check(player.global_position.y < takeoff_y - 20.0, "Smok powinien reagować na sterowanie wysokością.")
		_check(player.global_position.x > takeoff_x + 20.0, "Smok powinien reagować na sterowanie poziomym.")
		_check(player.vehicle_kind == "dragon", "Sterowanie lotem nie powinno przypadkowo zsiadać ze smoka.")
		_check(game.save_current_game(), "Zapis podczas lotu powinien się udać.")
		game.dragon_tamed = false
		game.saved_vehicle_kind = ""
		_check(game.load_game(), "Oswojenie smoka i lot powinny być możliwe do wczytania.")
		_check(game.dragon_tamed and game.saved_vehicle_kind == "dragon", "Wczytanie powinno zachować oswojenie i aktywny lot.")
		world.restore_saved_world()
		_check(player.vehicle_kind == "dragon" and player.flight_mode, "Wczytanie powinno ponownie dosadzić gracza na smoka.")
		player._try_interact()
		_check(player.landing_mode, "E powinno rozpocząć bezpieczne lądowanie smoka.")
		for _frame in 150:
			if player.mounted_vehicle == null:
				break
			await physics_frame
		_check(player.mounted_vehicle == null, "E powinno pozwolić zsiąść ze smoka.")
		player.global_position = Vector2(player.global_position.x, game.ground_height_at(player.global_position.x) - 1.0)
		player.velocity = Vector2.ZERO
		_check(world.deploy_vehicle("biplane"), "Dwupłatowiec powinien dać się uruchomić na powierzchni.")
		_check(player.vehicle_kind == "biplane" and player.flight_mode, "Dwupłatowiec powinien zapewniać sterowany lot.")
		var plane_takeoff_x := player.global_position.x
		var plane_takeoff_y := player.global_position.y
		Input.action_press("climb_up")
		Input.action_press("move_left")
		for _frame in 45:
			await physics_frame
		Input.action_release("climb_up")
		Input.action_release("move_left")
		_check(player.global_position.x < plane_takeoff_x - 20.0 and player.global_position.y < plane_takeoff_y - 20.0, "Dwupłatowiec powinien reagować na sterowanie lotem.")
		_check(game.save_current_game(), "Lot dwupłatowcem powinien dać się zapisać.")
		game.saved_vehicle_kind = ""
		_check(game.load_game(), "Zapis dwupłatowca powinien dać się wczytać.")
		world.restore_saved_world()
		_check(player.vehicle_kind == "biplane" and player.flight_mode, "Wczytanie powinno odtworzyć aktywny dwupłatowiec.")
		player._try_interact()
		_check(player.landing_mode, "E powinno rozpocząć bezpieczne lądowanie dwupłatowca.")
		for _frame in 150:
			if player.mounted_vehicle == null:
				break
			await physics_frame
		_check(player.mounted_vehicle == null and not player.flight_mode, "E powinno pozwolić wylądować i zsiąść z dwupłatowca.")

	world.queue_free()
	if owns_game:
		game.queue_free()
	await process_frame
	if failures > 0:
		quit(1)
	else:
		print("Movement tests passed.")
		quit(0)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	failures += 1
	push_error(message)
