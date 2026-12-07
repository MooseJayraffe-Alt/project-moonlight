extends RefCounted
class_name BSPLumpReader


func read_vertices(data: PackedByteArray) -> Array[Vector3]:
	var vertices: Array[Vector3] = []

	var vertex_count: int = data.size() / 12

	for i in range(vertex_count):
		var offset: int = i * 12

		var x: float = data.decode_float(offset)
		var y: float = data.decode_float(offset + 4)
		var z: float = data.decode_float(offset + 8)

		vertices.append(Vector3(x, y, z))

	return vertices
	
func read_planes(data: PackedByteArray) -> Array[Dictionary]:
	var planes: Array[Dictionary] = []

	var plane_size: int = 20
	var plane_count: int = data.size() / plane_size

	for i in range(plane_count):
		var offset: int = i * plane_size

		var normal := Vector3(
			data.decode_float(offset),
			data.decode_float(offset + 4),
			data.decode_float(offset + 8)
		)

		var distance: float = data.decode_float(offset + 12)
		var plane_type: int = data.decode_u32(offset + 16)

		planes.append({
			"normal": normal,
			"distance": distance,
			"type": plane_type
		})

	return planes

func read_textures(data: PackedByteArray) -> Array[int]:
	var texture_offsets: Array[int] = []

	var texture_count: int = data.decode_u32(0)

	for i in range(texture_count):
		var offset: int = 4 + (i * 4)

		var texture_offset: int = data.decode_s32(offset)

		texture_offsets.append(texture_offset)

	return texture_offsets
	
func read_edges(data: PackedByteArray) -> Array[Vector2i]:
	var edges: Array[Vector2i] = []

	var edge_count: int = data.size() / 4

	for i in range(edge_count):
		var offset: int = i * 4

		var vertex_a: int = data.decode_u16(offset)
		var vertex_b: int = data.decode_u16(offset + 2)

		edges.append(Vector2i(vertex_a, vertex_b))

	return edges
	
func read_surfedges(data: PackedByteArray) -> Array[int]:
	var surfedges: Array[int] = []

	var surfedge_count: int = data.size() / 4

	for i in range(surfedge_count):
		var offset: int = i * 4

		var edge_index: int = data.decode_s32(offset)

		surfedges.append(edge_index)

	return surfedges

func read_texinfo(data: PackedByteArray) -> Array[Dictionary]:
	var texinfo: Array[Dictionary] = []

	var entry_size: int = 40
	var entry_count: int = data.size() / entry_size

	for i in range(entry_count):
		var offset: int = i * entry_size

		var s_vector := Vector3(
			data.decode_float(offset),
			data.decode_float(offset + 4),
			data.decode_float(offset + 8)
		)

		var s_offset: float = data.decode_float(offset + 12)

		var t_vector := Vector3(
			data.decode_float(offset + 16),
			data.decode_float(offset + 20),
			data.decode_float(offset + 24)
		)

		var t_offset: float = data.decode_float(offset + 28)

		var miptexture: int = data.decode_s32(offset + 32)
		var flags: int = data.decode_s32(offset + 36)

		texinfo.append({
			"s_vector": s_vector,
			"s_offset": s_offset,
			"t_vector": t_vector,
			"t_offset": t_offset,
			"miptexture": miptexture,
			"flags": flags
		})

	return texinfo

func read_faces(data: PackedByteArray) -> Array[Dictionary]:
	var faces: Array[Dictionary] = []

	var entry_size: int = 20
	var entry_count: int = data.size() / entry_size

	for i in range(entry_count):
		var offset: int = i * entry_size

		var plane_index: int = data.decode_u16(offset)
		var side: int = data.decode_u16(offset + 2)

		var first_surfedge: int = data.decode_s32(offset + 4)
		var surfedge_count: int = data.decode_u16(offset + 8)

		var texinfo_index: int = data.decode_u16(offset + 10)

		var styles: PackedByteArray = data.slice(offset + 12, offset + 16)

		var lighting_offset: int = data.decode_s32(offset + 16)

		faces.append({
			"plane_index": plane_index,
			"side": side,
			"first_surfedge": first_surfedge,
			"surfedge_count": surfedge_count,
			"texinfo_index": texinfo_index,
			"styles": styles,
			"lighting_offset": lighting_offset
		})

	return faces

func read_all(bsp_file: BSPFile) -> BSPData:
	var bsp_data := BSPData.new()

	bsp_data.vertices = read_vertices(
		bsp_file.read_lump(BSPFile.Lump.VERTICES)
	)

	bsp_data.planes = read_planes(
		bsp_file.read_lump(BSPFile.Lump.PLANES)
	)

	bsp_data.texture_offsets = read_textures(
		bsp_file.read_lump(BSPFile.Lump.TEXTURES)
	)
	
	bsp_data.edges = read_edges(
		bsp_file.read_lump(BSPFile.Lump.EDGES)
	)

	bsp_data.surfedges = read_surfedges(
		bsp_file.read_lump(BSPFile.Lump.SURFEDGES)
	)
	
	bsp_data.texinfo = read_texinfo(
		bsp_file.read_lump(BSPFile.Lump.TEXINFO)
	)
	
	bsp_data.faces = read_faces(
		bsp_file.read_lump(BSPFile.Lump.FACES)
	)
	
	return bsp_data
