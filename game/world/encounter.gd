extends "res://combat/arena_combat.gd"

signal wave_cleared(wave_id: int)

const SPAWNS := [Vector3(1.5, 0, 1.6), Vector3(1.5, 0, -1.6), Vector3(4, 0, 3.4), Vector3(4, 0, -3.4)]
var phase := "setup"
var wave := 0
var units := {}
var bags := {}
var profiles := {}
var stats := {}
var prepared := {}
var menus := {}
var craft: Control
var bag: Inventory
var reward: MeshInstance3D
var shots: Array = []
var _serial := 2000
var _notice := ""
var _notice_left := 0.0
var _prompt: Button
var _first := true


func start(roster: Node3D, arena: Node3D) -> void:
	_setup(roster, arena)
	bag = Inventory.new(_local_id)
	players._sync.inventory_synced.connect(_receive_bag)
	craft = preload("res://ui/craft.tscn").instantiate()
	craft.hide()
	craft.requested.connect(players.request)
	craft.visibility_changed.connect(_menu_changed)
	arena.get_node("HUD").add_child(craft)
	_prompt = Button.new()
	_prompt.position = Vector2(440, 621)
	_prompt.custom_minimum_size = Vector2(400, 55)
	_prompt.focus_mode = Control.FOCUS_NONE
	_prompt.add_theme_font_size_override("font_size", 20)
	_prompt.pressed.connect(_prompt_action)
	arena.get_node("HUD").add_child(_prompt)
	reward = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.21
	ring.outer_radius = 0.3
	reward.mesh = ring
	reward.rotation.x = PI / 2
	reward.material_override = _glow(Color("ffcc56"))
	reward.hide()
	add_child(reward)


func register(body: CharacterBody3D) -> void:
	var id := int(str(body.name))
	stats[id] = RuneAttack.new()
	if NetSession.is_host():
		var inv := Inventory.new(id)
		inv.reset()
		if phase == "reward":
			inv.offer()
		bags[id] = inv
		body.staff = inv.staff
		profiles[id] = inv.appearance()
		body.attack_runner.hit_confirmed.connect(_landed.bind(id))
	else:
		body.attack_runner.set_physics_process(false)


func unregister(id: int) -> void:
	for table in [bags, profiles, stats, prepared, menus]:
		table.erase(id)
	if NetSession.is_host():
		_check_ready.call_deferred()


func send_bag(id: int) -> void:
	var inv: Inventory = bags[id]
	if id == _local_id:
		_receive_bag(inv.revision, inv.private_state())
	else:
		players._sync.sync_inventory.rpc_id(id, inv.revision, inv.private_state())


func _receive_bag(version: int, data: Dictionary) -> void:
	if not is_inside_tree() or not bag.restore(version, data):
		return
	craft.inv = bag
	if not NetSession.is_host():
		players._local.staff = bag.staff
	_refresh()


func _refresh() -> void:
	craft.phase = phase
	craft.ready_sent = prepared.has(_local_id)
	craft.ready_text = "Takım bekleniyor" if craft.ready_sent else "Hazırım  ·  Dalga %d" % (wave + 1)
	craft.refresh()


func _menu_changed() -> void:
	if is_inside_tree() and players.is_inside_tree() and not players._slots.is_empty():
		players.request("menu", {"open": craft.visible})
		players._local.aim_reticle.visible = not craft.visible


func blocked(id: int) -> bool:
	return menus.get(id, false) or phase in ["won", "lost"]


func handle_key(input: InputEvent) -> bool:
	if input.is_action_pressed("inventory") or (craft.visible and input.is_action_pressed("pause")):
		if phase in ["won", "lost"]:
			return true
		craft.visible = not craft.visible
		return true
	for slot in [1, 2]:
		if input.is_action_pressed("staff_%d" % slot):
			players.request("select", {"slot": slot})
			return true
	if input.is_action_pressed("interact") and not craft.visible:
		_prompt_action()
		return true
	return false


