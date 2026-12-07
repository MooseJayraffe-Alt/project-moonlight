
extends Node3D
class_name BSPImporter


# --------------------------------------------------
# CONFIGURATION
# --------------------------------------------------

const BSP_VERSION: int = 30
const LUMP_COUNT: int = 15

# GoldSrc lump indices.
enum Lump {
	ENTITIES,
	PLANES,
	TEXTURES,
	VERTICES,
	VISIBILITY,
	NODES,
	TEXINFO,
	FACES,
	LIGHTING,
	CLIPNODES,
	LEAVES,
	MARKSURFACES,
	EDGES,
	SURFEDGES,
	MODELS
}

@export_file("*.bsp") var bsp_path: String
@export var generate_collision: bool = false
@export var map_scale: float = 1.0


# --------------------------------------------------
# MAP LOADING
# --------------------------------------------------

func _ready() -> void:
	if not bsp_path.is_empty():
		load_bsp(bsp_path)


func load_bsp(path: String) -> bool:
	print("BSPImporter: Loading ", path)

	var file := FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error("BSPImporter: Could not open BSP file.")
		return false

	# Read BSP version.
	var version: int = file.get_32()

	if version != BSP_VERSION:
		push_error("BSPImporter: Unsupported BSP version.")
		return false

	# Read lump directory.
	var lumps: Array[Dictionary] = []

	for i in range(LUMP_COUNT):
		var offset: int = file.get_32()
		var length: int = file.get_32()

		if offset < 0 or length < 0:
			push_error("BSPImporter: Invalid lump information.")
			return false

		if offset + length > file.get_length():
			push_error("BSPImporter: Lump exceeds file boundaries.")
			return false

		lumps.append({
			"offset": offset,
			"length": length
		})

	print("BSPImporter: Header validated.")

	# Read required lumps.
	var vertices_data := read_lump(file, lumps, Lump.VERTICES)
	var edges_data := read_lump(file, lumps, Lump.EDGES)
	var surfedges_data := read_lump(file, lumps, Lump.SURFEDGES)
	var faces_data := read_lump(file, lumps, Lump.FACES)

	file.close()

	# Decode the required data.
	var vertices := decode_vertices(vertices_data)
	var edges := decode_edges(edges_data)
	var surfedges := decode_surfedges(surfedges_data)

	print("Vertices: ", vertices.size())
	print("Edges: ", edges.size())
	print("SurfEdges: ", surfedges.size())

	# Generate map geometry.
	var mesh := build_mesh(
		vertices,
		edges,
		surfedges,
		faces_data
	)

	if mesh == null:
		push_error("BSPImporter: Failed to generate map mesh.")
		return false

	# Create a MeshInstance3D.
	var map_instance := MeshInstance3D.new()
	map_instance.name = "ImportedMap"
	map_instance.mesh = mesh

	add_child(map_instance)

	# Optional collision.
	if generate_collision:
		var body := StaticBody3D.new()
		body.name = "MapCollision"

		var collision := CollisionShape3D.new()
		collision.shape = mesh.create_trimesh_shape()

		body.add_child(collision)
		add_child(body)

	print("BSPImporter: Map imported successfully!")

	return true


# --------------------------------------------------
# LUMP READING
# --------------------------------------------------

func read_lump(
	file: FileAccess,
	lumps: Array[Dictionary],
	lump_type: int
) -> PackedByteArray:

	if lump_type < 0 or lump_type >= lumps.size():
		push_error("BSPImporter: Invalid lump index.")
		return PackedByteArray()

	var info: Dictionary = lumps[lump_type]

	file.seek(info["offset"])

	var data := file.get_buffer(info["length"])

	if data.size() != info["length"]:
		push_error("BSPImporter: Failed to read lump.")
		return PackedByteArray()

	return data


# --------------------------------------------------
# VERTEX DECODING
# --------------------------------------------------

