extends RefCounted
class_name NPCSystem

const NPCS := {
	"aldric": {
		"name": "Альдрик", "role": "Управляющий",
		"dialogue": "Я позабочусь о поселении, пока ты странствуешь."
	},
	"blacksmith": {
		"name": "Брон", "role": "Кузнец",
		"dialogue": "Принеси руду и уголь — укреплю твоё оружие."
	},
	"merchant": {
		"name": "Мира", "role": "Торговка",
		"dialogue": "У меня найдётся припас для долгой дороги."
	},
	"herbalist": {
		"name": "Элина", "role": "Травница",
		"dialogue": "Лекарственные травы растут у старых ручьёв."
	}
}

static func get_npc(npc_id: String) -> Dictionary:
	return NPCS.get(npc_id, {}).duplicate(true)
