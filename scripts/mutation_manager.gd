# mutation_manager.gd
extends Node

# ─── Signals ────────────────────────────────────────────────
signal mutations_ready(options: Array[MutationData])

# ─── All mutations ──────────────────────────────────────────
var all_mutations: Array[MutationData] = []

# ─── Active mutations ───────────────────────────────────────
var active_mutations: Array[MutationData] = []

# ─── Bonus stats ────────────────────────────────────────────
var bonus_score_per_normal: int = 0
var bonus_score_per_all: int = 0
var score_multiplier: float = 1.0
var bonus_dna_per_apple: int = 0
var bonus_dna_per_dna_apple: int = 0
var speed_multiplier: float = 1.0
var snake_start_length_bonus: int = 0      # +N mỗi level
var snake_length_multiplier: float = 1.0   # ×N mỗi level
var score_requirement_reduction: int = 0
var snake_grow_bonus: int = 0      # +N độ dài mỗi lần ăn
var snake_grow_divisor: int = 1    # cần ăn N táo mới grow
# ─── Init ───────────────────────────────────────────────────
func _ready() -> void:
	_load_all_mutations()
	GameManager.level_complete.connect(_on_level_complete)
	GameManager.dna_changed.connect(_on_dna_changed)

func reset() -> void:
	active_mutations.clear()
	bonus_score_per_normal = 0
	bonus_score_per_all = 0
	score_multiplier = 1.0
	bonus_dna_per_apple = 0
	bonus_dna_per_dna_apple = 0
	speed_multiplier = 1.0
	snake_start_length_bonus = 0
	snake_length_multiplier = 1.0
	score_requirement_reduction = 0
	snake_grow_bonus = 0
	snake_grow_divisor = 1

# ─── Load mutations ─────────────────────────────────────────
func _load_all_mutations() -> void:
	_scan_folder("res://resources/mutations/common/")
	_scan_folder("res://resources/mutations/uncommon/")
	_scan_folder("res://resources/mutations/rare/")
	print("Loaded ", all_mutations.size(), " mutations")

func _scan_folder(path: String) -> void:
	var dir = DirAccess.open(path)
	if not dir:
		return
	dir.list_dir_begin()
	var file = dir.get_next()
	while file != "":
		if file.ends_with(".tres"):
			# Chỉ load MutationData, bỏ qua MutationEffect files
			var resource = load(path + file)
			if resource is MutationData:
				all_mutations.append(resource)
		file = dir.get_next()

# ─── Pick mutations ─────────────────────────────────────────
func _on_level_complete() -> void:
	var options = get_random_mutations(3)
	emit_signal("mutations_ready", options)

func get_random_mutations(count: int) -> Array[MutationData]:
	# Pool chỉ gồm mutation available
	var pool: Array = all_mutations.filter(func(m): return _is_available(m))
	
	var picked: Array[MutationData] = []
	
	while picked.size() < count and pool.size() > 0:
		# Tính tổng weight
		var total_weight = 0
		for m in pool:
			total_weight += m.weight
		
		# Weighted random
		var roll = randi_range(0, total_weight - 1)
		var cumulative = 0
		for m in pool:
			cumulative += m.weight
			if roll < cumulative:
				picked.append(m)
				pool.erase(m)  # không pick trùng
				break
	# Nếu không đủ (pool cạn), bỏ qua — trả về ít hơn count
	return picked
# Tính giá hiện tại của mutation dựa vào số lần đã mua
func get_mutation_cost(mutation: MutationData) -> int:
	var times_bought = active_mutations.filter(
		func(m): return m.id == mutation.id
	).size()
	# Giá tăng 50% mỗi lần mua, làm tròn lên
	return ceili(mutation.dna_cost * pow(1.5, times_bought))
func _is_active(mutation_id: String) -> bool:
	for m in active_mutations:
		if m.id == mutation_id:
			return true
	return false
func _is_available(mutation: MutationData) -> bool:
	if mutation.max_stack != 0:
		var count = active_mutations.filter(
			func(m): return m.id == mutation.id
		).size()
		if count >= mutation.max_stack:
			return false
	
	# Check prerequisites
	for required_id in mutation.required_mutations:
		if not _is_active(required_id):
			return false  # chưa có tiền điều kiện
	
	return true
# ─── Apply mutation ─────────────────────────────────────────
func apply_mutation(mutation: MutationData) -> void:
	active_mutations.append(mutation)
	_execute_effect(mutation)

func _execute_effect(mutation: MutationData) -> void:
	for effect in mutation.effects:
		_apply_single_effect(effect)

func _apply_single_effect(effect: MutationEffect) -> void:
	var spawner = get_tree().get_first_node_in_group("spawner")
	var snake   = get_tree().get_first_node_in_group("snake")

	match effect.effect_type:
		# ─── SNAKE ──────────────────────────
		MutationEffect.EffectType.SNAKE_SPEED:
			speed_multiplier *= effect.effect_value
			if snake:
				snake.apply_speed_multiplier(speed_multiplier)

		MutationEffect.EffectType.SNAKE_START_LENGTH:
			snake_start_length_bonus += int(effect.effect_value) 

		# ─── APPLE ──────────────────────────
		MutationEffect.EffectType.APPLE_SPAWN_CAP:
			if spawner:
				spawner.increase_max_apples(int(effect.effect_value))

		MutationEffect.EffectType.APPLE_ADD_TYPE:
			if spawner:
				spawner.add_apple_type(
					int(effect.effect_value),
					int(effect.effect_value_2)
				)

		MutationEffect.EffectType.APPLE_MODIFY_WEIGHT:
			if spawner:
				spawner.modify_apple_weight(
					int(effect.effect_value),
					int(effect.effect_value_2)
				)

		# ─── SCORE ──────────────────────────
		MutationEffect.EffectType.SCORE_BONUS_NORMAL:
			bonus_score_per_normal += int(effect.effect_value)

		MutationEffect.EffectType.SCORE_BONUS_ALL:
			bonus_score_per_all += int(effect.effect_value)

		MutationEffect.EffectType.SCORE_MULTIPLIER:
			score_multiplier *= effect.effect_value

		# ─── DNA ────────────────────────────
		MutationEffect.EffectType.DNA_BONUS_PER_APPLE:
			bonus_dna_per_apple += int(effect.effect_value)

		MutationEffect.EffectType.DNA_BONUS_DNA_APPLE:
			bonus_dna_per_dna_apple += int(effect.effect_value)

		MutationEffect.EffectType.DNA_START_BONUS:
			GameManager.add_dna(int(effect.effect_value))
		MutationEffect.EffectType.SNAKE_LENGTH_MULTIPLIER:
			snake_length_multiplier *= effect.effect_value

		MutationEffect.EffectType.SCORE_REQUIREMENT_REDUCE:
			score_requirement_reduction += int(effect.effect_value)
		MutationEffect.EffectType.SNAKE_GROW_BONUS:
			snake_grow_bonus += int(effect.effect_value)

		MutationEffect.EffectType.SNAKE_GROW_DIVISOR:
			snake_grow_divisor += int(effect.effect_value)

# ─── DNA changed → refresh card states ─────────────────────
func _on_dna_changed(_new_dna: int) -> void:
	var cards = get_tree().get_nodes_in_group("mutation_cards")
	for card in cards:
		card._update_button_state()
