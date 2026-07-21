extends Control
# Se pone como escena principal del proyecto: si ya se vio, redirige
# directo al menú sin mostrar nada.

@onready var start_btn: Button = $VBox/StartBtn

func _ready() -> void:
	if SaveSystem.tutorial_seen:
		SceneManager.goto("menu")
		return
	start_btn.pressed.connect(_on_start)

func _on_start() -> void:
	SoundManager.play_click()
	SaveSystem.tutorial_seen = true
	SaveSystem.save_game()
	SceneManager.goto("menu")
