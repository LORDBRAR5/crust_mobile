extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_tests")

func _run_smoke_tests() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("Main scene could not be loaded")
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	game._on_mode_selected("TRAINING RANGE")
	await process_frame
	if game.targets_remaining != 5:
		_fail("Training range did not spawn five targets")
		return
	var targets := get_nodes_in_group("training_target")
	if targets.size() != 5:
		_fail("Training target group count was not five")
		return
	game._return_to_menu()
	await process_frame
	game._on_mode_selected("FOUNDRY • TEAM DEATHMATCH")
	await process_frame
	var enemies := get_nodes_in_group("enemy_players")
	if enemies.size() != 4:
		_fail("TDM did not spawn four AI opponents")
		return
	if not game.match_running:
		_fail("TDM match did not enter running state")
		return
	game.player.apply_damage(100)
	await process_frame
	if game.player.alive:
		_fail("Player damage did not trigger elimination")
		return
	print("CRUST MOBILE SMOKE TESTS PASSED: training setup, TDM setup, AI spawn, player damage")
	quit(0)

func _fail(message: String) -> void:
	push_error("CRUST MOBILE SMOKE TEST FAILED: " + message)
	quit(1)
