extends SceneTree

const EPSILON: float = 0.001

var _failures: int = 0
var _step: int = 0
var _arena: Node3D = null


func _process(_delta: float) -> bool:
	if _step == 0:
		_step = 1
		root.size = Vector2i(1280, 720)
		var packed: PackedScene = load("res://lab/arena_lab.tscn")
		_check("arena_lab.tscn loaded", packed != null, "res://lab/arena_lab.tscn")
		if packed == null:
			quit(1)
			return true
		_arena = packed.instantiate()
		root.add_child(_arena)
		return false

	if _step == 1:
		_step = 2
		# Wait one physics frame so Jolt static bodies register in space
		return false

	_run_arena_and_player_checks()
	if _arena != null:
		_arena.free()

	if _failures == 0:
		print("[PASS] arena_player_test.gd: all T04 & T07 checks passed.")
		quit(0)
	else:
		printerr("[FAIL] arena_player_test.gd: %d check(s) failed." % _failures)
		quit(1)
	return true


func _run_arena_and_player_checks() -> void:
	var player: CharacterBody3D = _arena.get_node("Player")
	var cam: Camera3D = _arena.get_node("CameraRig/Camera3D")
	player.local_control_enabled = false

	# 1. T04: Four spawn points exist, inside 16x12 arena, unobstructed above floor
	var space_state: PhysicsDirectSpaceState3D = _arena.get_world_3d().direct_space_state
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.4
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.exclude = [player.get_rid()]

	for i in range(1, 5):
		var sp: Marker3D = _arena.get_node_or_null("SpawnPoints/Spawn%d" % i)
		_check("Spawn%d exists" % i, sp != null, "Spawn%d" % i)
		if sp == null:
			continue
		var pos: Vector3 = sp.global_position
		var in_bounds: bool = absf(pos.x) < 7.5 and absf(pos.z) < 5.5 and is_equal_approx(pos.y, 0.0)
		_check("Spawn%d inside 16x12 floor bounds" % i, in_bounds, str(pos))
		query.transform = Transform3D(Basis.IDENTITY, pos + Vector3(0.0, 0.75, 0.0))
		var hits: Array[Dictionary] = space_state.intersect_shape(query, 4)
		_check("Spawn%d unobstructed" % i, hits.is_empty(), "collisions=%d" % hits.size())

	# 2. T04: Front & back reference bodies and HUD focus_mode == FOCUS_NONE
	_check("Front and back reference bodies present", _arena.has_node("ReferenceBody") and _arena.has_node("ReferenceBodyFront"), "ReferenceBody + ReferenceBodyFront")
	for btn_path in [
		"HUD/Panel/Margin/VBox/CameraToggleButton",
		"HUD/Panel/Margin/VBox/DropCubeButton",
		"HUD/Panel/Margin/VBox/DamageRow/DamageDummyButton",
		"HUD/Panel/Margin/VBox/DamageRow/ResetDummyButton",
	]:
		var btn: Button = _arena.get_node(btn_path)
		_check("%s focus_mode is FOCUS_NONE" % btn.name, btn.focus_mode == Control.FOCUS_NONE, str(btn.focus_mode))

	# 2b. T09 & T10: HeroView scale (1.40m), root on floor (y=0), forward (-Z), Grip & Tip integrity during rotation/swing
	var hero_view: Node3D = player.get_node_or_null("Visual/HeroView")
	_check("Player has Visual/HeroView", hero_view != null, "Visual/HeroView")
	if hero_view != null:
		var body_mesh: MeshInstance3D = hero_view.get_node_or_null("ChibiBase/HeroRig/Skeleton3D/ChibiBaseMesh")
		var eyes_mesh: MeshInstance3D = hero_view.get_node_or_null("ChibiBase/HeroRig/Skeleton3D/ChibiEyes")
		_check("ChibiBaseMesh present", body_mesh != null, "ChibiBase/ChibiBaseMesh")
		if body_mesh != null:
			var aabb: AABB = body_mesh.get_aabb()
			_check("Chibi height matches 1.40m reference", absf(aabb.size.y - 1.4) < 0.01 and absf(aabb.position.y) < 0.01, "pos_y=%.4f size_y=%.4f" % [aabb.position.y, aabb.size.y])
		_check("ChibiEyes face -Z forward", eyes_mesh != null and eyes_mesh.get_aabb().get_center().z < -0.15, str(eyes_mesh.get_aabb() if eyes_mesh != null else Vector3.ZERO))
		var grip: Node3D = hero_view.call("get_grip")
		var tip: Node3D = hero_view.call("get_tip")
		var staff_node: Node3D = hero_view.get_node_or_null("hand_r/Grip/DraftStaff")
		_check("Contract Grip and Tip nodes exist", grip != null and tip != null and staff_node != null, "Grip + Tip")
		if grip != null and tip != null and staff_node != null:
			var local_tip_in_hero: Vector3 = hero_view.to_local(tip.global_position)
			_check("Staff Tip tilts forward (-Z) and clear of face (+X)", local_tip_in_hero.z < -0.2 and local_tip_in_hero.x > 0.45, str(local_tip_in_hero))
			hero_view.call("set_attack_phase", AttackRunner.Phase.ACTIVE)
			var detach_err: float = staff_node.global_position.distance_to(grip.global_position)
			var tip_dist: float = tip.global_position.distance_to(grip.global_position)
			_check("Staff stays locked to Grip during swing", detach_err < 0.0001 and absf(tip_dist - 0.85) < 0.001, "detach=%.6f tip_dist=%.3f" % [detach_err, tip_dist])
			hero_view.call("set_attack_phase", AttackRunner.Phase.IDLE)

	# 3. T07: Camera-projected movement (W = move_up => input_vec (0, -1) => screen up / -Z)
	cam.make_current()
	var vel_up: Vector3 = player._camera_relative_velocity(Vector2(0.0, -1.0))
	_check("W (move_up) moves up on screen (-Z)", vel_up.z < -4.99 and absf(vel_up.x) < EPSILON and is_equal_approx(vel_up.y, 0.0), str(vel_up))

	var vel_diag: Vector3 = player._camera_relative_velocity(Vector2(1.0, -1.0))
	_check("Diagonal W+D speed does not exceed 5.0", absf(vel_diag.length() - 5.0) <= EPSILON and is_equal_approx(vel_diag.y, 0.0), "%s len=%.5f" % [vel_diag, vel_diag.length()])

	# 4. T07: Aim raycast at center and all 4 corners in selected camera (Perspective 30 deg FOV) and Orthographic
	var test_points: Dictionary = {
		"center": Vector2(640, 360),
		"top_left": Vector2(64, 36),
		"top_right": Vector2(1216, 36),
		"bottom_left": Vector2(64, 684),
		"bottom_right": Vector2(1216, 684),
	}
	player.global_position = Vector3.ZERO
	_arena.get_node("CameraRig").global_position = Vector3.ZERO

	for mode_idx in range(2):
		if mode_idx == 1:
			_arena._on_toggle_camera() # switch to orthographic, then restore after
		var mode_name: String = "ortho" if mode_idx == 1 else "persp_30"
		for label in test_points.keys():
			var pt: Vector2 = test_points[label]
			var ok: bool = player.update_aim_from_screen_pos(pt)
			_check("[%s] aim hits ground at %s" % [mode_name, label], ok, str(pt))
			if ok:
				var reprojected: Vector2 = cam.unproject_position(player.aim_world_point)
				var px_err: float = reprojected.distance_to(pt)
				_check("[%s] aim reticle matches cursor at %s (<0.1px)" % [mode_name, label], px_err < 0.1, "err=%.4fpx world=%s" % [px_err, player.aim_world_point])
				var expected_dir: Vector3 = (player.aim_world_point - player.global_position)
				expected_dir.y = 0.0
				if expected_dir.length() > 0.05:
					var visual_fwd: Vector3 = -player.visual.global_transform.basis.z
					visual_fwd.y = 0.0
					_check("[%s] visual faces aim at %s" % [mode_name, label], visual_fwd.normalized().dot(expected_dir.normalized()) > 0.999, "dot=%.5f" % visual_fwd.normalized().dot(expected_dir.normalized()))
	_arena._on_toggle_camera() # back to perspective default

	# 5. T07: Wall collision stops player inside 16x12m arena along all 4 walls
	var wall_tests: Array[Dictionary] = [
		{"name": "NorthWall (-Z)", "start": Vector3(0.0, 0.0, -5.2), "vel": Vector3(0.0, 0.0, -8.0), "check_fn": func(p: Vector3) -> bool: return p.z > -6.05},
		{"name": "SouthWall (+Z)", "start": Vector3(0.0, 0.0, 5.2), "vel": Vector3(0.0, 0.0, 8.0), "check_fn": func(p: Vector3) -> bool: return p.z < 6.05},
		{"name": "WestWall (-X)", "start": Vector3(-7.2, 0.0, 0.0), "vel": Vector3(-8.0, 0.0, 0.0), "check_fn": func(p: Vector3) -> bool: return p.x > -8.05},
		{"name": "EastWall (+X)", "start": Vector3(7.2, 0.0, 0.0), "vel": Vector3(8.0, 0.0, 0.0), "check_fn": func(p: Vector3) -> bool: return p.x < 8.05},
	]
	for wt in wall_tests:
		player.global_position = wt["start"]
		for _step_i in range(30):
			player.velocity = wt["vel"]
			player.move_and_slide()
		var check_callable: Callable = wt["check_fn"]
		_check("Wall collision blocks player at %s" % wt["name"], check_callable.call(player.global_position), str(player.global_position))


func _check(label: String, condition: bool, detail: String) -> void:
	if condition:
		print("  OK   %s (%s)" % [label, detail])
	else:
		_failures += 1
		printerr("  FAIL %s (%s)" % [label, detail])
