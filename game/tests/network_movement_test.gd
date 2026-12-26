extends SceneTree

## Two independent processes exercise the real Main, NetSession and ENet RPCs.
var failures := 0
var main: Node
var session: Node
var is_client := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("[FAIL] ", message)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	is_client = not args.is_empty()
	session = root.get_node_or_null("NetSession")
	if not session:
		session = load("res://net/session.gd").new()
		session.name = "NetSession"
		root.add_child(session)
	main = load("res://main/main.tscn").instantiate()
	root.add_child(main)
	main._open_net_lab()
	var port := int(args[0]) if is_client else randi_range(22000, 49000)
	var panel: Control = main._active_ui_scene
	panel.port_input.value = port
	var pid := -1
	if is_client:
		panel.join_button.pressed.emit()
	else:
		panel.host_button.pressed.emit()
		var flags := ["--headless"] if DisplayServer.get_name() == "headless" else ["--windowed", "--resolution", "640x360", "--position", "660,60"]
		pid = OS.create_process(OS.get_executable_path(), flags + [
			"--path", ProjectSettings.globalize_path("res://"),
			"--script", get_script().resource_path, "--", str(port)])
	var deadline := Time.get_ticks_msec() + 18000
	while Time.get_ticks_msec() < deadline:
		await physics_frame
		var players := main.get_node_or_null("World/Players")
		if players != null and players.get_child_count() == 2:
			await _exercise(players)
			if not is_client:
				while OS.is_process_running(pid) and Time.get_ticks_msec() < deadline:
					await process_frame
				_check(OS.get_process_exit_code(pid) == 0, "client checks passed")
				await create_timer(0.3).timeout
				_check(players.get_child_count() == 1, "departed body removed")
				main.show_main_menu()
			_check(not main.has_node("World/Players"), "menu clears players")
			if failures == 0:
				print("[PASS] ", get_script().resource_path, " ", "client" if is_client else "host")
			await create_timer(0.2).timeout
			quit(0 if failures == 0 else 1)
			return
	printerr("[FAIL] two bodies did not spawn")
	quit(1)


func _exercise(players: Node) -> void:
	var local := players.get_node(str(session.get_local_peer_id()))
	var host := players.get_node("1") as CharacterBody3D
	var other := players.get_child(0) if players.get_child(1) == host else players.get_child(1)
	var arena: Node = main._active_world_scene
	_check(arena.player == local and arena.camera.current, "local camera")
	_check(local.local_control_enabled and local.aim_reticle.visible, "local input")
	var remote := host if is_client else other
	_check(not remote.local_control_enabled and not remote.aim_reticle.visible, "remote input disabled")
	var action := "move_down" if is_client else "move_right"
	Input.action_press(action)
	if is_client:
		var dash := InputEventAction.new()
		dash.action = "dash"
		dash.pressed = true
		players._unhandled_input(dash)
		players._unhandled_input(dash)
	await create_timer(0.45).timeout
	Input.action_release(action)
	await create_timer(0.45).timeout
	_check(host.position.x > -3.5 and absf(host.position.z - 2.5) < 0.05, "host moves only right %s" % host.position)
	_check(other.position.z > 0.5 and other.position.z < 2.8 and absf(other.position.x + 4.5) < 0.05, "client dashes once down %s" % other.position)
	_check(arena.camera_rig.position.distance_to(local.position) < 0.25, "camera follows owner")
	if is_client:
		players._on_state(0, {1: {"position": Vector3.ZERO, "yaw": 0.0}})
		_check(host.position != Vector3.ZERO, "old snapshot ignored")
		await create_timer(0.6).timeout
		main.show_main_menu()
	else:
		var id := int(str(other.name))
		var seq: int = players._inputs[id].seq
		players._receive_input(id, seq + 1, Vector2(5, 0), Vector3.ZERO)
		players._receive_input(id, seq + 2, Vector2.ZERO, Vector3(NAN, 0, 0))
		players._receive_input(id, seq - 1, Vector2.RIGHT, Vector3.ZERO)
		_check(players._inputs[id].seq == seq, "invalid and stale inputs ignored")
