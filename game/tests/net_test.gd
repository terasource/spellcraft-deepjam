extends SceneTree

const TEST_PORT_LIVE: int = 18777
const TEST_PORT_CLOSED: int = 18999

var _failures: int = 0
var _stage: int = 0
var _elapsed: float = 0.0

var _host_branch: Node = null
var _client_branch: Node = null
var _host_session: Node = null
var _client_session: Node = null
var _client_failed_count: int = 0


func _process(delta: float) -> bool:
	_elapsed += delta

	if _stage == 0:
		_stage = 1
		_setup_isolated_sessions()
		# 1. Offline flow check
		_host_session.start_offline()
		_check("offline mode active", _host_session.get_mode_name() == "offline", _host_session.get_mode_name())
		_check("offline peer id is 1", _host_session.get_local_peer_id() == 1, str(_host_session.get_local_peer_id()))
		_host_session.leave()
		_check("offline leave resets mode to none", _host_session.get_mode_name() == "none", _host_session.get_mode_name())

		# 2. Failed connection to closed port times out cleanly and keeps local_peer_id == 0 while connecting
		_client_session.set("connect_timeout_sec", 0.35)
		var join_closed_err: int = _client_session.join("127.0.0.1", TEST_PORT_CLOSED)
		_check("join closed port starts connecting (OK)", join_closed_err == OK, str(join_closed_err))
		_check("while connecting local_peer_id is 0", _client_session.get_local_peer_id() == 0, str(_client_session.get_local_peer_id()))
		_elapsed = 0.0
		return false

	# Poll custom multiplayer APIs manually each frame
	root.get_multiplayer().poll()
	get_multiplayer(NodePath("/root/ClientBranch")).poll()

	if _stage == 1 and _elapsed >= 0.5:
		_stage = 2
		_check("closed port timed out and emitted connection_failed", _client_failed_count == 1, "failed_count=%d" % _client_failed_count)
		_check("after timeout client mode resets to none", _client_session.get_mode_name() == "none", _client_session.get_mode_name())

		# 3. Retry after failed connection onto a live ENet host
		_client_session.set("connect_timeout_sec", 3.0)
		var host_err: int = _host_session.host(TEST_PORT_LIVE)
		_check("live ENet host started", host_err == OK, str(host_err))
		var retry_err: int = _client_session.join("127.0.0.1", TEST_PORT_LIVE)
		_check("retry join after failure returns OK", retry_err == OK, str(retry_err))
		_elapsed = 0.0
		return false

	if _stage == 2 and ((_client_session.get_local_peer_id() > 1 and _host_session.get_peer_ids().size() >= 2) or _elapsed >= 1.5):
		_stage = 3
		var host_id: int = _host_session.get_local_peer_id()
		var client_id: int = _client_session.get_local_peer_id()
		_check("host has peer_id 1", host_id == 1, str(host_id))
		_check("client has distinct peer_id > 1", client_id > 1 and client_id != host_id, "client_id=%d" % client_id)
		var host_peers: PackedInt32Array = _host_session.get_peer_ids()
		var client_peers: PackedInt32Array = _client_session.get_peer_ids()
		_check("host sees both peers", host_peers.size() == 2 and host_peers.has(1) and host_peers.has(client_id), str(host_peers))
		_check("client sees both peers", client_peers.size() == 2 and client_peers.has(1) and client_peers.has(client_id), str(client_peers))

		# 4. Client leaves -> host peer list shrinks back to [1]
		_client_session.leave()
		_elapsed = 0.0
		return false

	if _stage == 3 and _elapsed >= 0.25:
		_stage = 4
		var host_peers_after: PackedInt32Array = _host_session.get_peer_ids()
		_check("after client leaves host only sees self [1]", host_peers_after.size() == 1 and host_peers_after[0] == 1, str(host_peers_after))
		_host_session.leave()
		_teardown_isolated_sessions()
		_check_main_navigation_flow()

		if _failures == 0:
			print("[PASS] net_test.gd: all T05 & T10 checks passed.")
			quit(0)
		else:
			printerr("[FAIL] net_test.gd: %d check(s) failed." % _failures)
			quit(1)
		return true

	return false


func _setup_isolated_sessions() -> void:
	var session_script: GDScript = load("res://net/session.gd")

	_host_branch = Node.new()
	_host_branch.name = "HostBranch"
	root.add_child(_host_branch)
	_host_session = session_script.new()
	_host_branch.add_child(_host_session)

	_client_branch = Node.new()
	_client_branch.name = "ClientBranch"
	root.add_child(_client_branch)
	set_multiplayer(MultiplayerAPI.create_default_interface(), NodePath("/root/ClientBranch"))
	_client_session = session_script.new()
	_client_session.connection_failed.connect(func(_reason: String) -> void: _client_failed_count += 1)
	_client_branch.add_child(_client_session)


func _teardown_isolated_sessions() -> void:
	if _client_branch != null:
		set_multiplayer(null, NodePath("/root/ClientBranch"))
		_client_branch.free()
	if _host_branch != null:
		_host_branch.free()


func _check_main_navigation_flow() -> void:
	# T10: Main menu -> ArenaLab -> Main menu -> NetLab -> Main menu
	var net_autoload: Node = load("res://net/session.gd").new()
	net_autoload.name = "NetSession"
	root.add_child(net_autoload)

	var main_packed: PackedScene = load("res://main/main.tscn")
	var main_inst: Node = main_packed.instantiate()
	root.add_child(main_inst)

	main_inst.call("_open_arena_lab")
	_check("Main opens ArenaLab under World", main_inst.get_node("World").get_child_count() == 1, str(main_inst.get_node("World").get_child_count()))
	main_inst.call("show_main_menu")
	_check("TitlePanel visible after return from ArenaLab", (main_inst.get_node("UI/TitlePanel") as Control).visible, "TitlePanel")

	main_inst.call("_open_net_lab")
	_check("TitlePanel hidden when NetLab open", not (main_inst.get_node("UI/TitlePanel") as Control).visible, "NetLab open")
	main_inst.call("show_main_menu")
	_check("TitlePanel visible after return from NetLab", (main_inst.get_node("UI/TitlePanel") as Control).visible, "TitlePanel")

	main_inst.free()
	net_autoload.free()


func _check(label: String, condition: bool, detail: String) -> void:
	if condition:
		print("  OK   %s (%s)" % [label, detail])
	else:
		_failures += 1
		printerr("  FAIL %s (%s)" % [label, detail])
