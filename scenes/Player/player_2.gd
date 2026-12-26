
extends CharacterBody2D

enum State {
	IDLE,
	RUN,
	TALK
}

enum Floor {
	LOWER,
	UPPER
}

var current_floor: Floor = Floor.LOWER
var stair_route = null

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
	read_movement_input()
	movement_loop()
	animation_loop()


# INPUT
func read_movement_input() -> void:
	move_direction.x = int(Input.is_action_pressed("hright")) - int(Input.is_action_pressed("hleft"))
	move_direction.y = int(Input.is_action_pressed("hdown")) - int(Input.is_action_pressed("hup"))


# MOVEMENT
func movement_loop() -> void:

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
		move_and_slide()
		return

	# Normal movement
	var final_velocity = move_direction.normalized() * speed
	if is_instance_valid(stair_route):
		final_velocity = stair_route.walk_velocity(global_position, move_direction, speed)

	velocity = final_velocity
	move_and_slide()
	if is_instance_valid(stair_route):
		stair_route.update_floor(self)


# CHANGE STATE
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


# Shared stair route interface
func enter_stair_route(route: Area2D) -> void:
	if not is_instance_valid(stair_route) and route.can_enter(global_position, current_floor):
		stair_route = route

func leave_stair_route(route: Area2D) -> void:
	if stair_route == route:
		stair_route = null

func set_stair_floor(floor_value: int) -> void:
	if current_floor == floor_value:
		return
	current_floor = floor_value as Floor
	set_collision_mask_value(1, current_floor == Floor.LOWER)
	set_collision_mask_value(2, current_floor == Floor.UPPER)
	z_index = 1 if current_floor == Floor.LOWER else 3
