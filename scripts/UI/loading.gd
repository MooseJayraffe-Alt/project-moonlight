extends Control
signal loading_completed

var progress: float = 0.0

func set_map_name(map_name: String):
	$Background/CenterContainer/MainContainer/InformationPanel/VBoxContainer/MapName.text = map_name

func set_loading_status(status: String):
	$Background/CenterContainer/MainContainer/InformationPanel/VBoxContainer/LoadingStatus.text = status

func set_progress(value: float):
	$Background/CenterContainer/MainContainer/InformationPanel/VBoxContainer/ProgressBar.value = value
	
func reset_loading_screen():
	progress = 0
	position.y = 0.0
	set_progress(0)
	set_loading_status("Loading World...")

func hide_loading_screen():
	var tween = create_tween()
	
	tween.tween_property(self, "position:y", -get_viewport_rect().size.y, 0.8)
	
func update_loading(value: float, status: String):
	set_progress(value)
	set_loading_status(status)	
