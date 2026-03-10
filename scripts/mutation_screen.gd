# mutation_screen.gd
extends CanvasLayer

signal shop_closed

@onready var card_container: Node = $Control/CenterContainer/Panel/VBox/CardContainer
@onready var reroll_button: Button = $Control/CenterContainer/Panel/VBox/ButtonRow/RerollButton
@onready var continue_button: Button = $Control/CenterContainer/Panel/VBox/ButtonRow/ContinueButton
@export var card_scene: PackedScene

var reroll_cost: int = 1   # giá reroll ban đầu

func _ready() -> void:
	var control = $Control
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	var center = $Control/CenterContainer
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	var panel = $Control/CenterContainer/Panel
	panel.custom_minimum_size = Vector2(750, 220)

	reroll_button.pressed.connect(_on_reroll_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	
	MutationManager.mutations_ready.connect(_on_mutations_ready)
	hide()

func _on_mutations_ready(options: Array) -> void:
	print("mutations_ready received")
	reroll_cost = 1  # reset giá reroll mỗi level mới
	_refresh_cards(options)
	_update_reroll_button()
	show()

func _refresh_cards(options: Array) -> void:
	for child in card_container.get_children():
		child.queue_free()
	for mutation in options:
		var card = card_scene.instantiate()
		card_container.add_child(card)
		card.setup(mutation)
		card.selected.connect(_on_card_selected)
		card.custom_minimum_size = Vector2(230, 140)

# ─── Reroll ─────────────────────────────────────────────────
func _on_reroll_pressed() -> void:
	if GameManager.dna < reroll_cost:
		return
	GameManager.add_dna(-reroll_cost)
	reroll_cost += 1   # giá tăng gấp đôi mỗi lần
	var options = MutationManager.get_random_mutations(3)
	_refresh_cards(options)
	_update_reroll_button()

func _update_reroll_button() -> void:
	reroll_button.text = "Reroll (%d DNA)" % reroll_cost
	reroll_button.disabled = GameManager.dna < reroll_cost

# ─── Continue ───────────────────────────────────────────────
func _on_continue_pressed() -> void:
	GameManager.advance_level()  # ← advance level ở đây
	_close_shop()
func _refresh_button_states() -> void:
	for card in card_container.get_children():
		if not card.button.disabled:
			card._refresh_cost_label() 
			card._update_button_state() 
# ─── Mua mutation ───────────────────────────────────────────
func _on_card_selected(mutation: MutationData) -> void:
	var current_cost = MutationManager.get_mutation_cost(mutation)
	if GameManager.dna < current_cost:
		return
	
	GameManager.add_dna(-current_cost)  # ← dùng giá dynamic
	MutationManager.apply_mutation(mutation)
	
	# Disable card vừa mua
	for card in card_container.get_children():
		if card._mutation == mutation:
			card.button.disabled = true
			card.modulate = Color(0.5, 0.5, 0.5)
			break
	
	_refresh_button_states()
# ─── Đóng shop ──────────────────────────────────────────────
func _close_shop() -> void:
	var snake = get_tree().get_first_node_in_group("snake")
	if snake:
		snake.visible = true
	hide()
