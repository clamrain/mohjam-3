extends AnimatableBody3D
class_name Boat

@export var player: Player
@export_multiline var gui_text: String = "Cruise Control [W/S] - \nSteer [A/D] - Exit [E]"
@export_multiline var gui_text_speed_change: String = "Control: %.1f"
@export_range(0.0,1.0) var audio_pitch_mod := 0.1

@onready var camera: Camera3D = $Camera3D
@onready var speed_change_text_timer: Timer = %SpeedChangeTextTimer
@onready var thermal_engine: AnimatableBody3D = $ThermalEngine
@onready var running_asp: AudioStreamPlayer3D = $AudioStreamPlayer3D

var control_active = false
var interact_pressed = false

@export var effective_velocity := 0.0:
	set(value):
		effective_velocity = value
		if is_zero_approx(effective_velocity) and running_asp.playing:
			running_asp.stop()
		elif not running_asp.playing:
			running_asp.play(running_asp.get_playback_position())

@export var velocity_scale := 0.0
@export var steering_scale := 0.0
@export var velocity_increments := 0.2
@export var input_velocity_range := Vector2(-0.2, 1.0)

func _ready() -> void:
	camera.visible = false
	speed_change_text_timer.timeout.connect(_on_speed_change_text_timer_timeout)

func _physics_process(delta: float) -> void:
	if not thermal_engine.running:
		effective_velocity = 0.0
	else:
		effective_velocity = input_velocity

	var past_global_position = global_position
	global_position += quaternion * Vector3.RIGHT * effective_velocity * velocity_scale * delta
	#constant_linear_velocity = global_position - past_global_position

	if control_active:
		if Input.is_action_just_pressed("interact"):
			interact_pressed = true
		if Input.is_action_just_released("interact") and interact_pressed:
			interact_pressed = false
			exit_control()
		if Input.is_action_just_released("walk_forward"):
			input_velocity = input_velocity + velocity_increments
		if Input.is_action_just_released("walk_backward"):
			input_velocity = input_velocity - velocity_increments
		if Input.is_action_pressed("walk_left"):
			rotate_y(PI * steering_scale * delta)
		if Input.is_action_pressed("walk_right"):
			rotate_y(-PI * steering_scale * delta)

@export var input_velocity := 0.0:
	set(value):
		var hide_gui := false
		if not is_node_ready():
			hide_gui = true
			await ready
		var last_input_velocity = input_velocity
		input_velocity = clampf(value, input_velocity_range.x, input_velocity_range.y)
		if not hide_gui:
			GuiViewport.gui.show_text(gui_text_speed_change % input_velocity)
		speed_change_text_timer.start()
		thermal_engine.usage += abs(input_velocity) - abs(last_input_velocity)
		running_asp.pitch_scale = 1.0 + abs(input_velocity * audio_pitch_mod)
	
func enter_control():
	control_active = true
	camera.visible = true
	camera.current = true
	GuiViewport.gui.show_text(gui_text)

func exit_control():
	camera.visible = false
	control_active = false
	player.state_machine.current_state.transition("idle")
	GuiViewport.gui.hide_text()

func _on_speed_change_text_timer_timeout():
	if control_active:
		GuiViewport.gui.show_text(gui_text)
