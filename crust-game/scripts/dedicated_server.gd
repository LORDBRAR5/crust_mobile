extends SceneTree

func _initialize() -> void:
	call_deferred("_start_server")

func _start_server() -> void:
	var port := 9080
	var args := OS.get_cmdline_user_args()
	for index in range(args.size()):
		if args[index] == "--port" and index + 1 < args.size():
			port = clampi(int(args[index + 1]), 1024, 65535)
	var session := Node.new()
	session.set_script(load("res://scripts/network_session.gd"))
	root.add_child(session)
	var result: Error = session.host(port)
	if result != OK:
		push_error("CRUST dedicated server failed to start: %s" % error_string(result))
		quit(1)
		return
	print("CRUST dedicated WebSocket match server listening on port %d" % port)