func _prompt_action() -> void:
	if phase in ["lost", "won"]:
		players.request("restart", {})
	elif not bag.drop.is_empty():
		players.request("claim", {"uid": bag.drop})
	elif phase != "battle":
		craft.show()


func _hint(text: String) -> void:
	_notice = text
	_notice_left = 1.6


func action(id: int, kind: String, data: Dictionary) -> void:
	if not bags.has(id):
		return
	var body := players.get_node(str(id))
	var inv: Inventory = bags[id]
	if kind == "menu" and data.get("open") is bool:
		menus[id] = data.open
		return
	if kind == "restart" and phase in ["won", "lost"] and id == 1:
		_restart()
		return
	if prepared.has(id) or phase in ["won", "lost"] or body.health.is_dead():
		return
	if kind == "ready":
		if phase not in ["setup", "reward"] or not inv.drop.is_empty() or inv.staff.is_basic_staff_only():
			players.publish("hint", {"player": id, "text": "Önce ödülü al, element ve silah tak."})
			return
		prepared[id] = true
		_sync_phase()
		_check_ready()
	elif kind == "claim":
		if phase != "reward" or not data.get("uid") is String or not inv.claim(data.uid):
			return
		send_bag(id)
		players.publish("claimed", {"player": id})
	elif not body.attack_runner.is_busy() and inv.change(kind, data):
		send_bag(id)
		profiles[id] = inv.appearance()
		stats[id].combo = 0
		players.publish("gear", {"player": id, "look": profiles[id]})


func _check_ready() -> void:
	if not is_inside_tree() or phase not in ["setup", "reward"] or bags.is_empty():
		return
	if NetSession.mode == NetSession.Mode.HOST and bags.size() < 2:
		return
	for id in bags:
		if not prepared.has(id):
			return
	wave += 1
	phase = "battle"
	prepared.clear()
	for i in wave * 2:
		_serial += 1
		_add_unit(_serial, SPAWNS[i])
	_sync_phase()


func _sync_phase() -> void:
	players.publish("phase", initial_state())


func _add_unit(id: int, pos: Vector3) -> void:
	var unit := preload("res://enemies/infantry.tscn").instantiate()
	unit.get_node("Health").entity_id = id
	unit.position = pos
	add_child(unit)
	units[id] = unit
	if NetSession.is_host():
		unit.health.died.connect(_killed)
		unit.warned.connect(func(): players.publish("warning", {"id": id}))
		unit.struck.connect(_hurt)


func _killed(id: int) -> void:
	if not units.has(id):
		return
	players.publish("fallen", {"id": id})
	if units.is_empty() and phase == "battle":
		phase = "reward" if wave == 1 else "won"
		wave_cleared.emit(wave)
		_finish_wave.call_deferred()


func _finish_wave() -> void:
	if not is_inside_tree() or phase not in ["won", "reward"]:
		return
	_clear_shots()
	if phase == "reward":
		for id in bags:
			bags[id].offer()
			send_bag(id)
			players.get_node(str(id)).health.reset_health()
	_sync_phase()


func _restart() -> void:
	_clear_shots()
	for unit in units.values():
		unit.free()
	units.clear()
	phase = "setup"
	wave = 0
	prepared.clear()
	menus.clear()
	for id in bags:
		var body := players.get_node(str(id))
		body.health.reset_health()
		body.position = players._arena.get_node("SpawnPoints/Spawn%d" % players._slots[id]).position
		bags[id].reset()
		body.staff = bags[id].staff
		profiles[id] = bags[id].appearance()
		stats[id] = RuneAttack.new()
		send_bag(id)
	_sync_phase()


func initial_state() -> Dictionary:
	var health := {}
	for body in players.get_children():
		health[int(str(body.name))] = body.health.current_health
	return {"phase": phase, "wave": wave, "ready": prepared.duplicate(), "look": profiles.duplicate(true),
		"health": health, "frame": snapshot()}