func decode_vertices(data: PackedByteArray) -> Array[Vector3]:
	var vertices: Array[Vector3] = []

	if data.size() % 12 != 0:
		push_error("BSPImporter: Invalid vertex lump.")
		return vertices

	var count: int = data.size() / 12

	for i in range(count):
		var offset: int = i * 12

		var vertex := Vector3(
			data.decode_float(offset),
			data.decode_float(offset + 4),
			data.decode_float(offset + 8)
		)

		vertices.append(vertex)

	return vertices


# --------------------------------------------------
# EDGE DECODING
# --------------------------------------------------

func decode_edges(data: PackedByteArray) -> Array[Vector2i]:
	var edges: Array[Vector2i] = []

	if data.size() % 4 != 0:
		push_error("BSPImporter: Invalid edge lump.")
		return edges

	var count: int = data.size() / 4

	for i in range(count):
		var offset: int = i * 4

		var vertex_a: int = data.decode_u16(offset)
		var vertex_b: int = data.decode_u16(offset + 2)

		edges.append(Vector2i(vertex_a, vertex_b))

	return edges


# --------------------------------------------------
# SURFEDGE DECODING
# --------------------------------------------------

func decode_surfedges(data: PackedByteArray) -> Array[int]:
	var surfedges: Array[int] = []

	if data.size() % 4 != 0:
		push_error("BSPImporter: Invalid surfedge lump.")
		return surfedges

	var count: int = data.size() / 4

	for i in range(count):
		var offset: int = i * 4

		surfedges.append(data.decode_s32(offset))

	return surfedges


# --------------------------------------------------
# COORDINATE CONVERSION
# --------------------------------------------------

func goldsrc_to_godot(position: Vector3) -> Vector3:
	# GoldSrc uses Z-up.
	# Godot uses Y-up.

	return Vector3(
		position.x,
		position.z,
		-position.y
	) * map_scale


# --------------------------------------------------
# FACE RECONSTRUCTION
# --------------------------------------------------

func build_mesh(
	vertices: Array[Vector3],
	edges: Array[Vector2i],
	surfedges: Array[int],
	faces_data: PackedByteArray
) -> ArrayMesh:

	if faces_data.size() % 20 != 0:
		push_error("BSPImporter: Invalid face lump.")
		return null

	var surface := SurfaceTool.new()

	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	var face_count: int = faces_data.size() / 20
	var successful_faces: int = 0

	for i in range(face_count):
		var offset: int = i * 20

		var first_surfedge: int = faces_data.decode_s32(offset + 4)
		var surfedge_count: int = faces_data.decode_s16(offset + 8)

		if surfedge_count < 3:
			continue

		if first_surfedge < 0:
			continue

		if first_surfedge + surfedge_count > surfedges.size():
			continue

		var polygon: Array[Vector3] = []

		var valid_face := true

		# Reconstruct the face's vertex positions.
		for j in range(surfedge_count):
			var surfedge: int = surfedges[first_surfedge + j]

			var edge_index: int = abs(surfedge)

			if edge_index >= edges.size():
				valid_face = false
				break

			var edge: Vector2i = edges[edge_index]

			# The sign determines which end of
			# the edge starts the polygon segment.
			var vertex_index: int

			if surfedge >= 0:
				vertex_index = edge.x
			else:
				vertex_index = edge.y

			if vertex_index >= vertices.size():
				valid_face = false
				break

			var position: Vector3 = vertices[vertex_index]

			polygon.append(goldsrc_to_godot(position))

		if not valid_face or polygon.size() < 3:
			continue

		# Triangulate the polygon using a triangle fan.
		#
		# For example, a quad becomes:
		# Triangle 1: 0, 1, 2
		# Triangle 2: 0, 2, 3

		for j in range(1, polygon.size() - 1):
			surface.add_vertex(polygon[0])
			surface.add_vertex(polygon[j])
			surface.add_vertex(polygon[j + 1])

		successful_faces += 1

	print("Faces reconstructed: ", successful_faces)

	# Calculate surface normals.
	surface.generate_normals()

	return surface.commit()
