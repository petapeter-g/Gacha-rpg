extends Node
# Autoload: SoundManager
# Reproduce los SFX reales de assets/sfx/*.wav (generados con tools/generate_sfx.py).
# Reemplazar esos .wav por audio definitivo no requiere tocar este script.

var _player: AudioStreamPlayer
var _clips: Dictionary = {}

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	add_child(_player)
	for name in ["hit", "crit", "click", "pull", "legendary", "victory", "defeat"]:
		var path := "res://assets/sfx/%s.wav" % name
		if ResourceLoader.exists(path):
			_clips[name] = load(path)

func _play(name: String, volume_db: float = -4.0) -> void:
	if not _clips.has(name):
		return
	_player.volume_db = volume_db
	_player.stream = _clips[name]
	_player.play()

func play_click() -> void: _play("click", -10.0)
func play_hit() -> void: _play("hit")
func play_crit() -> void: _play("crit")
func play_pull() -> void: _play("pull")
func play_legendary() -> void: _play("legendary")
func play_victory() -> void: _play("victory")
func play_defeat() -> void: _play("defeat")
