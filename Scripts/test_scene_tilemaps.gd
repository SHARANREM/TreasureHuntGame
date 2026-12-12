extends Node2D

const GAME_TILEMAPS := preload("res://scenes/World/GameTileMaps.tscn")

func _ready() -> void:
	var tilemaps := GAME_TILEMAPS.instantiate()
	add_child(tilemaps)
	tilemaps.fill_water(Rect2i(-24, -14, 48, 28))
	var previews := [
		{ "palette": 1, "cell": Vector2i(-17, -6), "name": "COLOR 1  •  Village" },
		{ "palette": 2, "cell": Vector2i(-5, -6), "name": "COLOR 2  •  Forest" },
		{ "palette": 3, "cell": Vector2i(7, -6), "name": "COLOR 3  •  Magical Grove" },
		{ "palette": 4, "cell": Vector2i(-11, 5), "name": "COLOR 4  •  Highland" },
		{ "palette": 5, "cell": Vector2i(1, 5), "name": "COLOR 5  •  Pirate Isle" },
	]
	for preview in previews:
		var palette: int = preview.palette
		var cell: Vector2i = preview.cell
		tilemaps.place_land_chunk(palette, cell)
		var title := Label.new()
		title.text = preview.name
		title.position = Vector2(cell.x * 32, cell.y * 32 - 28)
		title.add_theme_color_override("font_color", Color("fff2be"))
		title.add_theme_color_override("font_outline_color", Color("172433"))
		title.add_theme_constant_override("outline_size", 4)
		add_child(title)
	for foam_cell in [Vector2i(-17, -8), Vector2i(-10, -4), Vector2i(-5, -8), Vector2i(2, -4), Vector2i(7, -8), Vector2i(14, -4), Vector2i(-11, 3), Vector2i(-4, 7), Vector2i(1, 3), Vector2i(8, 7)]:
		tilemaps.place_foam(foam_cell)
