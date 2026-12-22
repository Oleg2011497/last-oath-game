extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const ServicesScript = preload("res://scripts/game_services.gd")
const HUDScript = preload("res://scripts/ui/hud.gd")
const PanelScript = preload("res://scripts/ui/menu_panel.gd")

var player: Node2D
var services: Node
var hud: Control
var active_panel: Control
var enemies: Array[Node2D] = []
var kills := 0
var spawn_timer := 0.0
var autosave_timer := 0.0
var notice := "Эйдран: клятва ещё не исполнена..."
var notice_time := 5.0
var dragon_spawned := false

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#101b20"))
	services = ServicesScript.new()
	add_child(services)
	_load_progress()
	player = PlayerScript.new()
	player.position = Vector2(480, 270)
	add_child(player)
	hud = HUDScript.new()
	hud.state = services.state
	hud.potion_count = services.inventory.count_item("healing_potion")
	add_child(hud)
	hud.attack_pressed.connect(_on_attack_pressed)
	hud.potion_pressed.connect(_on_potion_pressed)
	hud.inventory_pressed.connect(func(): show_panel("Инвентарь", inventory_lines()))
	hud.character_pressed.connect(func(): show_panel("Герой", character_lines()))
	hud.quest_pressed.connect(func(): show_panel("Задание", quest_lines()))
	for i in range(5):
		spawn_enemy(Vector2(170 + i * 145, 115 + (i % 2) * 260))

func _process(delta: float) -> void:
	notice_time = maxf(0.0, notice_time - delta)
	spawn_timer += delta
	autosave_timer += delta
	if autosave_timer >= 300.0:
		autosave_timer = 0.0
		_save_progress()
	if kills < 8 and enemies.size() < 7 and spawn_timer > 3.0:
		spawn_timer = 0.0
		spawn_enemy(Vector2(randf_range(70, 890), randf_range(110, 460)))
	queue_redraw()

func _exit_tree() -> void:
	if is_instance_valid(services) and services.save_system != null:
		_save_progress()

func _physics_process(delta: float) -> void:
	if active_panel != null:
		player.move_direction = Vector2.ZERO
		return
	player.move_direction = hud.joystick_vector
	player.tick(delta)
	hud.player_position = player.position
	hud.enemy_positions.clear()
	for enemy in enemies:
		if is_instance_valid(enemy):
			hud.enemy_positions.append(enemy.position)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.chase(player.position, delta)
			if enemy.can_attack(player.position):
				enemy.attack_player(services.state)
				hud.queue_redraw()
				if services.state.health <= 0:
					services.state.health = services.state.max_health
					player.position = Vector2(480, 270)
					notice = "Эдран пал в бою. Вы восстановились у лагеря."
					notice_time = 4.0
					_save_progress()

func spawn_enemy(at: Vector2) -> void:
	var enemy = EnemyScript.new()
	enemy.position = at
	add_child(enemy)
	enemies.append(enemy)

func _on_attack_pressed() -> void:
	if active_panel != null:
		return
	player.play_attack()
	for enemy in enemies.duplicate():
		if is_instance_valid(enemy) and player.position.distance_to(enemy.position) < 92.0:
			enemy.take_damage(1)
			if enemy.health <= 0:
				enemies.erase(enemy)
				enemy.queue_free()
				kills += 1
				services.record_undead_defeat()
				notice = "Мертвец повержен"
				notice_time = 1.5
				if kills >= 8 and not dragon_spawned:
					_spawn_dragon()
				_save_progress()
			return

func _on_potion_pressed() -> void:
	if active_panel != null:
		return
	if services.inventory.remove_item("healing_potion"):
		var item_data: Dictionary = ItemCatalog.get_item("healing_potion")
		var healing := int(item_data.get("heal", 35))
		services.state.health = mini(services.state.max_health, services.state.health + healing)
		hud.potion_count = services.inventory.count_item("healing_potion")
		notice = "Здоровье восстановлено на %d" % healing
		notice_time = 2.0
		_save_progress()
	else:
		notice = "Зелья закончились"
		notice_time = 2.0

func _spawn_dragon() -> void:
	dragon_spawned = true
	notice = "Пепельный дракон пробудился!"
	notice_time = 8.0
	var dragon = EnemyScript.new()
	dragon.is_boss = true
	dragon.position = Vector2(760, 180)
	add_child(dragon)
	enemies.append(dragon)

func show_panel(title: String, lines: Array[String]) -> void:
	if active_panel != null:
		active_panel.queue_free()
	active_panel = PanelScript.new()
	active_panel.configure(title, lines)
	add_child(active_panel)
	active_panel.closed.connect(close_panel)

func close_panel() -> void:
	if active_panel != null:
		active_panel.queue_free()
		active_panel = null

