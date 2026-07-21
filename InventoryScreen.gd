extends Control
# Único sink de recursos por ahora: subir de nivel a un personaje del
# roster gastando oro + 1 material cualquiera (ver SaveSystem.level_up_character).

@onready var gold_label: Label = $VBox/GoldLabel
@onready var materials_label: Label = $VBox/MaterialsLabel
@onready var grid: GridContainer = $VBox/Scroll/Grid
@onready var back_btn: Button = $VBox/BackBtn

func _ready() -> void:
	back_btn.pressed.connect(func(): SceneManager.goto("menu"))
	_refresh()

func _refresh() -> void:
	gold_label.text = "Oro: %d" % SaveSystem.gold
	if SaveSystem.materials.is_empty():
		materials_label.text = "Materiales: (ninguno todavía)"
	else:
		var parts := []
		for name in SaveSystem.materials.keys():
			var tier: int = MaterialData.TIERS.get(name, 1)
			parts.append("%s [T%d] x%d" % [name, tier, SaveSystem.materials[name]])
		materials_label.text = "Materiales: " + ", ".join(parts)

	for child in grid.get_children():
		child.queue_free()
	for char_id in SaveSystem.roster.keys():
		grid.add_child(_make_card(char_id))

func _make_card(char_id: String) -> Control:
	var data: CharacterData = CharacterDatabase.get_character(char_id)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(140, 160)

	var sprite := TextureRect.new()
	sprite.custom_minimum_size = Vector2(80, 80)
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_path := "res://assets/sprites/%s.png" % char_id
	if ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path)
	box.add_child(sprite)

	var name_label := Label.new()
	name_label.text = "%s\nNv.%d" % [data.display_name, SaveSystem.roster[char_id]]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(name_label)

	var cost := SaveSystem.level_up_cost(char_id)
	var min_tier := SaveSystem.level_up_min_tier(char_id)
	var up_btn := Button.new()
	if SaveSystem.is_at_level_cap(char_id):
		up_btn.text = "Tope (Nv. cuenta %d)" % ProgressionSystem.player_level
		up_btn.disabled = true
	else:
		up_btn.text = "Subir (%d oro + mat. T%d+)" % [cost, min_tier]
		up_btn.disabled = SaveSystem.gold < cost or not SaveSystem._has_material(min_tier)
	up_btn.pressed.connect(func():
		if SaveSystem.level_up_character(char_id):
			_refresh()
	)
	box.add_child(up_btn)

	return box
