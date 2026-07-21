extends RefCounted
class_name DungeonData
# Lista estática de etapas. Agregar más aquí = más contenido, sin tocar UI.

const STAGES := [
	{"id": "stage_1", "name": "Bosque Sylvane — Claro", "enemy_ids": ["kael_brannoc"], "enemy_level": 5, "xp_reward": 150, "gold_reward": 50, "material": "Madera Encantada", "background": "res://assets/backgrounds/forest.jpg", "particle_color": Color(0.4, 1, 0.8, 0.6)},
	{"id": "stage_2", "name": "Bosque Sylvane — Ruinas", "enemy_ids": ["kael_brannoc", "bram_ironhide"], "enemy_level": 8, "xp_reward": 300, "gold_reward": 120, "material": "Piedra Rúnica", "background": "res://assets/backgrounds/forest.jpg", "particle_color": Color(0.4, 1, 0.8, 0.6)},
	{"id": "stage_3", "name": "Tierras Grises — Grieta", "enemy_ids": ["sera_windholt", "lyra_nightsong"], "enemy_level": 12, "xp_reward": 500, "gold_reward": 220, "material": "Esencia del Velo", "background": "res://assets/backgrounds/rift.jpg", "particle_color": Color(0.75, 0.4, 1, 0.6)},
	{"id": "stage_4", "name": "Kharn Dur — Cámara Sellada", "enemy_ids": ["bram_ironhide", "sera_windholt", "padre_aldric"], "enemy_level": 15, "xp_reward": 800, "gold_reward": 400, "material": "Núcleo Ancestral", "background": "res://assets/backgrounds/mine.jpg", "particle_color": Color(1, 0.6, 0.2, 0.6)},
	{"id": "stage_5", "name": "Thessaly — Biblioteca Prohibida", "enemy_ids": ["sera_windholt", "lyra_nightsong"], "enemy_level": 20, "xp_reward": 1100, "gold_reward": 550, "material": "Esencia del Velo", "background": "res://assets/backgrounds/rift.jpg", "particle_color": Color(0.75, 0.4, 1, 0.6)},
	{"id": "stage_6", "name": "Vaelmoor — Fortaleza Caída", "enemy_ids": ["kael_brannoc", "bram_ironhide", "padre_aldric"], "enemy_level": 25, "xp_reward": 1500, "gold_reward": 750, "material": "Núcleo Ancestral", "background": "res://assets/backgrounds/mine.jpg", "particle_color": Color(1, 0.6, 0.2, 0.6)},
	{"id": "stage_7", "name": "Tierras Grises — Corazón del Velo", "enemy_ids": ["sera_windholt", "lyra_nightsong", "bram_ironhide"], "enemy_level": 32, "xp_reward": 2200, "gold_reward": 1100, "material": "Núcleo Ancestral", "background": "res://assets/backgrounds/rift.jpg", "particle_color": Color(0.75, 0.4, 1, 0.6)},
	{"id": "stage_8", "name": "Trono de las Cenizas", "enemy_ids": ["kael_brannoc", "sera_windholt", "lyra_nightsong", "padre_aldric"], "enemy_level": 40, "xp_reward": 3200, "gold_reward": 1600, "material": "Núcleo Ancestral", "background": "res://assets/backgrounds/throne_ruins.jpg", "particle_color": Color(1, 0.3, 0.2, 0.6)},
]
