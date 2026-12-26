extends Node3D

## World/Players owns the network bodies. Only the host steps their physics.
const PLAYER := preload("res://actors/player.tscn")
const INPUT_TIMEOUT := 0.25

var waves := false
var combat: Node3D
var _sync: Node
var _arena: Node3D
var _local: CharacterBody3D
var _slots := {}
var _inputs := {}
var _tick := 0
var _last_tick := -1
var _event_id := 0
var _action_seq := 0
var _last_action := {}


func start(arena: Node3D, sync: Node, with_waves := false) -> void:
	waves = with_waves
	_sync = sync
	_arena = arena
	if waves:
		combat = preload("res://world/encounter.gd").new()
	else:
		combat = preload("res://combat/arena_combat.gd").new()
	combat.name = "Combat"
	arena.add_child(combat)
	combat.start(self, arena)
	# Keep ArenaLab's single camera tracking the original, local body.
	_local = arena.player
	_local.reparent(self)
	_configure(_local, NetSession.get_local_peer_id())
	if NetSession.is_host():
		_sync.input_received.connect(_receive_input)
		_sync.action_requested.connect(_on_action)
		NetSession.peer_joined.connect(_join)
		NetSession.peer_left.connect(_leave)
		_join(1)
	else:
		_local.hide()
		_sync.event_applied.connect(_on_event)
		_sync.state_synced.connect(_on_state)


func _configure(body: CharacterBody3D, id: int) -> void:
	body.name = str(id)
	body.health.entity_id = id
	combat.register(body)
	body.local_control_enabled = body == _local
	# All combat input goes through MatchSync, including the host.
	body.set_process_unhandled_input(false)
	body.set_physics_process(false)
	var label := Label3D.new()
	label.text = "Sen" if body == _local else ("Host" if id == 1 else "Oyuncu %d" % id)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 1.8
	label.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	label.font_size = 48
	label.outline_size = 16
	label.modulate = Color.AQUAMARINE if body == _local else Color.WHITE
	body.add_child(label)


func _spawn(id: int, slot: int) -> void:
	var body := _local
	if id != NetSession.get_local_peer_id():
		body = PLAYER.instantiate()
		body.local_control_enabled = false
		add_child(body)
		_configure(body, id)
	body.global_position = _arena.get_node("SpawnPoints/Spawn%d" % slot).global_position
	body.show()
	_slots[id] = slot


func _remove(id: int) -> void:
	if waves:
		combat.unregister(id)
	_inputs.erase(id)
	_last_action.erase(id)
	_slots.erase(id)
	get_node(str(id)).free()


func _join(id: int) -> void:
	if not is_inside_tree() or _slots.has(id):
		return
	for slot in range(1, 5):
		if not _slots.values().has(slot):
			_spawn(id, slot)
			_publish_roster()
			if waves:
				combat.send_bag(id)
			return


func _leave(id: int) -> void:
	if not is_inside_tree() or not NetSession.is_host() or not _slots.has(id):
		return
	_remove(id)
	_publish_roster()


func _publish_roster() -> void:
	publish("roster", _slots)
	publish("encounter", combat.initial_state())


func publish(kind: String, data: Dictionary) -> void:
	if not NetSession.is_host() or not is_inside_tree():
		return
	_event_id += 1
	if _slots.size() > 1:
		_sync.apply_event.rpc(_event_id, kind, data)
	if kind != "roster" and kind != "encounter":
		combat.event(kind, data)


func _on_event(_id: int, kind: String, roster: Dictionary) -> void:
	if not is_inside_tree():
		return
	if kind != "roster":
		combat.event(kind, roster)
		return
	for id in _slots.keys():
		if not roster.has(id):
			_remove(id)
	for id in roster:
		if not _slots.has(id):
			_spawn(id, roster[id])
	_arena.camera_rig.position = _local.position


