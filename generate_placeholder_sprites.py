from PIL import Image

# Paleta por clase (colores planos, estilo placeholder 16-bit)
CHARACTERS = {
    "kael_brannoc":   {"skin": (222,184,135), "outfit": (140,30,30),  "accent": (180,180,190)}, # warrior rojo/acero
    "sera_windholt":  {"skin": (240,220,210), "outfit": (40,90,200),  "accent": (150,220,255)}, # mage azul hielo
    "bram_ironhide":  {"skin": (200,160,120), "outfit": (90,70,50),   "accent": (150,150,150)}, # tank marron/gris
    "lyra_nightsong": {"skin": (210,180,170), "outfit": (40,20,60),   "accent": (150,40,180)},  # assassin purpura
    "padre_aldric":   {"skin": (230,200,180), "outfit": (230,225,210),"accent": (200,170,60)},  # cleric blanco/oro
}

def draw_sprite(skin, outfit, accent):
    img = Image.new("RGBA", (16, 16), (0,0,0,0))
    px = img.load()
    def set(x, y, c):
        if 0 <= x < 16 and 0 <= y < 16:
            px[x, y] = c + (255,)
    # cabeza
    for y in range(1,5):
        for x in range(6,10):
            set(x, y, skin)
    # cuerpo/outfit
    for y in range(5,11):
        for x in range(5,11):
            set(x, y, outfit)
    # detalle/acento (cinturon o accesorio)
    for x in range(5,11):
        set(x, 8, accent)
    # brazos
    for y in range(5,10):
        set(4, y, skin)
        set(11, y, skin)
    # piernas
    for y in range(11,15):
        set(6, y, outfit)
        set(9, y, outfit)
    return img.resize((128,128), Image.NEAREST)

for char_id, colors in CHARACTERS.items():
    sprite = draw_sprite(colors["skin"], colors["outfit"], colors["accent"])
    sprite.save(f"/home/claude/gacha_rpg/assets/sprites/{char_id}.png")

print("Sprites generados:", list(CHARACTERS.keys()))
