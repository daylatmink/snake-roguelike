# game_manager.gd
# Autoload: Project > Project Settings > Autoload > thêm file này với tên "GameManager"
extends Node

# ─── Signals ───────────────────────────────────────────────
signal score_changed(new_score: int)
signal dna_changed(new_dna: int)
signal level_changed(new_level: int)
signal level_complete()
signal game_over()

# ─── Enums ─────────────────────────────────────────────────
enum State { PLAYING, LEVEL_UP, GAME_OVER }

# ─── Level config ───────────────────────────────────────────
const SCORE_REQUIREMENTS: Array[int] = [5, 8, 12, 17, 23, 30, 38, 47, 57, 68]

# ─── Runtime state ─────────────────────────────────────────
var state: State = State.PLAYING
var score: int = 0
var dna: int = 0
var current_level: int = 1

# ─── Init ───────────────────────────────────────────────────
func _ready() -> void:
	reset_run()

func reset_run() -> void:
	score = 0
	dna = 0
	current_level = 1
	state = State.PLAYING
	emit_signal("score_changed", score)
	emit_signal("dna_changed", dna)
	emit_signal("level_changed", current_level)

# ─── Score ──────────────────────────────────────────────────
func add_score(amount: int) -> void:
	if state != State.PLAYING:
		return
	score += amount
	emit_signal("score_changed", score)
	_check_level_complete()

func add_dna(amount: int) -> void:
	dna = max(0, dna + amount)  # không cho DNA âm
	emit_signal("dna_changed", dna)

# ─── Level ──────────────────────────────────────────────────
func get_score_requirement() -> int:
	var idx = current_level - 1
	if idx < SCORE_REQUIREMENTS.size():
		return max(1, SCORE_REQUIREMENTS[idx] - MutationManager.score_requirement_reduction)
	# Ngoài bảng (level 11+): tăng ~10-12 mỗi level
	var base = SCORE_REQUIREMENTS[-1] + (idx - SCORE_REQUIREMENTS.size() + 1) * 12
	return max(1, base - MutationManager.score_requirement_reduction)

func _check_level_complete() -> void:
	if score >= get_score_requirement():
		state = State.LEVEL_UP
		emit_signal("level_complete")

func advance_level() -> void:
	current_level += 1
	score = 0
	state = State.PLAYING
	# Cộng DNA start bonus mỗi level
	_apply_level_start_bonuses()
	emit_signal("level_changed", current_level)
	emit_signal("score_changed", score)

func _apply_level_start_bonuses() -> void:
	# Tính tổng DNA_START_BONUS từ tất cả active mutations
	var dna_bonus = 0
	for mutation in MutationManager.active_mutations:
		for effect in mutation.effects:
			if effect.effect_type == MutationEffect.EffectType.DNA_START_BONUS:
				dna_bonus += int(effect.effect_value)
	if dna_bonus > 0:
		add_dna(dna_bonus)

# ─── Game Over ──────────────────────────────────────────────
func trigger_game_over() -> void:
	if state == State.GAME_OVER:
		return
	state = State.GAME_OVER
	emit_signal("game_over")
