extends Control

var input: Node

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var resting := Vector2(107, size.y - 128)
	var center: Vector2 = input.origin if input.finger >= 0 else resting
	var offset: Vector2 = input.stick * 41.0
	draw_circle(center, 54.0, Color(0.08, 0.14, 0.16, 0.60), true, -1.0, true)
	draw_arc(center, 53.0, 0.0, TAU, 48, Color(0.70, 0.86, 0.78, 0.80), 2.4, true)
	draw_circle(center + offset, 22.0, Color(0.70, 0.86, 0.78, 0.73), true, -1.0, true)

