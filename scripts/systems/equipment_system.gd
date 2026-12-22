extends RefCounted
class_name EquipmentSystem

var equipped := {
	"weapon": "rusty_sword",
	"armor": "leather_armor",
	"shield": ""
}

func equip(item_id: String) -> bool:
	var item := ItemCatalog.get_item(item_id)
	if item.is_empty():
		return false
	var slot: String = str(item.get("type", ""))
	if slot not in ["weapon", "armor", "shield"]:
		return false
	equipped[slot] = item_id
	return true

func get_total_damage() -> int:
	var item := ItemCatalog.get_item(str(equipped.weapon))
	return int(item.get("damage", 0))

func get_total_defense() -> int:
	var armor := ItemCatalog.get_item(str(equipped.armor))
	var shield := ItemCatalog.get_item(str(equipped.shield))
	return int(armor.get("defense", 0)) + int(shield.get("defense", 0))
