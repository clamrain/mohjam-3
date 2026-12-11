extends Node3D

@export var animation_closeup_speed := 1.0
@export var animation_rotation_speed := 1.0
@export var closeup_distance := 0.1

@onready var item: Node3D = %Item

@onready var init_item_rotation: Vector3 = %Item.global_rotation
var animating := false

func _process(delta: float) -> void:
	if animating:
		if item.global_position.z < closeup_distance:
			item.global_position.z += closeup_distance * animation_closeup_speed * delta
		item.rotate_y(animation_rotation_speed * TAU * delta)

func animate_obj(obj: Node3D):
	item.global_position.z = 0.0
	item.global_rotation = init_item_rotation
	item.add_child(obj)
	item.visible = true
	animating = true

func hide_obj():
	item.visible = false
	animating = false
	for n in item.get_children():
		item.remove_child(n)
