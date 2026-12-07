extends Node

@onready var map_container = $"../MapContainer"

@onready var loading_screen = $"../UI/LoadingScreen"

@export var test_map_1: PackedScene
@export var test_map_2: PackedScene

func unload_map():
	for child in map_container.get_children():
		if child:
			child.queue_free()
		
func generate_geometry():
	loading_screen.update_loading(50, "Generating geometry...")
	print("ML: Geometry data loaded!")
	pass
	
func generate_collision():
	loading_screen.update_loading(65, "Generating collisions...")
	print("ML: Collision data loaded!")
	pass

func load_materials():
	loading_screen.update_loading(80, "Loading Materials...")
	print("ML: Materials loaded!")
	pass

func spawn_entities():
	loading_screen.update_loading(95, "Validating Entities...")
	print("ML: Validated entities!")
	pass

func finalise_map():
	loading_screen.update_loading(100, "Ready to play!")
	print("ML: Map fully loaded!")
	loading_screen.hide_loading_screen()
	pass

		
func load_map_data():
	loading_screen.update_loading(25, "Reading Map Data...")
	print("ML: Map data read!")
	pass	

func load_map(map: PackedScene):
	loading_screen.reset_loading_screen()
	loading_screen.set_map_name(map.resource_path.get_file().get_basename())

	var currentMap := map.instantiate()

	unload_map()
	map_container.add_child(currentMap)
	loading_screen.hide_loading_screen()

func test_load():
	load_map(test_map_1)
	await get_tree().create_timer(5.0).timeout
	load_map(test_map_2)
	
func _ready() -> void:
	test_load()
