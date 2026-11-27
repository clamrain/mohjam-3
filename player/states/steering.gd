extends State

func enter():
	host.boat.enter_control()

func exit():
	host.camera.current = true