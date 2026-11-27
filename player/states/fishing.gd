extends State

var duration_ticks := 0

var init = false
func enter():
	if not init:
		host.fishing_rod.fully_reeled_in.connect(_on_fully_reeled_in)
		init = true
	duration_ticks = 0
	host.gaze_rc.enabled = false
	host.fishing_rod.cast(host.ocean)

func exit():
	host.gaze_rc.enabled = true
	host.gui.hide_text()

func physics_process(delta):
	if Input.is_action_pressed("interact") and duration_ticks > 5:
		host.fishing_rod.reel(delta)
	if duration_ticks == 1:
		host.gui.show_text("Reel [E]")

	duration_ticks += 1

func _on_fully_reeled_in():
	if get_parent().current_state == self:
		transition("idle")
