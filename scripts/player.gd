extends Node2D

var move_direction := Vector2.ZERO
var speed := 185.0
var max_health := 100
var health := 100
var attack_time := 0.0
var facing := Vector2.RIGHT

func tick(delta: float) -> void:
	attack_time = maxf(0.0, attack_time - delta)
	if move_direction.length() > 0.1:
		facing = move_direction.normalized()
	position += move_direction.limit_length(1.0) * speed * delta
	position.x = clampf(position.x, 24.0, 936.0)
	position.y = clampf(position.y, 90.0, 510.0)
	queue_redraw()

func play_attack() -> void:
	attack_time = 0.22
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2(0, 14), 17, Color(0, 0, 0, 0.28))
	draw_circle(Vector2.ZERO, 16, Color("#9b9b9b"))
	draw_circle(Vector2(0, -5), 10, Color("#d0b58a"))
	draw_rect(Rect2(-12, 5, 24, 19), Color("#405b70"), true, 4)
	draw_rect(Rect2(-15, 8, 8, 15), Color("#a5a9a8"), true, 3)
	draw_line(Vector2(12, 4), Vector2(27, -18), Color("#ded6c3"), 4)
	draw_line(Vector2(27, -18), Vector2(31, -24), Color("#e4d6a9"), 2)
	if attack_time > 0.0:
		var blade_dir := facing.rotated(-0.55)
		var blade_end := blade_dir * 58.0
		draw_arc(blade_end * 0.45, 34.0, -1.0, 1.0, 18, Color("#f5dfaa", 0.9), 5.0)
		draw_line(Vector2.ZERO, blade_end, Color("#fff0c4"), 6.0)
