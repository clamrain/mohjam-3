@tool
extends Node3D
class_name Ocean

@export var offset_target: Node3D
@export var radius: int = 16
@export_tool_button("Generate Meshes") var __setup_mmi = _refresh_chunks
@export_tool_button("Clear Meshes") var __clear_mmi = _clear_mmi
@export_tool_button("Refresh Texture") var __refresh_vp_texture = _refresh_vp_texture

@export_group("Waves")
@export var ocean_wave_velocity := Vector2.ZERO
@export var ocean_wave_height := 0.2
@export var ocean_wave_frequency := 0.2
@export var ocean_random_noise: NoiseTexture3D

@export_group("Physics")
@export var physics_interactions: Array[Node3D]
@export var physics_ocean_buoyancy := 1.0
@export var fishing_spot_scene: PackedScene
@export_range(0.0, 1.0) var fishing_spot_spawn_chance := 1.0
@export var fishing_spot_max_chunk_count := 16

@onready var template_mesh: MeshInstance3D = $TemplateMesh
@onready var chunks: Node3D = $Chunks

var chunk_size: int = -1

func _ready() -> void:
	if not Engine.is_editor_hint():
		assert(offset_target)
		_refresh_vp_texture()
		_refresh_chunks()

var _target_chunk_pos: Vector2i = Vector2i.ZERO
@onready var _physics_tick_time: int = Time.get_ticks_msec()
func _physics_process(_delta: float) -> void:
	_physics_tick_time = Time.get_ticks_msec()

	chunk_size = template_mesh.mesh.size.x
	var _new_target_chunk_pos = Vector2i(offset_target.global_position.x, offset_target.global_position.z)
	_new_target_chunk_pos /= chunk_size
	if _target_chunk_pos != _new_target_chunk_pos:
		_target_chunk_pos = _new_target_chunk_pos
		_refresh_chunks()

	template_mesh.mesh.material.set_shader_parameter("time", _physics_tick_time)
	template_mesh.mesh.material.set_shader_parameter("ocean_wave_velocity", ocean_wave_velocity)
	template_mesh.mesh.material.set_shader_parameter("ocean_wave_height", ocean_wave_height)
	template_mesh.mesh.material.set_shader_parameter("ocean_wave_frequency", ocean_wave_frequency)
	template_mesh.mesh.material.set_shader_parameter("noise_texture", ocean_random_noise)

	var points = [offset_target.global_position, offset_target.global_position+Vector3.FORWARD, offset_target.global_position+Vector3.RIGHT]
	for i in range(3):
		points[i].y = sample_sea_level(Vector2(points[i].x, points[i].z), false)
	var plane = Plane(points[0], points[1], points[2])
	var n = plane.normal if plane.normal.y > 0 else -(plane.normal)

	var q := offset_target.global_basis.get_rotation_quaternion()
	var twist := Quaternion(0, q.y, 0, q.w).normalized()
	var tilt := Quaternion(Vector3.UP, n.normalized())

	var new_pos = offset_target.global_position
	new_pos.y = points[0].y
	offset_target.global_transform = Transform3D(Basis(tilt) * Basis(twist), new_pos)
	#print(_physics_tick_time)

	#if not Engine.is_editor_hint():
	for b in physics_interactions:
		if not is_instance_valid(b):
			continue
		if b is RigidBody3D:
			var sea_level := sample_sea_level(Vector2(b.global_position.x, b.global_position.z))-0.005

			if b.global_position.y < sea_level+0.05:
				#var distance = abs(b.global_position.y - sea_level)
				b.apply_central_impulse((Vector3.UP * (9.81+2.0)) * _delta)
			if b.global_position.y < sea_level-0.5:
				b.global_position.y = sea_level-0.5
		elif b:
			b.global_position.y = sample_sea_level(Vector2(b.global_position.x, b.global_position.z))

func _refresh_vp_texture():
	template_mesh.mesh.material.set_shader_parameter("albedo_texture", $SubViewport.get_texture())

var _chunks_dict: Dictionary[Vector2i, MeshInstance3D]
func _refresh_chunks():
	chunk_size = template_mesh.mesh.size.x
	var del_array = []
	for mi in _chunks_dict.values():
		var chunk_pos: Vector2i = _chunks_dict.find_key(mi)
		if chunk_pos.distance_to(_target_chunk_pos) > radius:
			del_array.push_back(chunk_pos)
	for v in del_array:
		_clear_chunk(v)

	for y in range(_target_chunk_pos.y-radius, _target_chunk_pos.y+radius):
		for x in range(_target_chunk_pos.x-radius, _target_chunk_pos.x+radius):
			var chunk_pos := Vector2i(x,y)
			if _chunks_dict.has(chunk_pos):
				continue
			if chunk_pos.distance_to(_target_chunk_pos) > radius:
				continue
			_new_chunk(chunk_pos)

func _new_chunk(chunk_pos: Vector2i):
	var mi = MeshInstance3D.new()
	mi.mesh = template_mesh.mesh
	mi.extra_cull_margin = 16.0
	mi.transform = Transform3D(Basis(), Vector3((chunk_pos.x+0.5)*chunk_size, 0, (chunk_pos.y+0.5)*chunk_size))
	chunks.add_child(mi)
	mi.owner = self
	_chunks_dict[chunk_pos] = mi

	var area_size: Vector2 = mi.mesh.size
	for i in range(fishing_spot_max_chunk_count):
		if randf() <= fishing_spot_spawn_chance:
			var fishing_spot = fishing_spot_scene.instantiate()
			mi.add_child(fishing_spot)
			fishing_spot.owner = self
			fishing_spot.position = Vector3(area_size.x * randf_range(-.5,.5), 0.0, area_size.x * randf_range(-.5,.5))
			physics_interactions.append(fishing_spot)

func _clear_chunk(chunk_pos: Vector2i):
	var mi = _chunks_dict[chunk_pos]
	if mi:
		for n in mi.get_children():
			physics_interactions.erase(n)
		_chunks_dict.erase(chunk_pos)
		mi.queue_free()

func _clear_mmi():
	for n in chunks.get_children():
		n.queue_free()
	_chunks_dict.clear()
	physics_interactions.clear()

@onready var ocean_random_noise_data: Array[Image] = ocean_random_noise.get_data()
func sample_sea_level(pos: Vector2, with_noise: bool = true) -> float:
	var _v: Vector2 = ocean_wave_velocity.normalized() * pos * ocean_wave_frequency
	var value = sin(_v.x + _v.y + Time.get_ticks_msec()/1000.0 * ocean_wave_velocity.length()) * ocean_wave_height
	if with_noise:
		var noise_size = float(ocean_random_noise_data.size())
		var noise_pos := Vector3(pos.x, float(_physics_tick_time) / (1000.0*0.5), pos.y)
		noise_pos = Vector3(fposmod(noise_pos.x, noise_size), fposmod(noise_pos.y, noise_size), fposmod(noise_pos.z, noise_size))
		var noise: float = ocean_random_noise_data[int(noise_pos.z)].get_pixel(int(noise_pos.x), int(noise_pos.y)).r
		value += (noise-0.5)*1.0
	return value
