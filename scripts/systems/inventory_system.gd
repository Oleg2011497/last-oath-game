extends RefCounted
class_name InventorySystem

var items: Array[Dictionary] = []

func add_item(item_id: String, title: String, amount := 1) -> void:
	for item in items:
		if item.id == item_id:
			item.amount += amount
			return
	items.append({"id": item_id, "title": title, "amount": amount})

func remove_item(item_id: String, amount := 1) -> bool:
	for index in range(items.size()):
		if items[index].id == item_id and items[index].amount >= amount:
			items[index].amount -= amount
			if items[index].amount <= 0:
				items.remove_at(index)
			return true
	return false

func count_item(item_id: String) -> int:
	for item in items:
		if item.id == item_id:
			return item.amount
	return 0
