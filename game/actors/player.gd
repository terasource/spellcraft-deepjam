extends CharacterBody3D

signal active_staff_changed(slot: int, description: String)

const DASH_DURATION := 0.18
const DASH_PROTECTION := 0.12
const DASH_COOLDOWN := 0.8
const DASH_SPEED := 15.0

var _dash_age := DASH_COOLDOWN
var _dash_direction := Vector3.ZERO
@onready var health: Health = $Health

@export var move_speed: float = 5.0
@export var gravity: float = 20.0
@export var local_control_enabled: bool = true

@onready var visual: Node3D = $Visual
@onready var hero_view: HeroView = $Visual/HeroView
@onready var swing_arc_mesh: MeshInstance3D = $Visual/SwingArcMesh
@onready var aim_reticle: MeshInstance3D = $AimReticle
@onready var attack_runner: AttackRunner = $AttackRunner

var staff: Staff = Staff.new()
var aim_world_point: Vector3 = Vector3.ZERO
var _has_aim: bool = false


func _ready() -> void:
	aim_reticle.top_level = true
	aim_reticle.visible = local_control_enabled
	swing_arc_mesh.visible = false
	attack_runner.owner_body = self
	attack_runner.phase_changed.connect(_on_attack_phase_changed)
	active_staff_changed.emit(staff.get_active_staff_slot(), staff.describe_staff())


func _unhandled_input(event: InputEvent) -> void:
	if not local_control_enabled:
		return
	if event.is_action_pressed("dash"):
		_update_aim()
		try_dash(read_move())
	elif event.is_action_pressed("attack"):
		var forward: Vector3 = -visual.global_transform.basis.z
		attack_runner.try_start_staff_attack(global_position, forward, self)
	elif event.is_action_pressed("staff_1"):
		if staff.select_staff(1):
			active_staff_changed.emit(1, staff.describe_staff(1))
	elif event.is_action_pressed("staff_2"):
		if staff.select_staff(2):
			active_staff_changed.emit(2, staff.describe_staff(2))


func _physics_process(delta: float) -> void:
	var move := Vector2.ZERO
	if local_control_enabled:
		move = read_move()
		_update_aim()
	simulate_move(move, delta)


func read_move() -> Vector2:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := _camera_relative_direction(input)
	return Vector2(direction.x, direction.z)


func try_dash(move: Vector2) -> bool:
	if _dash_age < DASH_COOLDOWN or health.is_dead():
		return false
	_dash_direction = Vector3(move.x, 0.0, move.y).normalized()
	if _dash_direction.is_zero_approx():
		_dash_direction = -visual.global_basis.z.normalized()
	_dash_age = 0.0
	return true


func take_damage(amount: int) -> int:
	if _dash_age < DASH_PROTECTION:
		return 0
	return health.apply_damage(amount)


func simulate_move(move: Vector2, delta: float) -> void:
	var desired := MoveMath.planar_velocity(move, move_speed)
	if _dash_age < DASH_DURATION:
		# Scale the final partial tick so distance stays 2.7 m at any physics rate.
		var fraction := minf(1.0, (DASH_DURATION - _dash_age) / delta)
		desired = desired.lerp(_dash_direction * DASH_SPEED, fraction)
	_dash_age = minf(_dash_age + delta, DASH_COOLDOWN)
	velocity.x = desired.x
	velocity.z = desired.z

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	move_and_slide()
	hero_view.set_moving(get_real_velocity().length_squared() > 0.1)


func _camera_relative_velocity(input_vec: Vector2) -> Vector3:
	return _camera_relative_direction(input_vec) * move_speed


func _camera_relative_direction(input_vec: Vector2) -> Vector3:
	if input_vec.is_zero_approx():
		return Vector3.ZERO

	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return MoveMath.planar_velocity(input_vec, 1.0)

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
	return MoveMath.planar_velocity(projected_input, 1.0)


func _update_aim() -> void:
	update_aim_from_screen_pos(get_viewport().get_mouse_position())


func update_aim_from_screen_pos(screen_pos: Vector2) -> bool:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		aim_reticle.visible = false
		_has_aim = false
		return false

	var ray_origin: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(screen_pos)
	var ground_plane := Plane(Vector3.UP, global_position.y)
	var hit: Variant = ground_plane.intersects_ray(ray_origin, ray_dir)
	if hit == null:
		aim_reticle.visible = false
		_has_aim = false
		return false

	aim_world_point = hit
	_has_aim = true
	aim_reticle.visible = local_control_enabled
	aim_reticle.global_position = Vector3(aim_world_point.x, global_position.y + 0.04, aim_world_point.z)

	if not attack_runner.is_busy():
		face_target(aim_world_point)
	return true


func face_target(target: Vector3) -> void:
	var look_dir: Vector3 = target - global_position
	look_dir.y = 0.0
	if look_dir.length_squared() > 0.001:
		visual.look_at(global_position + look_dir, Vector3.UP)


func _on_attack_phase_changed(_attack_id: int, new_phase: int) -> void:
	if hero_view != null:
		hero_view.set_attack_phase(new_phase)
	swing_arc_mesh.visible = new_phase == AttackRunner.Phase.ACTIVE and hero_view.attack_clip != "cast"
