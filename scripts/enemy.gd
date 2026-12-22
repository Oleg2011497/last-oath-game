extends Node2D

var health := 2
var is_boss := false
var speed := 58.0
var spawn_position := Vector2.ZERO
var detection_range := 300.0
var return_range := 390.0
var attack_range := 38.0
var attack_damage := 8
var attack_interval := 1.25
var attack_timer := 0.0
var returning_to_spawn := false
var walk_time := 0.0
var facing := Vector2.RIGHT
var wander_target := Vector2.ZERO
var wander_timer := 0.0

func _ready() -> void:
	spawn_position = position
	wander_target = position + Vector2(randf_range(-70,70),randf_range(-55,55))
	if is_boss:
		health = 12
		speed = 42.0
		detection_range = 420.0
		return_range = 540.0
		attack_range = 62.0
		attack_damage = 14
		attack_interval = 1.6

func chase(target: Vector2, delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	wander_timer -= delta
	var to_player := target - position
	var distance_to_player := to_player.length()
	var distance_from_spawn := position.distance_to(spawn_position)
	var direction := Vector2.ZERO
	if returning_to_spawn:
		if distance_from_spawn <= 8.0:
			returning_to_spawn = false
		else:
			direction = (spawn_position-position).normalized()
	elif distance_to_player > return_range:
		returning_to_spawn = true
		direction = (spawn_position-position).normalized()
	elif distance_to_player <= detection_range:
		if distance_to_player > attack_range:
			direction = to_player.normalized()
	else:
		if wander_timer <= 0.0 or position.distance_to(wander_target) < 8.0:
			wander_timer = randf_range(1.5,3.5)
			wander_target = spawn_position + Vector2(randf_range(-95,95),randf_range(-75,75))
		direction = (wander_target-position).normalized()
	if direction.length() > 0.05:
		facing = direction
		position += direction * speed * delta
		walk_time += delta * 7.0
	else:
		walk_time = 0.0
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
	var r := 25.0 if is_boss else 14.0
	var step := sin(walk_time) * 4.0
	draw_circle(Vector2(0,12),r+4,Color(0,0,0,0.3))
	draw_line(Vector2(-6,7),Vector2(-10+step,20),Color("#343c35"),5)
	draw_line(Vector2(6,7),Vector2(10-step,20),Color("#343c35"),5)
	draw_line(Vector2(-9,-1),Vector2(-17-step,-9),Color("#69796a"),5)
	draw_line(Vector2(9,-1),Vector2(17+step,-9),Color("#69796a"),5)
	draw_circle(Vector2.ZERO,r,Color("#667b68") if not is_boss else Color("#713d43"))
	draw_circle(Vector2(0,-r*0.42),r*0.66,Color("#82917a") if not is_boss else Color("#92505a"))
	draw_circle(Vector2(-5,-5),2.5,Color("#e4c56d"))
	draw_circle(Vector2(5,-5),2.5,Color("#e4c56d"))
	if is_boss:
		draw_line(Vector2(-18,-20),Vector2(-31,-39),Color("#d2a45b"),5)
		draw_line(Vector2(18,-20),Vector2(31,-39),Color("#d2a45b"),5)
		draw_rect(Rect2(-34,-48,68,6),Color("#42252b"),true)
		draw_rect(Rect2(-34,-48,68.0*maxf(0.0,float(health)/12.0),6),Color("#b43d45"),true)
