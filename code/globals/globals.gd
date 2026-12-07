extends Node

var quanyity = 0
var ability = [false, false, false, false]
# 0 прыжок 1 притягивание пуль 2 крафт 3 притягивание врагов

var pickup_cooldown = 0.0
var cooldown = 2.0

func _process(delta: float) -> void:
	if pickup_cooldown > 0.0:
		pickup_cooldown -= delta

func can_pickup():
	return pickup_cooldown <= 0.0

func start_pickup_cooldown() -> void:
	pickup_cooldown = cooldown
