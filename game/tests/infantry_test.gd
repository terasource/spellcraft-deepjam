extends SceneTree

var failures := 0
var deaths := 0


func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("[FAIL] ", label)


func _run() -> void:
	var arena := preload("res://lab/arena_lab.tscn").instantiate()
	root.add_child(arena)
	var a: CharacterBody3D = arena.player
	a.position = Vector3.ZERO
	a.local_control_enabled = false
	var b := preload("res://actors/player.tscn").instantiate()
	b.local_control_enabled = false
	arena.add_child(b)
	b.position = Vector3(4, 0, 0)
	var squad := []
	for i in 3:
		var unit := preload("res://enemies/infantry.tscn").instantiate()
		arena.add_child(unit)
		unit.health.entity_id += i
		unit.position = Vector3(i - 1, 0, -4)
		squad.append(unit)
	var enemy: CharacterBody3D = squad[1]
	await physics_frame
	check(enemy.nearest([b, a]) == a, "nearest")
	a.take_damage(100)
	check(enemy.nearest([a, b]) == b, "skip dead")
	a.health.reset_health()
	for i in 140:
		await physics_frame
		for unit in squad:
			unit.step(1.0 / 60, [a], squad)
		if enemy.get_node("Warning").visible:
			break
	for unit in squad:
		for other in squad:
			if other != unit:
				check(unit.position.distance_to(other.position) > 0.65, "separation")
	check(enemy.get_node("Warning").visible, "telegraph")
	a.position.z = 3
	enemy.step(0.7, [a], squad)
	check(a.health.current_health == 100, "escaped during windup")
	a.position = Vector3.ZERO
	enemy.step(1, [a], squad)
	enemy.step(0.7, [a], squad)
	check(a.health.current_health == 90, "one hit after recovery")
	enemy.health.died.connect(func(_id): deaths += 1)
	enemy.health.apply_damage(20)
	for actor in [a, b]:
		actor.attack_runner.try_start_staff_attack(Vector3.ZERO, enemy.position.normalized(), actor)
	for actor in [a, b]:
		actor.attack_runner.step(0.11, [enemy])
	check(deaths == 1 and enemy.health.is_dead(), "simultaneous lethal strikes")
	var view: HeroView = a.hero_view
	var clips := view.clips
	check(clips.has_animation("idle") and clips.has_animation("staff_hit"), "combat clips")
	clips.play("run")
	clips.seek(0, true)
	var shin := view.skeleton.find_bone("shin_r")
	var first := view.skeleton.get_bone_pose(shin)
	clips.seek(0.3, true)
	check(not first.is_equal_approx(view.skeleton.get_bone_pose(shin)), "knee bends")
	clips.seek(0.6, true)
	check(first.is_equal_approx(view.skeleton.get_bone_pose(shin)), "seamless run")
	view.set_attack_phase(AttackRunner.Phase.WINDUP)
	view.set_attack_phase(AttackRunner.Phase.ACTIVE)
	view._attach_staff()
	var hand := view.skeleton.get_bone_global_pose(view.skeleton.find_bone("hand_r"))
	check(view.grip.position.is_zero_approx() and view.hand_r.position.distance_to(hand.origin) < 0.001, "grip follows bone")
	print("Contact tip ", view.tip.global_position - a.global_position)
	check(view.tip.global_position.z < a.global_position.z - 0.5, "staff points forward at contact")
	if failures == 0:
		print("[PASS] T15 T16 T18")
	quit(0 if failures == 0 else 1)
