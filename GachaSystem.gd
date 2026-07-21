extends Node
class_name GachaSystem
# Instanciar uno por banner activo. No es autoload porque cada banner
# tiene su propio featured_5star, pero el pity_counter se recomienda
# persistir por CUENTA (guardar/cargar), no resetear entre banners.

signal pull_result(character: CharacterData, is_new_pity: bool)

const HARD_PITY := 90
const SOFT_PITY_START := 74          # desde esta tirada empieza a subir la tasa
const BASE_5STAR_RATE := 0.006
const BASE_4STAR_RATE := 0.051
const SOFT_PITY_INCREMENT := 0.06    # +6% de tasa por tirada tras el 74
const PULLS_UNTIL_4STAR_GUARANTEE := 10

# --- Estado persistente (guardar en save file del jugador) ---
var pity_counter_5star: int = 0
var pity_counter_4star: int = 0
var guaranteed_featured_5star: bool = false

# --- Config del banner activo ---
var featured_5star_id: String = ""
var pool_5star_ids: Array[String] = []
var pool_4star_ids: Array[String] = []
var pool_3star_ids: Array[String] = []

func _get_5star_rate() -> float:
	if pity_counter_5star < SOFT_PITY_START - 1:
		return BASE_5STAR_RATE
	var pulls_into_soft := pity_counter_5star - (SOFT_PITY_START - 1)
	return min(BASE_5STAR_RATE + pulls_into_soft * SOFT_PITY_INCREMENT, 1.0)

func pull_single() -> CharacterData:
	pity_counter_5star += 1
	pity_counter_4star += 1

	var roll := randf()
	var rate_5star := _get_5star_rate()

	var result: CharacterData
	if pity_counter_5star >= HARD_PITY or roll < rate_5star:
		result = _resolve_5star()
	elif pity_counter_4star >= PULLS_UNTIL_4STAR_GUARANTEE or roll < rate_5star + BASE_4STAR_RATE:
		pity_counter_4star = 0
		result = _resolve_4star()
	else:
		result = _resolve_3star()

	return result

func pull_ten() -> Array[CharacterData]:
	var results: Array[CharacterData] = []
	for i in range(9):
		results.append(pull_single())
	# Garantía estándar del género: la tirada 10 nunca es más baja que 4★
	var has_rare := false
	for c in results:
		if c.rarity >= CharacterData.Rarity.RARE:
			has_rare = true
			break
	if not has_rare:
		pity_counter_4star = 0
		results.append(_resolve_4star())
	else:
		results.append(pull_single())
	return results

func _resolve_5star() -> CharacterData:
	pity_counter_5star = 0
	pity_counter_4star = 0
	var result_id: String
	if guaranteed_featured_5star or randf() < 0.5:
		result_id = featured_5star_id
		guaranteed_featured_5star = false
	else:
		result_id = pool_5star_ids.pick_random() if pool_5star_ids.size() > 0 else featured_5star_id
		guaranteed_featured_5star = true
	var char_data: CharacterData = CharacterDatabase.get_character(result_id)
	pull_result.emit(char_data, true)
	return char_data

func _resolve_4star() -> CharacterData:
	var id: String = pool_4star_ids.pick_random()
	var char_data: CharacterData = CharacterDatabase.get_character(id)
	pull_result.emit(char_data, false)
	return char_data

func _resolve_3star() -> CharacterData:
	var id: String = pool_3star_ids.pick_random()
	var char_data: CharacterData = CharacterDatabase.get_character(id)
	pull_result.emit(char_data, false)
	return char_data

# --- Utilidad para UI: mostrar cuántas tiradas faltan para pity garantizado ---
func pulls_until_hard_pity() -> int:
	return HARD_PITY - pity_counter_5star
