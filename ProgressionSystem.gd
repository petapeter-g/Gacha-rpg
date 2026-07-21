extends Node
# Autoload: ProgressionSystem
# Controla el nivel del jugador (cuenta, no personaje individual) y qué
# sistemas se desbloquean. Los personajes tienen su propio nivel aparte,
# limitado por el "rango de cuenta" (patrón estándar del género).

signal player_leveled_up(new_level: int)
signal feature_unlocked(feature_id: String, feature_name: String)

const XP_CURVE_BASE := 100
const XP_CURVE_GROWTH := 1.12

var player_level: int = 1
var current_xp: int = 0

# feature_id -> {name, min_level}
const UNLOCKS := {
	"team_slot_2": {"name": "2do slot de party", "level": 10},
	"equipment": {"name": "Sistema de equipo (armas/armaduras)", "level": 10},
	"dungeon_mode": {"name": "Modo Mazmorra", "level": 20},
	"team_slot_3": {"name": "3er slot de party", "level": 20},
	"ascension": {"name": "Sistema de ascensión de personajes", "level": 30},
	"pvp_basic": {"name": "PvP básico", "level": 30},
	"guilds": {"name": "Gremios/clanes", "level": 40},
	"weekly_bosses": {"name": "Jefes semanales cooperativos", "level": 40},
	"arena": {"name": "Arena competitiva", "level": 50},
	"team_slot_4": {"name": "4to slot de party (party completa)", "level": 50},
	"endgame_tower": {"name": "Torre infinita (endgame)", "level": 60},
	"talent_tree_2": {"name": "Segundo árbol de talentos", "level": 60},
}

func xp_required_for_level(level: int) -> int:
	return int(XP_CURVE_BASE * pow(level, XP_CURVE_GROWTH))

func add_xp(amount: int) -> void:
	current_xp += amount
	var required := xp_required_for_level(player_level)
	while current_xp >= required and player_level < 60:
		current_xp -= required
		player_level += 1
		player_leveled_up.emit(player_level)
		_check_unlocks(player_level)
		required = xp_required_for_level(player_level)

func _check_unlocks(level: int) -> void:
	for feature_id in UNLOCKS.keys():
		var info: Dictionary = UNLOCKS[feature_id]
		if info["level"] == level:
			feature_unlocked.emit(feature_id, info["name"])

func is_unlocked(feature_id: String) -> bool:
	if not UNLOCKS.has(feature_id):
		return false
	return player_level >= UNLOCKS[feature_id]["level"]

func get_max_party_size() -> int:
	if player_level >= 50:
		return 4
	elif player_level >= 20:
		return 3
	elif player_level >= 10:
		return 2
	return 1
