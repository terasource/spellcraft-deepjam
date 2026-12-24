extends SceneTree

var _failures: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return false
	_ran = true

	_check_project_settings()
	_check_input_map()
	_check_session_contract()
	_check_scenes()

	if _failures == 0:
		print("[PASS] foundation_test.gd: all checks passed.")
		quit(0)
	else:
		printerr("[FAIL] foundation_test.gd: %d check(s) failed." % _failures)
		quit(1)
	return true


func _check_project_settings() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene", "")
	_check("main_scene is res://main/main.tscn", main_scene == "res://main/main.tscn", main_scene)
	var autoload: String = ProjectSettings.get_setting("autoload/NetSession", "")
	_check("autoload NetSession is *res://net/session.gd", autoload == "*res://net/session.gd", autoload)


func _check_input_map() -> void:
	var expected_keys: Dictionary = {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"dash": [KEY_SPACE],
		"staff_1": [KEY_1],
		"staff_2": [KEY_2],
		"item_1": [KEY_Q],
		"item_2": [KEY_F],
		"inventory": [KEY_TAB],
		"interact": [KEY_E],
		"pause": [KEY_ESCAPE],
	}

	for action in expected_keys.keys():
		_check("InputMap has action '%s'" % action, InputMap.has_action(action), action)
		if not InputMap.has_action(action):
			continue
		var found_codes: Array[int] = []
		for ev in InputMap.action_get_events(action):
			if ev is InputEventKey:
				found_codes.append((ev as InputEventKey).physical_keycode)
		for code in expected_keys[action]:
			_check("Action '%s' binds physical key %d" % [action, code], found_codes.has(code), str(found_codes))

	_check("InputMap has action 'attack'", InputMap.has_action("attack"), "attack")
	if InputMap.has_action("attack"):
		var has_left_mouse: bool = false
		for ev in InputMap.action_get_events("attack"):
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				has_left_mouse = true
		_check("Action 'attack' binds MOUSE_BUTTON_LEFT", has_left_mouse, str(has_left_mouse))


func _check_session_contract() -> void:
	var session_script: GDScript = load("res://net/session.gd")
	_check("session.gd loaded", session_script != null, "res://net/session.gd")
	if session_script == null:
		return
	var inst: Node = session_script.new()
	_check("NetSession has signal peer_joined", inst.has_signal("peer_joined"), "peer_joined")
	_check("NetSession has signal peer_left", inst.has_signal("peer_left"), "peer_left")
	inst.free()


func _check_scenes() -> void:
	var checks: Array[Dictionary] = [
		{"path": "res://main/main.tscn", "nodes": ["World", "MatchSync"]},
		{"path": "res://art/hero/hero_view.tscn", "nodes": ["ChibiBase", "hand_r", "hand_r/Grip", "hand_r/Grip/DraftStaff/Tip"]},
		{"path": "res://actors/player.tscn", "nodes": ["CollisionShape3D", "Visual", "Visual/HeroView", "Visual/SwingArcMesh", "AimReticle", "AttackRunner"]},
		{"path": "res://lab/dummy.tscn", "nodes": ["Health", "HealthLabel"]},
		{"path": "res://lab/arena_lab.tscn", "nodes": ["SpawnPoints/Spawn1", "SpawnPoints/Spawn2", "SpawnPoints/Spawn3", "SpawnPoints/Spawn4", "ScaleRef1m", "FallingCubeTest/FallingCube", "Player", "Dummy", "BackDummy", "CameraRig/Camera3D"]},
		{"path": "res://lab/net_lab.tscn", "nodes": ["Center/Panel/Margin/VBox/PeersList", "Center/Panel/Margin/VBox/LogOutput"]},
	]

	for entry in checks:
		var path: String = entry["path"]
		var packed: PackedScene = load(path)
		_check("Loaded scene %s" % path, packed != null, path)
		if packed == null:
			continue
		var inst: Node = packed.instantiate()
		_check("Instantiated scene %s" % path, inst != null, path)
		if inst != null:
			_check("%s root script attached" % path, inst.get_script() != null, str(inst.get_script()))
			for node_path in entry["nodes"]:
				_check("%s has node %s" % [path, node_path], inst.has_node(node_path), node_path)
			inst.free()


func _check(label: String, condition: bool, detail: String) -> void:
	if condition:
		print("  OK   %s (%s)" % [label, detail])
	else:
		_failures += 1
		printerr("  FAIL %s (%s)" % [label, detail])
