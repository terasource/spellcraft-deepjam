extends Node

var main: Node
var is_client := false
var failures := 0
var deaths := 0
var hp_log: Array[int] = []
var attackers := {}


func _check(ok: bool, label: String) -> void:
	if not ok:
		printerr("[FAIL] ", label)
		failures += 1


# Explicit opt-in for the standalone Windows package, without editor script flags.
func packaged(role: String, port: int) -> void:
	main = get_parent()
	is_client = role == "client"
	main._open_net_lab()
	var panel: Control = main._active_ui_scene
	panel.port_input.value = port
	if is_client:
		panel.join_button.pressed.emit()
	else:
		panel.host_button.pressed.emit()
	var limit := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < limit:
		await get_tree().physics_frame
		var roster := main.get_node_or_null("World/Players")
		if roster and roster.get_child_count() == 2 and roster.combat.enemy != null:
			await exercise(roster)
			if not is_client:
				for i in 180:
					if roster.get_child_count() == 1:
						break
					await get_tree().physics_frame
				_check(roster.get_child_count() == 1, "peer left")
				main.show_main_menu()
			_check(not main.has_node("World/Players"), "menu")
			await get_tree().create_timer(0.3).timeout
			print("T20 ", role, " failures=", failures)
			get_tree().quit(0 if failures == 0 else 1)
			return
	printerr("[FAIL] spawn timed out")
	get_tree().quit(1)


func exercise(players: Node) -> void:
	var combat: Node = players.combat
	var enemy: CharacterBody3D = combat.enemy
	var local := players.get_node(str(main.get_node("/root/NetSession").get_local_peer_id()))
	combat.enemy_died.connect(func(_id): deaths += 1)
	enemy.health.health_changed.connect(func(hp, _max): hp_log.append(hp))
	if is_client:
		main.match_sync.event_applied.connect(func(_id, kind, data):
			if kind == "impact":
				attackers[data.player] = true)
	else:
		for body in players.get_children():
			body.attack_runner.hit_confirmed.connect(_record_hit.bind(body.name))
	var start: Vector3 = local.position
	var limit := Time.get_ticks_msec() + 9500
	var last_attack := -1000
	while not enemy.health.is_dead() and Time.get_ticks_msec() < limit:
		await get_tree().physics_frame
		var diff: Vector3 = enemy.position - local.position
		var move := Vector2(diff.x, diff.z).normalized() if diff.length() > 1.65 else Vector2.ZERO
		_walk(move)
		var now := Time.get_ticks_msec()
		# Host opens, client follows. Both submit a finishing strike.
		var hp: int = enemy.health.current_health
		if hp == 30 and is_client or hp == 20 and not is_client:
			continue
		if diff.length() < 2.05 and now - last_attack >= 480 and hp > 0:
			last_attack = now
			players._action_seq += 1
			var data := {"move": move, "aim": enemy.position}
			for duplicate in 2:
				if is_client:
					main.match_sync.request_action.rpc_id(1, players._action_seq, "attack", data)
				else:
					main.match_sync.request_action(players._action_seq, "attack", data)
	_walk(Vector2.ZERO)
	await get_tree().create_timer(0.8).timeout
	print("T20 health=", hp_log, " deaths=", deaths, " attackers=", attackers.size())
	_check(local.position.distance_to(start) > 0.2, "movement replicated")
	_check(hp_log == [20, 10, 0], "same 30 -> 20 -> 10 -> 0 on both peers")
	_check(deaths == 1 and not enemy.visible, "single death")
	_check(attackers.size() == 2, "both players hit")
	if is_client:
		main.show_main_menu()


func _record_hit(_attack, _enemy, _id, _step, _damage, name_id) -> void:
	attackers[name_id] = true


func _walk(v: Vector2) -> void:
	for key in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(key)
	if absf(v.x) > 0.01:
		Input.action_press("move_right" if v.x > 0 else "move_left", absf(v.x))
	if absf(v.y) > 0.01:
		Input.action_press("move_down" if v.y > 0 else "move_up", absf(v.y))
