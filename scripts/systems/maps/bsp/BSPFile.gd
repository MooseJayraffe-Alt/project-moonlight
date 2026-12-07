extends RefCounted
class_name BSPFile

const BSP_VERSION: int = 30
const LUMP_COUNT: int = 15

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

var file: FileAccess
var file_path: String

var version: int = -1
var lump_directory: Array[Dictionary] = []


func open(path: String) -> bool:
	file_path = path

	file = FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error("BSPFile: Failed to open file.")
		return false

	version = file.get_32()

	if version != BSP_VERSION:
		push_error("BSPFile: Unsupported BSP version.")
		return false

	return true

func read_lump_directory() -> bool:
	lump_directory.clear()

	if file.get_length() < 124:
		push_error("BSPFile: File is too small.")
		return false

	for i in range(LUMP_COUNT):
		var offset: int = file.get_32()
		var length: int = file.get_32()

		if offset < 0 or length < 0:
			push_error("BSPFile: Invalid lump information.")
			return false

		if offset + length > file.get_length():
			push_error("BSPFile: Lump extends beyond file boundaries.")
			return false

		lump_directory.append({
			"offset": offset,
			"length": length
		})

	return true
	
func read_lump(lump_type: Lump) -> PackedByteArray:
	if lump_type < 0 or lump_type >= lump_directory.size():
		push_error("BSPFile: Invalid lump type.")
		return PackedByteArray()

	var lump_info: Dictionary = lump_directory[lump_type]

	file.seek(lump_info["offset"])

	var data: PackedByteArray = file.get_buffer(lump_info["length"])

	if data.size() != lump_info["length"]:
		push_error("BSPFile: Failed to read complete lump.")
		return PackedByteArray()

	return data
