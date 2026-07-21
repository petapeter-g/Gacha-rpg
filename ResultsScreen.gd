extends Control

@onready var title_label: Label = $VBox/TitleLabel
@onready var detail_label: Label = $VBox/DetailLabel
@onready var menu_btn: Button = $VBox/MenuBtn
@onready var dungeon_btn: Button = $VBox/DungeonBtn

func _ready() -> void:
	var result: Dictionary = BattleContext.last_result
	var won: bool = result.get("won", false)
	var stage_name: String = result.get("stage_name", "Batalla")

	title_label.text = "¡Victoria!" if won else "Derrota..."
	if won:
		detail_label.text = "%s\n+%d XP · +%d oro\n+1 %s" % [
			stage_name, result.get("xp", 0), result.get("gold", 0), result.get("material", "")
		]
	else:
		detail_label.text = "%s\nSin recompensa. Prueba otra party o sube de nivel." % stage_name

	menu_btn.pressed.connect(func(): SceneManager.goto("menu"))
	dungeon_btn.pressed.connect(func(): SceneManager.goto("dungeon"))
