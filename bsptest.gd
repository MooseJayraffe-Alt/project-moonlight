extends Node

func _ready():
	var reader := BSPReader.new()

	var data := reader.load_map("res://assets/files/c1a0.bsp")

	if data == null:
		print("Failed to load BSP.")
		return

	print("BSP loaded successfully!")
	print("Vertices: ", data.vertices.size())
	print("Planes: ", data.planes.size())
	print("Textures: ", data.texture_offsets.size())
