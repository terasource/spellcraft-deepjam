extends Node3D

const SOUNDS := {
	"impact": preload("res://fx/impact.wav"),
	"swing": preload("res://fx/swing.wav"),
	"warn": preload("res://fx/warn.wav"),
}


func play(cue: String, point: Vector3, local_hit := false) -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = SOUNDS[cue]
	sound.volume_db = -5 if cue == "impact" else -10
	add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()
	if cue != "impact":
		return
	var flash := OmniLight3D.new()
	add_child(flash)
	flash.global_position = point
	flash.light_color = Color("ffcb78")
	flash.light_energy = 6
	var fade := flash.create_tween()
	fade.tween_property(flash, "light_energy", 0, 0.14)
	fade.tween_callback(flash.queue_free)
	var wood := BoxMesh.new()
	wood.size = Vector3(0.045, 0.18, 0.045)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffcb78")
	wood.material = mat
	for i in 8:
		var chip := MeshInstance3D.new()
		chip.mesh = wood
		add_child(chip)
		chip.global_position = point
		var dir := Vector3(1, 0.45 + (i % 3) * 0.35, 0).rotated(Vector3.UP, i * TAU / 8)
		var burst := chip.create_tween().set_parallel()
		burst.tween_property(chip, "position", chip.position + dir * 0.7, 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		burst.tween_property(chip, "rotation", dir * 4, 0.21)
		burst.tween_property(chip, "scale", Vector3.ZERO, 0.21)
		burst.chain().tween_callback(chip.queue_free)
	var camera := get_viewport().get_camera_3d()
	if local_hit and camera:
		camera.v_offset = 0.09
		camera.create_tween().tween_property(camera, "v_offset", 0.0, 0.14)
