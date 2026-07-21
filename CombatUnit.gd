extends RefCounted
class_name CombatUnit
# Envuelve un CharacterData + nivel + estado de combate (HP actual, buffs).
# No es un Resource: se crea en runtime, uno por unidad en la batalla.

var data: CharacterData
var level: int
var current_hp: int
var max_hp: int
var is_player_side: bool

var def_buff_turns: int = 0
var def_buff_mult: float = 1.0
var crit_buff_turns: int = 0
var crit_buff_bonus: float = 0.0
var frozen: bool = false

func _init(character_data: CharacterData, char_level: int, player_side: bool) -> void:
	data = character_data
	level = char_level
	is_player_side = player_side
	max_hp = data.get_hp_at_level(level)
	current_hp = max_hp

func get_effective_atk() -> int:
	return data.get_atk_at_level(level)

func get_effective_mag() -> int:
	return data.get_mag_at_level(level)

func get_effective_def() -> int:
	var base := data.get_def_at_level(level)
	return int(base * def_buff_mult)

func get_effective_vel() -> int:
	return data.get_vel_at_level(level)

func is_alive() -> bool:
	return current_hp > 0

func take_damage(amount: int) -> void:
	current_hp = max(0, current_hp - amount)

func heal(amount: int) -> void:
	current_hp = min(max_hp, current_hp + amount)

func tick_turn_end() -> void:
	if def_buff_turns > 0:
		def_buff_turns -= 1
		if def_buff_turns == 0:
			def_buff_mult = 1.0
	if crit_buff_turns > 0:
		crit_buff_turns -= 1
		if crit_buff_turns == 0:
			crit_buff_bonus = 0.0
	frozen = false # el congelamiento dura solo 1 turno en esta versión
