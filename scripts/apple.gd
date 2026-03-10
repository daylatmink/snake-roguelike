# apple.gd
# Attach vào Node2D gốc của Apple scene
class_name Apple
extends Node2D

# ─── Apple types ────────────────────────────────────────────
enum Type { NORMAL, DNA, SPEED, GOLD}

# ─── Config (set bởi Spawner khi tạo) ──────────────────────
var apple_type: Type = Type.NORMAL
var grid_position: Vector2i = Vector2i.ZERO

# Màu placeholder theo type
const TYPE_COLORS = {
	Type.NORMAL: Color.RED,
	Type.DNA:    Color(0.5, 0.0, 1.0),  # tím
	Type.SPEED:  Color.YELLOW,
	Type.GOLD:   Color.GOLD
}

# ─── Init ───────────────────────────────────────────────────
func setup(type: Type, cell: Vector2i, offset: Vector2 = Vector2.ZERO) -> void:
	apple_type = type
	grid_position = cell
	position = _cell_to_pixel(cell) + offset 
	_draw_visual()
	add_to_group("apples")

func _draw_visual() -> void:
	var rect = ColorRect.new()
	rect.size = Vector2(28, 28)
	rect.color = TYPE_COLORS[apple_type]
	rect.position = Vector2(2, 2)
	add_child(rect)

# ─── Effect — gọi khi snake ăn ─────────────────────────────
func apply_effect() -> void:
	match apple_type:
		Apple.Type.NORMAL:
			var bonus = MutationManager.bonus_score_per_normal
			GameManager.add_score(1 + bonus)
			GameManager.add_dna(MutationManager.bonus_dna_per_apple)

		Apple.Type.DNA:
			GameManager.add_score(1)
			GameManager.add_dna(2 + MutationManager.bonus_dna_per_apple + MutationManager.bonus_dna_per_dna_apple)

		Apple.Type.SPEED:
			GameManager.add_score(1)
			GameManager.add_dna(MutationManager.bonus_dna_per_apple)
			_trigger_speed_boost()
		Apple.Type.GOLD:                      
			GameManager.add_score(3)
			GameManager.add_dna(MutationManager.bonus_dna_per_apple)

func _trigger_speed_boost() -> void:
	var snake = get_tree().get_first_node_in_group("snake")
	if snake:
		# Tăng thêm 1.5x lên trên multiplier hiện tại
		snake.apply_speed_multiplier(MutationManager.speed_multiplier * 1.5)
		await get_tree().create_timer(5.0).timeout
		# Reset về đúng multiplier từ mutation
		snake.apply_speed_multiplier(MutationManager.speed_multiplier)

func _cell_to_pixel(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * 32, cell.y * 32)
