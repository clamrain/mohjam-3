extends RigidBody3D
class_name Bobber

signal target_found(target: Node3D)
signal target_lost()

var current_target: Node3D

func trigger(target: Node3D):
	current_target = target
	target_found.emit(current_target)

func untrigger(_target: Node3D):
	current_target = null
	target_lost.emit()
