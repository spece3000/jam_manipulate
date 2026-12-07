extends RigidBody2D

@onready var area = $Area2D

var is_mouse = false
var is_dragging = false

var last_mouse_position: Vector2
var mouse_velocity: Vector2 = Vector2.ZERO

@export var max_throw_speed: float = 2000.0
@export var throw_multiplier: float = 1.0

@export var lives = 2
@export var damage = 1

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("mouse") and is_mouse and Globals.quanyity == 1 and Globals.can_pickup():
		is_dragging = true
		freeze = true
		Globals.start_pickup_cooldown()
		last_mouse_position = get_global_mouse_position()

	if is_dragging:
		var current_mouse := get_global_mouse_position()
		mouse_velocity = (current_mouse - last_mouse_position) / delta
		last_mouse_position = current_mouse
		global_position = current_mouse

	if Input.is_action_just_released("mouse") and is_dragging:
		is_dragging = false
		freeze = false
		set_collision_layer_value(3, false)
		set_collision_layer_value(6, true)
		set_collision_mask_value(4, true)
		area.set_collision_mask_value(4, true)
		area.set_collision_layer_value(6, true)
		var throw_velocity = mouse_velocity * throw_multiplier
		if throw_velocity.length() > max_throw_speed:
			throw_velocity = throw_velocity.normalized() * max_throw_speed
		linear_velocity = throw_velocity
		mouse_velocity = Vector2.ZERO
	
	if lives <= 0:
		Globals.quanyity = 0
		queue_free()

func _on_area_2d_mouse_entered() -> void:
	Globals.quanyity += 1
	is_mouse = true

func _on_area_2d_mouse_exited() -> void:
	Globals.quanyity = max(Globals.quanyity - 1, 0)
	is_mouse = false

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("ground"):
		set_collision_layer_value(3, true)
		set_collision_layer_value(6, false)
		set_collision_mask_value(4, false)
		area.set_collision_mask_value(4, false)
		area.set_collision_layer_value(6, false)
		return
	Events.take_damage_robot.emit(damage, body)
	lives -= 1
