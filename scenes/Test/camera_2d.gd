extends Camera2D

@export var speed: float = 300.0
@export var zoom_speed: float = 0.1
@export var min_zoom: float = 0.5
@export var max_zoom: float = 10.0

func _process(delta):
	var direction = Vector2.ZERO

	if Input.is_key_pressed(KEY_UP):
		direction.y -= 0.5
	if Input.is_key_pressed(KEY_DOWN):
		direction.y += 0.5
	if Input.is_key_pressed(KEY_LEFT):
		direction.x -= 0.5
	if Input.is_key_pressed(KEY_RIGHT):
		direction.x += 0.5

	position += direction.normalized() * speed * delta


func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom += Vector2.ONE * zoom_speed

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom -= Vector2.ONE * zoom_speed

		zoom.x = clamp(zoom.x, min_zoom, max_zoom)
		zoom.y = clamp(zoom.y, min_zoom, max_zoom)
