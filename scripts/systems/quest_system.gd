extends RefCounted
class_name QuestSystem

signal quest_updated(quest_id: String, progress: int, goal: int)
signal quest_completed(quest_id: String)

var quests: Dictionary = {}

func add_quest(id: String, title: String, goal: int) -> void:
	quests[id] = {"title": title, "progress": 0, "goal": maxi(1, goal), "completed": false}
	quest_updated.emit(id, 0, maxi(1, goal))

func advance(id: String, amount := 1) -> void:
	if not quests.has(id) or quests[id].completed:
		return
	quests[id].progress = mini(quests[id].goal, quests[id].progress + amount)
	quest_updated.emit(id, quests[id].progress, quests[id].goal)
	if quests[id].progress >= quests[id].goal:
		quests[id].completed = true
		quest_completed.emit(id)
