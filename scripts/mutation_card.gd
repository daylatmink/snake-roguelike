# mutation_card.gd
extends PanelContainer

signal selected(mutation: MutationData)

@onready var name_label: Label = $VBox/NameLabel
@onready var desc_label: Label = $VBox/DescLabel
@onready var cost_label: Label = $VBox/CostLabel      # ← thêm node mới
@onready var button: Button = $VBox/SelectButton

var _mutation: MutationData

func _ready() -> void:
	custom_minimum_size = Vector2(230, 150)
	$VBox/DescLabel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_to_group("mutation_cards") 

func setup(mutation: MutationData) -> void:
	_mutation = mutation
	name_label.text = mutation.name
	desc_label.text = mutation.description
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	button.text = "Mua"
	button.pressed.connect(_on_button_pressed)
	_refresh_cost_label()  # ← thay vì set cứng
	_update_button_state()
	_apply_rarity_style()
func _refresh_cost_label() -> void:
	var current_cost = MutationManager.get_mutation_cost(_mutation)
	cost_label.text = "💰 %d DNA" % current_cost
func _apply_rarity_style() -> void:
	match _mutation.rarity:
		MutationData.Rarity.COMMON:
			pass  # giữ nguyên style mặc định

		MutationData.Rarity.UNCOMMON:
			add_theme_stylebox_override("panel", _make_border_style(Color.GREEN))

		MutationData.Rarity.RARE:
			add_theme_stylebox_override("panel", _make_border_style(Color.RED))
func _make_border_style(color: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.15)  # nền tối giống mặc định
	style.border_color = color
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	return style
# ─── Cập nhật trạng thái nút theo DNA hiện tại ──────────────
func _update_button_state() -> void:
	var current_cost = MutationManager.get_mutation_cost(_mutation)
	var can_afford = GameManager.dna >= current_cost
	button.disabled = not can_afford
	cost_label.modulate = Color.WHITE if can_afford else Color.RED
func _on_button_pressed() -> void:
	emit_signal("selected", _mutation)
