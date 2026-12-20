
extends CharacterBody2D

enum State {
	IDLE,
	RUN,
	TALK
}

@export_category("Stats")
@export var speed: int = 400

var state: State = State.IDLE
var move_direction: Vector2 = Vector2.ZERO
var facing_right: bool = true

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	animated_sprite.animation_finished.connect(_on_animation_finished)
	animated_sprite.play("idle")


func _physics_process(delta: float) -> void:
	movement_loop()
	animation_loop()


# MOVEMENT
func movement_loop() -> void:

	move_direction.x = int(Input.is_action_pressed("hright")) - int(Input.is_action_pressed("hleft"))
	move_direction.y = int(Input.is_action_pressed("hdown")) - int(Input.is_action_pressed("hup"))

	# Remember facing direction
	if move_direction.x > 0:
		facing_right = true
	elif move_direction.x < 0:
		facing_right = false

	# Flip sprite
	animated_sprite.flip_h = not facing_right

	# Cannot move while talking
	if state == State.TALK:
		velocity = Vector2.ZERO
	else:
		velocity = move_direction.normalized() * speed

	move_and_slide()


# CHANGE STATE AND PLAY ANIMATION
func change_state(new_state: State, animation_name: String) -> void:

	if state == new_state:
		return

	state = new_state
	animated_sprite.play(animation_name)


# ANIMATION FINISHED
func _on_animation_finished() -> void:

	if state == State.TALK:

		if move_direction == Vector2.ZERO:
			change_state(State.IDLE, "idle")
		else:
			change_state(State.RUN, "run")


# ANIMATION STATE MACHINE
func animation_loop() -> void:

	# Don't interrupt the talk animation
	if state == State.TALK:
		return

	# Start talking
	if Input.is_action_just_pressed("chat"):
		change_state(State.TALK, "talk")
		return

	# MOVEMENT
	if move_direction == Vector2.ZERO:
		change_state(State.IDLE, "idle")
	else:
		change_state(State.RUN, "run")
