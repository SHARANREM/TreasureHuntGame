extends Node2D

const WATER_SOURCE_ID := 1
const FOAM_SOURCE_ID := 2
const LAND_SOURCE_IDS := {
	1: 3,
	2: 4,
	3: 5,
	4: 6,
	5: 7,
}
const FOAM_ATLAS_COORDS := Vector2i(3, 3)

# Each color sheet uses the same 32 px atlas grid. Multi-cell shapes begin at:
# (0,0) 6x6, (6,0) 2x6, (12,0) 6x6, (0,6) 6x2,
# (6,6) 2x2, (0,8) 6x4, and (12,6) 6x6 (cliff edge).

@onready var water: TileMapLayer = $Water
@onready var water_foam: TileMapLayer = $WaterFoam

func fill_water(cells: Rect2i) -> void:
	for y in range(cells.position.y, cells.end.y):
		for x in range(cells.position.x, cells.end.x):
			var atlas_coords := Vector2i(posmod(x, 2), posmod(y, 2))
			water.set_cell(Vector2i(x, y), WATER_SOURCE_ID, atlas_coords)

func place_land_chunk(palette: int, cell: Vector2i, shape: Vector2i = Vector2i.ZERO) -> void:
	if not LAND_SOURCE_IDS.has(palette):
		push_warning("Land palette must be between 1 and 5")
		return
	var layer := get_node_or_null("Land_Color%d" % palette) as TileMapLayer
	if layer:
		layer.set_cell(cell, LAND_SOURCE_IDS[palette], shape)

func place_foam(cell: Vector2i) -> void:
	water_foam.set_cell(cell, FOAM_SOURCE_ID, FOAM_ATLAS_COORDS)

func clear_land(palette: int = 0) -> void:
	if palette == 0:
		for index in range(1, 6):
			(get_node("Land_Color%d" % index) as TileMapLayer).clear()
	elif LAND_SOURCE_IDS.has(palette):
		(get_node("Land_Color%d" % palette) as TileMapLayer).clear()
