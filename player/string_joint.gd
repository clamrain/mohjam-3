@tool
extends Node3D
class_name StringJoint

@export_node_path("Node3D") var node_a_path: NodePath
@export_node_path("Node3D") var node_b_path: NodePath

@export_group("Joint Visuals")
@export var segment_mesh: Mesh
@export var segment_count := 10
@export_range(0.0, 100.0, 0.01, "exp") var curvature := 6.0
@export_range(0.0, 1.0) var overlap_ratio := 0.0
@export var update := false

@export_group("Joint Physics")
@export var physics_enabled := false
@export var max_length := 1.0

@export_group("Editor Tools")
@export_tool_button("Build Line") var __build_line = build_line
@export_tool_button("Clear Line") var __clear_line = clear_line

@onready var node_a: Node3D = get_node(node_a_path)
@onready var node_b: Node3D = get_node(node_b_path)
@onready var meshes: Node3D = $Meshes

# @onready var bobber: RigidBody3D = %Bobber
# @onready var string_origin: Node3D = %StringOrigin

func _ready() -> void:
	if not Engine.is_editor_hint():
		build_line()
		update = true
		physics_enabled = true

func _physics_process(delta: float) -> void:
	if update:
		update_line()
	if physics_enabled:
		for nodes in [[node_a, node_b], [node_b, node_a]]:
			var distance: Vector3 = nodes[1].global_position - nodes[0].global_position
			if nodes[0] is RigidBody3D and distance.length() > max_length:
				var impulse = distance.normalized() * (distance.length() - max_length)
				nodes[0].apply_central_impulse(impulse)

func build_line():
	clear_line()
	for i in range(segment_count):
		var seg_mi = MeshInstance3D.new()
		seg_mi.mesh = segment_mesh.duplicate()
		meshes.add_child(seg_mi)
	update_line()

func update_line():
	var _node_a = get_node_or_null(node_a_path)
	if _node_a:
		node_a = _node_a
	var _node_b = get_node_or_null(node_b_path)
	if _node_b:
		node_b = _node_b

	var distance := node_b.global_position - node_a.global_position
	var unit_distance: = distance / segment_count
	var segments: Array[Vector3] = [node_a.global_position]
	for i in range(segment_count+1):
		var seg := segments[i] + unit_distance
		segments.push_back(seg)

	for i in range(segment_count+1):
		var x = (segments[i].x - segments[0].x)/distance.x
		var y = node_b.global_position.y - distance.y * _get_y(x)
		segments[i].y = y

	var seg_mis = meshes.get_children()
	for i in range(segment_count):
		var seg_mi = seg_mis[i]
		var seg_distance = segments[i+1] - segments[i]
		if not seg_distance.is_finite() or seg_distance.length_squared() < 1e-6:
			continue

		seg_mi.global_position = segments[i] + seg_distance / 2.0

		var dir = seg_distance.normalized()
		var up = Vector3.UP if abs(dir.dot(Vector3.UP)) < 0.999 else Vector3.RIGHT
		seg_mi.global_basis = Basis.looking_at(-dir, up) 

		seg_mi.rotate_object_local(Vector3.RIGHT, PI/2.0)
		seg_mi.mesh.height = seg_distance.length() * (1.0 + overlap_ratio)

func clear_line():
	for n in meshes.get_children():
		n.queue_free()

func _get_y(x: float):
	if curvature == 1.0:
		return (1.0-x)
	var a = curvature ** 2
	return (pow(a, 1.0 - x) - 1.0) / (a - 1.0)

func get_length():
	var _node_a = get_node_or_null(node_a_path)
	if _node_a:
		node_a = _node_a
	var _node_b = get_node_or_null(node_b_path)
	if _node_b:
		node_b = _node_b

	return (node_b.global_position - node_a.global_position).length()