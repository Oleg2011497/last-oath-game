extends RefCounted
class_name CraftingSystem

const RECIPES := {
	"iron_sword": {"name": "Железный меч", "cost": {"iron_ore": 3, "wood": 1}},
	"wooden_shield": {"name": "Деревянный щит", "cost": {"wood": 5}},
	"healing_potion": {"name": "Зелье лечения", "cost": {"herb": 3, "wood": 1}}
}

func can_craft(recipe_id: String, resources: Dictionary) -> bool:
	if not RECIPES.has(recipe_id):
		return false
	for resource in RECIPES[recipe_id].cost:
		if int(resources.get(resource, 0)) < int(RECIPES[recipe_id].cost[resource]):
			return false
	return true

func craft(recipe_id: String, resources: Dictionary) -> Dictionary:
	if not can_craft(recipe_id, resources):
		return {}
	for resource in RECIPES[recipe_id].cost:
		resources[resource] = int(resources.get(resource, 0)) - int(RECIPES[recipe_id].cost[resource])
	return {"id": recipe_id, "name": RECIPES[recipe_id].name, "amount": 1}
