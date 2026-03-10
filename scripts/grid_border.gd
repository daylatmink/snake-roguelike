extends Node2D

const CELL_SIZE: int = 32
const GRID_WIDTH: int = 20
const GRID_HEIGHT: int = 20
const BORDER_COLOR: Color = Color(0.5, 0.5, 0.5, 1.0)  # xám
const BORDER_WIDTH: float = 2.0

func _draw() -> void:
	var rect = Rect2(
		Vector2(0, 0),
		Vector2(GRID_WIDTH * CELL_SIZE, GRID_HEIGHT * CELL_SIZE)
	)
	draw_rect(rect, BORDER_COLOR, false, BORDER_WIDTH)
