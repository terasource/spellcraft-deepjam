extends MeshInstance3D

var direction: Vector3
var piercing: bool
var velocity: float
var struck := {}
var source: int
var serial: int


func launch(data: Dictionary, tint: Color) -> void:
	position = data.origin + Vector3.UP * 0.75
	direction = data.forward
	source = data.player
	serial = data.attack
	piercing = data.circle
	velocity = 7.0 if piercing else 14.0
	var ball := SphereMesh.new()
	ball.radius = 0.42 if piercing else 0.19
	ball.height = 2 * ball.radius
	mesh = ball
	var glow := StandardMaterial3D.new()
	glow.albedo_color = tint
	glow.emission_enabled = true
	glow.emission = tint
	glow.emission_energy_multiplier = 2.4
	material_override = glow


# Sweep along the segment, nearest target first, so low frame rates cannot skip hits.
func advance(delta: float, enemies: Array, hit: Callable) -> bool:
	var start := position
	position += direction * velocity * delta
	var contacts := []
	for unit in enemies:
		var id: int = unit.health.entity_id
		if unit.health.is_dead() or struck.has(id):
			continue
		var center: Vector3 = unit.position + Vector3.UP * 0.75
		if Geometry3D.get_closest_point_to_segment(center, start, position).distance_to(center) <= mesh.radius + 0.36:
			contacts.append(unit)
	contacts.sort_custom(func(a, b): return start.distance_squared_to(a.position) < start.distance_squared_to(b.position))
	for unit in contacts:
		struck[unit.health.entity_id] = true
		hit.call(unit, source, serial)
		if not piercing:
			return false
	return absf(position.x) < 8.0 and absf(position.z) < 6.0
