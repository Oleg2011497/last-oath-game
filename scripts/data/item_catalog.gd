extends RefCounted
class_name ItemCatalog

const ITEMS := {
	"rusty_sword": {"name": "Ржавый меч", "type": "weapon", "damage": 4, "price": 8},
	"oak_bow": {"name": "Дубовый лук", "type": "weapon", "damage": 3, "price": 10},
	"iron_axe": {"name": "Железный топор", "type": "weapon", "damage": 7, "price": 22},
	"apprentice_staff": {"name": "Посох ученика", "type": "weapon", "damage": 3, "magic": 5, "price": 18},
	"wooden_shield": {"name": "Деревянный щит", "type": "shield", "defense": 3, "price": 12},
	"leather_armor": {"name": "Кожаная броня", "type": "armor", "defense": 2, "price": 15},
	"healing_potion": {"name": "Малое зелье лечения", "type": "consumable", "heal": 35, "price": 12},
	"mana_potion": {"name": "Малое зелье маны", "type": "consumable", "mana": 25, "price": 12},
	"wood": {"name": "Древесина", "type": "resource", "price": 2},
	"iron_ore": {"name": "Железная руда", "type": "resource", "price": 4}
}

static func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {}).duplicate(true)
