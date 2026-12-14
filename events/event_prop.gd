extends Resource
class_name EventProp

@export var id: NodePath
@export var target_value: Variant
@export var duration: float
@export var priority := 0

@export var weight := 0.0:
	set(value):
		weight = clampf(value, 0.0, 1.0)