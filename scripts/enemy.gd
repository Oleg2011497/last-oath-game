extends Node2D

var health := 2
var is_boss := false
var speed := 58.0

func _ready() -> void:
	if is_boss:
		health = 12
		speed = 42.0

func chase(target: Vector2, delta: float) -> void:
	var distance := position.distance_to(target)
	if distance > (54.0 if is_boss else 30.0):
		position += (target - position).normalized() * speed * delta
	queue_redraw()

func take_damage(amount: int) -> void:
	health -= amount
	queue_redraw()

func _draw() -> void:
	var radius := 27.0 if is_boss else 14.0
	draw_circle(Vector2(0, 10), radius + 3.0, Color(0, 0, 0, 0.25))
	draw_circle(Vector2.ZERO, radius, Color("#7e8a78") if not is_boss else Color("#713d43"))
	draw_circle(Vector2(-5, -4), 2.5, Color("#e4c56d"))
	draw_circle(Vector2(5, -4), 2.5, Color("#e4c56d"))
	if is_boss:
		draw_line(Vector2(-18, -20), Vector2(-31, -39), Color("#d2a45b"), 5)
		draw_line(Vector2(18, -20), Vector2(31, -39), Color("#d2a45b"), 5)
		draw_rect(Rect2(-34, -48, 68, 6), Color("#42252b"), true)
		draw_rect(Rect2(-34, -48, 68.0 * maxf(0.0, float(health) / 12.0), 6), Color("#b43d45"), true)
