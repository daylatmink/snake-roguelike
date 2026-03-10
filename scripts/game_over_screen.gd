# game_over_screen.gd
# Attach vào GameOverScreen node
extends CanvasLayer

# ─── Node references ────────────────────────────────────────
@onready var final_score_label: Label = $Panel/VBox/FinalScoreLabel
@onready var level_reached_label: Label = $Panel/VBox/LevelReachedLabel
@onready var restart_button: Button = $Panel/VBox/RestartButton

# ─── Init ───────────────────────────────────────────────────
func _ready() -> void:
	var control = $Panel  # dùng thẳng Panel
	
	# Căn giữa Panel bằng anchor
	$Panel.set_anchors_preset(Control.PRESET_CENTER)
	$Panel.custom_minimum_size = Vector2(300, 220)
	
	GameManager.game_over.connect(_on_game_over)
	hide()
	restart_button.pressed.connect(_on_restart_pressed)

# ─── Hiển thị khi game over ─────────────────────────────────
func _on_game_over() -> void:
	final_score_label.text = "Score: %d" % GameManager.score
	level_reached_label.text = "Level: %d" % GameManager.current_level
	show()

# ─── Restart ────────────────────────────────────────────────
func _on_restart_pressed() -> void:
	print("restart pressed")
	
	GameManager.reset_run()
	print("GameManager reset - level: ", GameManager.current_level)
	
	MutationManager.reset()
	print("MutationManager reset")
	
	var spawner = get_tree().get_first_node_in_group("spawner")
	if spawner:
		spawner.reset()
		print("Spawner reset")
	else:
		print("Spawner NOT FOUND")
	
	var snake = get_tree().get_first_node_in_group("snake")
	if snake:
		snake._segments.clear()
		snake.reset()
		print("Snake reset")
	else:
		print("Snake NOT FOUND")
	
	hide()
