class_name MoveMath
extends RefCounted

## Converts a 2D input vector into an XZ planar velocity vector (Y is always 0).
## Input magnitude is clamped to 1.0 so diagonal movement never exceeds `speed`.
static func planar_velocity(input: Vector2, speed: float) -> Vector3:
	if speed <= 0.0 or input.is_zero_approx():
		return Vector3.ZERO
	var clamped: Vector2 = input.limit_length(1.0)
	return Vector3(clamped.x * speed, 0.0, clamped.y * speed)
