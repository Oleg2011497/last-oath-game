extends RefCounted
class_name KingdomSteward

var mode := "advisor"
var assigned_jobs := {"farmer": 0, "guard": 0, "lumberjack": 0, "miner": 0}

func assign_job(job: String, count: int, available_residents: int) -> bool:
	if not assigned_jobs.has(job) or count < 0:
		return false
	var total := count
	for key in assigned_jobs:
		if key != job:
			total += int(assigned_jobs[key])
	if total > available_residents:
		return false
	assigned_jobs[job] = count
	return true

func get_advice(kingdom: KingdomSystem) -> String:
	if kingdom.wood < 10:
		return "Нужно больше древесины для строительства."
	if kingdom.stone < 8:
		return "Стоит отправить жителей добывать камень."
	return "Запасы позволяют начать новое строительство."
