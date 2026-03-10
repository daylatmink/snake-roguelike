# mutation_data.gd
class_name MutationData
extends Resource

# ─── Identity ───────────────────────────────────────────────
@export var id: String = ""
@export var name: String = ""
@export var description: String = ""
@export var max_stack: int = 0  # 0 = không giới hạn, 1 = chỉ 1 lần
@export var required_mutations: Array[String] = []
# ─── Rarity ─────────────────────────────────────────────────
enum Rarity { COMMON, UNCOMMON, RARE }
@export var rarity: Rarity = Rarity.COMMON

# ─── Shop ───────────────────────────────────────────────────
@export var dna_cost: int = 2
@export var weight: int = 100

# ─── Effects (có thể có nhiều effect) ───────────────────────
@export var effects: Array[MutationEffect] = []
