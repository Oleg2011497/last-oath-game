extends Node
class_name CombatSystem

signal hit_landed(target: Node, damage: int)
signal target_defeated(target: Node)

var attack_cooldown := 0.0
var attack_interval := 0.42
var base_damage := 1

func _process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)

func can_attack() -> bool:
	return attack_cooldown <= 0.0

func attack(attacker: Node2D, targets: Array, range_value := 92.0) -> bool:
	if not can_attack():
		return false
	attack_cooldown = attack_interval
	for target in targets:
		if is_instance_valid(target) and target is Node2D:
			if attacker.global_position.distance_to(target.global_position) <= range_value:
				if target.has_method("take_damage"):
					target.take_damage(base_damage)
					hit_landed.emit(target, base_damage)
					if "health" in target and target.health <= 0:
						target_defeated.emit(target)
				return true
	return false
