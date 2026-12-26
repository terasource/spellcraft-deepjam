class_name HeroView
extends Node3D

@onready var skeleton: Skeleton3D = $ChibiBase/HeroRig/Skeleton3D
@onready var clips: AnimationPlayer = $ChibiBase/AnimationPlayer
@onready var hand_r: Node3D = $hand_r
@onready var grip: Marker3D = $hand_r/Grip
@onready var tip: Marker3D = $hand_r/Grip/DraftStaff/Tip
var _bone: int
var _rest_inverse: Basis
var _moving := false
var _attacking := false


func _ready() -> void:
	for mesh in find_children("*", "MeshInstance3D"):
		mesh.set_layer_mask_value(2, true)
	_bone = skeleton.find_bone("hand_r")
	_rest_inverse = skeleton.get_bone_global_rest(_bone).basis.inverse()
	skeleton.skeleton_updated.connect(_attach_staff)
	for clip in ["idle", "run"]:
		clips.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	clips.play("idle")
	_attach_staff()


func _attach_staff() -> void:
	if not is_inside_tree() or not skeleton.is_inside_tree() or not hand_r.is_inside_tree():
		return
	var pose := skeleton.get_bone_global_pose(_bone)
	hand_r.global_transform = skeleton.global_transform * Transform3D(pose.basis * _rest_inverse, pose.origin)


func get_grip() -> Marker3D:
	return grip


func get_tip() -> Marker3D:
	return tip


func set_moving(value: bool) -> void:
	if _moving == value:
		return
	_moving = value
	if not _attacking:
		clips.play("run" if value else "idle", 0.08)


func set_attack_phase(phase: int) -> void:
	_attacking = phase != AttackRunner.Phase.IDLE
	match phase:
		AttackRunner.Phase.WINDUP:
			clips.play("staff_hit")
		AttackRunner.Phase.ACTIVE:
			clips.seek(0.10, true)
		AttackRunner.Phase.IDLE:
			clips.play("run" if _moving else "idle", 0.05)
