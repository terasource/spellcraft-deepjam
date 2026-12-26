extends Node3D

signal enemy_died(enemy_id: int)

var players: Node3D
var enemy: CharacterBody3D
var fx: Node3D
var status: Label
var _local_id: int
var _resolved := false


func start(roster: Node3D, arena: Node3D) -> void:
	_setup(roster, arena)
	if NetSession.is_host():
		_spawn(Vector3.ZERO)


func _setup(roster: Node3D, arena: Node3D) -> void:
	players = roster
	add_child(preload("res://combat/arena_light.gd").new())
	_local_id = NetSession.get_local_peer_id()
	for prop in ["ScaleRef1m", "ReferenceBody", "ReferenceBodyFront", "FallingCubeTest", "SpawnPoints"]:
		arena.get_node(prop).hide()
	var floor_material := ShaderMaterial.new()
	floor_material.shader = preload("res://combat/arena_floor.gdshader")
	arena.get_node("Floor/MeshInstance3D").material_override = floor_material
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("364457")
	for wall in arena.get_node("Walls").get_children():
		wall.get_node("MeshInstance3D").material_override = stone
	for dummy in [arena.dummy, arena.back_dummy]:
		dummy.remove_from_group("damageable")
		dummy.hide()
		dummy.collision_layer = 0
		dummy.collision_mask = 0
	fx = preload("res://fx/hit_view.tscn").instantiate()
	add_child(fx)
	status = Label.new()
	status.position = Vector2(198, 16)
	var strip := StyleBoxFlat.new()
	strip.bg_color = Color(0.035, 0.05, 0.09, 0.84)
	strip.set_corner_radius_all(5)
	strip.set_content_margin_all(6)
	status.add_theme_stylebox_override("normal", strip)
	status.add_theme_font_size_override("font_size", 20)
	status.add_theme_color_override("font_outline_color", Color("171b24"))
	status.add_theme_constant_override("outline_size", 6)
	arena.get_node("HUD/Panel").hide()
	arena.get_node("HUD").add_child(status)
	arena.get_node("HUD").show()



func _spawn(at: Vector3) -> void:
	enemy = preload("res://enemies/infantry.tscn").instantiate()
	add_child(enemy)
	enemy.position = at
	enemy.health.died.connect(_death)
	if NetSession.is_host():
		enemy.warned.connect(func(): players.publish("warning", {}))
		enemy.struck.connect(_hurt)


func register(body: CharacterBody3D) -> void:
	if NetSession.is_host():
		body.attack_runner.hit_confirmed.connect(_hit.bind(int(str(body.name))))
	else:
		# A replica only advances animation. Hit detection stays on the host.
		body.attack_runner.set_physics_process(false)


func initial_state() -> Dictionary:
	var hp := {}
	for body in players.get_children():
		hp[int(str(body.name))] = body.health.current_health
	return {"position": enemy.position, "hp": enemy.health.current_health, "players": hp}


func snapshot() -> Dictionary:
	return {"position": enemy.position, "yaw": enemy.rotation.y, "phase": enemy.phase, "time": enemy.remaining}


func receive_snapshot(data: Dictionary) -> void:
	if enemy == null or enemy.health.is_dead():
		return
	enemy.position = data.position
	enemy.rotation.y = data.yaw
	enemy.show_phase(data.phase, data.time)


func step(delta: float) -> void:
	if enemy == null:
		return
	var waiting: bool = NetSession.mode == NetSession.Mode.HOST and players.get_child_count() < 2
	if NetSession.is_host() and not waiting:
		enemy.step(delta, players.get_children(), [enemy])
	elif not NetSession.is_host():
		for body in players.get_children():
			body.attack_runner.step(delta, [])
	var local := players.get_node(str(_local_id))
	var message := "Sol tık · Saldır     Boşluk · Atıl"
	if waiting:
		message = "Diğer oyuncu bekleniyor…"
	elif enemy.health.is_dead():
		message = "Piyade yenildi!    Esc · Ana menü"
	elif local.health.is_dead():
		message = "Düştün    Esc · Ana menü"
	status.text = "Can %d / 100     Piyade %d / 30     %s" % [local.health.current_health, enemy.health.current_health, message]


func attack(body: CharacterBody3D) -> void:
	if NetSession.mode == NetSession.Mode.HOST and players.get_child_count() < 2:
		return
	if body.health.is_dead() or enemy.health.is_dead() or body.attack_runner.is_busy():
		return
	var forward: Vector3 = -body.visual.global_basis.z
	var id: int = body.attack_runner.try_start_staff_attack(body.position, forward, body)
	if id > 0:
		players.publish("swing", {"player": int(str(body.name)), "forward": forward, "attack": id})


func _hit(attack_id: int, target: Node, _id: int, _step: int, amount: int, source: int) -> void:
	if target == enemy:
		players.publish("impact", {"player": source, "hp": enemy.health.current_health, "damage": amount, "attack": attack_id})


func _hurt(body: CharacterBody3D, amount: int) -> void:
	if amount > 0:
		players.publish("hurt", {"player": int(str(body.name)), "hp": body.health.current_health})


func _death(id: int) -> void:
	if _resolved:
		return
	_resolved = true
	enemy_died.emit(id)
	if NetSession.is_host():
		players.publish("death", {"id": id})


func _set_hp(health: Health, hp: int) -> void:
	health.apply_damage(health.current_health - hp)


func event(kind: String, data: Dictionary) -> void:
	if kind == "encounter":
		if enemy == null:
			_spawn(data.position)
		_set_hp(enemy.health, data.hp)
		for id in data.players:
			_set_hp(players.get_node(str(id)).health, data.players[id])
		return
	if enemy == null:
		return
	var body := players.get_node_or_null(str(data.get("player", 0)))
	var local: bool = data.get("player", 0) == _local_id
	match kind:
		"warning":
			fx.play("warn", enemy.position)
		"swing":
			if body and not NetSession.is_host():
				body.attack_runner.try_start_staff_attack(body.position, data.forward, body)
			fx.play("swing", Vector3.ZERO)
		"impact":
			_set_hp(enemy.health, data.hp)
			fx.play("impact", enemy.position + Vector3.UP, local)
		"hurt":
			if body:
				_set_hp(body.health, data.hp)
				fx.play("impact", body.position + Vector3.UP, local)
		"death":
			_set_hp(enemy.health, 0)
