@tool
extends Control
class_name Gui

@export_tool_button("Show Text") var __show_text = show_text.bind("Interact [E]")
@export_tool_button("Hide Text") var __hide_text = hide_text

@onready var interact_label: Label = %InteractLabel
@onready var interact_container: MarginContainer = %InteractContainer
@onready var anim_player: AnimationPlayer = %AnimationPlayer

var interact_label_open := false
var interact_text := ""

func _ready() -> void:
	anim_player.animation_finished.connect(_on_animation_finished)

func show_text(text: String, no_anim: bool = false):
	if no_anim:
		interact_text = text
		interact_label.text = text
		interact_label_open = true
	else:
		interact_text = text
		interact_label.text = " ".repeat(text.length())
		if anim_player.current_animation != "open_interact" and not interact_label_open:
			var time = 0.0
			if anim_player.is_playing():
				time = (anim_player.current_animation_length - anim_player.current_animation_position)
			anim_player.play("open_interact")
			anim_player.seek(time)

func hide_text():
	if anim_player.current_animation != "close_interact":
		var time = 0.0
		interact_label.text = " ".repeat(interact_text.length())
		if anim_player.is_playing():
			time = (anim_player.current_animation_length - anim_player.current_animation_position)
		#interact_label.visible = false
		anim_player.play("close_interact")
		anim_player.seek(time)
		interact_label_open = false

func _on_animation_finished(animation: String):
	if animation == "open_interact":
		interact_label_open = true
		interact_label.text = interact_text
