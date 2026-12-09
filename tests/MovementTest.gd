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
	var start_x := player.global_position.x
	Input.action_press("move_right")
	for _frame in 90:
		await physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x > start_x + 150.0, "Gracz powinien przejść po nierównym terenie bez blokowania się.")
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
