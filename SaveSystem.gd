extends Node
# Autoload: SaveSystem
# Persiste roster, pity del gacha y nivel de cuenta en user://savegame.json
# (carpeta de datos del usuario, funciona igual en Android y desktop).

const SAVE_PATH := "user://savegame.json"

var roster: Dictionary = {}   # char_id (String) -> level (int)
var gold: int = 0
var materials: Dictionary = {} # nombre (String) -> cantidad (int)
var pity_5star: int = 0
var pity_4star: int = 0
var guaranteed_featured: bool = false
var player_level: int = 1
var current_xp: int = 0
var tutorial_seen: bool = false

func _ready() -> void:
	load_game()
	ProgressionSystem.player_leveled_up.connect(func(_lvl):
		sync_from_progression()
		save_game()
	)

func save_game() -> void:
	var data := {
		"roster": roster,
		"gold": gold,
		"materials": materials,
		"pity_5star": pity_5star,
		"pity_4star": pity_4star,
		"guaranteed_featured": guaranteed_featured,
		"player_level": player_level,
		"current_xp": current_xp,
		"tutorial_seen": tutorial_seen,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	roster = parsed.get("roster", {})
	gold = parsed.get("gold", 0)
	materials = parsed.get("materials", {})
	pity_5star = parsed.get("pity_5star", 0)
	pity_4star = parsed.get("pity_4star", 0)
	guaranteed_featured = parsed.get("guaranteed_featured", false)
	player_level = parsed.get("player_level", 1)
	current_xp = parsed.get("current_xp", 0)
	tutorial_seen = parsed.get("tutorial_seen", false)

	ProgressionSystem.player_level = player_level
	ProgressionSystem.current_xp = current_xp

# --- Roster ---
func add_to_roster(char_id: String, level: int = 1) -> void:
	if not roster.has(char_id):
		roster[char_id] = level

func has_character(char_id: String) -> bool:
	return roster.has(char_id)

# --- Economía ---
func add_gold(amount: int) -> void:
	gold += amount

func add_material(name: String, amount: int) -> void:
	materials[name] = materials.get(name, 0) + amount

func _consume_material(min_tier: int) -> bool:
	var candidates: Array = []
	for name in materials.keys():
		if materials[name] > 0 and MaterialData.TIERS.get(name, 1) >= min_tier:
			candidates.append(name)
	if candidates.is_empty():
		return false
	candidates.sort_custom(func(a, b): return MaterialData.TIERS[a] < MaterialData.TIERS[b])
	var pick: String = candidates[0]
	materials[pick] -= 1
	if materials[pick] <= 0:
		materials.erase(pick)
	return true

func _has_material(min_tier: int) -> bool:
	for name in materials.keys():
		if materials[name] > 0 and MaterialData.TIERS.get(name, 1) >= min_tier:
			return true
	return false

# Sube 1 nivel a un personaje del roster. Cuesta oro (escala con su nivel)
# + 1 material del tier requerido por su rareza (o superior). Devuelve
# true si se pudo pagar.
func level_up_character(char_id: String) -> bool:
	if not roster.has(char_id):
		return false
	if roster[char_id] >= ProgressionSystem.player_level:
		return false
	var data: CharacterData = CharacterDatabase.get_character(char_id)
	var min_tier := MaterialData.required_tier(data.rarity)
	var cost_gold: int = roster[char_id] * 20
	if gold < cost_gold or not _has_material(min_tier):
		return false
	gold -= cost_gold
	_consume_material(min_tier)
	roster[char_id] += 1
	save_game()
	return true

func level_up_cost(char_id: String) -> int:
	return roster.get(char_id, 1) * 20

func level_up_min_tier(char_id: String) -> int:
	var data: CharacterData = CharacterDatabase.get_character(char_id)
	return MaterialData.required_tier(data.rarity) if data else 1

func is_at_level_cap(char_id: String) -> bool:
	return roster.get(char_id, 1) >= ProgressionSystem.player_level

# --- Puente con GachaSystem (instanciado, no autoload) ---
func sync_to_gacha(gacha: GachaSystem) -> void:
	gacha.pity_counter_5star = pity_5star
	gacha.pity_counter_4star = pity_4star
	gacha.guaranteed_featured_5star = guaranteed_featured

func sync_from_gacha(gacha: GachaSystem) -> void:
	pity_5star = gacha.pity_counter_5star
	pity_4star = gacha.pity_counter_4star
	guaranteed_featured = gacha.guaranteed_featured_5star

func sync_from_progression() -> void:
	player_level = ProgressionSystem.player_level
	current_xp = ProgressionSystem.current_xp
