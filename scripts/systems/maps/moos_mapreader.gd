extends RefCounted
class_name MoosMapReader

# Called when the node enters the scene tree for the first time.
func read_file():
	var file = FileAccess.open("res://assets/files/valve.txt", FileAccess.READ)
	print(file.get_as_text())

func read_binary():
	var file = FileAccess.open("res://assets/files/valve.txt", FileAccess.READ)
	var bytes = file.get_buffer(4)
	
	var expected_magic = PackedByteArray([77, 79, 79, 83])	
	
	if bytes == expected_magic:
		return "Valid MOOS archive!"
	else: 
		return "Invalid MOOS archive."
	
