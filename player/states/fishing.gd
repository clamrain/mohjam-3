extends State

@export var nuclear_fuel_item_scene: PackedScene
@onready var nuclear_fuel_item: Node3D = nuclear_fuel_item_scene.instantiate()

var duration_ticks := 0
var reeling_complete := false
var reeling_btn_released := false

var init = false
func enter():
	if not init:
		host.fishing_rod.fully_reeled_in.connect(_on_fully_reeled_in)
		host.fishing_rod.caught.connect(_on_caught)
		init = true
	duration_ticks = 0
	host.gaze_rc.enabled = false
	reeling_complete = false
	caught = false
	host.fishing_rod.cast(host.ocean)

func exit():
	GuiViewport.gui.hide_text()
	GuiViewport.gui.hide_item()
	host.gaze_rc.enabled = true

func physics_process(delta):
	if reeling_complete:
		if Input.is_action_just_released("interact"):
			if not reeling_btn_released:
				reeling_btn_released = true
			else:
				transition("idle")
	else:
		if Input.is_action_pressed("interact") and duration_ticks > 5:
			reeling_btn_released = false
			host.fishing_rod.reel(delta)
		if duration_ticks == 1:
			GuiViewport.gui.show_text("Reel [E]")

	duration_ticks += 1

var caught = false
func _on_caught(item: Node3D):
	caught = true
	if get_parent().current_state == self:
		reeling_complete = true
		GuiViewport.gui.show_text("caught Nuclear Fuel (1)\nOK [E]")
		GuiViewport.gui.show_item(nuclear_fuel_item)
		host.fuel_count += 1

func _on_fully_reeled_in():
	if not caught and get_parent().current_state == self:
		transition("idle")
