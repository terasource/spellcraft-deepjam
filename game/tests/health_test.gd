extends SceneTree

var _failures: int = 0
var _died_count: int = 0
var _last_died_entity_id: int = -1
var _last_hp: int = -1
var _last_max: int = -1


func _init() -> void:
	var health_script: GDScript = load("res://combat/health.gd")
	var hp: Node = health_script.new()
	hp.set("max_health", 100)
	hp.set("entity_id", 42)
	hp.health_changed.connect(_on_health_changed)
	hp.died.connect(_on_died)
	root.add_child(hp)

	# 4 x 25 damage -> single death at 0
	for i in range(4):
		hp.apply_damage(25)

	_check("after 4x25 damage current == 0", hp.get("current_health") == 0, str(hp.get("current_health")))
	_check("after 4x25 damage is_dead == true", hp.is_dead(), str(hp.is_dead()))
	_check("after 4x25 damage died emitted once", _died_count == 1, "died_count=%d" % _died_count)
	_check("died signal carried entity_id 42", _last_died_entity_id == 42, "entity_id=%d" % _last_died_entity_id)

	# Overkill damage must not go negative or emit died again
	hp.apply_damage(50)
	_check("overkill keeps current == 0", hp.get("current_health") == 0, str(hp.get("current_health")))
	_check("overkill keeps died_count == 1", _died_count == 1, "died_count=%d" % _died_count)

	# Reset restores 100 and allows a fresh death event
	hp.reset_health()
	_check("reset restores current == 100", hp.get("current_health") == 100, str(hp.get("current_health")))
	_check("reset clears is_dead", not hp.is_dead(), str(hp.is_dead()))
	_check("health_changed reported 100/100", _last_hp == 100 and _last_max == 100, "%d/%d" % [_last_hp, _last_max])

	hp.apply_damage(100)
	_check("second lethal cycle emits died once more", _died_count == 2, "died_count=%d" % _died_count)

	hp.free()

	if _failures == 0:
		print("[PASS] health_test.gd: all assertions passed.")
		quit(0)
	else:
		printerr("[FAIL] health_test.gd: %d assertion(s) failed." % _failures)
		quit(1)


func _on_health_changed(current: int, maximum: int) -> void:
	_last_hp = current
	_last_max = maximum


func _on_died(entity_id: int) -> void:
	_died_count += 1
	_last_died_entity_id = entity_id


func _check(label: String, condition: bool, detail: String) -> void:
	if condition:
		print("  OK   %s (%s)" % [label, detail])
	else:
		_failures += 1
		printerr("  FAIL %s (%s)" % [label, detail])