func inventory_lines() -> Array[String]:
	var result: Array[String] = ["Золото: %d" % services.state.gold]
	for item in services.inventory.items:
		result.append("%s x%d" % [item.title, item.amount])
	if result.size() == 1:
		result.append("Пока пусто")
	result.append("Зелье лечения: нажми кнопку «ЗЕЛЬЕ» в игровом меню")
	return result

func character_lines() -> Array[String]:
	var class_data: Dictionary = ClassCatalog.get_class_data(services.progression.active_class)
	return [
		"Класс: %s" % services.progression.active_class,
		"Уровень: %d" % services.state.level,
		"Здоровье: %d / %d" % [services.state.health, services.state.max_health],
		"Опыт: %d" % services.state.experience,
		"Навык: %s" % class_data.get("skill", "—"),
		"Сила оружия: %d" % services.equipment.get_total_damage(),
		"Защита: %d" % services.equipment.get_total_defense()
	]

func quest_lines() -> Array[String]:
	return [
		"ГЛАВА I — ПОСЛЕДНЯЯ КЛЯТВА",
		"Королевство Эйрдан пало под проклятием Пепельной короны.",
		"Сир Эдран — последний рыцарь Ордена Пепла.",
		"У костра старый летописец просил найти источник скверны.",
		"Цель: очистить окрестности от мертвецов.",
		"Побеждено: %d / 8" % services.state.defeated_undead,
		"Награда: опыт и путь к Пепельному дракону"
	]

func _save_progress() -> void:
	var data := {
		"gold": services.state.gold,
		"level": services.state.level,
		"experience": services.state.experience,
		"health": services.state.health,
		"defeated_undead": services.state.defeated_undead,
		"active_class": services.progression.active_class,
		"kills": kills,
		"dragon_spawned": dragon_spawned,
		"inventory": services.inventory.items
	}
	services.save_system.save_data(data)

func _load_progress() -> void:
	var data: Dictionary = services.save_system.load_data()
	if data.is_empty():
		return
	services.inventory.items.clear()
	for saved_item in data.get("inventory", []):
		if saved_item is Dictionary:
			services.inventory.items.append(saved_item.duplicate(true))
	services.state.gold = int(data.get("gold", services.state.gold))
	services.state.level = int(data.get("level", services.state.level))
	services.state.experience = int(data.get("experience", services.state.experience))
	services.state.health = int(data.get("health", services.state.health))
	services.state.defeated_undead = int(data.get("defeated_undead", 0))
	services.progression.active_class = str(data.get("active_class", "Рыцарь"))
	kills = int(data.get("kills", 0))
	dragon_spawned = bool(data.get("dragon_spawned", false))
	if dragon_spawned:
		_spawn_dragon()
	notice = "Прогресс загружен" if kills > 0 else notice
	notice_time = 3.0

func _draw() -> void:
	# Continuous forest floor: no checkerboard tile pattern.
	draw_rect(Rect2(0, 0, 960, 540), Color("#263b32"))
	# Soft irregular moss and soil patches, placed deterministically.
	for i in range(34):
		var x := float((i * 173 + 41) % 960)
		var y := float((i * 97 + 29) % 540)
		var radius := float(18 + (i * 11) % 24)
		var shade := Color("#2d4938") if i % 3 == 0 else Color("#22372f")
		draw_circle(Vector2(x, y), radius, shade)
	# Winding worn-earth path through the clearing.
	var path_points := PackedVector2Array([
		Vector2(-20, 360), Vector2(125, 325), Vector2(265, 350),
		Vector2(405, 315), Vector2(560, 330), Vector2(710, 285),
		Vector2(980, 305), Vector2(980, 390), Vector2(720, 365),
		Vector2(560, 410), Vector2(390, 390), Vector2(245, 420),
		Vector2(100, 395), Vector2(-20, 430)
	])
	draw_colored_polygon(path_points, Color("#554b38"))
	for i in range(90):
		var x := float((i * 83 + 17) % 960)
		var y := float((i * 137 + 53) % 540)
		if (i % 4) != 0:
			draw_line(Vector2(x, y), Vector2(x + 3, y - 5), Color("#58734a"), 2.0)
		else:
			draw_circle(Vector2(x, y), 2.5, Color("#77805a"))
	# Ruined stones and old tree trunks at the clearing edges.
	for p in [Vector2(70, 145), Vector2(860, 135), Vector2(825, 455), Vector2(145, 470), Vector2(520, 95)]:
		draw_circle(p, 22, Color("#182923"))
		draw_circle(p + Vector2(-5, -4), 14, Color("#314637"))
		draw_rect(Rect2(p.x - 4, p.y + 10, 8, 22), Color("#59452f"))
	if notice_time > 0.0:
		draw_rect(Rect2(290, 92, 380, 38), Color(0.02, 0.04, 0.05, 0.75), true, 8)
		draw_string(ThemeDB.fallback_font, Vector2(305, 117), notice, HORIZONTAL_ALIGNMENT_LEFT, 350, 15, Color("#f6e8c7"))
