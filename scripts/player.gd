extends Node2D

var move_direction := Vector2.ZERO
var speed := 185.0
var max_health := 100
var health := 100
var attack_time := 0.0
var facing := Vector2.RIGHT
var walk_time := 0.0

func tick(delta: float) -> void:
	attack_time = maxf(0.0, attack_time - delta)
	if move_direction.length() > 0.12:
		facing = move_direction.normalized()
		walk_time += delta * 9.0
	else:
		walk_time = 0.0
	position += move_direction.limit_length(1.0) * speed * delta
	position.x = clampf(position.x, 34.0, 926.0)
	position.y = clampf(position.y, 105.0, 500.0)
	queue_redraw()

func play_attack() -> void:
	attack_time = 0.24
	queue_redraw()

func _draw() -> void:
	var bob := sin(walk_time) * 2.0
	draw_ellipse(Vector2(0, 17), Vector2(17, 8), Color(0, 0, 0, 0.32))
	draw_polygon(PackedVector2Array([Vector2(-12, 2+bob),Vector2(12,2+bob),Vector2(14,23+bob),Vector2(-14,23+bob)]), PackedColorArray([Color("#263b50")]))
	draw_rect(Rect2(-10, 4+bob, 20, 16), Color("#425b70"), true, 4)
	draw_circle(Vector2(0, -7+bob), 10, Color("#c8a47d"))
	draw_arc(Vector2(0,-8+bob), 10, PI, TAU, 16, Color("#d5d0c3"), 4)
	draw_line(Vector2(-9, 10+bob), Vector2(-14, 20+bob), Color("#9a9b98"), 5)
	draw_line(Vector2(9, 10+bob), Vector2(14, 20+bob), Color("#c8a47d"), 5)
	var side := facing.rotated(0.7)
	var hand := facing * 10.0 + Vector2(0, 5+bob)
	var blade_start := hand + side * 5.0
	var blade_end := hand + facing * (48.0 if attack_time > 0.0 else 31.0) + side * (8.0 if attack_time > 0.0 else 2.0)
	draw_line(hand, blade_start, Color("#a77a4d"), 4)
	draw_line(blade_start, blade_end, Color("#d9e0df"), 4)
	draw_line(blade_end, blade_end + facing * 5.0, Color("#fff0c4"), 2)
	if attack_time > 0.0:
		draw_arc(facing * 25.0, 29.0, facing.angle()-0.85, facing.angle()+0.85, 20, Color("#f6df9b",0.95), 5.0)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	draw_set_transform(center)
	draw_circle(Vector2.ZERO, 1.0, color)
	draw_set_transform(Vector2.ZERO)
