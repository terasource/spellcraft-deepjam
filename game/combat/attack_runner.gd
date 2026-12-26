class_name AttackRunner
extends Node

enum Phase {
	IDLE = 0,
	WINDUP = 1,
	ACTIVE = 2,
	RECOVERY = 3,
}

signal attack_started(attack_id: int, kind: String, origin: Vector3, forward: Vector3)
signal phase_changed(attack_id: int, phase: int)
signal hit_confirmed(attack_id: int, target: Node, target_entity_id: int, hit_step: int, damage: int)
signal attack_finished(attack_id: int)

@export var staff_damage: int = 10
@export var staff_windup: float = 0.10
@export var staff_active: float = 0.08
@export var staff_recovery: float = 0.22
@export var staff_range: float = 2.1
@export var staff_arc_degrees: float = 110.0
@export var default_target_radius: float = 0.35

var phase: Phase = Phase.IDLE
var current_attack_id: int = 0
var owner_body: Node3D = null

var _next_attack_id: int = 0
var _phase_timer: float = 0.0
var _current_origin: Vector3 = Vector3.ZERO
var _current_forward: Vector3 = Vector3.FORWARD
var _current_hit_step: int = 0
var _current_damage: int = 10
var _arc: float
var _ranged := false
var _current_kind: String = "staff_basic"
var _hit_keys: Dictionary = {}


static func is_in_front_arc(
	origin: Vector3,
	forward: Vector3,
	target_pos: Vector3,
	max_range: float,
	arc_degrees: float,
	target_radius: float = 0.0
) -> bool:
	var flat_fwd := Vector3(forward.x, 0.0, forward.z)
	if flat_fwd.length_squared() < 0.0001:
		flat_fwd = Vector3.FORWARD
	else:
		flat_fwd = flat_fwd.normalized()

	var to_target := Vector3(target_pos.x - origin.x, 0.0, target_pos.z - origin.z)
	var dist: float = to_target.length()
	var effective_range: float = max_range + maxf(target_radius, 0.0)
	if dist > effective_range:
		return false
	if dist <= 0.0001:
		return true

	var dir: Vector3 = to_target / dist
	var half_angle_rad: float = deg_to_rad(clampf(arc_degrees, 0.0, 360.0) * 0.5)
	return flat_fwd.dot(dir) >= cos(half_angle_rad)


func _physics_process(delta: float) -> void:
	if phase == Phase.IDLE:
		return
	var candidates: Array = get_tree().get_nodes_in_group("damageable") if is_inside_tree() else []
	step(delta, candidates)


func is_busy() -> bool:
	return phase != Phase.IDLE


func try_start_staff_attack(origin: Vector3, forward: Vector3, attacker: Node3D = null, profile: Dictionary = {}) -> int:
	if is_busy():
		return 0

	var flat_fwd := Vector3(forward.x, 0.0, forward.z)
	if flat_fwd.length_squared() < 0.0001:
		flat_fwd = Vector3.FORWARD
	else:
		flat_fwd = flat_fwd.normalized()

	_next_attack_id += 1
	current_attack_id = _next_attack_id
	_current_origin = origin
	_current_forward = flat_fwd
	_current_hit_step = 0
	_current_damage = profile.get("damage", staff_damage)
	_arc = 360.0 if profile.get("circle", false) else staff_arc_degrees
	_ranged = profile.get("weapon", 0) == 2
	_current_kind = "staff_basic"
	owner_body = attacker
	_hit_keys.clear()

	phase = Phase.WINDUP
	_phase_timer = maxf(staff_windup, 0.0)
	attack_started.emit(current_attack_id, _current_kind, _current_origin, _current_forward)
	phase_changed.emit(current_attack_id, phase)
	return current_attack_id


func step(delta: float, candidates: Array = []) -> void:
	if phase == Phase.IDLE:
		return

	var remaining_delta: float = maxf(delta, 0.0)
	while phase != Phase.IDLE:
		if phase == Phase.ACTIVE:
			_resolve_hits(candidates)

		if _phase_timer > remaining_delta:
			_phase_timer -= remaining_delta
			break

		remaining_delta -= _phase_timer
		_advance_phase(candidates)
		if remaining_delta <= 0.0 and phase != Phase.ACTIVE:
			break


func _advance_phase(candidates: Array) -> void:
	match phase:
		Phase.WINDUP:
			phase = Phase.ACTIVE
			_phase_timer = maxf(staff_active, 0.0)
			phase_changed.emit(current_attack_id, phase)
			_resolve_hits(candidates)
		Phase.ACTIVE:
			phase = Phase.RECOVERY
			_phase_timer = maxf(staff_recovery, 0.0)
			phase_changed.emit(current_attack_id, phase)
		Phase.RECOVERY:
			var finished_id: int = current_attack_id
			phase = Phase.IDLE
			_phase_timer = 0.0
			_hit_keys.clear()
			phase_changed.emit(finished_id, phase)
			attack_finished.emit(finished_id)


func _resolve_hits(candidates: Array) -> void:
	if _ranged:
		return
	for raw_target in candidates:
		if raw_target == null or not is_instance_valid(raw_target):
			continue
		if not (raw_target is Node3D):
			continue
		var target := raw_target as Node3D
		if owner_body != null and target == owner_body:
			continue

		var hp: Health = target.get_node_or_null("Health") as Health
		if hp == null or hp.is_dead():
			continue

		var radius: float = default_target_radius
		var custom_radius: Variant = target.get("hit_radius")
		if custom_radius is float or custom_radius is int:
			radius = float(custom_radius)

		if not is_in_front_arc(
			_current_origin,
			_current_forward,
			target.global_position,
			staff_range,
			_arc,
			radius
		):
			continue

		var key: String = "%d:%d:%d" % [current_attack_id, hp.entity_id, _current_hit_step]
		if _hit_keys.has(key):
			continue
		_hit_keys[key] = true

		var applied: int = 0
		if target.has_method("take_damage"):
			applied = int(target.take_damage(_current_damage))
		else:
			applied = hp.apply_damage(_current_damage)

		if applied > 0:
			hit_confirmed.emit(current_attack_id, target, hp.entity_id, _current_hit_step, applied)
