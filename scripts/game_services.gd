extends Node
class_name GameServices

var state := GameState.new()
var inventory := InventorySystem.new()
var quests := QuestSystem.new()
var kingdom := KingdomSystem.new()
var equipment := EquipmentSystem.new()
var crafting := CraftingSystem.new()
var seasons := SeasonSystem.new()
var progression := ClassProgression.new()
var combat := CombatSystem.new()
var save_system: SaveSystem
var merchant := MerchantSystem.new()
var steward := KingdomSteward.new()
var dialogue := DialogueSystem.new()

func _ready() -> void:
	save_system = SaveSystem.new()
	add_child(combat)
	quests.add_quest("first_hunt", "Очистить окрестности от мертвецов", 8)
	inventory.add_item("healing_potion", "Малое зелье лечения", 2)

func record_undead_defeat() -> void:
	state.defeated_undead += 1
	state.add_experience(20)
	quests.advance("first_hunt")
