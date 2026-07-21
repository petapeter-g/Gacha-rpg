extends Control
# Pantalla de gacha: banner de prueba con Lyra como featured.

@onready var result_label: RichTextLabel = $VBox/ResultLabel
@onready var sprite_row: HBoxContainer = $VBox/SpriteScroll/SpriteRow
@onready var pity_label: Label = $VBox/PityLabel
@onready var pull1_btn: Button = $VBox/HBox/Pull1Btn
@onready var pull10_btn: Button = $VBox/HBox/Pull10Btn
@onready var back_btn: Button = $VBox/BackBtn

var gacha := GachaSystem.new()

func _ready() -> void:
	gacha.featured_5star_id = "lyra_nightsong"
	gacha.pool_5star_ids = ["lyra_nightsong"]
	gacha.pool_4star_ids = ["sera_windholt"]
	gacha.pool_3star_ids = ["kael_brannoc", "bram_ironhide", "padre_aldric"]
	SaveSystem.sync_to_gacha(gacha)

	pull1_btn.pressed.connect(_on_pull1)
	pull10_btn.pressed.connect(_on_pull10)
	back_btn.pressed.connect(func(): SceneManager.goto("menu"))
	_update_pity_label()

func _on_pull1() -> void:
	var c := gacha.pull_single()
	_show_results([c])

func _on_pull10() -> void:
	var results := gacha.pull_ten()
	_show_results(results)

func _show_results(chars: Array[CharacterData]) -> void:
	result_label.clear()
	for child in sprite_row.get_children():
		child.queue_free()

	for c in chars:
		var color := "white"
		if c.rarity == CharacterData.Rarity.LEGENDARY:
			color = "gold"
		elif c.rarity == CharacterData.Rarity.RARE:
			color = "aqua"
		result_label.append_text("[color=%s]%s — %d★[/color]\n" % [color, c.display_name, c.rarity])
		SaveSystem.add_to_roster(c.id)
		if c.rarity == CharacterData.Rarity.LEGENDARY:
			SoundManager.play_legendary()
		else:
			SoundManager.play_pull()

		var tex_path := "res://assets/sprites/%s.png" % c.id
		if ResourceLoader.exists(tex_path):
			var sprite := TextureRect.new()
			sprite.texture = load(tex_path)
			sprite.custom_minimum_size = Vector2(64, 64)
			sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sprite_row.add_child(sprite)

	SaveSystem.sync_from_gacha(gacha)
	SaveSystem.save_game()
	_update_pity_label()

func _update_pity_label() -> void:
	pity_label.text = "Pity: %d/90 | Próx. 4★ garantizado en %d tiradas" % [
		gacha.pity_counter_5star,
		GachaSystem.PULLS_UNTIL_4STAR_GUARANTEE - gacha.pity_counter_4star
	]
