class_name HeroView
extends Node3D

@onready var skeleton: Skeleton3D = $ChibiBase/HeroRig/Skeleton3D
@onready var clips: AnimationPlayer = $ChibiBase/AnimationPlayer
@onready var hand_r: Node3D = $hand_r
@onready var grip: Marker3D = $hand_r/Grip
@onready var tip: Marker3D = $hand_r/Grip/DraftStaff/Tip
const COLORS := [Color.WHITE, Color("ff643d"), Color("43c9ff"), Color("ffbe52"), Color("6bf7ab")]
const HEADS := [null, preload("res://art/weapons/sword_head.glb"), preload("res://art/weapons/mage_head.glb")]
var attack_clip := "staff_hit"
var weapon := 0
var element := 0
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


func equip(kind: int, color: int) -> void:
	if kind == weapon and element == color:
		return
	weapon = kind
	element = color
	for old in tip.get_children():
		old.free()
	if kind == 0:
		return
	var head: Node3D = HEADS[kind].instantiate()
	tip.add_child(head)
	var tint := StandardMaterial3D.new()
	tint.albedo_color = COLORS[color]
	tint.emission_enabled = true
	tint.emission = COLORS[color]
	tint.emission_energy_multiplier = 0.45
	for part in head.find_children("*", "MeshInstance3D"):
		if part.name in ["Crystal", "Blade", "Point"]:
			part.material_override = tint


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
			tip.visible = attack_clip != "staff_hit" or weapon == 0
			clips.play(attack_clip)
		AttackRunner.Phase.ACTIVE:
			clips.seek(0.10, true)
		AttackRunner.Phase.IDLE:
			tip.show()
			clips.play("run" if _moving else "idle", 0.05)
