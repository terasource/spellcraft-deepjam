extends Node3D

# Keep fixtures outside the collision boundary and below the camera sightlines.
func _ready() -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("976640")
	metal.metallic = 0.65
	var glass := StandardMaterial3D.new()
	glass.emission_enabled = true
	glass.emission = Color("ffae49")
	glass.emission_energy_multiplier = 5.0
	for x in [-6.4, -2.6, 2.6, 6.4]:
		var p := Vector3(x, 1.12, -5.98)
		_piece(p, 0.16, 0.49, glass)
		_piece(p + Vector3.UP * 0.29, 0.24, 0.10, metal)
		_piece(p - Vector3.UP * 0.29, 0.24, 0.10, metal)
		var light := OmniLight3D.new()
		light.light_color = Color("ffac59")
		light.light_energy = 3.2
		light.omni_range = 2.4
		light.position = p + Vector3.BACK * 0.32
		add_child(light)
	var motes := CPUParticles3D.new()
	motes.amount = 105
	motes.lifetime = 6.0
	motes.preprocess = 6.0
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(7, 1, 5)
	motes.position.y = 1.2
	motes.gravity = Vector3(0.025, 0.06, 0.01)
	motes.scale_amount_min = 0.35
	motes.scale_amount_max = 1.0
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var speck := SphereMesh.new()
	speck.radius = 0.018
	speck.height = 0.036
	speck.radial_segments = 5
	speck.rings = 2
	speck.material = glass
	motes.mesh = speck
	add_child(motes)


func _piece(at: Vector3, radius: float, height: float, material: Material) -> void:
	var part := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = 8
	shape.material = material
	part.mesh = shape
	part.position = at
	add_child(part)
