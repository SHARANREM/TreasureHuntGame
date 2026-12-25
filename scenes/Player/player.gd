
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
var stair_route = null

@export_category("Stats")
@export var speed: int = 400

var state: State = State.IDLE
var move_direction: Vector2 = Vector2.ZERO
var attack_counter: int = 0
var facing_right: bool = true
var climbing_stairs: bool = false
var stair_direction: int = 0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	animated_sprite.animation_finished.connect(_on_animation_finished)
	animated_sprite.play("idle")


func _physics_process(delta: float) -> void:
	read_movement_input()
	animation_loop()
	movement_loop()


# INPUT
func read_movement_input() -> void:
	move_direction.x = int(Input.is_action_pressed("right")) - int(Input.is_action_pressed("left"))
	move_direction.y = int(Input.is_action_pressed("down")) - int(Input.is_action_pressed("up"))


# MOVEMENT
func movement_loop() -> void:
	#print(self.y_sort_enabled)
	#print(self.z_index)
	if move_direction.x > 0:
		facing_right = true
	elif move_direction.x < 0:
		facing_right = false

	animated_sprite.flip_h = not facing_right

	if state == State.GUARD or state == State.DEAD:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	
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

		if Input.is_action_pressed("attack") and not Input.is_action_pressed("guard"):
			start_attack()

		else:
			if move_direction == Vector2.ZERO:
				change_state(State.IDLE, "idle")
			else:
				change_state(State.RUN, "run")


# ANIMATION STATE MACHINE
func animation_loop() -> void:

	if state == State.DEAD or state == State.SPAWN:
		return

	if Input.is_action_pressed("guard"):
		change_state(State.GUARD, "guard")
		return

	if state == State.ATTACK1 or state == State.ATTACK2:
		return

	if Input.is_action_just_pressed("attack") or (state == State.GUARD and Input.is_action_pressed("attack")):
		start_attack()
		return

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
