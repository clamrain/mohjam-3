extends AnimatableBody3D

signal capacity_changed(capacity: float)

@onready var asp: AudioStreamPlayer3D = $AudioStreamPlayer3D

@export_multiline var gui_text_template: String
var gui_text: String:
	get():
		return gui_text_template % int(capacity * 100.0)

@export var capacity := 0.0:
	set(value):
		if not is_node_ready():
			await ready
		if not is_equal_approx(value, capacity):
			capacity = clampf(value, 0.0, 1.0)
			capacity_changed.emit(capacity)
			light.light_energy = light_max_energy * capacity
			running = not is_zero_approx(capacity)
		
@export var capacity_increase_per_fuel := 0.1
@export_exp_easing("positive_only") var capacity_decay_sec := 0.01
@export var usage := 0.0
@export var base_usage := 0.1

@onready var light: OmniLight3D = $OmniLight3D
@export var light_max_energy := 1.0

var running := false:
	set(value):
		if running != value:
			running = value
			if running:
				asp.play()
			else:
				asp.stop()

func _physics_process(delta: float) -> void:
	capacity -= capacity_decay_sec * delta * (usage + base_usage)

func add_fuel():
	capacity = clampf(capacity + capacity_increase_per_fuel, 0.0, 1.0)
