extends StaticBody3D

@export var entity_id: int = 1001
@export var hit_radius: float = 0.36

@onready var health: Health = $Health
@onready var health_label: Label3D = $HealthLabel
@onready var body_mesh: MeshInstance3D = $Visual/Body

var death_count: int = 0
var _base_color: Color = Color(0.76, 0.56, 0.34, 1.0)
var _flash_timer: float = 0.0
var _mat: StandardMaterial3D = null


func _ready() -> void:
	add_to_group("damageable")
	health.entity_id = entity_id

	_mat = StandardMaterial3D.new()
	_mat.albedo_color = _base_color
	body_mesh.material_override = _mat

	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_died)
	_update_label(health.current_health, health.max_health)


func _process(delta: float) -> void:
	if _flash_timer > 0.0:
		_flash_timer = max(_flash_timer - delta, 0.0)
		if _flash_timer == 0.0:
			_apply_status_color()


func take_damage(amount: int) -> int:
	var applied: int = health.apply_damage(amount)
	if applied > 0:
		_flash_timer = 0.14
		if _mat != null:
			_mat.albedo_color = Color(0.95, 0.28, 0.22, 1.0)
	return applied


func reset_dummy() -> void:
	health.reset_health()
	_flash_timer = 0.0
	_apply_status_color()


func _on_health_changed(current: int, maximum: int) -> void:
	_update_label(current, maximum)
	if _flash_timer <= 0.0:
		_apply_status_color()


func _on_died(_entity_id: int) -> void:
	death_count += 1
	_update_label(health.current_health, health.max_health)
	_apply_status_color()


func _update_label(current: int, maximum: int) -> void:
	if health_label == null:
		return
	var state_text: String = " [YIKILDI]" if health.is_dead() else ""
	health_label.text = "Kukla: %d/%d%s\nÖlüm: %d" % [current, maximum, state_text, death_count]


func _apply_status_color() -> void:
	if _mat == null:
		return
	if health.is_dead():
		_mat.albedo_color = Color(0.35, 0.35, 0.38, 1.0)
	else:
		_mat.albedo_color = _base_color
