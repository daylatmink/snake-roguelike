# hud.gd
# Attach vào HUD node trong UI scene
extends CanvasLayer

# ─── Node references ────────────────────────────────────────
@onready var score_label: Label = $Control/VBoxContainer/ScoreLabel
@onready var dna_label: Label = $Control/VBoxContainer/DNALabel
@onready var level_label: Label = $Control/VBoxContainer/LevelLabel
@onready var score_bar: ProgressBar = $Control/VBoxContainer/ScoreBar

# ─── Init ───────────────────────────────────────────────────
func _ready() -> void:
	# HUD góc trên trái, full width
	$Control/VBoxContainer.position = Vector2(10, 10)
	$Control/VBoxContainer.size = Vector2(300, 100)
	
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.dna_changed.connect(_on_dna_changed)
	GameManager.level_changed.connect(_on_level_changed)
	_refresh_all()

func _refresh_all() -> void:
	_on_score_changed(GameManager.score)
	_on_dna_changed(GameManager.dna)
	_on_level_changed(GameManager.current_level)

# ─── Signal handlers ────────────────────────────────────────
func _on_score_changed(new_score: int) -> void:
	print("score changed: ", new_score)  # debug
	score_label.text = "Score: %d" % new_score
	score_bar.max_value = GameManager.get_score_requirement()
	score_bar.value = new_score

func _on_dna_changed(new_dna: int) -> void:
	dna_label.text = "DNA: %d" % new_dna

func _on_level_changed(new_level: int) -> void:
	level_label.text = "Level: %d" % new_level
	score_bar.max_value = GameManager.get_score_requirement()
	score_bar.value = GameManager.score
