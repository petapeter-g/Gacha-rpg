extends Resource
class_name CharacterData

enum Rarity { COMMON = 3, RARE = 4, LEGENDARY = 5 }
enum CharClass { WARRIOR, MAGE, TANK, ASSASSIN, CLERIC }

@export var id: String
@export var display_name: String
@export var char_class: CharClass
@export var rarity: Rarity

@export_group("Stats Base (Nivel 1)")
@export var base_str: int
@export var base_def: int
@export var base_mag: int
@export var base_vel: int
@export var base_hp: int

@export_group("Skill")
@export var skill_name: String
@export var skill_description: String
@export var skill_multiplier: float = 1.0
@export var skill_target_type: String = "single" # single, aoe, self, ally_all
@export var skill_effect: String = "" # "buff_def", "debuff_def", "heal", "crit_boost", "freeze"

@export_group("Narrativa")
@export var lore: String

# Calcula stats escalados por nivel (curva simple, ajustable)
func get_stat_at_level(base_value: int, level: int) -> int:
	return int(base_value * (1.0 + (level - 1) * 0.08))

func get_hp_at_level(level: int) -> int:
	return get_stat_at_level(base_hp, level)

func get_atk_at_level(level: int) -> int:
	# ATK físico usa STR, ATK mágico usa MAG — el combate elige cuál según skill
	return get_stat_at_level(base_str, level)

func get_mag_at_level(level: int) -> int:
	return get_stat_at_level(base_mag, level)

func get_def_at_level(level: int) -> int:
	return get_stat_at_level(base_def, level)

func get_vel_at_level(level: int) -> int:
	return get_stat_at_level(base_vel, level)
