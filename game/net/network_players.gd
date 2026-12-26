extends Node3D

## World/Players owns the network bodies. Only the host steps their physics.
const PLAYER := preload("res://actors/player.tscn")
const INPUT_TIMEOUT := 0.25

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


func start(arena: Node3D, sync: Node) -> void:
	_sync = sync
	_arena = arena
	_arena.get_node("HUD").hide()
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
	body.local_control_enabled = body == _local
	# T18 will route combat through the host. No local-only damage here.
	body.set_process_unhandled_input(false)
	body.set_physics_process(false)
	var label := Label3D.new()
	label.text = "Sen" if body == _local else ("Host" if id == 1 else "Oyuncu %d" % id)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 1.8
	label.font_size = 40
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
			return


func _leave(id: int) -> void:
	if not is_inside_tree() or not NetSession.is_host() or not _slots.has(id):
		return
	_remove(id)
	_publish_roster()


func _publish_roster() -> void:
	_event_id += 1
	_sync.apply_event.rpc(_event_id, "roster", _slots)


func _on_event(_id: int, kind: String, roster: Dictionary) -> void:
	if kind != "roster" or not is_inside_tree():
		return
	for id in _slots.keys():
		if not roster.has(id):
			_remove(id)
	for id in roster:
		if not _slots.has(id):
			_spawn(id, roster[id])
	_arena.camera_rig.position = _local.position


func _unhandled_input(event: InputEvent) -> void:
	if _slots.is_empty() or not event.is_action_pressed("dash"):
		return
	_action_seq += 1
	_local.update_aim_from_screen_pos(get_viewport().get_mouse_position())
	var data := {"move": _local.read_move(), "aim": _local.aim_world_point}
	if NetSession.is_host():
		_sync.request_action(_action_seq, "dash", data)
	else:
		_sync.request_action.rpc_id(1, _action_seq, "dash", data)


func _on_action(id: int, seq: int, kind: String, data: Dictionary) -> void:
	if kind != "dash" or not _slots.has(id) or seq <= _last_action.get(id, 0):
		return
	if not (data.get("move") is Vector2 and data.get("aim") is Vector3):
		return
	if not _valid_sample(data.move, data.aim):
		return
	_last_action[id] = seq
	var body: CharacterBody3D = get_node(str(id))
	body.face_target(data.aim)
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
	_local.update_aim_from_screen_pos(get_viewport().get_mouse_position())
	if not NetSession.is_host():
		_sync.submit_input.rpc_id(1, _tick, _local.read_move(), _local.aim_world_point)
		return

	_sync.submit_input(_tick, _local.read_move(), _local.aim_world_point)
	var state := {}
	for id in _slots:
		var body: CharacterBody3D = get_node(str(id))
		var move := Vector2.ZERO
		if _inputs.has(id):
			var sample: Dictionary = _inputs[id]
			sample.age += delta
			if sample.age <= INPUT_TIMEOUT:
				move = sample.move
				body.face_target(sample.aim)
		body.simulate_move(move, delta)
		state[id] = {"position": body.position, "yaw": body.visual.rotation.y}
	if _slots.size() > 1:
		_sync.sync_state.rpc(_tick, state)


func _on_state(tick: int, state: Dictionary) -> void:
	if tick <= _last_tick or not is_inside_tree():
		return
	_last_tick = tick
	for id in state:
		if _slots.has(id):
			var body: CharacterBody3D = get_node(str(id))
			body.position = state[id].position
			body.visual.rotation.y = state[id].yaw
