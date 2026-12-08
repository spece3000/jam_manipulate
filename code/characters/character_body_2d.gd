extends CharacterBody2D

@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0

@onready var TimerBattery = $Timer
@onready var anim = $AnimatedSprite2D

var health = 3

func _ready() -> void:
	add_to_group("player")
	Events.take_damage_hero.connect(take_damage)
	Events.get_batery.connect(get_batery)

func _physics_process(delta: float) -> void:
	if true:
		Globals.ability[0] = true
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor() and Globals.ability[0]:
		velocity.y = JUMP_VELOCITY
		anim.play("jump")
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
		if velocity.y == 0:
			anim.play("run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if velocity.y == 0:
			anim.play("idle")
	if direction == -1:
		$AnimatedSprite2D.flip_h = true
	elif direction == 1:
		$AnimatedSprite2D.flip_h = false
	if velocity.y > 0:
		anim.play("fall")
	
	if health <= 0:
		Globals.quanyity = 0
		get_tree().reload_current_scene()
	move_and_slide()

func take_damage(d):
	health -= d

func get_batery():
	TimerBattery.start()
	Globals.cooldown = 0.0
	Globals.ability.fill(true)

func _on_timer_timeout() -> void:
	Events.end_batery.emit()
	Globals.cooldown = 2.0
	Globals.ability.fill(false)
