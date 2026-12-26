extends SceneTree

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("[FAIL] ", message)


func _run() -> void:
	var arena: Node = load("res://lab/arena_lab.tscn").instantiate()
	root.add_child(arena)
	var player: CharacterBody3D = arena.player
	player.local_control_enabled = false
	player.position = Vector3.ZERO
	await physics_frame
	player.face_target(Vector3.RIGHT)
	_check(player.try_dash(Vector2.ZERO), "dash from idle")
	_check(player.take_damage(10) == 0, "protected on start")
	for i in range(48):
		_check(not player.try_dash(Vector2.UP), "cooldown tick %d" % i)
		if i == 7:
			_check(player.take_damage(10) == 0, "protected at 117 ms")
		if i == 8:
			_check(player.take_damage(10) == 10, "vulnerable at 133 ms")
		await physics_frame
	_check(player.position.distance_to(Vector3(2.7, 0, 0)) < 0.05, "idle dash follows aim %s" % player.position)
	player.position = Vector3(0, 0, -5)
	_check(player.try_dash(Vector2.UP), "cooldown expires at 800 ms")
	for i in range(15):
		await physics_frame
	_check(player.position.z > -6 and player.position.z < -5.1, "dash blocked by north wall")
	if failures == 0:
		print("[PASS] T14 dash")
	quit(0 if failures == 0 else 1)
