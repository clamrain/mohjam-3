@abstract
extends Resource
class_name Event

signal finished

@abstract
func start(tween_ref: Node)

@abstract
func end(tween_ref: Node)

@abstract
func get_props() -> Array[EventProp]