extends Node3D

signal fully_reeled_in
signal caught(item: Node3D)

@export var casting_force := 10.0
@export var reeling_speed := 1.0
@export var reeling_max_length := 5.0
@export var reeling_min_threshold := 0.5

@export var bite_duration_range := Vector2(5.0, 15.0)
@export var bite_reel_window_duration := 1.0

@onready var bobber: RigidBody3D = %Bobber
@onready var bobber_origin: Node3D = $BobberOrigin
@onready var string_joint: StringJoint = %StringJoint
@onready var bite_timer: Timer = $BiteTimer
@onready var reel_timer: Timer = $ReelTimer

func _ready() -> void:
	await get_tree().create_timer(2).timeout
	bobber.target_found.connect(_on_bobber_target_found)
	bobber.target_lost.connect(_on_bobber_target_lost)
	bite_timer.timeout.connect(_on_bite_timer_timeout)
	reel_timer.timeout.connect(_on_reel_timer_timeout)

var target: Ocean = null
var bobber_target: Node3D = null

func cast(_target: Ocean):
	string_joint.max_length = reeling_max_length
	target = _target
	if not target.physics_interactions.has(bobber):
		target.physics_interactions.push_back(bobber)
	bobber_origin.remove_child(bobber)
	target.add_child(bobber)
	bobber.global_position = bobber_origin.global_position
	bobber.freeze = false
	bobber.apply_central_impulse(global_basis.orthonormalized() * Vector3.LEFT * casting_force)

func reel(delta: float):
	if not reel_timer.is_stopped():
		# success
		caught.emit(null)
		reset()

	string_joint.max_length -= delta * reeling_speed
	var impulse = bobber_origin.global_position - bobber.global_position
	#impulse.y = 0.0
	bobber.apply_central_impulse(impulse.normalized() * delta * 4.0)
	#if string_joint.max_length <= reeling_min_threshold and string_joint.get_length() <= reeling_min_threshold:
	if string_joint.max_length <= reeling_min_threshold:
		reset()

func _on_bite_timer_timeout():
	reel_timer.start(bite_reel_window_duration)
	bobber.apply_central_impulse((Vector3.DOWN * 2.0))

func _on_reel_timer_timeout():
	if bobber_target:
		reset()

func _on_bobber_target_found(target: Node3D):
	bobber_target = target
	bite_timer.start(randf_range(bite_duration_range.x, bite_duration_range.y))

func _on_bobber_target_lost():
	if not reel_timer.is_stopped():
		return
	bite_timer.stop()
	reel_timer.stop()
	bobber_target = null

func reset():
	bite_timer.stop()
	reel_timer.stop()
	target.remove_child(bobber)
	bobber.freeze = true
	bobber_origin.add_child(bobber)
	bobber.position = Vector3.ZERO
	target = null
	if bobber_target:
		bobber_target.queue_free()
	fully_reeled_in.emit()
