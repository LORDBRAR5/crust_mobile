extends Control

signal vector_changed(value: Vector2)

@export var base_radius := 72.0
@export var knob_radius := 29.0
var active_finger := -1
var vector := Vector2.ZERO
var knob_offset := Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(176, 176)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_finger == -1:
			active_finger = event.index
			_update_from_position(event.position)
			accept_event()
		elif not event.pressed and event.index == active_finger:
			active_finger = -1
			vector = Vector2.ZERO
			knob_offset = Vector2.ZERO
			vector_changed.emit(vector)
			queue_redraw()
			accept_event()
	elif event is InputEventScreenDrag and event.index == active_finger:
		_update_from_position(event.position)
		accept_event()

func _update_from_position(position: Vector2) -> void:
	var center := size * 0.5
	knob_offset = (position - center).limit_length(base_radius)
	vector = Vector2(knob_offset.x / base_radius, knob_offset.y / base_radius)
	vector_changed.emit(vector)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, base_radius + 7.0, Color(0.02, 0.035, 0.05, 0.32))
	draw_arc(center, base_radius, 0.0, TAU, 48, Color(0.62, 0.72, 0.82, 0.62), 2.0, true)
	draw_circle(center + knob_offset, knob_radius, Color(0.72, 0.82, 0.90, 0.72))
	draw_arc(center + knob_offset, knob_radius, 0.0, TAU, 32, Color(0.95, 0.98, 1.0, 0.9), 2.0, true)
