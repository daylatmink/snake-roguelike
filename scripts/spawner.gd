# spawner.gd
# Attach vào Node trong Main scene
class_name Spawner
extends Node

# ─── Config ─────────────────────────────────────────────────
var max_apples: int = 3          # mutation Orchard có thể tăng số này
const GRID_OFFSET: Vector2 = Vector2(256, 4)
# Apple pool: weight mặc định
# Mutation có thể thêm type mới hoặc thay đổi weight
var apple_pool: Dictionary = {
	Apple.Type.NORMAL: 80,
	Apple.Type.DNA:    20,
}
# Speed Apple chưa có trong pool mặc định
# → mutation "Apple Chaos" sẽ add vào sau

# ─── References ─────────────────────────────────────────────
@export var apple_scene: PackedScene   # kéo Apple.tscn vào Inspector

# ─── Init ───────────────────────────────────────────────────
func _ready() -> void:
	# Khởi tạo pool ở đây, lúc này Apple đã được load
	add_to_group("spawner")
	apple_pool = {
		Apple.Type.NORMAL: 80,
		Apple.Type.DNA:    20,
	}
	GameManager.level_complete.connect(_on_level_complete)

func _process(_delta: float) -> void:
	if GameManager.state != GameManager.State.PLAYING:
		return
	_try_spawn()

# ─── Spawn logic ────────────────────────────────────────────
func _try_spawn() -> void:
	var current_apples = get_tree().get_nodes_in_group("apples")
	if current_apples.size() >= max_apples:
		return
	_spawn_one()

func _spawn_one() -> void:
	var cell = _pick_empty_cell()
	if cell == Vector2i(-1, -1):
		return
	var type = _weighted_random_type()
	var apple = apple_scene.instantiate()
	get_parent().add_child(apple)
	apple.setup(type, cell, GRID_OFFSET) 

# ─── Weighted random ────────────────────────────────────────
func _weighted_random_type() -> Apple.Type:
	# Tính tổng weight
	var total_weight: int = 0
	for w in apple_pool.values():
		total_weight += w

	# Random trong [0, total_weight)
	var roll = randi_range(0, total_weight - 1)

	var cumulative: int = 0
	for type in apple_pool.keys():
		cumulative += apple_pool[type]
		if roll < cumulative:
			return type

	# Fallback (không bao giờ xảy ra nếu pool hợp lệ)
	return Apple.Type.NORMAL

# ─── Pick empty cell ────────────────────────────────────────
func _pick_empty_cell() -> Vector2i:
	# Lấy tất cả ô đang bị chiếm
	var occupied: Array[Vector2i] = []

	var apples = get_tree().get_nodes_in_group("apples")
	for apple in apples:
		occupied.append(apple.grid_position)

	var snake = get_tree().get_first_node_in_group("snake")
	if snake:
		occupied.append_array(snake._segments)

	# Tạo danh sách ô trống
	var empty_cells: Array[Vector2i] = []
	for x in range(20):   # GRID_WIDTH
		for y in range(20):  # GRID_HEIGHT
			var cell = Vector2i(x, y)
			if cell not in occupied:
				empty_cells.append(cell)

	if empty_cells.is_empty():
		return Vector2i(-1, -1)

	return empty_cells[randi_range(0, empty_cells.size() - 1)]

# ─── Mutation hooks ─────────────────────────────────────────
func add_apple_type(type: Apple.Type, weight: int) -> void:
	apple_pool[type] = weight

func modify_apple_weight(type: Apple.Type, new_weight: int) -> void:
	if type in apple_pool:
		apple_pool[type] = new_weight

func increase_max_apples(amount: int) -> void:
	max_apples += amount

# ─── Reset mỗi run ──────────────────────────────────────────
func reset() -> void:
	max_apples = 3
	apple_pool = {
		Apple.Type.NORMAL: 80,
		Apple.Type.DNA:    20,
	}
	# Xóa hết apple còn trên map
	for apple in get_tree().get_nodes_in_group("apples"):
		apple.queue_free()

func _on_level_complete() -> void:
	# Xóa táo còn sót trên map khi chuyển level
	for apple in get_tree().get_nodes_in_group("apples"):
		apple.queue_free()
