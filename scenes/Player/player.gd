extends CharacterBody2D

enum State {
	IDLE,
	RUN,
	ATTACK1,
	ATTACK2,
	DEAD,
	SPAWN,
	GUARD
}
enum Floor {
	LOWER,
	UPPER
}

var current_floor: Floor = Floor.LOWER

@export_category("Stats")
@export var speed: int = 400

var state: State = State.IDLE
var move_direction: Vector2 = Vector2.ZERO
var attack_counter: int = 0
var facing_right: bool = true

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var upper_floor = $"../plateau"
func _ready() -> void:
	animated_sprite.animation_finished.connect(_on_animation_finished)
	animated_sprite.play("idle")


func _physics_process(delta: float) -> void:
	animation_loop()
	movement_loop()
	
# MOVEMENT
func movement_loop() -> void:

	move_direction.x = int(Input.is_action_pressed("right")) - int(Input.is_action_pressed("left"))
	move_direction.y = int(Input.is_action_pressed("down")) - int(Input.is_action_pressed("up"))

	# Remember facing direction
	if move_direction.x > 0:
		facing_right = true
	elif move_direction.x < 0:
		facing_right = false

	# Flip sprite
	animated_sprite.flip_h = not facing_right

	# Cannot move while guarding or dead
	if state == State.GUARD or state == State.DEAD:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	velocity = move_direction.normalized() * speed
	move_and_slide()

# CHANGE STATE AND PLAY ANIMATION
func change_state(new_state: State, animation_name: String) -> void:

	if state == new_state:
		return

	state = new_state
	animated_sprite.play(animation_name)
	
# ATTACK SYSTEM
func start_attack() -> void:

	attack_counter += 1

	if attack_counter % 2 == 1:
		change_state(State.ATTACK1, "attack1")
	else:
		change_state(State.ATTACK2, "attack2")
		
# ANIMATION FINISHED
func _on_animation_finished() -> void:

	if state == State.ATTACK1 or state == State.ATTACK2:

		# Continue combo while attack is held
		if Input.is_action_pressed("attack") and not Input.is_action_pressed("guard"):
			start_attack()

		# Otherwise return to movement
		else:
			if move_direction == Vector2.ZERO:
				change_state(State.IDLE, "idle")
			else:
				change_state(State.RUN, "run")
				
# ANIMATION STATE MACHINE
func animation_loop() -> void:

	# Dead and spawn states are protected
	if state == State.DEAD or state == State.SPAWN:
		return

	# GUARD has highest priority
	if Input.is_action_pressed("guard"):
		change_state(State.GUARD, "guard")
		return

	# Don't interrupt an ongoing attack
	if state == State.ATTACK1 or state == State.ATTACK2:
		return

	# Start attack
	if Input.is_action_just_pressed("attack") or (state == State.GUARD and Input.is_action_pressed("attack")):
		start_attack()
		return

	# MOVEMENT
	if move_direction == Vector2.ZERO:
		change_state(State.IDLE, "idle")
	else:
		change_state(State.RUN, "run")
		
func enter_upper_floor():
	current_floor = Floor.UPPER
	upper_floor.y_sort_enabled = false
	set_collision_mask_value(1, false)
	set_collision_mask_value(2, true)


func enter_lower_floor():
	current_floor = Floor.LOWER
	upper_floor.y_sort_enabled = true
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, false)
	
	
func _on_area_2d_body_entered(body: Node2D) -> void:

	if body == self and current_floor == Floor.LOWER:
		enter_upper_floor()
		print("Entered Upper Floor")
	else:
		enter_lower_floor()
		print("In Lower Floor")
