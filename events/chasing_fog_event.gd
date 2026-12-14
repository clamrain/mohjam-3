extends Event
class_name ChasingFogEvent

@export var boat_np: NodePath
@export var _fog_property: EventProp
@export var _sanity_property: EventProp

var fog_property: EventProp
var sanity_property: EventProp

@export var fog_chasing_speed := 0.1

var active := false
var boat: Boat = null

func _physics_process(delta: float) -> void:
	if active and boat:
		var stasis_value = __stasis_func(abs(boat.effective_velocity)) * delta * fog_chasing_speed
		fog_property.weight += stasis_value
		sanity_property.weight -= stasis_value
	elif not boat:
		var tree := Engine.get_main_loop() as SceneTree
		boat = tree.current_scene.get_node(boat_np)

const a := 3.2
const b := 4.0
func __stasis_func(x: float):
	var y = (1.0 + b - x) / (a * x + 1.0) - b
	return clampf(y, -3.0, 1.0)

func start(tween_ref: Node):
	fog_property = _fog_property.duplicate(true)
	sanity_property = _sanity_property.duplicate(true)
	active = true

func end(tween_ref: Node):
	active = false

func get_props() -> Array[EventProp]:
	return [fog_property, sanity_property]
