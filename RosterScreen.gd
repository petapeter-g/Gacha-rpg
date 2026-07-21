extends Control

@onready var grid: GridContainer = $VBox/Scroll/Grid
@onready var back_btn: Button = $VBox/BackBtn
@onready var empty_label: Label = $VBox/EmptyLabel

func _ready() -> void:
	back_btn.pressed.connect(func(): SceneManager.goto("menu"))
	_populate()

func _populate() -> void:
	for child in grid.get_children():
		child.queue_free()

	empty_label.visible = SaveSystem.roster.is_empty()

	for char_id in SaveSystem.roster.keys():
		var data: CharacterData = CharacterDatabase.get_character(char_id)
		if data == null:
			continue
		var level: int = SaveSystem.roster[char_id]
		grid.add_child(_make_card(data, level))

func _make_card(data: CharacterData, level: int) -> Control:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(120, 150)

	var sprite := TextureRect.new()
	sprite.custom_minimum_size = Vector2(96, 96)
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_path := "res://assets/sprites/%s.png" % data.id
	if ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path)
	box.add_child(sprite)

	var name_label := Label.new()
	name_label.text = "%s (%d★)" % [data.display_name, data.rarity]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(name_label)

	var level_label := Label.new()
	level_label.text = "Nv. %d" % level
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(level_label)

	return box
