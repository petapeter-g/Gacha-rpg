import numpy as np
import wave, struct, os

SR = 22050
OUT = "/home/claude/gacha_rpg/assets/sfx"
os.makedirs(OUT, exist_ok=True)

def save(name, samples):
    samples = np.clip(samples, -1.0, 1.0)
    data = (samples * 32767).astype(np.int16)
    with wave.open(f"{OUT}/{name}.wav", "w") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes(data.tobytes())

def tone(freq, dur, fade=0.5, wave_type="sine"):
    t = np.linspace(0, dur, int(SR * dur), endpoint=False)
    if wave_type == "square":
        w = np.sign(np.sin(2 * np.pi * freq * t))
    else:
        w = np.sin(2 * np.pi * freq * t)
    env = np.exp(-t * fade / dur * 8)  # fade-out exponencial
    return w * env

def chime(freqs, dur):
    t = np.linspace(0, dur, int(SR * dur), endpoint=False)
    w = sum(np.sin(2 * np.pi * f * t) for f in freqs) / len(freqs)
    env = np.exp(-t * 5)
    return w * env

def sequence(parts):
    return np.concatenate(parts)

def silence(dur):
    return np.zeros(int(SR * dur))

# --- Golpe básico: thump corto (ruido filtrado + tono grave) ---
t = np.linspace(0, 0.08, int(SR * 0.08), endpoint=False)
noise = np.random.uniform(-1, 1, len(t)) * np.exp(-t * 40)
low = np.sin(2 * np.pi * 90 * t) * np.exp(-t * 25)
save("hit", (noise * 0.4 + low * 0.8))

# --- Crítico: golpe grave + "ping" agudo superpuesto ---
crit = tone(180, 0.15, fade=6) * 0.7
ping = tone(900, 0.15, fade=3) * 0.5
save("crit", crit + ping)

# --- Click de botón: blip corto ---
save("click", tone(1000, 0.04, fade=10, wave_type="square") * 0.3)

# --- Tirada de gacha: chime suave de 2 notas ---
save("pull", sequence([tone(523, 0.08, fade=4), tone(659, 0.12, fade=4)]) * 0.5)

# --- Legendario: arpegio ascendente brillante ---
save("legendary", sequence([
    tone(523, 0.09, fade=3), tone(659, 0.09, fade=3),
    tone(784, 0.09, fade=3), chime([1046, 1318, 1568], 0.35)
]) * 0.5)

# --- Victoria: fanfarria ascendente corta ---
save("victory", sequence([
    tone(523, 0.12, fade=3), tone(659, 0.12, fade=3), chime([784, 988, 1174], 0.3)
]) * 0.55)

# --- Derrota: descenso grave ---
save("defeat", sequence([
    tone(300, 0.18, fade=3), tone(220, 0.18, fade=3), tone(140, 0.35, fade=2)
]) * 0.55)

print("SFX generados:", os.listdir(OUT))
