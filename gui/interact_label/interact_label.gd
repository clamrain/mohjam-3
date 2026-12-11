@tool
extends Control
class_name InteractLabel

@export var resize_duration_sec := 0.1
@export var target_scale := 1.0
@export_group("editor tools")
@export var editor_update_text: String = ""
@export_tool_button("update text") var __update_text:
	get():
		return update_text.bind(editor_update_text)

@onready var label = %Label

enum {
	STATE_HIDDEN,
	STATE_OPENING,
	STATE_VISIBLE,
	STATE_CLOSING,
}

@export var _current_state: int = STATE_HIDDEN
var _queued_text: String = ""

func _process(delta: float) -> void:
	match(_current_state):
		STATE_OPENING:
			scale = Vector2.ONE * clamp(scale.x + (target_scale/resize_duration_sec) * delta, 0.0, 1.0)
			if scale >= Vector2.ONE * target_scale:
				scale = Vector2.ONE * target_scale
				_current_state = STATE_VISIBLE
				label.text = _queued_text
		STATE_CLOSING:
			scale = Vector2.ONE * clamp(scale.x - (target_scale/resize_duration_sec) * delta, 0.0, 1.0)
			if scale <= Vector2.ZERO:
				scale = Vector2.ZERO
				_current_state = STATE_HIDDEN

func update_text(new_text: String):
	if new_text == _queued_text:
		return

	_queued_text = new_text
	match(_current_state):
		STATE_HIDDEN, STATE_CLOSING:
			if not _queued_text.is_empty():
				label.text = _get_invisible_str(_queued_text)
				_current_state = STATE_OPENING
		STATE_OPENING:
			if _queued_text.is_empty():
				_current_state = STATE_CLOSING
			else:
				label.text = _get_invisible_str(_queued_text)
		STATE_VISIBLE:
			if _queued_text.is_empty():
				label.text = _get_invisible_str(label.text)
				_current_state = STATE_CLOSING
			else:
				label.text = _queued_text

func _get_invisible_str(str: String) -> String:
	return Array(str.split()).reduce(__get_invisible_str_cb, "")

func __get_invisible_str_cb(str: String, char: String) -> String:
	if char == '\n':
		return str + char
	else:
		return str + " "