extends SceneTree

var failures := 0
var game: Node


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	game = load("res://scripts/Game.gd").new()
	game.name = "Game"
	root.add_child(game)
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
	var start_x := player.global_position.x
	Input.action_press("move_right")
	for _frame in 90:
		await physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x > start_x + 150.0, "Gracz powinien przejść po nierównym terenie bez blokowania się.")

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
