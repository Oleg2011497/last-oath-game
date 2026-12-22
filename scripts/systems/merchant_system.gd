extends RefCounted
class_name MerchantSystem

func buy(state: GameState, inventory: InventorySystem, item_id: String, amount := 1) -> bool:
	var item := ItemCatalog.get_item(item_id)
	if item.is_empty() or amount <= 0:
		return false
	var total := int(item.get("price", 0)) * amount
	if state.gold < total:
		return false
	state.gold -= total
	inventory.add_item(item_id, str(item.name), amount)
	return true

func sell(state: GameState, inventory: InventorySystem, item_id: String, amount := 1) -> bool:
	if amount <= 0 or inventory.count_item(item_id) < amount:
		return false
	var item := ItemCatalog.get_item(item_id)
	if item.is_empty() or not inventory.remove_item(item_id, amount):
		return false
	state.add_gold(maxi(1, int(item.get("price", 1)) / 2) * amount)
	return true
