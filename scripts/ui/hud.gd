extends Control
class_name GameHUD

signal attack_pressed
signal potion_pressed
signal inventory_pressed
signal character_pressed
signal quest_pressed

var state: GameState
var player_position := Vector2(480, 270)
var enemy_positions: Array[Vector2] = []
var potion_count := 0
var joystick_vector := Vector2.ZERO
var joystick_active := false
var attack_button := Rect2(790, 385, 130, 130)
var potion_button := Rect2(635, 420, 112, 62)
var inventory_button := Rect2(820, 92, 110, 42)
var character_button := Rect2(700, 92, 110, 42)
var quest_button := Rect2(580, 92, 110, 42)
var joystick_center := Vector2(105, 430)
var joystick_position := joystick_center
var font: Font

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font = ThemeDB.fallback_font
	set_process(true)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if state == null:
		return
	draw_rect(Rect2(12, 12, 278, 76), Color(0.025, 0.045, 0.05, 0.9), true, 12)
	draw_rect(Rect2(12, 12, 278, 76), Color("#9c8055"), false, 12, 2.0)
	draw_string(font, Vector2(30, 38), "%s • Ур. %d" % [state.player_name, state.level], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#f0d8a3"))
	draw_rect(Rect2(30, 49, 190, 12), Color("#442b2b"), true, 4)
	var ratio := clampf(float(state.health) / maxf(1.0, float(state.max_health)), 0.0, 1.0)
	draw_rect(Rect2(30, 49, 190.0 * ratio, 12), Color("#a83e3e"), true, 4)
	draw_string(font, Vector2(30, 72), "Золото: %d" % state.gold, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#e8bd55"))
	_draw_menu_button(quest_button, "ЗАДАНИЕ")
	_draw_menu_button(character_button, "ГЕРОЙ")
	_draw_menu_button(inventory_button, "СУМКА")
	_draw_minimap()
	draw_circle(joystick_center, 66, Color(0.025, 0.04, 0.045, 0.72))
	draw_circle(joystick_center, 62, Color(0.05, 0.07, 0.08, 0.48))
	draw_arc(joystick_center, 62, 0.0, TAU, 48, Color("#b5a17a"), 2.0)
	draw_circle(joystick_position, 27, Color(0.72, 0.65, 0.48, 0.72))
	draw_rect(attack_button, Color(0.30, 0.075, 0.065, 0.9), true, 22)
	draw_rect(attack_button, Color("#d5a45e"), false, 22, 2.5)
	draw_arc(attack_button.get_center(), 53, 0.0, TAU, 48, Color("#e2b36d"), 3.0)
	draw_string(font, Vector2(808, 462), "МЕЧ", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#fff0d0"))
	draw_string(font, Vector2(805, 483), "АТАКА", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#d9bd8d"))
	draw_rect(potion_button, Color(0.07, 0.20, 0.15, 0.92), true, 12)
	draw_rect(potion_button, Color("#b5a17a"), false, 12, 2.0)
	draw_string(font, Vector2(650, 457), "ЗЕЛЬЕ", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#e5f4d8"))
	draw_string(font, Vector2(650, 475), "x%d" % potion_count, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#e5f4d8"))


func _draw_minimap() -> void:
	var box := Rect2(820, 145, 112, 76)
	draw_rect(box, Color(0.025, 0.045, 0.04, 0.94), true, 9)
	draw_rect(box, Color("#b5a17a"), false, 7, 2.0)
	for p in enemy_positions:
		var dot := Vector2(826.0 + p.x / 960.0 * 100.0, 151.0 + p.y / 540.0 * 64.0)
		draw_circle(dot, 2.5, Color("#c65a50"))
	var hero_dot := Vector2(826.0 + player_position.x / 960.0 * 100.0, 151.0 + player_position.y / 540.0 * 64.0)
	draw_circle(hero_dot, 4.0, Color("#f4d27c"))
	draw_string(font, Vector2(826, 236), "КАРТА", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f0d8a3"))

func _draw_menu_button(rect: Rect2, label: String) -> void:
	draw_rect(rect, Color(0.04, 0.07, 0.08, 0.88), true, 7)
	draw_rect(rect, Color("#b5a17a"), false, 7, 1.5)
	draw_string(font, Vector2(rect.position.x + 10, rect.position.y + 27), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f0d8a3"))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event.position, event.pressed)
	elif event is InputEventScreenDrag:
		if joystick_active:
			_update_joystick(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_touch(event.position, event.pressed)

func _handle_touch(pos: Vector2, pressed: bool) -> void:
	if not pressed:
		joystick_active = false
		joystick_vector = Vector2.ZERO
		joystick_position = joystick_center
		return
	if attack_button.has_point(pos):
		attack_pressed.emit()
	elif potion_button.has_point(pos):
		potion_pressed.emit()
	elif inventory_button.has_point(pos):
		inventory_pressed.emit()
	elif character_button.has_point(pos):
		character_pressed.emit()
	elif quest_button.has_point(pos):
		quest_pressed.emit()
	elif pos.x < 260 and pos.y > 280:
		joystick_active = true
		_update_joystick(pos)

func _update_joystick(pos: Vector2) -> void:
	joystick_position = joystick_center + (pos - joystick_center).limit_length(62.0)
	joystick_vector = (joystick_position - joystick_center) / 62.0
