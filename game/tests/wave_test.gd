extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if not root.has_node("NetSession"):
		var session = load("res://net/session.gd").new()
		session.name = "NetSession"
		root.add_child(session)
	var main: Node = load("res://main/main.tscn").instantiate()
	root.add_child(main)
	var probe := preload("res://tests/wave_probe.gd").new()
	main.add_child(probe)
	await probe.packaged("solo", 0)
