extends Node

## Autoload at /root/NetSession
## Contract signals (docs/contracts.md)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)

## Lifecycle signals for UI
signal status_changed(text: String)
signal session_started(mode: String)
signal session_ended()
signal connection_failed(reason: String)

const DEFAULT_PORT: int = 7777
const MAX_CLIENTS: int = 3 # 1 host + 3 clients = 4 players

@export var connect_timeout_sec: float = 5.0

enum Mode { NONE, OFFLINE, HOST, CLIENT }

var mode: Mode = Mode.NONE
var _peer_ids: PackedInt32Array = PackedInt32Array()
var _status_text: String = "Bağlı değil"
var _connect_elapsed: float = 0.0


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func _process(delta: float) -> void:
	if mode != Mode.CLIENT:
		return
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	if peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING:
		_connect_elapsed += delta
		if connect_timeout_sec > 0.0 and _connect_elapsed >= connect_timeout_sec:
			_on_connection_failed()


func start_offline() -> void:
	leave()
	var offline_peer := OfflineMultiplayerPeer.new()
	multiplayer.multiplayer_peer = offline_peer
	mode = Mode.OFFLINE
	_peer_ids = PackedInt32Array([1])
	_set_status("Çevrimdışı oturum hazır (ID: 1)")
	session_started.emit(get_mode_name())
	peer_joined.emit(1)


func host(port: int = DEFAULT_PORT, max_clients: int = MAX_CLIENTS) -> Error:
	leave()
	var peer := ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(port, max_clients)
	if err != OK:
		_set_status("Sunucu açılamadı (hata %d)" % err)
		connection_failed.emit("Sunucu açılamadı (port %d, hata %d)" % [port, err])
		return err
	multiplayer.multiplayer_peer = peer
	mode = Mode.HOST
	var local_id: int = multiplayer.get_unique_id()
	_peer_ids = PackedInt32Array([local_id])
	_set_status("Host açık · Port %d · ID: %d" % [port, local_id])
	session_started.emit(get_mode_name())
	peer_joined.emit(local_id)
	return OK


func join(address: String, port: int = DEFAULT_PORT) -> Error:
	leave()
	var clean_address: String = address.strip_edges()
	if clean_address.is_empty():
		_set_status("Geçersiz IP adresi")
		connection_failed.emit("IP adresi boş olamaz")
		return ERR_INVALID_PARAMETER
	var peer := ENetMultiplayerPeer.new()
	var err: Error = peer.create_client(clean_address, port)
	if err != OK:
		_set_status("Bağlantı başlatılamadı (hata %d)" % err)
		connection_failed.emit("Bağlantı başlatılamadı (%s:%d, hata %d)" % [clean_address, port, err])
		return err
	multiplayer.multiplayer_peer = peer
	mode = Mode.CLIENT
	_connect_elapsed = 0.0
	_set_status("Bağlanılıyor: %s:%d..." % [clean_address, port])
	return OK


func leave() -> void:
	var had_session: bool = mode != Mode.NONE or multiplayer.multiplayer_peer != null
	var previous_peers: PackedInt32Array = _peer_ids.duplicate()
	_close_peer()
	_peer_ids.clear()
	mode = Mode.NONE
	_connect_elapsed = 0.0
	for pid in previous_peers:
		peer_left.emit(pid)
	if had_session:
		_set_status("Oturum kapatıldı")
		session_ended.emit()


func get_peer_ids() -> PackedInt32Array:
	return _peer_ids.duplicate()


func get_local_peer_id() -> int:
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return 0
	return multiplayer.get_unique_id()


func is_host() -> bool:
	return mode == Mode.OFFLINE or mode == Mode.HOST


func get_mode_name() -> String:
	match mode:
		Mode.OFFLINE:
			return "offline"
		Mode.HOST:
			return "host"
		Mode.CLIENT:
			return "client"
		_:
			return "none"


func get_status_text() -> String:
	return _status_text


func _close_peer() -> void:
	var existing: MultiplayerPeer = multiplayer.multiplayer_peer
	if existing != null:
		existing.close()
		multiplayer.multiplayer_peer = null


func _set_status(text: String) -> void:
	_status_text = text
	status_changed.emit(text)


func _on_peer_connected(peer_id: int) -> void:
	if not _peer_ids.has(peer_id):
		_peer_ids.append(peer_id)
		_peer_ids.sort()
	peer_joined.emit(peer_id)
	_set_status("%s · Oyuncular: %d" % [get_mode_name().to_upper(), _peer_ids.size()])


func _on_peer_disconnected(peer_id: int) -> void:
	var idx: int = _peer_ids.find(peer_id)
	if idx >= 0:
		_peer_ids.remove_at(idx)
	peer_left.emit(peer_id)
	_set_status("%s · Oyuncular: %d" % [get_mode_name().to_upper(), _peer_ids.size()])


func _on_connected_to_server() -> void:
	_connect_elapsed = 0.0
	var local_id: int = multiplayer.get_unique_id()
	if not _peer_ids.has(local_id):
		_peer_ids.append(local_id)
		_peer_ids.sort()
	_set_status("Bağlandı · ID: %d" % local_id)
	session_started.emit(get_mode_name())
	peer_joined.emit(local_id)


func _on_connection_failed() -> void:
	_close_peer()
	_peer_ids.clear()
	mode = Mode.NONE
	_connect_elapsed = 0.0
	_set_status("Bağlantı başarısız. Tekrar deneyebilirsiniz.")
	connection_failed.emit("Sunucuya bağlanılamadı")


func _on_server_disconnected() -> void:
	var previous_peers: PackedInt32Array = _peer_ids.duplicate()
	_close_peer()
	_peer_ids.clear()
	mode = Mode.NONE
	_connect_elapsed = 0.0
	for pid in previous_peers:
		peer_left.emit(pid)
	_set_status("Sunucu bağlantısı koptu")
	session_ended.emit()
