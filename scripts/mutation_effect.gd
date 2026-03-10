# mutation_effect.gd
class_name MutationEffect
extends Resource

enum EffectType {
	# ─── SNAKE ──────────────────────────────
	SNAKE_SPEED,
	SNAKE_START_LENGTH,
	# ─── APPLE ──────────────────────────────
	APPLE_SPAWN_CAP,
	APPLE_ADD_TYPE,
	APPLE_MODIFY_WEIGHT,
	# ─── SCORE ──────────────────────────────
	SCORE_BONUS_NORMAL,
	SCORE_BONUS_ALL,
	SCORE_MULTIPLIER,
	# ─── DNA ────────────────────────────────
	DNA_BONUS_PER_APPLE,
	DNA_BONUS_DNA_APPLE,
	DNA_START_BONUS,
	# ─── SNAKE LENGTH ────────────────────
	SNAKE_LENGTH_MULTIPLIER,     # nhân độ dài hiện tại

	# ─── SCORE REQUIREMENT ───────────────
	SCORE_REQUIREMENT_REDUCE,    # giảm score requirement level này
		# ─── SNAKE GROW ─────────────────────
	SNAKE_GROW_BONUS,      # +N độ dài thêm mỗi lần ăn táo
	SNAKE_GROW_DIVISOR,    # cần ăn N táo mới tăng 1 độ dài
}

@export var effect_type: EffectType
@export var effect_value: float = 1.0
@export var effect_value_2: float = 0.0
