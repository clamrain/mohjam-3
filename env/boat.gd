extends AnimatableBody3D
class_name Boat

@export var player: Player
@export_multiline var gui_text: String = "Cruise Control [W/S] - \nSteer [A/D] - Exit [E]"
@export_multiline var gui_text_speed_change: String = "Control: %.1f"

@onready var camera: Camera3D = $Camera3D
@onready var gui: Gui = %GUI 
@onready var speed_change_text_timer: Timer = %SpeedChangeTextTimer 

var control_active = false
var interact_pressed = false

@export var velocity := 0.0
@export var velocity_scale := 0.0
@export var steering_scale := 0.0
@export var velocity_increments := 0.2

func _ready() -> void:
	camera.visible = false
	speed_change_text_timer.timeout.connect(_on_speed_change_text_timer_timeout)
	gui.show_text(gui_text)

func _physics_process(delta: float) -> void:
	var past_global_position = global_position
	global_position += quaternion * Vector3.RIGHT * velocity * velocity_scale * delta
	#constant_linear_velocity = global_position - past_global_position

	if control_active:
		if Input.is_action_just_pressed("interact"):
			interact_pressed = true
		if Input.is_action_just_released("interact") and interact_pressed:
			interact_pressed = false
			exit_control()
		if Input.is_action_just_released("walk_forward"):
			change_speed(velocity + velocity_increments)
		if Input.is_action_just_released("walk_backward"):
			change_speed(velocity - velocity_increments)
		if Input.is_action_pressed("walk_left"):
			rotate_y(PI * steering_scale * delta)
		if Input.is_action_pressed("walk_right"):
			rotate_y(-PI * steering_scale * delta)

func change_speed(new_value: float):
	velocity = clampf(new_value, -0.2, 1.0)
	gui.show_text(gui_text_speed_change % velocity, true)
	speed_change_text_timer.start()
	
func enter_control():
	control_active = true
	camera.visible = true
	camera.current = true

func exit_control():
	camera.visible = false
	control_active = false
	player.state_machine.current_state.transition("idle")

func _on_speed_change_text_timer_timeout():
	gui.show_text(gui_text, true)