extends CharacterBody3D

enum Phase { CHASE, WINDUP, RECOVER }
const REACH := 1.55
const WINDUP := 0.65
const RECOVERY := 0.95

signal warned
signal struck(target: CharacterBody3D, amount: int)

@onready var health: Health = $Health
var phase := Phase.CHASE
var remaining := 0.0
@onready var clips: AnimationPlayer = $Model/AnimationPlayer
var anim_phase := -1
var target: CharacterBody3D


func _ready() -> void:
	clips.get_animation("walk").loop_mode = Animation.LOOP_LINEAR
	health.health_changed.connect(_display_health)
	health.died.connect(_die)


func _display_health(hp: int, maximum: int) -> void:
	$Caption.text = "Piyade  %d / %d" % [hp, maximum]


func _die(_id: int) -> void:
	$Caption.hide()
	$Warning.hide()
	clips.play("fall")
	create_tween().tween_callback(hide).set_delay(0.55)
	$CollisionShape3D.set_deferred("disabled", true)


func nearest(players: Array) -> CharacterBody3D:
	var closest: CharacterBody3D
	var distance := INF
	for player in players:
		if player.health.is_dead():
			continue
		var d := global_position.distance_squared_to(player.global_position)
		if d < distance:
			distance = d
			closest = player
	return closest


func _separation(neighbors: Array) -> Vector3:
	var push := Vector3.ZERO
	for enemy in neighbors:
		if enemy == self or enemy.health.is_dead():
			continue
		var diff: Vector3 = global_position - enemy.global_position
		diff.y = 0
		push += diff.normalized() * maxf(0.0, 1.25 - diff.length())
	return push.limit_length()


# Called only by the host. Lock the target until impact and recheck range.
func step(delta: float, players: Array, neighbors: Array) -> void:
	if health.is_dead():
		return
	remaining -= delta
	if phase == Phase.WINDUP and remaining <= 0:
		phase = Phase.RECOVER
		remaining = RECOVERY
		if is_instance_valid(target) and not target.health.is_dead() and global_position.distance_to(target.global_position) <= REACH:
			struck.emit(target, target.take_damage(10))
	elif phase == Phase.RECOVER and remaining <= 0:
		phase = Phase.CHASE
	if phase == Phase.CHASE:
		target = nearest(players)
		if target != null:
			var offset := target.global_position - global_position
			offset.y = 0
			if offset.length_squared() > 0.001:
				look_at(global_position + offset)
			if offset.length() < 1.25:
				phase = Phase.WINDUP
				remaining = WINDUP
				warned.emit()
			else:
				velocity = offset.normalized() * 1.7 + _separation(neighbors) * 2.4
				move_and_slide()
	show_phase(phase, remaining)


func show_phase(value: int, time_left: float) -> void:
	$Warning.visible = value == Phase.WINDUP
	if value != anim_phase:
		anim_phase = value
		clips.play(["walk", "prepare", "hit"][value], 0.04)
	if value == Phase.WINDUP:
		clips.seek(clampf(WINDUP - time_left, 0.0, WINDUP), true)
