extends Node

@export var ocean: OceanSurface

func _ready() -> void:
	await get_tree().process_frame
	var meshes := ocean.find_children("*", "MeshInstance3D", true, false)
	for mesh in meshes:
		mesh.extra_cull_margin = 16384.0
	print("Ocean meshes fixed: ", meshes.size())
