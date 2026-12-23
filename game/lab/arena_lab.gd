extends Node3D

const PERSPECTIVE_FOV: float = 30.0
const ORTHO_SIZE: float = 11.5
const CUBE_START_Y: float = 6.0
const CUBE_REST_Y: float = 0.4
const CUBE_GRAVITY: float = 16.0

@export var camera_follow_smooth: float = 8.0

@onready var player: CharacterBody3D = $Player
@onready var dummy: StaticBody3D = $Dummy
@onready var back_dummy: StaticBody3D = $BackDummy
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var falling_cube: MeshInstance3D = $FallingCubeTest/FallingCube
@onready var camera_toggle_button: Button = $HUD/Panel/Margin/VBox/CameraToggleButton
@onready var camera_info_label: Label = $HUD/Panel/Margin/VBox/CameraInfoLabel
@onready var drop_cube_button: Button = $HUD/Panel/Margin/VBox/DropCubeButton
@onready var damage_dummy_button: Button = $HUD/Panel/Margin/VBox/DamageRow/DamageDummyButton
@onready var reset_dummy_button: Button = $HUD/Panel/Margin/VBox/DamageRow/ResetDummyButton
@onready var dummy_status_label: Label = $HUD/Panel/Margin/VBox/DummyStatusLabel
@onready var attack_status_label: Label = $HUD/Panel/Margin/VBox/AttackStatusLabel

var _is_ortho: bool = false
var _cube_falling: bool = false
var _cube_vel_y: float = 0.0
var _last_attack_id: int = 0
var _last_attack_hits: int = 0
var _active_staff_desc: String = "Asa 1: Temel Sopa"


func _ready() -> void:
	_apply_camera_mode()
	camera_rig.global_position = Vector3(player.global_position.x, 0.0, player.global_position.z)

	camera_toggle_button.pressed.connect(_on_toggle_camera)
	drop_cube_button.pressed.connect(_on_drop_cube)
	damage_dummy_button.pressed.connect(_on_damage_dummy)
	reset_dummy_button.pressed.connect(_on_reset_dummy)

	if dummy != null and dummy.has_node("Health"):
		var hp: Health = dummy.get_node("Health")
		hp.health_changed.connect(_on_dummy_health_changed)
		hp.died.connect(_on_dummy_died)
	if back_dummy != null and back_dummy.has_node("Health"):
		var back_hp: Health = back_dummy.get_node("Health")
		back_hp.health_changed.connect(_on_dummy_health_changed)
		back_hp.died.connect(_on_dummy_died)
	if player != null and player.has_node("AttackRunner"):
		var runner: AttackRunner = player.get_node("AttackRunner")
		runner.attack_started.connect(_on_attack_started)
		runner.hit_confirmed.connect(_on_attack_hit_confirmed)
	if player != null and player.has_signal("active_staff_changed"):
		player.active_staff_changed.connect(_on_active_staff_changed)
		if player.get("staff") != null:
			_active_staff_desc = player.staff.describe_staff()
	_update_dummy_status()
	_update_attack_status()


func _process(delta: float) -> void:
	if player != null and camera_rig != null:
		var target := Vector3(player.global_position.x, 0.0, player.global_position.z)
		camera_rig.global_position = camera_rig.global_position.lerp(target, clampf(camera_follow_smooth * delta, 0.0, 1.0))

	if _cube_falling and falling_cube != null:
		_cube_vel_y -= CUBE_GRAVITY * delta
		falling_cube.position.y += _cube_vel_y * delta
		if falling_cube.position.y <= CUBE_REST_Y:
			falling_cube.position.y = CUBE_REST_Y
			_cube_vel_y = 0.0
			_cube_falling = false


func _on_toggle_camera() -> void:
	_is_ortho = not _is_ortho
	_apply_camera_mode()


func _apply_camera_mode() -> void:
	if camera == null:
		return
	if _is_ortho:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = ORTHO_SIZE
		camera_toggle_button.text = "Kamera: Ortografik → Perspektife Geç"
		camera_info_label.text = "Eğim: 42° · Ortografik Size: %.1f" % ORTHO_SIZE
	else:
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera.fov = PERSPECTIVE_FOV
		camera_toggle_button.text = "Kamera: Perspektif → Ortografiğe Geç"
		camera_info_label.text = "Eğim: 42° · Perspektif FOV: %.0f°" % PERSPECTIVE_FOV


func _on_drop_cube() -> void:
	if falling_cube == null:
		return
	falling_cube.position.y = CUBE_START_Y
	_cube_vel_y = 0.0
	_cube_falling = true


func _on_damage_dummy() -> void:
	if dummy != null and dummy.has_method("take_damage"):
		dummy.take_damage(25)
		_update_dummy_status()


func _on_reset_dummy() -> void:
	if dummy != null and dummy.has_method("reset_dummy"):
		dummy.reset_dummy()
	if back_dummy != null and back_dummy.has_method("reset_dummy"):
		back_dummy.reset_dummy()
	_update_dummy_status()


func _on_attack_started(attack_id: int, _kind: String, _origin: Vector3, _forward: Vector3) -> void:
	_last_attack_id = attack_id
	_last_attack_hits = 0
	_update_attack_status()


func _on_attack_hit_confirmed(_attack_id: int, _target: Node, _target_entity_id: int, _hit_step: int, _damage: int) -> void:
	_last_attack_hits += 1
	_update_attack_status()


func _on_active_staff_changed(_slot: int, description: String) -> void:
	_active_staff_desc = description
	_update_attack_status()


func _on_dummy_health_changed(_current: int, _maximum: int) -> void:
	_update_dummy_status()


func _on_dummy_died(_entity_id: int) -> void:
	_update_dummy_status()


func _update_dummy_status() -> void:
	if dummy == null or not dummy.has_node("Health"):
		return
	var hp: Health = dummy.get_node("Health")
	var deaths: int = dummy.get("death_count")
	var state_text: String = "ÖLDÜ" if hp.is_dead() else "CANLI"
	var back_text: String = ""
	if back_dummy != null and back_dummy.has_node("Health"):
		var back_hp: Health = back_dummy.get_node("Health")
		back_text = " · Arka: %d/%d" % [back_hp.current_health, back_hp.max_health]
	dummy_status_label.text = "Ön: %d/%d (%s, Ölüm: %d)%s" % [hp.current_health, hp.max_health, state_text, deaths, back_text]


func _update_attack_status() -> void:
	if attack_status_label == null:
		return
	attack_status_label.text = "Sol Tık: Vuruş · 1-2: Asa\n%s · Saldırı #%d · İsabet: %d" % [_active_staff_desc, _last_attack_id, _last_attack_hits]
