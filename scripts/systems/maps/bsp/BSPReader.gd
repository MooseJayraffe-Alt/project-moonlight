extends RefCounted
class_name BSPReader

var bsp_file := BSPFile.new()
var lump_reader := BSPLumpReader.new()


func load_map(path: String) -> BSPData:
	if not bsp_file.open(path):
		return null

	if not bsp_file.read_lump_directory():
		return null

	var bsp_data: BSPData = lump_reader.read_all(bsp_file)

	return bsp_data
