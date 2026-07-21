extends Control
# Batalla usando el roster real del jugador (hasta el tamaño de party
# desbloqueado) contra un escuadrón enemigo generado automáticamente.
# Turnos simplificados: la party del jugador actúa unidad por unidad,
# luego los enemigos contraatacan todos en secuencia.

@onready var party_box: VBoxContainer = $VBox/PartyBox
@onready var enemy_box: VBoxContainer = $VBox/EnemyBox
@onready var turn_label: Label = $VBox/TurnLabel
@onready var log_label: RichTextLabel = $VBox/Log
@onready var attack_btn: Button = $VBox/HBox/AttackBtn
@onready var skill_btn: Button = $VBox/HBox/SkillBtn
@onready var back_btn: Button = $VBox/BackBtn
@onready var continue_btn: Button = $VBox/ContinueBtn
@onready var empty_label: Label = $VBox/EmptyLabel

var combat := CombatSystem.new()
var player_party: Array[CombatUnit] = []
var enemy_party: Array[CombatUnit] = []
var hp_bars: Dictionary = {} # CombatUnit -> ProgressBar
var acting_index := 0
var battle_over := false

func _ready() -> void:
	back_btn.pressed.connect(func(): SceneManager.goto("menu"))
	continue_btn.pressed.connect(func(): SceneManager.goto("results"))
	attack_btn.pressed.connect(func(): _player_act(false))
	skill_btn.pressed.connect(func(): _player_act(true))

	if SaveSystem.roster.is_empty():
		empty_label.visible = true
		attack_btn.disabled = true
		skill_btn.disabled = true
		return

	_setup_background()
	_build_parties()
	combat.setup_battle(player_party, enemy_party)
	combat.damage_dealt.connect(_on_damage_dealt)
	combat.battle_ended.connect(_on_battle_ended)
	_prompt_next_player()

func _setup_background() -> void:
	var stage: Dictionary = BattleContext.current_stage
	var bg_path: String = stage.get("background", "")
	if bg_path != "" and ResourceLoader.exists(bg_path):
		var bg := TextureRect.new()
		bg.anchor_right = 1.0
		bg.anchor_bottom = 1.0
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture = load(bg_path)
		add_child(bg)
		move_child(bg, 0)

	var fx := BackgroundFX.new()
	fx.particle_color = stage.get("particle_color", Color(1, 1, 1, 0.4))
	fx.particle_count = 20
	add_child(fx)
	move_child(fx, 1)

func _build_parties() -> void:
	var party_ids: Array = BattleContext.selected_party_ids
	if party_ids.is_empty():
		party_ids = SaveSystem.roster.keys()
	var max_size := ProgressionSystem.get_max_party_size()
	for i in range(min(max_size, party_ids.size())):
		var char_id: String = party_ids[i]
		var data: CharacterData = CharacterDatabase.get_character(char_id)
		var unit := CombatUnit.new(data, SaveSystem.roster.get(char_id, 1), true)
		player_party.append(unit)
		_add_row(unit, party_box)

	var stage: Dictionary = BattleContext.current_stage
	var enemy_ids: Array = stage.get("enemy_ids", [])
	var enemy_level: int = stage.get("enemy_level", _average_level())
	if enemy_ids.is_empty():
		var all_ids: Array = CharacterDatabase.all_characters.keys()
		for i in range(player_party.size()):
			enemy_ids.append(all_ids[i % all_ids.size()])
	for enemy_id in enemy_ids:
		var enemy_data: CharacterData = CharacterDatabase.get_character(enemy_id)
		var enemy := CombatUnit.new(enemy_data, enemy_level, false)
		enemy_party.append(enemy)
		_add_row(enemy, enemy_box)

func _average_level() -> int:
	if player_party.is_empty():
		return 1
	var total := 0
	for u in player_party:
		total += u.level
	return max(1, total / player_party.size())

func _add_row(unit: CombatUnit, parent: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	var sprite := TextureRect.new()
	sprite.custom_minimum_size = Vector2(48, 48)
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex_path := "res://assets/sprites/%s.png" % unit.data.id
	if ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path)
	row.add_child(sprite)

	var vbox := VBoxContainer.new()
	var name_label := Label.new()
	name_label.text = "%s Nv.%d" % [unit.data.display_name, unit.level]
	vbox.add_child(name_label)
	var hp_bar := ProgressBar.new()
	hp_bar.max_value = unit.max_hp
	hp_bar.value = unit.current_hp
	hp_bar.show_percentage = false
	vbox.add_child(hp_bar)
	row.add_child(vbox)

	parent.add_child(row)
	hp_bars[unit] = hp_bar

func _refresh_bars() -> void:
	for u in hp_bars.keys():
		hp_bars[u].value = u.current_hp

func _first_alive(party: Array[CombatUnit]) -> CombatUnit:
	for u in party:
		if u.is_alive():
			return u
	return null

func _alive_player_units() -> Array[CombatUnit]:
	var result: Array[CombatUnit] = []
	for u in player_party:
		if u.is_alive():
			result.append(u)
	return result

func _prompt_next_player() -> void:
	var alive := _alive_player_units()
	if acting_index >= alive.size():
		acting_index = 0
		_enemy_phase()
		return
	turn_label.text = "Turno de: %s" % alive[acting_index].data.display_name

func _player_act(use_skill: bool) -> void:
	if battle_over:
		return
	var alive := _alive_player_units()
	if acting_index >= alive.size():
		return
	var attacker := alive[acting_index]
	var target := _first_alive(enemy_party)
	if target == null:
		return

	if use_skill:
		var effect := attacker.data.skill_effect
		var targets: Array[CombatUnit] = player_party if (effect == "heal" or effect == "buff_def") else [target]
		combat.execute_skill(attacker, targets)
	else:
		combat.execute_basic_attack(attacker, target)

	combat.end_turn(attacker)
	acting_index += 1
	if not battle_over:
		_prompt_next_player()

func _enemy_phase() -> void:
	for enemy in enemy_party:
		if battle_over:
			return
		if not enemy.is_alive():
			continue
		var target := _first_alive(player_party)
		if target == null:
			return
		combat.execute_basic_attack(enemy, target)
		combat.end_turn(enemy)
	if not battle_over:
		_prompt_next_player()

func _on_damage_dealt(attacker: CombatUnit, target: CombatUnit, amount: int, is_crit: bool) -> void:
	if is_crit:
		SoundManager.play_crit()
	else:
		SoundManager.play_hit()
	var crit_tag := " [color=orange](CRIT)[/color]" if is_crit else ""
	log_label.append_text("%s → %s: %d daño%s\n" % [attacker.data.display_name, target.data.display_name, amount, crit_tag])
	_refresh_bars()

func _on_battle_ended(player_won: bool) -> void:
	battle_over = true
	SoundManager.play_victory() if player_won else SoundManager.play_defeat()
	var xp := 0
	var gold := 0
	var material := ""
	if player_won:
		var stage := BattleContext.current_stage
		xp = stage.get("xp_reward", 100)
		gold = stage.get("gold_reward", 0)
		material = stage.get("material", "")
		ProgressionSystem.add_xp(xp)
		SaveSystem.add_gold(gold)
		if material != "":
			SaveSystem.add_material(material, 1)
		SaveSystem.sync_from_progression()
		SaveSystem.save_game()
	BattleContext.last_result = {
		"won": player_won,
		"xp": xp,
		"gold": gold,
		"material": material,
		"stage_name": BattleContext.current_stage.get("name", "Batalla"),
	}
	attack_btn.disabled = true
	skill_btn.disabled = true
	continue_btn.visible = true

