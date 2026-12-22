extends RefCounted
class_name GameState

var player_name := "Эдран"
var player_class := "Рыцарь"
var level := 1
var experience := 0
var gold := 12
var magic_stones := 0
var health := 100
var max_health := 100
var mana := 40
var max_mana := 40
var current_region := "Зелёные земли"
var current_chapter := 1
var defeated_undead := 0
var inventory: Array[Dictionary] = []
var completed_quests: Array[String] = []

func add_gold(amount: int) -> void:
	gold = maxi(0, gold + amount)

func add_experience(amount: int) -> void:
	experience += maxi(0, amount)
	while experience >= level * 100:
		experience -= level * 100
		level += 1
		max_health += 10
		health = max_health
