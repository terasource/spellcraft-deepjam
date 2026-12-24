class_name HeroView
extends Node3D

## In-game hero visual wrapper (docs/contracts.md: Visual -> HeroView).
## Preserves chibi_base.glb root at (0, 0, 0) facing -Z and exposes hand_r, Grip, and Tip.

@onready var model: Node3D = $ChibiBase
@onready var hand_r: Node3D = $hand_r
@onready var grip: Marker3D = $hand_r/Grip
@onready var tip: Marker3D = $hand_r/Grip/DraftStaff/Tip

var _base_hand_rot: Vector3 = Vector3.ZERO


func _ready() -> void:
	_base_hand_rot = hand_r.rotation


func get_grip() -> Marker3D:
	return grip


func get_tip() -> Marker3D:
	return tip


func set_attack_phase(new_phase: int) -> void:
	match new_phase:
		AttackRunner.Phase.WINDUP:
			hand_r.rotation = _base_hand_rot + Vector3(0.45, -0.55, 0.0)
		AttackRunner.Phase.ACTIVE:
			hand_r.rotation = _base_hand_rot + Vector3(-0.35, 0.9, 0.0)
		AttackRunner.Phase.RECOVERY:
			hand_r.rotation = _base_hand_rot + Vector3(0.0, 0.45, 0.0)
		_:
			hand_r.rotation = _base_hand_rot
