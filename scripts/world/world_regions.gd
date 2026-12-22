extends RefCounted
class_name WorldRegions

const REGIONS := {
	"Зелёные земли": {"level": 1, "weather": ["Ясно", "Дождь"], "danger": 1},
	"Гнилые болота": {"level": 5, "weather": ["Туман", "Дождь"], "danger": 3},
	"Северные горы": {"level": 10, "weather": ["Снег", "Метель"], "danger": 4},
	"Пепельные пустоши": {"level": 15, "weather": ["Пепельный ветер"], "danger": 5},
	"Павшая столица": {"level": 20, "weather": ["Туман", "Пепел"], "danger": 5},
	"Драконьи владения": {"level": 25, "weather": ["Жар", "Пепельный шторм"], "danger": 6}
}

static func get_region(region_name: String) -> Dictionary:
	return REGIONS.get(region_name, {})
