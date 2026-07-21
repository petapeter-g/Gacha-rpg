extends Node
# Autoload: BattleContext
# Puente simple entre pantallas: qué mazmorra se eligió y qué personajes
# lleva el jugador. Se llena en DungeonScreen/PartySelectScreen y lo
# lee BattleScreen al construir la batalla.

var current_stage: Dictionary = {}
var selected_party_ids: Array = []
var last_result: Dictionary = {}
