extends RefCounted
class_name ClassCatalog

const CLASSES := {
	"Рыцарь": {
		"health_bonus": 15, "defense_bonus": 20, "speed_bonus": 0,
		"physical_bonus": 0, "magic_bonus": 0, "crit_bonus": 0,
		"resource_bonus": 0, "skill": "Стальная стена",
		"description": "Крепкий защитник, выдерживающий тяжёлые удары."
	},
	"Маг": {
		"health_bonus": 0, "defense_bonus": 0, "speed_bonus": 0,
		"physical_bonus": 0, "magic_bonus": 15, "crit_bonus": 0,
		"resource_bonus": 25, "skill": "Чародейский импульс",
		"description": "Мастер разрушительной магии и контроля."
	},
	"Разбойник": {
		"health_bonus": 0, "defense_bonus": 0, "speed_bonus": 20,
		"physical_bonus": 0, "magic_bonus": 0, "crit_bonus": 15,
		"resource_bonus": 0, "skill": "Теневой шаг",
		"description": "Быстрый боец, полагающийся на ловкость и критические удары."
	},
	"Воин": {
		"health_bonus": 0, "defense_bonus": 0, "speed_bonus": 0,
		"physical_bonus": 20, "magic_bonus": 0, "crit_bonus": 0,
		"resource_bonus": 15, "skill": "Ярость берсерка",
		"description": "Сильный ближний боец с мощными атаками."
	},
	"Лучник": {
		"health_bonus": 0, "defense_bonus": 0, "speed_bonus": 0,
		"physical_bonus": 0, "magic_bonus": 0, "crit_bonus": 0,
		"resource_bonus": 0, "skill": "Точный выстрел",
		"description": "Меткий стрелок, эффективный на расстоянии."
	}
}

static func get_class_data(class_name: String) -> Dictionary:
	return CLASSES.get(class_name, CLASSES["Рыцарь"]).duplicate(true)

static func get_class_names() -> Array:
	return CLASSES.keys()
