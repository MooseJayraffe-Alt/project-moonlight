
extends Node3D

var mouse_sensitivity = 0.002
var pitch = 0.0

@onready var weapon = $Camera3D/WeaponHolder/PistolPlaceholder

@onready var player = get_parent()
@onready var camera = $Camera3D

var footstep_threshold: float = 0.4
var last_step_time: int = 0

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

var step_distance: float = 3.6 # Meters traveled per footstep (tweak to taste)
var distance_walked: float = 0.0

func _physics_process(delta: float) -> void:
	var move_state = player.state
	var horizontal_speed = Vector2(move_state.velocity.x, move_state.velocity.z).length()
	
	# Use a higher threshold (e.g., 1.0 instead of 0.1) so friction sliding doesn't trigger steps
	if move_state.on_floor and horizontal_speed > 1.0:
		distance_walked += horizontal_speed * delta
		
		if distance_walked >= step_distance:
			%Footsteps.play()
			distance_walked = 0.0
	else:
		# Pre-load slightly (e.g., 50% of a step) so starting feels responsive without instant double-taps
		distance_walked = step_distance * 0.5


func _process(_delta):
	if Input.is_action_just_pressed("unlock"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(event):
	if event is InputEventMouseButton:
		print("MOUSE BUTTON: ", event.button_index)
		
	if event.is_action_pressed("shoot") and not event.is_echo():
		print("Black Mesa")
		shoot()
	
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# Rotate the actual player
		player.rotate_y(-event.relative.x * mouse_sensitivity)

		# Rotate the camera vertically
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clampf(pitch, -deg_to_rad(70), deg_to_rad(70))
		camera.rotation.x = pitch

	if event.is_action_pressed("click"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func shoot():
	if weapon:
		weapon.fire()
		print("Black Mesa")
