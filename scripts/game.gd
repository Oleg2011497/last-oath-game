extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const ServicesScript = preload("res://scripts/game_services.gd")

var player
var services
var attack_cooldown := 0.0
var enemies: Array[Node2D] = []
var kills := 0
var spawn_timer := 0.0
var touch_move := Vector2.ZERO
var joystick_center := Vector2(105, 430)
var joystick_pos := joystick_center
var attack_down := false
var attack_rect := Rect2(790, 390, 125, 125)
var notice := "Убей 8 мертвецов"
var notice_time := 5.0
var dragon_spawned := false

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#101b20"))
	services = ServicesScript.new()
	add_child(services)
	player = PlayerScript.new()
	player.position = Vector2(480, 270)
	add_child(player)
	for i in range(5):
		spawn_enemy(Vector2(170 + i * 145, 115 + (i % 2) * 260))

func _process(delta: float) -> void:
	notice_time = maxf(0.0, notice_time - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	spawn_timer += delta
	if kills < 8 and enemies.size() < 7 and spawn_timer > 3.0:
		spawn_timer = 0.0
		spawn_enemy(Vector2(randf_range(70, 890), randf_range(110, 460)))
	if attack_down:
		attack()
	queue_redraw()

func _physics_process(delta: float) -> void:
	var direction := touch_move
	if direction.length() < 0.1:
		direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	player.move_direction = direction
	player.tick(delta)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.chase(player.position, delta)

func spawn_enemy(at: Vector2) -> void:
	var enemy = EnemyScript.new()
	enemy.position = at
	add_child(enemy)
	enemies.append(enemy)

func attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.42
	for enemy in enemies.duplicate():
		if is_instance_valid(enemy) and player.position.distance_to(enemy.position) < 92.0:
			enemy.take_damage(1)
			if enemy.health <= 0:
				enemies.erase(enemy)
				enemy.queue_free()
				kills += 1
				services.record_undead_defeat()
				if kills >= 8 and not dragon_spawned:
					dragon_spawned = true
					notice = "Пепельный дракон пробудился!"
					notice_time = 8.0
					var dragon = EnemyScript.new()
					dragon.is_boss = true
					dragon.position = Vector2(760, 180)
					add_child(dragon)
					enemies.append(dragon)
				else:
					notice = "Мертвец повержен"
					notice_time = 1.5

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if attack_rect.has_point(event.position):
				attack_down = true
			elif event.position.x < 260 and event.position.y > 280:
				joystick_pos = event.position
				touch_move = (event.position - joystick_center).limit_length(65.0) / 65.0
		else:
			attack_down = false
			touch_move = Vector2.ZERO
			joystick_pos = joystick_center
	elif event is InputEventScreenDrag:
		if event.position.x < 270 and event.position.y > 280:
			joystick_pos = event.position
			touch_move = (event.position - joystick_center).limit_length(65.0) / 65.0
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		attack_down = event.pressed and attack_rect.has_point(event.position)

func _draw() -> void:
	for x in range(0, 960, 64):
		for y in range(0, 540, 64):
			var tile := Color("#20352d") if ((x / 64 + y / 64) % 2 == 0) else Color("#1c302a")
			draw_rect(Rect2(x, y, 64, 64), tile)
	for i in range(9):
		var p := Vector2(55 + i * 112, 185 + sin(float(i) * 1.7) * 80)
		draw_circle(p, 17, Color("#263b31"))
		draw_rect(Rect2(p.x - 3, p.y - 8, 6, 16), Color("#604b32"))
	draw_rect(Rect2(18, 16, 270, 62), Color(0.02, 0.04, 0.05, 0.82), true, 10)
	draw_string(ThemeDB.fallback_font, Vector2(32, 40), "ЭДРАН • %s" % services.progression.active_class, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#f0d8a3"))
	draw_rect(Rect2(32, 50, 160, 12), Color("#442b2b"), true, 4)
	draw_rect(Rect2(32, 50, 145, 12), Color("#a83e3e"), true, 4)
	draw_rect(Rect2(690, 16, 250, 62), Color(0.02, 0.04, 0.05, 0.82), true, 10)
	draw_string(ThemeDB.fallback_font, Vector2(708, 42), "МЕРТВЕЦЫ: %d / 8" % kills, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#f0d8a3"))
	draw_string(ThemeDB.fallback_font, Vector2(708, 64), "ЗОЛОТО: 12", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#e8bd55"))
	if notice_time > 0.0:
		draw_rect(Rect2(290, 92, 380, 38), Color(0.02, 0.04, 0.05, 0.75), true, 8)
		draw_string(ThemeDB.fallback_font, Vector2(305, 117), notice, HORIZONTAL_ALIGNMENT_LEFT, 350, 15, Color("#f6e8c7"))
	draw_circle(joystick_center, 62, Color(0.05, 0.07, 0.08, 0.48))
	draw_arc(joystick_center, 62, 0.0, TAU, 48, Color("#b5a17a"), 2.0)
	draw_circle(joystick_pos, 27, Color(0.72, 0.65, 0.48, 0.72))
	draw_rect(attack_rect, Color(0.38, 0.12, 0.10, 0.78), true, 18)
	draw_arc(attack_rect.get_center(), 53, 0.0, TAU, 48, Color("#e2b36d"), 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(812, 462), "УДАР", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#fff0d0"))
