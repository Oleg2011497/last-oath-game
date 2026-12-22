extends RefCounted
class_name KingdomSystem

signal resources_changed
signal building_started(building_id: String)

var wood := 0
var stone := 0
var iron_ore := 0
var residents := 0
var buildings: Dictionary = {}

const BUILD_COSTS := {
	"house": {"wood": 10, "stone": 4},
	"forge": {"wood": 12, "stone": 8, "iron_ore": 3},
	"watchtower": {"wood": 8, "stone": 12}
}

func add_resource(resource: String, amount: int) -> void:
	if resource in ["wood", "stone", "iron_ore"]:
		set(resource, maxi(0, int(get(resource)) + amount))
		resources_changed.emit()

func can_build(building_id: String) -> bool:
	if not BUILD_COSTS.has(building_id):
		return false
	for resource in BUILD_COSTS[building_id]:
		if int(get(resource)) < BUILD_COSTS[building_id][resource]:
			return false
	return true

func build(building_id: String) -> bool:
	if not can_build(building_id):
		return false
	for resource in BUILD_COSTS[building_id]:
		set(resource, int(get(resource)) - BUILD_COSTS[building_id][resource])
	buildings[building_id] = int(buildings.get(building_id, 0)) + 1
	building_started.emit(building_id)
	resources_changed.emit()
	return true