func snapshot() -> Dictionary:
	var enemies := {}
	for id in units:
		var unit: CharacterBody3D = units[id]
		enemies[id] = [unit.position, unit.rotation.y, unit.phase, unit.remaining, unit.health.current_health]
	var mana := {}
	for id in stats:
		mana[id] = stats[id].mana
	return {"units": enemies, "mana": mana}


func receive_snapshot(data: Dictionary) -> void:
	for id in data.units:
		if not units.has(id):
			continue
		var state: Array = data.units[id]
		var unit: CharacterBody3D = units[id]
		unit.position = state[0]
		unit.rotation.y = state[1]
		unit.show_phase(state[2], state[3])
		_set_hp(unit.health, state[4])
	for id in data.mana:
		if stats.has(id):
			stats[id].mana = data.mana[id]


func _apply_phase(data: Dictionary) -> void:
	var changed: bool = craft.phase != data.phase
	phase = data.phase
	wave = data.wave
	prepared = data.ready
	if not NetSession.is_host():
		for id in units.keys():
			if not data.frame.units.has(id):
				units[id].free()
				units.erase(id)
		for id in data.frame.units:
			if not units.has(id):
				_add_unit(id, data.frame.units[id][0])
		receive_snapshot(data.frame)
		for id in data.health:
			var hp: Health = players.get_node(str(id)).health
			if data.health[id] > hp.current_health:
				hp.reset_health()
			_set_hp(hp, data.health[id])
	for id in data.look:
		_equip(id, data.look[id])
	if changed:
		_clear_shots()
		_notice_left = 0
		craft.hide()
		if phase == "setup":
			_first = true
			craft.selected = ""
	_refresh()


func _equip(id: int, look: Dictionary) -> void:
	profiles[id] = look
	var body := players.get_node(str(id))
	body.hero_view.equip(look.weapon, look.element)


func event(kind: String, data: Dictionary) -> void:
	var local: bool = data.get("player", 0) == _local_id
	match kind:
		"encounter", "phase":
			_apply_phase(data)
		"gear":
			_equip(data.player, data.look)
		"hint":
			if local:
				_hint(data.text)
		"claimed":
			if local:
				craft.selected = bag.copies.find_key("circle")
				craft.detailed = false
				_refresh()
				craft.show()
		"fallen":
			if units.has(data.id):
				var unit: CharacterBody3D = units[data.id]
				units.erase(data.id)
				unit.health.apply_damage(30)
				unit.remove_from_group("damageable")
				unit.create_tween().tween_callback(unit.queue_free).set_delay(0.65)
				enemy_died.emit(data.id)
		"hurt":
			var body := players.get_node(str(data.player))
			_set_hp(body.health, data.hp)
			fx.play("impact", body.position + Vector3.UP, local)
		"warning":
			fx.play("warn", Vector3.ZERO)
		"strike":
			_visual_attack(data, local)
		"contact":
			if units.has(data.id):
				_set_hp(units[data.id].health, data.hp)
			fx.play("impact", data.at + Vector3.UP, local)
		"stop_orb":
			for ball in shots:
				if ball.serial == data.attack and ball.source == data.player:
					shots.erase(ball)
					ball.queue_free()
					break


func attack(body: CharacterBody3D) -> void:
	var id: int = body.health.entity_id
	if blocked(id) or body.health.is_dead() or body.attack_runner.is_busy():
		return
	var data: Dictionary = stats[id].spend(profiles[id])
	data.player = id
	data.origin = body.position
	data.forward = -body.visual.global_basis.z
	body.hero_view.attack_clip = data.clip
	data.attack = body.attack_runner.try_start_staff_attack(body.position, data.forward, body, data)
	players.publish("strike", data)


