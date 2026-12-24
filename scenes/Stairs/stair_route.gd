extends Area2D

## Place the scene at the bottom landing. Set this to top minus bottom.
@export var top_offset := Vector2(41, -41)
@export_range(12.0, 128.0) var corridor_width := 28.0
@export_range(4.0, 48.0) var landing_padding := 16.0

func _ready() -> void:
	if top_offset.length() < 1.0:
		push_warning("Stair route needs distinct bottom and top positions.")
		monitoring = false
		return
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(top_offset.length() + landing_padding * 2.0, corridor_width)
	var collider: CollisionShape2D = $CollisionShape2D
	collider.shape = rectangle
	collider.position = top_offset * 0.5
	collider.rotation = top_offset.angle()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func axis() -> Vector2:
	return (to_global(top_offset) - global_position).normalized()

func progress(point: Vector2) -> float:
	var segment := to_global(top_offset) - global_position
	return (point - global_position).dot(segment) / segment.length_squared()

func can_enter(point: Vector2, floor_value: int) -> bool:
	var t := progress(point)
	var margin := landing_padding / maxf(top_offset.length(), 1.0)
	return (floor_value == 0 and t <= margin) or (floor_value == 1 and t >= 1.0 - margin)

func walk_velocity(point: Vector2, input_direction: Vector2, speed: float) -> Vector2:
	var t := progress(point)
	var along := input_direction.normalized().dot(axis())
	# Allow free movement out of either landing.
	if (t <= 0.0 and along <= 0.0) or (t >= 1.0 and along >= 0.0):
		return input_direction.normalized() * speed
	if absf(along) < 0.1:
		return Vector2.ZERO
	return axis() * signf(along) * speed

func update_floor(body: CharacterBody2D) -> void:
	var t := progress(body.global_position)
	# Switch as the feet reach the landing, before the body meets its edge.
	var tolerance := minf(landing_padding * 0.6 / maxf(top_offset.length(), 1.0), 0.25)
	if t >= 1.0 - tolerance and body.velocity.dot(axis()) > 0.0:
		body.call("set_stair_floor", 1)
	elif t <= tolerance and body.velocity.dot(axis()) < 0.0:
		body.call("set_stair_floor", 0)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("enter_stair_route"):
		body.call("enter_stair_route", self)

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("leave_stair_route"):
		body.call("leave_stair_route", self)
