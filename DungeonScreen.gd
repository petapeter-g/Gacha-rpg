extends Control
# Lista de etapas de mazmorra. Elegir una guarda el contexto y pasa
# a seleccionar la party.

@onready var list_box: VBoxContainer = $VBox/List
@onready var back_btn: Button = $VBox/BackBtn

func _ready() -> void:
	back_btn.pressed.connect(func(): SceneManager.goto("menu"))
	for stage in DungeonData.STAGES:
		var btn := Button.new()
		btn.text = "%s — Nv.%d — %d XP · %d oro · %s" % [
			stage["name"], stage["enemy_level"], stage["xp_reward"], stage["gold_reward"], stage["material"]
		]
		btn.pressed.connect(_select_stage.bind(stage))
		list_box.add_child(btn)

func _select_stage(stage: Dictionary) -> void:
	BattleContext.current_stage = stage
	SceneManager.goto("party_select")
