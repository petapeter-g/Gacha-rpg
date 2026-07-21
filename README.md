# Gacha RPG Pixel — Base del Proyecto

Godot 4.x · GDScript · Target: Android (Play Store) + Web (HTML5 demo)

## Cómo importar
1. Abre Godot 4.3+, "Import" → selecciona `project.godot`.
2. `CharacterDatabase` y `ProgressionSystem` ya están registrados como **autoload** (singleton global), accesibles desde cualquier script sin instanciar.

## Estructura
```
scripts/
  characters/
    CharacterData.gd       -> Resource: ficha de personaje (stats, skill, lore)
    CharacterDatabase.gd   -> Autoload: registro de los 5 personajes iniciales
  gacha/
    GachaSystem.gd          -> Pity system, soft/hard pity, 50/50 featured
  combat/
    CombatUnit.gd            -> Instancia de personaje en batalla (HP, buffs)
    CombatSystem.gd          -> Turnos, fórmula de daño, skills
  progression/
    ProgressionSystem.gd   -> Autoload: nivel de cuenta, desbloqueos cada 10 niveles
```

## Ejemplo de uso rápido (GDScript)

```gdscript
# Tirar en un banner
var gacha := GachaSystem.new()
gacha.featured_5star_id = "lyra_nightsong"
gacha.pool_5star_ids = ["lyra_nightsong"]
gacha.pool_4star_ids = ["sera_windholt"]
gacha.pool_3star_ids = ["kael_brannoc", "bram_ironhide", "padre_aldric"]

var resultados = gacha.pull_ten()
for personaje in resultados:
    print(personaje.display_name, " - ", personaje.rarity, "★")

# Montar una batalla
var kael_data = CharacterDatabase.get_character("kael_brannoc")
var sera_data = CharacterDatabase.get_character("sera_windholt")

var player_unit = CombatUnit.new(kael_data, 10, true)
var enemy_unit = CombatUnit.new(sera_data, 8, false)

var combat := CombatSystem.new()
combat.setup_battle([player_unit], [enemy_unit])
combat.execute_basic_attack(player_unit, enemy_unit)
print(enemy_unit.current_hp)
```

## Pendiente (siguiente iteración sugerida)
- [ ] Escenas (.tscn) de UI: pantalla de gacha, pantalla de batalla, inventario
- [ ] Sprites pixel-art (usar el prompt de estilo IA ya generado para consistencia)
- [ ] Sistema de guardado (save/load) para persistir pity_counter, nivel, roster
- [ ] Enemigos base + tabla de mazmorras
- [ ] Integración de banners como Resources (.tres) en vez de hardcodeados

## Notas legales (recordatorio)
Antes de publicar en Play Store: mostrar las tasas de drop dentro del juego (obligatorio). Revisar si tu región/mercado objetivo restringe loot boxes con dinero real (ej. Bélgica las prohíbe).
