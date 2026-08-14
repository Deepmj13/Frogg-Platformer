extends CharacterBody2D


const SPEED = 200.0
const JUMP_VELOCITY = -400.0

@onready var  anim = get_node("AnimationPlayer")
@onready var JumpSound = $Jump_sound
@onready var FallSound = $Fall_sound
@onready var Running = $Running_sound

func _ready():
	#anim.play("idle")
	pass
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY 
		if velocity.y != -400.0 and velocity.y < 0:
			JumpSound.play()
		anim.play("jump")

	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
		if velocity.y == 0:
			anim.play("run")
			Running.play()
		if direction == -1:
			get_node("AnimatedSprite2D").flip_h = true
		else:
			get_node("AnimatedSprite2D").flip_h = false
			
			
	else:
		velocity.x = move_toward(velocity.x, 0, 200)
		if velocity.y == 0:
			anim.play("idle")
	
	if not is_on_floor() and velocity.y > 0:
		FallSound.play()
		anim.play("fall")


	move_and_slide()
	#if (is_on_ceiling() or is_on_wall()) and velocity.y < 0:
		#velocity.y = 0
		#JumpSound.stop()
		#JumpSound.play()
