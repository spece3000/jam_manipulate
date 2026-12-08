extends RigidBody2D

@onready var area = $Area2D

var is_mouse = false
var is_dragging = false
var is_craft = false

var last_mouse_position: Vector2
var mouse_velocity: Vector2 = Vector2.ZERO

@export var max_throw_speed: float = 2000.0
@export var throw_multiplier: float = 1.0

@export var lives = 2
@export var damage = 1
@export var name_obj = "wood"

func _ready() -> void:
	add_to_group("obj")

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("mouse") and is_mouse and Globals.quanyity == 1 and Globals.can_pickup():
		is_dragging = true
		freeze = true
		last_mouse_position = get_global_mouse_position()

	if is_dragging:
		var current_mouse := get_global_mouse_position()
		mouse_velocity = (current_mouse - last_mouse_position) / delta
		last_mouse_position = current_mouse
		global_position = current_mouse
		if Globals.ability[1]:
			is_craft = true

	if Input.is_action_just_released("mouse") and is_dragging:
		Globals.start_pickup_cooldown()
		is_dragging = false
		freeze = false
		is_craft = false
		set_collision_layer_value(3, false)
		set_collision_layer_value(6, true)
		if !can_punching():
			set_collision_mask_value(4, true)
		area.set_collision_mask_value(4, true)
		area.set_collision_layer_value(6, true)
		var throw_velocity = mouse_velocity * throw_multiplier
		if throw_velocity.length() > max_throw_speed:
			throw_velocity = throw_velocity.normalized() * max_throw_speed
		linear_velocity = throw_velocity
		mouse_velocity = Vector2.ZERO
	
	if lives <= 0:
		queue_free()

func _on_area_2d_mouse_entered() -> void:
	Globals.quanyity += 1
	is_mouse = true

func _on_area_2d_mouse_exited() -> void:
	Globals.quanyity = max(Globals.quanyity - 1, 0)
	is_mouse = false

func _exit_tree() -> void:
	if is_mouse:
		Globals.quanyity = max(Globals.quanyity - 1, 0)
		is_mouse = false

func can_punching() -> bool:
	return false

func can_stop() -> bool:
	return false

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == self or body == owner:
		return
	if body.is_in_group("ground") and !can_stop():
		call_deferred("set_collision_layer_value", 3, true)
		call_deferred("set_collision_layer_value", 6, false)
		call_deferred("set_collision_mask_value", 4, false)
		area.call_deferred("set_collision_mask_value", 4, false)
		area.call_deferred("set_collision_layer_value", 6, false)
		return
	if body.is_in_group("obj") and is_craft:
		craft_menager(body)
		return
	if body.is_in_group("enemies"):
		Events.take_damage_robot.emit(damage, body)
		lives -= 1

func craft_menager(body):
	if body.name_obj == "wood" and self.name_obj == "wood":
		var obj = load("res://scene/environment/wood_circle.tscn").instantiate()
		craft(obj, body)
	elif body.name_obj == "stone" and self.name_obj == "stone":
		var obj = load("res://scene/environment/big_stone.tscn").instantiate()
		craft(obj, body)
	elif body.name_obj == "metall" and self.name_obj == "metall":
		var obj = load("res://scene/environment/anvil.tscn").instantiate()
		craft(obj, body)
	elif body.name_obj == "metall" and self.name_obj == "wood" or body.name_obj == "wood" and self.name_obj == "metall":
		var obj = load("res://scene/environment/rail.tscn").instantiate()
		craft(obj, body)
	elif body.name_obj == "metall" and self.name_obj == "stone" or body.name_obj == "stone" and self.name_obj == "metall":
		var obj = load("res://scene/environment/metall_circle.tscn").instantiate()
		craft(obj, body)
	elif body.name_obj == "wood" and self.name_obj == "stone" or body.name_obj == "stone" and self.name_obj == "wood":
		var obj = load("res://scene/environment/spear.tscn").instantiate()
		craft(obj, body)
	else:
		print("no")

func craft(obj, body):
	obj.global_position = global_position
	add_sibling(obj)
	body.queue_free()
	queue_free()
