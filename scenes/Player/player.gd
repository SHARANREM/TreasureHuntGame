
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
@export var tileMap: TileMapLayer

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

	if "stair" in get_tile_name():

		var stair_axis = Vector2(1, -1).normalized()
		var input_direction = move_direction.normalized()
		var climb_input = input_direction.dot(stair_axis)

		if climb_input > 0.1:
			final_velocity = stair_axis * speed
		elif climb_input < -0.1:
			final_velocity = -stair_axis * speed
		else:
			final_velocity = Vector2.ZERO

	velocity = final_velocity
	move_and_slide()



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


# FLOOR TRANSITIONS
func _on_stairs_top_body_entered(body: Node2D) -> void:

	if body != self:
		return

	current_floor = Floor.UPPER
	set_collision_mask_value(1, false)
	set_collision_mask_value(2, true)
	z_index = 2


func _on_stairs_bottom_body_entered(body: Node2D) -> void:

	if body != self:
		return

	current_floor = Floor.LOWER
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, false)
	z_index = 1


# TILE DETECTION
func get_tile_name() -> String:

	if tileMap == null:
		return ""

	var search_position = global_position + Vector2(0, 10)
	var tile_position = tileMap.local_to_map(tileMap.to_local(search_position))
	var tile_data = tileMap.get_cell_tile_data(tile_position)

	if tile_data:
		return str(tile_data.get_custom_data("tileName"))

	return ""