func _visual_attack(data: Dictionary, local: bool) -> void:
	var body := players.get_node(str(data.player))
	body.hero_view.attack_clip = data.clip
	if not NetSession.is_host():
		body.face_target(data.origin + data.forward)
		body.attack_runner.try_start_staff_attack(data.origin, data.forward, body, data)
	fx.play("swing", data.origin)
	if local and data.low:
		_hint("Mana yetersiz · Sopa vuruşu")
	if data.weapon == 2:
		var ball := preload("res://combat/orb.gd").new()
		add_child(ball)
		ball.launch(data, HeroView.COLORS[data.element])
		shots.append(ball)
	elif data.circle:
		var sweep := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 1.92
		torus.outer_radius = 2.1
		sweep.mesh = torus
		sweep.material_override = _glow(HeroView.COLORS[data.element])
		add_child(sweep)
		sweep.position = data.origin + Vector3.UP * 0.6
		sweep.scale = Vector3.ONE * 0.2
		var tween := sweep.create_tween()
		tween.tween_property(sweep, "scale", Vector3.ONE, 0.1)
		tween.tween_property(sweep, "transparency", 1.0, 0.18)
		tween.tween_callback(sweep.queue_free)


func _glow(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = tint
	return m


func _clear_shots() -> void:
	for ball in shots:
		ball.queue_free()
	shots.clear()


func _orb_hit(unit: CharacterBody3D, source: int, serial: int) -> void:
	var amount: int = unit.health.apply_damage(25)
	if amount > 0:
		_landed(serial, unit, unit.health.entity_id, 0, amount, source)


func _landed(serial: int, target: Node, id: int, _step: int, amount: int, source: int) -> void:
	players.publish("contact", {"player": source, "id": id, "hp": target.health.current_health,
		"damage": amount, "attack": serial, "at": target.position})


func step(delta: float) -> void:
	if not profiles.has(_local_id) or bag.revision == 0:
		return
	if NetSession.is_host():
		for stat in stats.values():
			stat.tick(delta)
		if phase == "battle":
			var team := players.get_children()
			var group := units.values()
			for unit in group:
				unit.step(delta, team, group)
			if team.all(func(p): return p.health.is_dead()):
				phase = "lost"
				_clear_shots()
				_sync_phase()
	else:
		for body in players.get_children():
			body.attack_runner.step(delta, [])
	for ball in shots.duplicate():
		var candidates := units.values() if NetSession.is_host() else []
		if not ball.advance(delta, candidates, _orb_hit):
			if NetSession.is_host():
				players.publish("stop_orb", {"attack": ball.serial, "player": ball.source})
			else:
				shots.erase(ball)
				ball.queue_free()
	_update_display(delta)


func _update_display(delta: float) -> void:
	var body: CharacterBody3D = players._local
	if _first:
		_first = false
		if phase == "setup":
			craft.show()
	_notice_left -= delta
	var state := "Dalga %d / 2    •    %d piyade" % [wave, units.size()]
	if phase == "setup":
		state = "Hazırlık"
	elif phase == "reward":
		state = "Dalga arası"
	elif phase == "won":
		state = "Zafer!"
	elif phase == "lost":
		state = "Takım düştü"
	if _notice_left > 0:
		state = _notice
	status.text = "  Can %d     Mana %d     |     %s     |     %s     ·     Tab   " % [body.health.current_health, int(stats[_local_id].mana), state, bag.staff.describe_staff()]
	reward.visible = phase == "reward" and not bag.drop.is_empty()
	reward.position = body.position + Vector3(0.65, 0.95, 0)
	reward.rotate_y(delta * 2)
	_prompt.visible = not craft.visible and phase != "battle"
	_prompt.disabled = false
	if phase in ["lost", "won"]:
		_prompt.disabled = _local_id != 1
		_prompt.text = "E    Yeniden başlat" if _local_id == 1 else "Liderin yeniden başlatması bekleniyor"
	elif reward.visible:
		_prompt.text = "E    Çember rününü al"
	elif prepared.has(_local_id):
		_prompt.text = "Takım bekleniyor…"
	else:
		_prompt.text = "Tab    Asa kur ve hazır ol"
