extends RefCounted
class_name MaterialData
# Tier 1 = común, Tier 4 = el más raro. Un personaje de mayor rareza
# necesita materiales de tier más alto para subir de nivel.

const TIERS := {
	"Madera Encantada": 1,
	"Piedra Rúnica": 2,
	"Esencia del Velo": 3,
	"Núcleo Ancestral": 4,
}

static func required_tier(rarity: int) -> int:
	match rarity:
		CharacterData.Rarity.LEGENDARY:
			return 3
		CharacterData.Rarity.RARE:
			return 2
		_:
			return 1
