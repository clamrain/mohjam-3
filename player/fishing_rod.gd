extends Node3D

signal fully_reeled_in

@export var casting_force := 10.0
@export var reeling_speed := 1.0
@export var reeling_max_length := 5.0
@export var reeling_min_threshold := 0.5

@onready var bobber: RigidBody3D = %Bobber
@onready var bobber_origin: Node3D = $BobberOrigin
@onready var string_joint: StringJoint = %StringJoint

func _ready() -> void:
	await get_tree().create_timer(2).timeout

var target: Ocean = null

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
	string_joint.max_length -= delta * reeling_speed
	if string_joint.max_length <= reeling_min_threshold and string_joint.get_length() <= reeling_min_threshold:
		target.remove_child(bobber)
		bobber.freeze = true
		bobber_origin.add_child(bobber)
		bobber.position = Vector3.ZERO
		target = null
		fully_reeled_in.emit()
