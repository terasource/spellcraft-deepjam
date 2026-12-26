extends Node

var role := "solo"
var main: Node
var failures := 0
var roster: Node
var fight: Node
var transitions := []
var ids := []
var weapon := "sword"


func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("[FAIL] T30 ", role, " ", label)
		failures += 1


func packaged(mode: String, port: int) -> void:
	main = get_parent()
	role = mode
	weapon = "mage" if role == "client" else "sword"
	main._open_net_lab(true)
	var panel: Control = main._active_ui_scene
	panel.port_input.value = port
	match role:
		"host": panel.host_button.pressed.emit()
		"client": panel.join_button.pressed.emit()
		"solo": panel.offline_button.pressed.emit()
	var limit := Time.get_ticks_msec() + 16000
	while Time.get_ticks_msec() < limit:
		await get_tree().physics_frame
		roster = main.get_node_or_null("World/Players")
		if roster and roster.get_child_count() == (1 if role == "solo" else 2) and roster.combat.bag.revision > 0:
			fight = roster.combat
			await exercise()
			print("T30 ", role, " ", transitions, " deaths=", ids.size(), " failures=", failures)
			main.show_main_menu()
			await get_tree().create_timer(0.4).timeout
			get_tree().quit(0 if failures == 0 else 1)
			return
	printerr("[FAIL] T30 spawn timeout")
	get_tree().quit(1)


func key(action: String) -> void:
	var input := InputEventAction.new()
	input.action = action
	input.pressed = true
	roster._input(input)


func click(label: String) -> void:
	for node in fight.craft.get_children():
		if node is Button and node.text.begins_with(label) and not node.disabled:
			node.pressed.emit()
			return
	check(false, "missing button " + label)


func pause(seconds := 0.12) -> void:
	await get_tree().create_timer(seconds).timeout


func exercise() -> void:
	await pause()
	var bag: Inventory = fight.bag
	var owner: int = bag.owner_id
	main.match_sync.inventory_synced.connect(func(_rev, data): check(data.owner == owner, "private RPC"))
	main.match_sync.event_applied.connect(func(_id, _kind, data): check(not data.has("items") and not data.has("equipped"), "no bag in shared events"))
	fight.enemy_died.connect(func(id): ids.append(id))
	check(bag.copies.size() == 6 and bag.staff.is_basic_staff_only(), "starter runes")
	check(fight.craft.visible, "craft opens")
	check(fight.bags.is_empty() if role == "client" else fight.bags.size() == roster.get_child_count(), "private inventories")
	roster.request("attack", {"move": Vector2.ZERO, "aim": Vector3.ZERO})
	await pause()
	check(not roster._local.attack_runner.is_busy(), "menu consumes attacks")
	click("Ateş" if role != "client" else "Su")
	click("Asa 1’e tak")
	await pause()
	click("Kılıç" if weapon == "sword" else "Büyü Asası")
	click("Asa 1’e tak")
	await pause()
	check(bag.staff.get_effective_weapon_type() == (1 if weapon == "sword" else 2), "weapon")
	key("staff_2")
	await pause()
	check(bag.staff.is_basic_staff_only() and roster._local.hero_view.tip.get_child_count() == 0, "empty second staff")
	key("staff_1")
	await pause()
	check(roster._local.hero_view.tip.get_child_count() == 1, "single head")
	for n in [1, 2]:
		# Exercise both orderings: a client and then the host close the ready gate.
		if (role == "client" and n == 1) or (role == "host" and n == 2):
			await pause(0.45)
		click("Hazırım")
		var limit := Time.get_ticks_msec() + 8000
		while fight.phase != "battle" and Time.get_ticks_msec() < limit:
			await pause(0.04)
		check(fight.phase == "battle" and fight.units.size() == 2*n, "wave start %d" % n)
		if fight.phase != "battle":
			return
		transitions.append(fight.phase)
		for body in roster.get_children():
			check(fight.profiles[body.health.entity_id].circle == (n == 2), "shared circle state")
			check(body.hero_view.weapon == (1 if body.name == &"1" else 2), "public weapon")
		await pause(0.12)
		check(not fight.craft.visible and not fight.blocked(owner), "local control after ready")
		var spent := false
		var before: float = fight.stats[bag.owner_id].mana
		limit = Time.get_ticks_msec() + 20000
		while fight.phase == "battle" and Time.get_ticks_msec() < limit:
			if not is_instance_valid(fight):
				check(false, "arena closed early")
				return
			var closest: CharacterBody3D
			var dist := INF
			for unit in fight.units.values():
				var d: float = roster._local.position.distance_to(unit.position)
				if d < dist:
					closest = unit
					dist = d
			# Keep one enemy approaching each player until both can demonstrate their weapon.
			if closest and dist < (3.0 if weapon == "mage" else 2.25):
				roster.request("attack", {"move": Vector2.ZERO, "aim": closest.position})
			await pause(0.14)
			var current: float = fight.stats[bag.owner_id].mana
			spent = spent or current < before
			before = current
		transitions.append(fight.phase)
		check(spent, "mana spent during wave %d" % n)
		check(fight.phase == ("reward" if n == 1 else "won"), "wave clear")
		check(fight.units.is_empty(), "no active enemies")
		if fight.phase == "battle" or fight.phase == "lost":
			return
		await pause(0.55)
		if n == 1:
			check(not bag.drop.is_empty(), "personal drop")
			roster.request("claim", {"uid": "other-player"})
			await pause()
			check(not bag.drop.is_empty(), "reject foreign drop")
			key("interact")
			await pause()
			check(fight.craft.visible and bag.copies.size() == 7, "pick up with E")
			click("Çember")
			click("Asa 1’e tak")
			await pause()
			check(bag.appearance().circle, "circle equipped")
	check(ids.size() == 6, "six deaths")
	if role != "client":
		await pause(0.35)
		key("interact")
	var deadline := Time.get_ticks_msec() + 6500
	while (fight.phase != "setup" or bag.copies.size() != 6) and Time.get_ticks_msec() < deadline:
		await pause(0.05)
	check(fight.phase == "setup" and fight.wave == 0 and bag.copies.size() == 6, "restart")
	check(bag.staff.is_basic_staff_only() and fight.units.is_empty(), "reset loadout")
	if role == "host":
		while roster.get_child_count() > 1 and Time.get_ticks_msec() < deadline:
			await pause(0.05)
		check(roster.get_child_count() == 1, "client reset and left")
