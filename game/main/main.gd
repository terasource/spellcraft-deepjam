extends Node

const ARENA_LAB_SCENE: String = "res://lab/arena_lab.tscn"
const NET_LAB_SCENE: String = "res://lab/net_lab.tscn"

@onready var world: Node3D = $World
@onready var match_sync: Node = $MatchSync
@onready var title_panel: Control = $UI/TitlePanel
@onready var back_button: Button = $UI/BackButton
@onready var arena_button: Button = $UI/TitlePanel/Margin/VBox/ArenaButton
@onready var net_button: Button = $UI/TitlePanel/Margin/VBox/NetButton
@onready var quit_button: Button = $UI/TitlePanel/Margin/VBox/QuitButton
@onready var status_label: Label = $UI/TitlePanel/Margin/VBox/StatusLabel

var _waves := false
var _active_world_scene: Node = null
var _active_ui_scene: Node = null


func _ready() -> void:
	arena_button.pressed.connect(_open_arena_lab)
	net_button.pressed.connect(_open_net_lab.bind(true))
	quit_button.pressed.connect(_on_quit_pressed)
	back_button.pressed.connect(show_main_menu)
	NetSession.session_started.connect(_start_network_arena)
	NetSession.session_ended.connect(_on_session_ended)
	show_main_menu()
	var args := OS.get_cmdline_user_args()
	if args.size() == 3 and args[0] == "--t30" and args[1] in ["solo", "host", "client"] and args[2].is_valid_int():
		var test := preload("res://tests/wave_probe.gd").new()
		add_child(test)
		test.packaged.call_deferred(args[1], int(args[2]))
	if args.size() == 3 and args[0] == "--t20" and args[1] in ["host", "client"] and args[2].is_valid_int():
		var probe := preload("res://tests/coop_probe.gd").new()
		add_child(probe)
		probe.packaged.call_deferred(args[1], int(args[2]))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and (_active_world_scene != null or _active_ui_scene != null):
		show_main_menu()
		get_viewport().set_input_as_handled()


func _start_network_arena(_mode: String) -> void:
	if _active_ui_scene == null:
		return
	_open_arena_lab()
	var players := preload("res://net/network_players.gd").new()
	players.name = "Players"
	world.add_child(players)
	players.start(_active_world_scene, match_sync, _waves)


func _on_session_ended() -> void:
	if world.has_node("Players"):
		show_main_menu()
		status_label.text = NetSession.get_status_text()


func show_main_menu() -> void:
	_clear_loaded_scenes()
	if NetSession.mode != NetSession.Mode.NONE:
		NetSession.leave()
	match_sync.reset_sync_state()
	title_panel.visible = true
	back_button.visible = false
	status_label.text = "Godot %s · Hazır" % Engine.get_version_info().get("string", "4")


func _open_arena_lab() -> void:
	_clear_loaded_scenes()
	var packed: PackedScene = load(ARENA_LAB_SCENE)
	if packed == null:
		status_label.text = "Arena sahnesi yüklenemedi."
		return
	var instance: Node = packed.instantiate()
	var sky: WorldEnvironment = instance.get_node("WorldEnvironment")
	sky.environment = sky.environment.duplicate()
	sky.environment.sdfgi_enabled = $UI/TitlePanel/Margin/VBox/BounceLight.button_pressed
	world.add_child(instance)
	_active_world_scene = instance
	title_panel.visible = false
	back_button.visible = true


func _open_net_lab(waves := false) -> void:
	_waves = waves
	_clear_loaded_scenes()
	var packed: PackedScene = load(NET_LAB_SCENE)
	if packed == null:
		status_label.text = "Ağ deneme sahnesi yüklenemedi."
		return
	var instance: Node = packed.instantiate()
	$UI.add_child(instance)
	$UI.move_child(back_button, $UI.get_child_count() - 1)
	_active_ui_scene = instance
	title_panel.visible = false
	back_button.visible = true


func _clear_loaded_scenes() -> void:
	if _active_world_scene != null:
		_active_world_scene.queue_free()
		_active_world_scene = null
	for child in world.get_children():
		world.remove_child(child)
		child.queue_free()
	if _active_ui_scene != null:
		_active_ui_scene.queue_free()
		_active_ui_scene = null


func _on_quit_pressed() -> void:
	get_tree().quit()
