extends CharacterBody2D

var SPEED = 350.0
var damage = 1
var is_mouse = false

func _physics_process(delta: float) -> void:
	var collision = move_and_collide(Vector2.RIGHT * delta * SPEED) #transform.x потом
	if collision:
		var collider = collision.get_collider()
		if collider.is_in_group("player"):
			collider.take_damage(damage)
		queue_free()
		return
	if Input.is_action_just_pressed("mouse") and is_mouse and Globals.ability[2]:
		queue_free()

func _on_area_2d_mouse_entered() -> void:
	is_mouse = true

func _on_area_2d_mouse_exited() -> void:
	is_mouse = false
