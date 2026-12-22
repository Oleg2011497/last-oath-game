extends Control
class_name MenuPanel

signal closed

var panel_title := "Меню"
var lines: Array[String] = []
var font: Font

func _ready() -> void:
	font = ThemeDB.fallback_font
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func configure(title: String, content: Array[String]) -> void:
	panel_title = title
	lines = content
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.02, 0.03, 0.72))
	var panel := Rect2(size * 0.5 - Vector2(250, 175), Vector2(500, 350))
	draw_rect(panel, Color("#17252a"), true, 14)
	draw_rect(panel, Color("#b5a17a"), false, 14, 2)
	draw_string(font, panel.position + Vector2(24, 42), panel_title, HORIZONTAL_ALIGNMENT_LEFT, 450, 25, Color("#f0d8a3"))
	var y := panel.position.y + 88.0
	for line in lines:
		draw_string(font, Vector2(panel.position.x + 26, y), line, HORIZONTAL_ALIGNMENT_LEFT, 440, 17, Color("#e6e0d2"))
		y += 30.0
	draw_string(font, panel.position + Vector2(24, 320), "Нажми внизу, чтобы закрыть", HORIZONTAL_ALIGNMENT_LEFT, 450, 13, Color("#b5a17a"))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		closed.emit()
	elif event is InputEventScreenTouch and event.pressed:
		closed.emit()
