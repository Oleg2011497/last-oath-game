extends Node2D

var health := 2
var is_boss := false
var speed := 58.0
var spawn_position := Vector2.ZERO
var detection_range := 250.0
var return_range := 330.0
var attack_range := 38.0
var attack_damage := 8
var attack_interval := 1.25
var attack_timer := 0.0
var returning_to_spawn := false

func _ready() -> void:
	spawn_position = position
	if is_boss:
		health = 12
		speed = 42.0
		detection_range = 390.0
		return_range = 520.0
		attack_range = 62.0
		attack_damage = 14
		attack_interval = 1.6

func chase(target: Vector2, delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	var distance_to_player := position.distance_to(target)
	var distance_from_spawn := position.distance_to(spawn_position)

	if returning_to_spawn:
		if distance_from_spawn <= 8.0:
			returning_to_spawn = false
		else:
			position = position.move_toward(spawn_position, speed * 1.25 * delta)
			queue_redraw()
			return
	elif distance_to_player > return_range:
		returning_to_spawn = true
		position = position.move_toward(spawn_position, speed * 1.25 * delta)
		queue_redraw()
		return
	elif distance_to_player <= detection_range:
		if distance_to_player > attack_range:
			position = position.move_toward(target, speed * delta)

	queue_redraw()

func can_attack(target: Vector2) -> bool:
	return not returning_to_spawn and position.distance_to(target) <= attack_range and attack_timer <= 0.0

func attack_player(state: GameState) -> void:
	if state.health <= 0:
		return
	state.health = maxi(0, state.health - attack_damage)
	attack_timer = attack_interval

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
