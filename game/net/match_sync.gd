extends Node

## Contract RPC node at /root/Main/MatchSync (docs/contracts.md).
## Full authority & synchronization logic is implemented in T11, T18, T28 and T49.

signal input_received(sender_id: int, seq: int, move: Vector2, aim: Vector3)
signal action_requested(sender_id: int, seq: int, kind: String, data: Dictionary)
signal state_synced(tick: int, state: Dictionary)
signal event_applied(event_id: int, kind: String, data: Dictionary)
signal inventory_synced(revision: int, data: Dictionary)

var _applied_event_ids: Dictionary = {}


func reset_sync_state() -> void:
	_applied_event_ids.clear()


func has_applied_event(event_id: int) -> bool:
	return _applied_event_ids.has(event_id)


@rpc("any_peer", "unreliable_ordered")
func submit_input(seq: int, move: Vector2, aim: Vector3) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	input_received.emit(sender_id, seq, move, aim)


@rpc("any_peer", "reliable")
func request_action(seq: int, kind: String, data: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	action_requested.emit(sender_id, seq, kind, data)


@rpc("authority", "unreliable_ordered")
func sync_state(tick: int, state: Dictionary) -> void:
	state_synced.emit(tick, state)


@rpc("authority", "reliable")
func apply_event(event_id: int, kind: String, data: Dictionary) -> void:
	if _applied_event_ids.has(event_id):
		return
	_applied_event_ids[event_id] = true
	event_applied.emit(event_id, kind, data)


@rpc("authority", "reliable")
func sync_inventory(revision: int, data: Dictionary) -> void:
	inventory_synced.emit(revision, data)
