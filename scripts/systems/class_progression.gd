extends RefCounted
class_name ClassProgression

var active_class := "Рыцарь"
var level := 1
var unspent_points := 0
var stats := {"health": 100, "attack": 10, "defense": 5, "agility": 5, "magic": 0, "stamina": 50}
var class_stone_used := false

func level_up() -> void:
	level += 1
	unspent_points += 3

func spend_point(stat_name: String) -> bool:
	if unspent_points <= 0 or not stats.has(stat_name):
		return false
	stats[stat_name] += 1
	unspent_points -= 1
	return true

func use_class_stone(new_class: String) -> bool:
	if class_stone_used or not ClassCatalog.CLASSES.has(new_class):
		return false
	if new_class == active_class:
		return false
	active_class = new_class
	class_stone_used = true
	return true
