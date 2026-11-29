extends AnimatableBody3D

@onready var anim_player: AnimationPlayer = $AnimationPlayer

var open := false

func toggle():
	if open:
		anim_player.play_backwards("door_open");
	else:
		anim_player.play("door_open");
	open = !open