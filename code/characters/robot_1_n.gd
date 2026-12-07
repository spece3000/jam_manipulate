extends CharacterBody2D

@onready var area = $Area2D

@export var lives = 3
@export var damage = 1
@export var max_throw_speed: float = 2000.0
@export var throw_multiplier: float = 1.0

var is_mouse = false
var is_dragging = false
var was_thrown = false
var has_left_ground = false

var last_mouse_position: Vector2
var mouse_velocity: Vector2 = Vector2.ZERO

const DAMAGE_COOLDOWN := 0.5
var damage_cooldown_left := 0.0

func _ready() -> void:
	add_to_group("enemies")
	Events.take_damage_robot.connect(take_damage)
	Events.end_batery.connect(end_battery)

func _physics_process(delta: float) -> void:
	if is_dragging:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta
		
	move_and_slide()

	if was_thrown:
		if not is_on_floor():
			has_left_ground = true
		elif has_left_ground:
			land()

func _process(delta: float) -> void:
	if damage_cooldown_left > 0.0:
		damage_cooldown_left -= delta

	if lives <= 0:
		queue_free()
		return

	if not Globals.ability[3]:
		return

	if Input.is_action_just_pressed("mouse") and is_mouse and Globals.quanyity == 1 and Globals.can_pickup():
		is_dragging = true
		was_thrown = false
		velocity = Vector2.ZERO
		Globals.start_pickup_cooldown()
		last_mouse_position = get_global_mouse_position()

	if is_dragging:
		var current_mouse := get_global_mouse_position()
		mouse_velocity = (current_mouse - last_mouse_position) / delta
		last_mouse_position = current_mouse
		global_position = current_mouse

	if Input.is_action_just_released("mouse") and is_dragging:
		is_dragging = false
		was_thrown = true
		has_left_ground = false
		
		set_collision_layer_value(3, false)
		set_collision_layer_value(6, true)
		set_collision_mask_value(3, true)
		set_collision_mask_value(4, true)
		
		area.set_collision_mask_value(3, true)
		area.set_collision_mask_value(4, true)
		area.set_collision_layer_value(6, true)
		
		var throw_velocity = mouse_velocity * throw_multiplier
		if throw_velocity.length() > max_throw_speed:
			throw_velocity = throw_velocity.normalized() * max_throw_speed
		velocity = throw_velocity
		mouse_velocity = Vector2.ZERO

func land() -> void:
	was_thrown = false
	velocity.x = 0
	
	set_collision_layer_value(3, true)
	set_collision_layer_value(6, false)
	set_collision_mask_value(3, false)
	set_collision_mask_value(4, false)
	
	area.set_collision_mask_value(3, false)
	area.set_collision_mask_value(4, false)
	area.set_collision_layer_value(6, false)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == self or body == owner:
		return
	if damage_cooldown_left > 0.0:
		return
	if not body is CollisionObject2D:
		return

	if body.get_collision_layer_value(2):
		damage_cooldown_left = DAMAGE_COOLDOWN
		Events.take_damage_hero.emit(damage)
		lives -= 1
		return

	if body.is_in_group("enemies"):
		damage_cooldown_left = DAMAGE_COOLDOWN
		if body.has_method("take_damage"):
			body.take_damage(damage, body)
			lives -= damage

func take_damage(damage_obj, target) -> void:
	if target == self:
		lives -= damage_obj

func _on_area_2d_mouse_entered() -> void:
	if Globals.ability[3]:
		Globals.quanyity += 1
		is_mouse = true

func _on_area_2d_mouse_exited() -> void:
	if is_mouse:
		Globals.quanyity = max(Globals.quanyity - 1, 0)
		is_mouse = false

func _exit_tree() -> void:
	if is_mouse:
		Globals.quanyity = max(Globals.quanyity - 1, 0)
		is_mouse = false

func end_battery() -> void:
	if is_dragging:
		is_dragging = false
		mouse_velocity = Vector2.ZERO
		was_thrown = false
		has_left_ground = false

		set_collision_layer_value(3, true)
		set_collision_layer_value(6, false)
		set_collision_mask_value(3, false)
		set_collision_mask_value(4, false)
		
		area.set_collision_mask_value(3, false)
		area.set_collision_mask_value(4, false)
		area.set_collision_layer_value(6, false)
