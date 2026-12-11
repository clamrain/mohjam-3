extends Node3D

@onready var area: Area3D = $Area3D

func _ready() -> void:
	area.body_entered.connect(_on_area_body_entered)
	area.body_exited.connect(_on_area_body_exited)

func _on_area_body_entered(body: Node3D):
	if body is Bobber:
		body.trigger(self)

func _on_area_body_exited(body: Node3D):
	if body is Bobber:
		body.untrigger(self)