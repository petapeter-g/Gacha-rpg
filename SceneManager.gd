extends Node
# Autoload: SceneManager
# Cambia de pantalla completa. Simple y centralizado: agregar más rutas
# aquí a medida que crezcan las pantallas (inventario, mazmorra, etc).

const SCENES := {
	"menu": "res://scenes/MainMenu.tscn",
	"tutorial": "res://scenes/TutorialScreen.tscn",
	"gacha": "res://scenes/GachaScreen.tscn",
	"battle": "res://scenes/BattleScreen.tscn",
	"roster": "res://scenes/RosterScreen.tscn",
	"dungeon": "res://scenes/DungeonScreen.tscn",
	"party_select": "res://scenes/PartySelectScreen.tscn",
	"results": "res://scenes/ResultsScreen.tscn",
	"inventory": "res://scenes/InventoryScreen.tscn",
}

func goto(screen_id: String) -> void:
	if not SCENES.has(screen_id):
		push_error("SceneManager: pantalla desconocida '%s'" % screen_id)
		return
	get_tree().change_scene_to_file(SCENES[screen_id])
