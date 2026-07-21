extends Node
# Autoload: CharacterDatabase
# Registra y sirve todos los CharacterData del juego.

var all_characters: Dictionary = {} # id (String) -> CharacterData

func _ready() -> void:
	_register(_make_kael())
	_register(_make_sera())
	_register(_make_bram())
	_register(_make_lyra())
	_register(_make_aldric())

func _register(c: CharacterData) -> void:
	all_characters[c.id] = c

func get_character(id: String) -> CharacterData:
	return all_characters.get(id, null)

func get_by_rarity(rarity: int) -> Array[CharacterData]:
	var result: Array[CharacterData] = []
	for c in all_characters.values():
		if c.rarity == rarity:
			result.append(c)
	return result

# ---------------- Fichas ----------------

func _make_kael() -> CharacterData:
	var c := CharacterData.new()
	c.id = "kael_brannoc"
	c.display_name = "Kael Brannoc"
	c.char_class = CharacterData.CharClass.WARRIOR
	c.rarity = CharacterData.Rarity.COMMON
	c.base_str = 18; c.base_def = 15; c.base_mag = 4; c.base_vel = 10; c.base_hp = 120
	c.skill_name = "Golpe Quebrantador"
	c.skill_description = "150% ATK a 1 objetivo, -20% DEF enemigo por 2 turnos"
	c.skill_multiplier = 1.5
	c.skill_target_type = "single"
	c.skill_effect = "debuff_def"
	c.lore = "Ex-soldado del Reino de Vaelmoor, deserta tras una masacre injusta ordenada por su propio general."
	return c

func _make_sera() -> CharacterData:
	var c := CharacterData.new()
	c.id = "sera_windholt"
	c.display_name = "Sera Windholt"
	c.char_class = CharacterData.CharClass.MAGE
	c.rarity = CharacterData.Rarity.RARE
	c.base_str = 5; c.base_def = 8; c.base_mag = 22; c.base_vel = 14; c.base_hp = 85
	c.skill_name = "Tormenta Gélida"
	c.skill_description = "Daño en área 120% MAG, 30% de probabilidad de congelar"
	c.skill_multiplier = 1.2
	c.skill_target_type = "aoe"
	c.skill_effect = "freeze"
	c.lore = "Discípula expulsada de la Academia Arcana de Thessaly por experimentar con magia prohibida."
	return c

func _make_bram() -> CharacterData:
	var c := CharacterData.new()
	c.id = "bram_ironhide"
	c.display_name = "Bram Ironhide"
	c.char_class = CharacterData.CharClass.TANK
	c.rarity = CharacterData.Rarity.COMMON
	c.base_str = 12; c.base_def = 24; c.base_mag = 2; c.base_vel = 6; c.base_hp = 180
	c.skill_name = "Muro de Acero"
	c.skill_description = "+40% DEF propia y aliado adyacente durante 2 turnos"
	c.skill_multiplier = 0.0
	c.skill_target_type = "self_and_ally"
	c.skill_effect = "buff_def"
	c.lore = "Herrero real convertido en guardián tras la caída de las minas de Kharn Dur."
	return c

func _make_lyra() -> CharacterData:
	var c := CharacterData.new()
	c.id = "lyra_nightsong"
	c.display_name = "Lyra Nightsong"
	c.char_class = CharacterData.CharClass.ASSASSIN
	c.rarity = CharacterData.Rarity.LEGENDARY
	c.base_str = 20; c.base_def = 6; c.base_mag = 8; c.base_vel = 24; c.base_hp = 95
	c.skill_name = "Danza de Sombras"
	c.skill_description = "3 golpes de 60% ATK, +50% crítico este turno"
	c.skill_multiplier = 0.6 # x3 hits, aplicado en CombatSystem
	c.skill_target_type = "single_multi_hit"
	c.skill_effect = "crit_boost"
	c.lore = "Última superviviente del gremio de asesinos Cuervo Negro, busca venganza contra quien lo destruyó."
	return c

func _make_aldric() -> CharacterData:
	var c := CharacterData.new()
	c.id = "padre_aldric"
	c.display_name = "Padre Aldric"
	c.char_class = CharacterData.CharClass.CLERIC
	c.rarity = CharacterData.Rarity.COMMON
	c.base_str = 6; c.base_def = 12; c.base_mag = 16; c.base_vel = 9; c.base_hp = 100
	c.skill_name = "Luz Sanadora"
	c.skill_description = "Cura 100% MAG a todo el equipo, remueve 1 debuff"
	c.skill_multiplier = 1.0
	c.skill_target_type = "ally_all"
	c.skill_effect = "heal"
	c.lore = "Sacerdote errante de la Orden del Alba, viaja curando pueblos afectados por la corrupción mágica."
	return c
