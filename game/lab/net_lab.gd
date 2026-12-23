extends Control

@onready var mode_label: Label = $Center/Panel/Margin/VBox/InfoGrid/ModeValue
@onready var peer_id_label: Label = $Center/Panel/Margin/VBox/InfoGrid/PeerIdValue
@onready var status_label: Label = $Center/Panel/Margin/VBox/InfoGrid/StatusValue
@onready var ip_input: LineEdit = $Center/Panel/Margin/VBox/AddressRow/IpInput
@onready var port_input: SpinBox = $Center/Panel/Margin/VBox/AddressRow/PortInput
@onready var offline_button: Button = $Center/Panel/Margin/VBox/ButtonsRow/OfflineButton
@onready var host_button: Button = $Center/Panel/Margin/VBox/ButtonsRow/HostButton
@onready var join_button: Button = $Center/Panel/Margin/VBox/ButtonsRow/JoinButton
@onready var leave_button: Button = $Center/Panel/Margin/VBox/ButtonsRow/LeaveButton
@onready var peers_list: ItemList = $Center/Panel/Margin/VBox/PeersList
@onready var log_output: RichTextLabel = $Center/Panel/Margin/VBox/LogOutput


func _ready() -> void:
	offline_button.pressed.connect(_on_offline_pressed)
	host_button.pressed.connect(_on_host_pressed)
	join_button.pressed.connect(_on_join_pressed)
	leave_button.pressed.connect(_on_leave_pressed)

	NetSession.peer_joined.connect(_on_peer_joined)
	NetSession.peer_left.connect(_on_peer_left)
	NetSession.status_changed.connect(_on_status_changed)
	NetSession.session_started.connect(_on_session_started)
	NetSession.session_ended.connect(_on_session_ended)
	NetSession.connection_failed.connect(_on_connection_failed)

	_refresh_view()
	_append_log("Ağ deneme ekranı hazır.")


func _exit_tree() -> void:
	if NetSession == null:
		return
	if NetSession.peer_joined.is_connected(_on_peer_joined):
		NetSession.peer_joined.disconnect(_on_peer_joined)
	if NetSession.peer_left.is_connected(_on_peer_left):
		NetSession.peer_left.disconnect(_on_peer_left)
	if NetSession.status_changed.is_connected(_on_status_changed):
		NetSession.status_changed.disconnect(_on_status_changed)
	if NetSession.session_started.is_connected(_on_session_started):
		NetSession.session_started.disconnect(_on_session_started)
	if NetSession.session_ended.is_connected(_on_session_ended):
		NetSession.session_ended.disconnect(_on_session_ended)
	if NetSession.connection_failed.is_connected(_on_connection_failed):
		NetSession.connection_failed.disconnect(_on_connection_failed)


func _on_offline_pressed() -> void:
	NetSession.start_offline()
	_refresh_view()


func _on_host_pressed() -> void:
	var port: int = int(port_input.value)
	var err: Error = NetSession.host(port)
	if err != OK:
		_append_log("Host hatası: %d" % err)
	_refresh_view()


func _on_join_pressed() -> void:
	var port: int = int(port_input.value)
	var err: Error = NetSession.join(ip_input.text, port)
	if err != OK:
		_append_log("Katılma hatası: %d" % err)
	_refresh_view()


func _on_leave_pressed() -> void:
	NetSession.leave()
	_refresh_view()


func _on_peer_joined(peer_id: int) -> void:
	_append_log("peer_joined: %d" % peer_id)
	_refresh_view()


func _on_peer_left(peer_id: int) -> void:
	_append_log("peer_left: %d" % peer_id)
	_refresh_view()


func _on_status_changed(_text: String) -> void:
	_refresh_view()


func _on_session_started(session_mode: String) -> void:
	_append_log("Oturum başladı: %s" % session_mode)
	_refresh_view()


func _on_session_ended() -> void:
	_append_log("Oturum sonlandı.")
	_refresh_view()


func _on_connection_failed(reason: String) -> void:
	_append_log("Bağlantı başarısız: %s" % reason)
	_refresh_view()


func _refresh_view() -> void:
	mode_label.text = NetSession.get_mode_name()
	peer_id_label.text = str(NetSession.get_local_peer_id())
	status_label.text = NetSession.get_status_text()

	peers_list.clear()
	var local_id: int = NetSession.get_local_peer_id()
	for pid in NetSession.get_peer_ids():
		var suffix: String = " (yerel)" if pid == local_id else ""
		peers_list.add_item("Peer %d%s" % [pid, suffix])


func _append_log(line: String) -> void:
	log_output.append_text("%s\n" % line)