func request(kind: String, data: Dictionary) -> void:
	_action_seq += 1
	if NetSession.is_host():
		# A local menu can close inside a remote ready RPC. Its sender is still the host.
		_on_action(NetSession.get_local_peer_id(), _action_seq, kind, data)
	else:
		_sync.request_action.rpc_id(1, _action_seq, kind, data)


func _input(event: InputEvent) -> void:
	if waves and not _slots.is_empty() and combat.handle_key(event):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if waves and combat.craft.visible:
		return
	var kind := "attack" if event.is_action_pressed("attack") else "dash"
	if _slots.is_empty() or not event.is_action_pressed(kind):
		return
	_local.update_aim_from_screen_pos(get_viewport().get_mouse_position())
	request(kind, {"move": _local.read_move(), "aim": _local.aim_world_point})


func _on_action(id: int, seq: int, kind: String, data: Dictionary) -> void:
	if not _slots.has(id) or seq <= _last_action.get(id, 0):
		return
	if kind not in ["dash", "attack"]:
		if waves:
			_last_action[id] = seq
			combat.action(id, kind, data)
		return
	if waves and combat.blocked(id):
		return
	if not (data.get("move") is Vector2 and data.get("aim") is Vector3):
		return
	if not _valid_sample(data.move, data.aim):
		return
	_last_action[id] = seq
	var body: CharacterBody3D = get_node(str(id))
	if body.health.is_dead() or body.attack_runner.is_busy():
		return
	body.face_target(data.aim)
	if kind == "attack":
		combat.attack(body)
	else:
		body.try_dash(data.move)


func _valid_sample(move: Vector2, aim: Vector3) -> bool:
	return move.is_finite() and aim.is_finite() and move.length_squared() <= 1.001 and aim.length_squared() <= 10000.0


func _receive_input(id: int, seq: int, move: Vector2, aim: Vector3) -> void:
	if not _slots.has(id) or seq <= 0 or not _valid_sample(move, aim):
		return
	if _inputs.has(id) and seq <= _inputs[id].seq:
		return
	_inputs[id] = {"seq": seq, "move": move.limit_length(), "aim": aim, "age": 0.0}


func _physics_process(delta: float) -> void:
	if _slots.is_empty():
		return
	_tick += 1
	combat.step(delta)
	var control: Vector2 = Vector2.ZERO if waves and combat.craft.visible else _local.read_move()
	if not waves or not combat.craft.visible:
		_local.update_aim_from_screen_pos(get_viewport().get_mouse_position())
	if not NetSession.is_host():
		_sync.submit_input.rpc_id(1, _tick, control, _local.aim_world_point)
		return

	_sync.submit_input(_tick, control, _local.aim_world_point)
	var state := {}
	for id in _slots:
		var body: CharacterBody3D = get_node(str(id))
		var move := Vector2.ZERO
		if _inputs.has(id) and not body.health.is_dead() and (not waves or not combat.blocked(id)):
			var sample: Dictionary = _inputs[id]
			sample.age += delta
			if sample.age <= INPUT_TIMEOUT:
				move = sample.move
				if not body.attack_runner.is_busy():
					body.face_target(sample.aim)
		body.simulate_move(move, delta)
		state[id] = {"position": body.position, "yaw": body.visual.rotation.y, "moving": body.get_real_velocity().length_squared() > 0.1}
	if _slots.size() > 1:
		_sync.sync_state.rpc(_tick, {"players": state, "enemy": combat.snapshot()})


func _on_state(tick: int, state: Dictionary) -> void:
	if tick <= _last_tick or not is_inside_tree():
		return
	_last_tick = tick
	combat.receive_snapshot(state.enemy)
	for id in state.players:
		if _slots.has(id):
			var body: CharacterBody3D = get_node(str(id))
			body.position = state.players[id].position
			body.visual.rotation.y = state.players[id].yaw
			body.hero_view.set_moving(state.players[id].moving)
