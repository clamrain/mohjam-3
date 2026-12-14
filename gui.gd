@tool
extends Control
class_name Gui

@export_tool_button("Show Text") var __show_text = show_text.bind("Interact [E]")
@export_tool_button("Hide Text") var __hide_text = hide_text

@export var interact_label_anim_duration := 1.0
@export var blink_speed := 0.2

@onready var interact_label: InteractLabel = %InteractLabel
@onready var item_display: Node3D = %ItemDisplay
@onready var eye_overlay: ColorRect = $EyeOverlay

func show_text(text: String):
	interact_label.update_text(text)

func hide_text():
	interact_label.update_text("")

func show_item(obj: Node3D):
	item_display.animate_obj(obj)

func hide_item():
	item_display.hide_obj()

var blink_tween: Tween = null
func blink():
	# if blink_tween and blink_tween.is_running():
	# 	return
	blink_tween = create_tween()
	blink_tween.tween_property(eye_overlay, "material:shader_parameter/eye_state", 1.0, blink_speed/2.0)
	blink_tween.tween_property(eye_overlay, "material:shader_parameter/eye_state", 0.0, blink_speed/2.0)
