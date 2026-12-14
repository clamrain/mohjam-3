extends Node
class_name EventController

@export var world: World

var prop_dict: Dictionary[NodePath, Array]

@export var init_events: Array[Event]

func _ready() -> void:
	for event in init_events:
		event.start(self)
		register_event(event)
		

func _physics_process(delta: float) -> void:
	for event in init_events:
		if event is ChasingFogEvent:
			event._physics_process(delta)

var counter := 0
func _process(_delta: float) -> void:
	for np: NodePath in prop_dict.keys():
		var node = world.get_node(np)
		var prop = NodePath(np.get_concatenated_subnames())
		var eps: Array = prop_dict[np]
		var prop_type = typeof(node.get_indexed(prop))

		var eps_prioritized: Dictionary[int, Array] = {}
		for ep in eps:
			if not eps_prioritized.has(ep.priority):
				eps_prioritized[ep.priority] = []
			eps_prioritized[ep.priority].append(ep)

		var eps_prioritized_combined: Dictionary[int, Array] = {}

		var final_value: Variant = null
		var prios = eps_prioritized.keys()
		prios.sort()
		prios.reverse()
		# descend down priorities
		var init := true
		var missing_weight := 1.0

		for prio in prios:
			var combined_value = combine(eps_prioritized[prio], prop_type)
			var value = combined_value[0]
			var weight = combined_value[1]
			if init:
				init=false
				final_value = value * weight
				missing_weight -= weight
			else:
				final_value += value * min(weight, missing_weight)
				missing_weight -= min(weight, missing_weight)
			if is_zero_approx(missing_weight) or missing_weight < 0.0:
				break	
		if final_value:
			node.set_indexed(prop, final_value)

	counter += 1

# func get_weighted(combined_value: Array, type: int) -> Variant:
# 	var value = combined_value[0]
# 	var weight = combined_value[1]
# 	match(type):
# 		TYPE_FLOAT, TYPE_INT:
# 			return value * weight
# 		TYPE_COLOR:
# 			return Color(value.r * weight, value.g * weight, value.b * weight, value.a * weight)
# 		_:
# 			return null



func combine(eps: Array, type: int) -> Array:
	var combined_value: Variant
	var combined_weight := 0.0
	var init := true
	for ep: EventProp in eps:
		if init:
			init = false
			combined_weight = ep.weight
			assert(typeof(ep.target_value) == type)
			match(type):
				TYPE_FLOAT, TYPE_INT:
					combined_value = float(ep.target_value) * ep.weight
				TYPE_COLOR:
					var c: Color = ep.target_value
					combined_value = Vector4(c.r,c.g,c.b,c.a) * ep.weight
		else:
			combined_weight += ep.weight
			assert(typeof(ep.target_value) == type)
			match(type):
				TYPE_FLOAT, TYPE_INT:
					combined_value += float(ep.target_value) * ep.weight
				TYPE_COLOR:
					var c: Color = ep.target_value
					combined_value += Vector4(c.r,c.g,c.b,c.a) * ep.weight

	if combined_weight > 0.01:
		combined_value /= combined_weight
	match(type):
		TYPE_FLOAT:
			return [float(combined_value), min(combined_weight, 1.0)]
		TYPE_INT:
			return [int(combined_value), min(combined_weight, 1.0)]
		TYPE_COLOR:
			for i in range(4):
				assert(combined_value[i] >= -0.01, "invalid index %d: %d" % [i, combined_value[i]])
				assert(combined_value[i] <= 1.01, "invalid index %d: %d" % [i, combined_value[i]])
			return [Color(combined_value.x, combined_value.y, combined_value.z, combined_value.w), min(combined_weight, 1.0)]
		_:
			assert(false, "invalid variant type: %s" % str(type))
			return []

func register_event(event: Event):
	for event_property in event.get_props():
		if not prop_dict.has(event_property.id):
			prop_dict[event_property.id] = []
		prop_dict[event_property.id].push_back(event_property)

func deregister_event(event: Event):
	for event_property in event.get_props():
		prop_dict[event_property.id].erase(event_property)
		if prop_dict[event_property.id].is_empty():
			prop_dict.erase(event_property.id)
