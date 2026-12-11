extends State

var interact_pressed = false

func physics_process(_delta):
	if Input.get_vector("walk_left", "walk_right", "walk_forward", "walk_backward"):
		transition("walking")
		return

	if Input.is_action_just_pressed("interact"):
		interact_pressed = true
	if Input.is_action_just_released("interact") and interact_pressed:
		interact_pressed = false
		if host.current_collider:
			match(host.current_collider.name):
				"FishArea":
					transition("fishing")
				"ConsoleArea":
					transition("steering")
				"DoorArea":
					var door = host.current_collider.get_parent()
					if not door.anim_player.is_playing():
						door.toggle()
				"ThermalEngine":
					if host.fuel_count > 0:
						host.fuel_count -= 1
						host.current_collider.add_fuel()
						
	if Input.is_action_pressed("jump"):
		host.velocity.y = host.jump_up_velocity

	if not host.is_on_floor():
		transition("airborne")
		return

	host.velocity.x = host._momentum.x * host.momentum_scale
	host.velocity.z = host._momentum.z * host.momentum_scale