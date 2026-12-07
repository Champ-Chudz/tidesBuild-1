extends MeshInstance3D

@export var Boat: FloatingBody

func _ready() -> void:
	extra_cull_margin = 16384.0

	var noise := FastNoiseLite.new()
	noise.frequency = 0.05

	var tex := NoiseTexture3D.new()
	tex.width = 64
	tex.height = 64
	tex.depth = 64
	tex.seamless = true
	tex.noise = noise
	material_override.set_shader_parameter("noise_tex", tex)

func _process(_delta: float) -> void:
	if Boat:
		material_override.set_shader_parameter("res://Player.tscn::ShaderMaterial_yf5fn", Boat.global_position)

	var lights := get_tree().get_nodes_in_group("fog_lights").filter(
		func(l): return l.is_visible_in_tree())
	var here := get_viewport().get_camera_3d().global_position
	lights.sort_custom(func(a, b):
		return here.distance_squared_to(a.global_position) < here.distance_squared_to(b.global_position))

	var positions := PackedVector3Array()
	var colors := PackedVector3Array()
	var ranges := PackedFloat32Array()
	positions.resize(8)
	colors.resize(8)
	ranges.resize(8)

	var count := mini(lights.size(), 8)
	for i in count:
		var l: OmniLight3D = lights[i]
		var c := l.light_color * l.light_energy
		positions[i] = l.global_position
		colors[i] = Vector3(c.r, c.g, c.b)
		ranges[i] = l.omni_range

	material_override.set_shader_parameter("light_count", count)
	material_override.set_shader_parameter("light_pos", positions)
	material_override.set_shader_parameter("light_col", colors)
	material_override.set_shader_parameter("light_range", ranges)
