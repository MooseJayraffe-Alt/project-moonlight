extends Control

@export_file("*.tscn") var next_scene: String = "res://map.tscn"
@onready var video_player: VideoStreamPlayer = $VideoStreamPlayer

func _ready() -> void:
	# Optional: Skip the splash video when testing inside the Godot editor
	video_player.finished.connect(_go_to_next_scene)

func _unhandled_input(event: InputEvent) -> void:
	# Allow players to skip the intro video with any key or click
	if event.is_pressed() and not event.is_echo():
		_go_to_next_scene()

func _go_to_next_scene() -> void:
	get_tree().change_scene_to_file(next_scene)
