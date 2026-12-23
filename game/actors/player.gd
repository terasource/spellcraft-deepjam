extends CharacterBody3D

signal active_staff_changed(slot: int, description: String)

@export var move_speed: float = 5.0
@export var gravity: float = 20.0
@export var local_control_enabled: bool = true

@onready var visual: Node3D = $Visual
@onready var right_hand: Node3D = $Visual/RightHand
@onready var swing_arc_mesh: MeshInstance3D = $Visual/SwingArcMesh
@onready var aim_reticle: MeshInstance3D = $AimReticle
@onready var attack_runner: AttackRunner = $AttackRunner

var staff: Staff = Staff.new()
var aim_world_point: Vector3 = Vector3.ZERO
var _has_aim: bool = false
var _base_hand_rot: Vector3 = Vector3.ZERO


func _ready() -> void:
	aim_reticle.top_level = true
	aim_reticle.visible = local_control_enabled
	swing_arc_mesh.visible = false
	_base_hand_rot = right_hand.rotation
	attack_runner.owner_body = self
	attack_runner.phase_changed.connect(_on_attack_phase_changed)
	active_staff_changed.emit(staff.get_active_staff_slot(), staff.describe_staff())


func _unhandled_input(event: InputEvent) -> void:
	if not local_control_enabled:
		return
	if event.is_action_pressed("attack"):
		var forward: Vector3 = -visual.global_transform.basis.z
		attack_runner.try_start_staff_attack(global_position, forward, self)
	elif event.is_action_pressed("staff_1"):
		if staff.select_staff(1):
			active_staff_changed.emit(1, staff.describe_staff(1))
	elif event.is_action_pressed("staff_2"):
		if staff.select_staff(2):
			active_staff_changed.emit(2, staff.describe_staff(2))


func _physics_process(delta: float) -> void:
	if local_control_enabled:
		var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var desired_vel: Vector3 = _camera_relative_velocity(input_vec)
		velocity.x = desired_vel.x
		velocity.z = desired_vel.z
		_update_aim()
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	move_and_slide()


func _camera_relative_velocity(input_vec: Vector2) -> Vector3:
	if input_vec.is_zero_approx():
		return Vector3.ZERO

	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return MoveMath.planar_velocity(input_vec, move_speed)

	var cam_basis: Basis = cam.global_transform.basis
	var forward: Vector3 = -cam_basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.0001:
		forward = Vector3.FORWARD
	else:
		forward = forward.normalized()

	var right: Vector3 = cam_basis.x
	right.y = 0.0
	if right.length_squared() < 0.0001:
		right = Vector3.RIGHT
	else:
		right = right.normalized()

	var planar_dir: Vector3 = right * input_vec.x + forward * (-input_vec.y)
	var projected_input := Vector2(planar_dir.x, planar_dir.z)
	return MoveMath.planar_velocity(projected_input, move_speed)


func _update_aim() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		aim_reticle.visible = false
		return

	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var ray_origin: Vector3 = cam.project_ray_origin(mouse_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(mouse_pos)
	var ground_plane := Plane(Vector3.UP, global_position.y)
	var hit: Variant = ground_plane.intersects_ray(ray_origin, ray_dir)
	if hit == null:
		aim_reticle.visible = false
		_has_aim = false
		return

	aim_world_point = hit
	_has_aim = true
	aim_reticle.visible = true
	aim_reticle.global_position = Vector3(aim_world_point.x, global_position.y + 0.04, aim_world_point.z)

	var look_dir: Vector3 = aim_world_point - global_position
	look_dir.y = 0.0
	if look_dir.length_squared() > 0.001:
		visual.look_at(global_position + look_dir, Vector3.UP)


func _on_attack_phase_changed(_attack_id: int, new_phase: int) -> void:
	match new_phase:
		AttackRunner.Phase.WINDUP:
			right_hand.rotation = _base_hand_rot + Vector3(0.45, -0.55, 0.0)
			swing_arc_mesh.visible = false
		AttackRunner.Phase.ACTIVE:
			right_hand.rotation = _base_hand_rot + Vector3(-0.35, 0.9, 0.0)
			swing_arc_mesh.visible = true
		AttackRunner.Phase.RECOVERY:
			right_hand.rotation = _base_hand_rot + Vector3(0.0, 0.45, 0.0)
			swing_arc_mesh.visible = false
		_:
			right_hand.rotation = _base_hand_rot
			swing_arc_mesh.visible = false
