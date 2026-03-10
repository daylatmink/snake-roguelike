# snake.gd
# Attach vào Node2D gốc của Snake scene
class_name Snake
extends Node2D

# ─── Signals ───────────────────────────────────────────────
signal ate_apple(apple_node)   # spawner lắng nghe để spawn táo mới

# ─── Constants ─────────────────────────────────────────────
const CELL_SIZE: int = 32          # pixel mỗi ô grid
const GRID_WIDTH: int = 20
const GRID_HEIGHT: int = 20
const START_POSITION: Vector2i = Vector2i(10, 10)  # ô giữa map	
const START_DIRECTION: Vector2i = Vector2i(1, 0)   # ban đầu đi phải

# ─── Movement timing ───────────────────────────────────────
@export var base_move_interval: float = 0.2   # giây giữa mỗi bước
var _move_interval: float = base_move_interval
var _move_timer: float = 0.0

# ─── Snake state ────────────────────────────────────────────
var _segments: Array[Vector2i] = []   # [0] = head, [-1] = tail
var _direction: Vector2i = START_DIRECTION
var _next_direction: Vector2i = START_DIRECTION
var _is_alive: bool = true
var _apples_eaten_this_grow: int = 0  # đếm táo cho divisor

# ─── Visuals ────────────────────────────────────────────────
# Mỗi segment là 1 ColorRect tạo động (placeholder cho MVP)
var _segment_nodes: Array[ColorRect] = []

# ─── Init ───────────────────────────────────────────────────
func _ready() -> void:
	add_to_group("snake")
	reset()
	

func reset() -> void:
	# Lưu độ dài trước khi xóa
	var previous_length: int = _segments.size()
	# Xóa visuals
	for node in _segment_nodes:
		node.queue_free()
	_segment_nodes.clear()
	_segments.clear()

	_direction = START_DIRECTION
	_next_direction = START_DIRECTION
	_is_alive = true
	_move_timer = 0.0
	_move_interval = base_move_interval
	_apples_eaten_this_grow = 0

	# Tính độ dài
	var length: int
	if previous_length == 0:
		# Run mới hoàn toàn
		length = 3
	else:
		# Level tiếp → giữ độ dài tích lũy
		length = previous_length

	# Áp dụng mutation
	length += MutationManager.snake_start_length_bonus
	length = max(1, int(length * MutationManager.snake_length_multiplier))

	for i in range(length):
		var cell = START_POSITION - Vector2i(i, 0)
		_segments.append(cell)
		_spawn_segment_node(cell)

# ─── Input ──────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if not _is_alive:
		return
	if event.is_action_pressed("ui_right") and _direction != Vector2i(-1, 0):
		_next_direction = Vector2i(1, 0)
	elif event.is_action_pressed("ui_left") and _direction != Vector2i(1, 0):
		_next_direction = Vector2i(-1, 0)
	elif event.is_action_pressed("ui_down") and _direction != Vector2i(0, -1):
		_next_direction = Vector2i(0, 1)
	elif event.is_action_pressed("ui_up") and _direction != Vector2i(0, 1):
		_next_direction = Vector2i(0, -1)

# ─── Update loop ────────────────────────────────────────────
func _process(delta: float) -> void:
	if not _is_alive:
		return
	if GameManager.state != GameManager.State.PLAYING:
		return

	_move_timer += delta
	if _move_timer >= _move_interval:
		_move_timer = 0.0
		_step()

func _step() -> void:
	_direction = _next_direction
	var new_head: Vector2i = _segments[0] + _direction

	# Kiểm tra va chạm tường
	if new_head.x < 0 or new_head.x >= GRID_WIDTH \
	or new_head.y < 0 or new_head.y >= GRID_HEIGHT:
		_die()
		return

	# Kiểm tra va chạm thân
	if new_head in _segments:
		_die()
		return

	# Di chuyển: thêm head mới, xóa tail cũ (sẽ giữ nếu ăn táo)
	_segments.push_front(new_head)
	var tail_cell = _segments.pop_back()

	# Cập nhật visuals
	_update_visuals(tail_cell)

	# Kiểm tra ăn táo (tìm apple tại ô head mới)
	_check_apple_collision(new_head)

func _check_apple_collision(cell: Vector2i) -> void:
	# Lấy tất cả apple trong scene và kiểm tra
	var apples = get_tree().get_nodes_in_group("apples")
	for apple in apples:
		if apple.grid_position == cell:
			_eat_apple(apple)
			return
func _eat_apple(apple: Node) -> void:
	apple.apply_effect()
	emit_signal("ate_apple", apple)
	apple.queue_free()
	_try_grow()

func _try_grow() -> void:
	var divisor = MutationManager.snake_grow_divisor
	var bonus = MutationManager.snake_grow_bonus

	_apples_eaten_this_grow += 1

	if _apples_eaten_this_grow >= divisor:
		_apples_eaten_this_grow = 0
		# Grow 1 + bonus lần
		var grow_amount = 1 + bonus
		for i in range(grow_amount):
			var new_tail = _segments[-1]
			_segments.append(new_tail)
			_spawn_segment_node(new_tail)

# ─── Collision & Death ──────────────────────────────────────
func _die() -> void:
	_is_alive = false
	GameManager.trigger_game_over()

# ─── Speed modifier (dùng cho mutation Fast Snake) ──────────
func apply_speed_multiplier(multiplier: float) -> void:
	_move_interval = base_move_interval / multiplier

# ─── Visuals (placeholder ColorRect) ───────────────────────
func _spawn_segment_node(cell: Vector2i) -> void:
	var rect = ColorRect.new()
	rect.size = Vector2(CELL_SIZE - 2, CELL_SIZE - 2)
	rect.color = Color.GREEN if _segment_nodes.is_empty() else Color(0.2, 0.8, 0.2)
	rect.position = _cell_to_pixel(cell)
	add_child(rect)
	_segment_nodes.append(rect)

func _update_visuals(_removed_tail: Vector2i) -> void:
	# Xóa tail node cuối
	if _segment_nodes.size() > _segments.size():
		_segment_nodes[-1].queue_free()
		_segment_nodes.pop_back()
	
	# Thêm head node mới
	var rect = ColorRect.new()
	rect.size = Vector2(CELL_SIZE - 2, CELL_SIZE - 2)
	rect.position = _cell_to_pixel(_segments[0])
	rect.color = Color.GREEN
	add_child(rect)
	_segment_nodes.push_front(rect)
	if _segment_nodes.size() > 1:
		_segment_nodes[1].color = Color(0.2, 0.8, 0.2)

func _cell_to_pixel(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * CELL_SIZE, cell.y * CELL_SIZE)
