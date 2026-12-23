extends SceneTree

const EPSILON: float = 0.0001
const SPEED: float = 5.0

var _failures: int = 0


func _init() -> void:
	var move_math_script: GDScript = load("res://actors/move_math.gd")

	var v_zero: Vector3 = move_math_script.planar_velocity(Vector2.ZERO, SPEED)
	_check("zero input -> length 0", is_equal_approx(v_zero.length(), 0.0) and is_equal_approx(v_zero.y, 0.0), str(v_zero))

	var v_right: Vector3 = move_math_script.planar_velocity(Vector2(1.0, 0.0), SPEED)
	_check("right input -> (5, 0, 0)", is_equal_approx(v_right.x, 5.0) and is_equal_approx(v_right.z, 0.0) and is_equal_approx(v_right.y, 0.0), str(v_right))

	var v_diag: Vector3 = move_math_script.planar_velocity(Vector2(1.0, -1.0), SPEED)
	_check("diagonal input -> total speed 5, y=0", absf(v_diag.length() - 5.0) <= EPSILON and is_equal_approx(v_diag.y, 0.0), "%s (len=%.6f)" % [v_diag, v_diag.length()])

	var v_half: Vector3 = move_math_script.planar_velocity(Vector2(0.5, 0.0), SPEED)
	_check("half right input -> (2.5, 0, 0)", is_equal_approx(v_half.x, 2.5) and is_equal_approx(v_half.length(), 2.5) and is_equal_approx(v_half.y, 0.0), str(v_half))

	if _failures == 0:
		print("[PASS] move_test.gd: all 4 cases passed.")
		quit(0)
	else:
		printerr("[FAIL] move_test.gd: %d case(s) failed." % _failures)
		quit(1)


func _check(label: String, condition: bool, detail: String) -> void:
	if condition:
		print("  OK   %s (%s)" % [label, detail])
	else:
		_failures += 1
		printerr("  FAIL %s (%s)" % [label, detail])
