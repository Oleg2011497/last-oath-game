extends RefCounted
class_name DungeonCatalog

const DUNGEONS := {
	"abandoned_forge": {
		"name": "Заброшенная кузня", "recommended_level": 4,
		"boss": "Железный голем", "rewards": ["iron_ore", "forge_blueprint"]
	},
	"cursed_crypt": {
		"name": "Склеп проклятых", "recommended_level": 7,
		"boss": "Король мертвецов", "rewards": ["magic_stone", "ancient_armor"]
	},
	"forgotten_mines": {
		"name": "Забытые шахты", "recommended_level": 10,
		"boss": "Пещерный исполин", "rewards": ["iron_ore", "mithril_fragment"]
	},
	"dragons_lair": {
		"name": "Логово дракона", "recommended_level": 20,
		"boss": "Пепельный дракон", "rewards": ["dragon_scale", "legendary_weapon"]
	}
}

static func get_dungeon(dungeon_id: String) -> Dictionary:
	return DUNGEONS.get(dungeon_id, {}).duplicate(true)
