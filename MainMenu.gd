extends Control

@onready var gacha_btn: Button = $VBox/GachaBtn
@onready var battle_btn: Button = $VBox/BattleBtn
@onready var roster_btn: Button = $VBox/RosterBtn
@onready var inventory_btn: Button = $VBox/InventoryBtn

func _ready() -> void:
	gacha_btn.pressed.connect(func(): SoundManager.play_click(); SceneManager.goto("gacha"))
	battle_btn.pressed.connect(func(): SoundManager.play_click(); SceneManager.goto("dungeon"))
	roster_btn.pressed.connect(func(): SoundManager.play_click(); SceneManager.goto("roster"))
	inventory_btn.pressed.connect(func(): SoundManager.play_click(); SceneManager.goto("inventory"))
