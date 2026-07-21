extends Node
class_name CombatSystem
# Orquesta una batalla por turnos entre party del jugador y enemigos.

signal turn_started(unit: CombatUnit)
signal damage_dealt(attacker: CombatUnit, target: CombatUnit, amount: int, is_crit: bool)
signal unit_defeated(unit: CombatUnit)
signal battle_ended(player_won: bool)

const CRIT_BASE_CHANCE := 0.05
const CRIT_VEL_DIVISOR := 1000.0
const CRIT_DAMAGE_MULT := 1.5
const DEF_MITIGATION_FACTOR := 0.5
const VARIANCE_MIN := 0.9
const VARIANCE_MAX := 1.1

var player_party: Array[CombatUnit] = []
var enemy_party: Array[CombatUnit] = []
var turn_order: Array[CombatUnit] = []

func setup_battle(players: Array[CombatUnit], enemies: Array[CombatUnit]) -> void:
	player_party = players
	enemy_party = enemies
	_build_turn_order()

func _build_turn_order() -> void:
	turn_order.clear()
	for u in player_party:
		if u.is_alive():
			turn_order.append(u)
	for u in enemy_party:
		if u.is_alive():
			turn_order.append(u)
	turn_order.sort_custom(func(a, b): return a.get_effective_vel() > b.get_effective_vel())

# Fórmula central de daño (usar tanto para ataque físico como skill)
func calculate_damage(attacker: CombatUnit, target: CombatUnit, multiplier: float, use_magic: bool = false) -> Dictionary:
	var atk_stat := attacker.get_effective_mag() if use_magic else attacker.get_effective_atk()
	var base_damage := atk_stat * multiplier
	var mitigated := base_damage - (target.get_effective_def() * DEF_MITIGATION_FACTOR)
	mitigated = max(1.0, mitigated)

	var crit_chance := CRIT_BASE_CHANCE + (attacker.get_effective_vel() / CRIT_VEL_DIVISOR) + attacker.crit_buff_bonus
	var is_crit := randf() < crit_chance
	var crit_mult := CRIT_DAMAGE_MULT if is_crit else 1.0

	var variance := randf_range(VARIANCE_MIN, VARIANCE_MAX)
	var final_damage := int(max(1, mitigated * crit_mult * variance))

	return {"damage": final_damage, "is_crit": is_crit}

func execute_basic_attack(attacker: CombatUnit, target: CombatUnit) -> void:
	var result := calculate_damage(attacker, target, 1.0, false)
	target.take_damage(result["damage"])
	damage_dealt.emit(attacker, target, result["damage"], result["is_crit"])
	_check_defeat(target)

func execute_skill(attacker: CombatUnit, targets: Array[CombatUnit]) -> void:
	var data := attacker.data
	var use_magic := data.char_class == CharacterData.CharClass.MAGE or data.char_class == CharacterData.CharClass.CLERIC

	match data.skill_effect:
		"heal":
			for t in targets:
				var heal_amount := int(attacker.get_effective_mag() * data.skill_multiplier)
				t.heal(heal_amount)
		"buff_def":
			for t in targets:
				t.def_buff_mult = 1.4
				t.def_buff_turns = 2
		"debuff_def":
			for t in targets:
				t.def_buff_mult = 0.8
				t.def_buff_turns = 2
				var result := calculate_damage(attacker, t, data.skill_multiplier, use_magic)
				t.take_damage(result["damage"])
				damage_dealt.emit(attacker, t, result["damage"], result["is_crit"])
				_check_defeat(t)
		"crit_boost":
			attacker.crit_buff_bonus = 0.5
			attacker.crit_buff_turns = 1
			for t in targets:
				for hit in range(3): # Danza de Sombras: 3 golpes
					var result := calculate_damage(attacker, t, data.skill_multiplier, use_magic)
					t.take_damage(result["damage"])
					damage_dealt.emit(attacker, t, result["damage"], result["is_crit"])
					if not t.is_alive():
						break
				_check_defeat(t)
		"freeze":
			for t in targets:
				var result := calculate_damage(attacker, t, data.skill_multiplier, use_magic)
				t.take_damage(result["damage"])
				damage_dealt.emit(attacker, t, result["damage"], result["is_crit"])
				if randf() < 0.3:
					t.frozen = true
				_check_defeat(t)
		_:
			for t in targets:
				var result := calculate_damage(attacker, t, data.skill_multiplier, use_magic)
				t.take_damage(result["damage"])
				damage_dealt.emit(attacker, t, result["damage"], result["is_crit"])
				_check_defeat(t)

func _check_defeat(unit: CombatUnit) -> void:
	if not unit.is_alive():
		unit_defeated.emit(unit)
		_check_battle_end()

func _check_battle_end() -> void:
	var players_alive := player_party.any(func(u): return u.is_alive())
	var enemies_alive := enemy_party.any(func(u): return u.is_alive())
	if not players_alive:
		battle_ended.emit(false)
	elif not enemies_alive:
		battle_ended.emit(true)

func end_turn(unit: CombatUnit) -> void:
	unit.tick_turn_end()
