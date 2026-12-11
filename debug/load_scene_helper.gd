extends Node

@export_file_path("*.tscn") var world_scene_fp: String

func _ready() -> void:
	SceneLoader.load_scene(world_scene_fp)