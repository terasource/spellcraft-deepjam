extends SceneTree

var _failures: int = 0
var _hit_events: Array[Dictionary] = []
var _finished_ids: Array[int] = []
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return false
	_ran = true

	_test_front_arc_geometry()
	_test_attack_lifecycle_and_dedup()

	if _failures == 0:
		print("[PASS] attack_test.gd: all assertions passed.")
		quit(0)
	else:
		printerr("[FAIL] attack_test.gd: %d assertion(s) failed." % _failures)
		quit(1)
	return true


func _test_front_arc_geometry() -> void:
	var runner_script: GDScript = load("res://combat/attack_runner.gd")
	var origin := Vector3.ZERO
	var forward := Vector3.FORWARD

	_check(
		"front target within range is inside arc",
		runner_script.is_in_front_arc(origin, forward, Vector3(0.0, 0.0, -1.5), 2.1, 110.0, 0.36),
		"z=-1.5"
	)
	_check(
		"target behind attacker is outside arc",
		not runner_script.is_in_front_arc(origin, forward, Vector3(0.0, 0.0, 1.5), 2.1, 110.0, 0.36),
		"z=+1.5"
	)
	_check(
		"target beyond range is outside arc",
		not runner_script.is_in_front_arc(origin, forward, Vector3(0.0, 0.0, -3.5), 2.1, 110.0, 0.36),
		"z=-3.5"
	)
	_check(
		"side target at 90 degrees is outside 110 deg arc",
		not runner_script.is_in_front_arc(origin, forward, Vector3(1.5, 0.0, 0.0), 2.1, 110.0, 0.36),
		"x=+1.5"
	)


func _test_attack_lifecycle_and_dedup() -> void:
	var runner_script: GDScript = load("res://combat/attack_runner.gd")
	var dummy_scene: PackedScene = load("res://lab/dummy.tscn")

	var runner: Node = runner_script.new()
	runner.hit_confirmed.connect(_on_hit_confirmed)
	runner.attack_finished.connect(_on_attack_finished)
	root.add_child(runner)

	var front_dummy: Node3D = dummy_scene.instantiate()
	front_dummy.set("entity_id", 101)
	front_dummy.position = Vector3(0.0, 0.0, -1.5)
	root.add_child(front_dummy)

	var back_dummy: Node3D = dummy_scene.instantiate()
	back_dummy.set("entity_id", 102)
	back_dummy.position = Vector3(0.0, 0.0, 1.5)
	root.add_child(back_dummy)

	var candidates: Array = [front_dummy, back_dummy]

	# Start first swing facing -Z
	var first_id: int = runner.try_start_staff_attack(Vector3.ZERO, Vector3.FORWARD)
	_check("first attack gets positive id", first_id > 0, "id=%d" % first_id)
	_check("overlapping attack while busy returns 0", runner.try_start_staff_attack(Vector3.ZERO, Vector3.FORWARD) == 0, "busy")

	# Step across windup -> multiple active frames -> recovery -> idle
	for _i in range(25):
		runner.step(0.02, candidates)

	var front_hp: Node = front_dummy.get_node("Health")
	var back_hp: Node = back_dummy.get_node("Health")
	_check("swing finishes back in IDLE", not runner.is_busy(), "phase=%d" % runner.get("phase"))
	_check("attack_finished emitted for first_id", _finished_ids.has(first_id), str(_finished_ids))
	_check("front dummy takes exactly 10 damage", front_hp.get("current_health") == 90, str(front_hp.get("current_health")))
	_check("back dummy takes 0 damage", back_hp.get("current_health") == 100, str(back_hp.get("current_health")))
	_check("hit_confirmed emitted exactly once", _hit_events.size() == 1, "hits=%d" % _hit_events.size())

	# Second swing must have strictly greater ID and deal another 10 damage
	var second_id: int = runner.try_start_staff_attack(Vector3.ZERO, Vector3.FORWARD)
	_check("second attack gets unique greater id", second_id > first_id, "%d > %d" % [second_id, first_id])
	for _i in range(25):
		runner.step(0.02, candidates)

	_check("second swing reduces front dummy to 80", front_hp.get("current_health") == 80, str(front_hp.get("current_health")))
	_check("back dummy still at 100", back_hp.get("current_health") == 100, str(back_hp.get("current_health")))
	_check("total hit_confirmed events == 2", _hit_events.size() == 2, "hits=%d" % _hit_events.size())

	front_dummy.free()
	back_dummy.free()
	runner.free()


func _on_hit_confirmed(attack_id: int, _target: Node, target_entity_id: int, hit_step: int, damage: int) -> void:
	_hit_events.append({
		"attack_id": attack_id,
		"target_entity_id": target_entity_id,
		"hit_step": hit_step,
		"damage": damage,
	})


func _on_attack_finished(attack_id: int) -> void:
	_finished_ids.append(attack_id)


func _check(label: String, condition: bool, detail: String) -> void:
	if condition:
		print("  OK   %s (%s)" % [label, detail])
	else:
		_failures += 1
		printerr("  FAIL %s (%s)" % [label, detail])
