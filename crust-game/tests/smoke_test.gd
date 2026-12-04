extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_tests")

func _run_smoke_tests() -> void:
	var network_script = load("res://scripts/network_session.gd")
	if network_script == null:
		_fail("WebSocket network session script could not be loaded")
		return
	var session := Node.new()
	session.set_script(network_script)
	root.add_child(session)
	await process_frame
	if session.status != "Offline" or session.connected:
		_fail("Network session did not initialize safely in offline mode")
		return
	if not session.has_method("host") or not session.has_method("join") or not session.has_method("leave"):
		_fail("Network session host/join/leave API is incomplete")
		return
	session.leave()
	session.queue_free()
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
	if not game.player.has_method("toggle_view_mode"):
		_fail("Player view-mode toggle is missing")
		return
	game.player.toggle_view_mode()
	if not game.player.first_person or game.player.character_visual.visible:
		_fail("First-person view did not hide the third-person character")
		return
	game.player.toggle_view_mode()
	game.player.set_aiming(true)
	if not game.player.aiming:
		_fail("Aim-down-sights state did not enable")
		return
	game.player.set_aiming(false)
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
	enemies[0].apply_damage(100)
	await process_frame
	if game.red_score != 1:
		_fail("Eliminating an AI opponent did not award a red-team point")
		return
	game.player.apply_damage(100)
	await process_frame
	if game.player.alive:
		_fail("Player damage did not trigger elimination")
		return
	print("CRUST MOBILE SMOKE TESTS PASSED: network session initialization, offline mode, scene load, training setup, FPP/TPP, ADS, TDM setup, AI elimination scoring, player damage")
	quit(0)

func _fail(message: String) -> void:
	push_error("CRUST MOBILE SMOKE TEST FAILED: " + message)
	quit(1)
