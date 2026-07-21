extends Control
# Elegir manualmente qué personajes del roster van a la party
# (hasta el máximo desbloqueado). Al confirmar, lanza la batalla.

@onready var grid: GridContainer = $VBox/Scroll/Grid
@onready var info_label: Label = $VBox/InfoLabel
@onready var confirm_btn: Button = $VBox/ConfirmBtn
@onready var back_btn: Button = $VBox/BackBtn

var selected: Array = []
var max_size := 1

func _ready() -> void:
	max_size = ProgressionSystem.get_max_party_size()
	back_btn.pressed.connect(func(): SceneManager.goto("dungeon"))
	confirm_btn.pressed.connect(_on_confirm)
	for char_id in SaveSystem.roster.keys():
		var data: CharacterData = CharacterDatabase.get_character(char_id)
		if data:
			grid.add_child(_make_toggle(char_id, data))
	_update_info()

func _make_toggle(char_id: String, data: CharacterData) -> Button:
	var btn := Button.new()
	btn.toggle_mode = true
	btn.custom_minimum_size = Vector2(120, 60)
	btn.text = "%s\nNv.%d" % [data.display_name, SaveSystem.roster[char_id]]
	btn.toggled.connect(func(pressed): _on_toggle(char_id, pressed, btn))
	return btn

func _on_toggle(char_id: String, pressed: bool, btn: Button) -> void:
	if pressed:
		if selected.size() >= max_size:
			btn.button_pressed = false
			return
		selected.append(char_id)
	else:
		selected.erase(char_id)
	_update_info()

func _update_info() -> void:
	info_label.text = "Party: %d/%d elegidos" % [selected.size(), max_size]
	confirm_btn.disabled = selected.is_empty()

func _on_confirm() -> void:
	BattleContext.selected_party_ids = selected
	SceneManager.goto("battle")
