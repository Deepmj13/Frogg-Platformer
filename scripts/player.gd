extends CharacterBody2D


const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const DECELERATION = 1000.0

@onready var anim = get_node("AnimationPlayer")
@onready var jump_sound = $Jump_sound
@onready var fall_sound = $Fall_sound
@onready var running_sound = $Running_sound

var spawn_position: Vector2

func _ready() -> void:
	spawn_position = global_position

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and (is_on_floor() or is_on_wall()):
		velocity.y = JUMP_VELOCITY
		anim.play("jump")

	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
		if is_on_floor() and velocity.y == 0:
			anim.play("run")
			if not running_sound.playing:
				running_sound.play()
		else:
			running_sound.stop()
		$AnimatedSprite2D.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, DECELERATION * delta)
		if is_on_floor() and velocity.y == 0:
			anim.play("idle")
		running_sound.stop()

	if not is_on_floor() and velocity.y > 0:
		if not fall_sound.playing:
			fall_sound.play()
		anim.play("fall")

	var was_ascending := velocity.y < 0
	move_and_slide()
	if was_ascending and is_on_ceiling():
		velocity.y = 0
		jump_sound.play()

func _on_pause_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Main_menu.tscn")

func die() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	running_sound.stop()
	anim.play("idle")
