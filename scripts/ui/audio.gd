extends Node
## Autoload `Sfx` (P24): efeitos sonoros por id (assets/audio/sfx/<id>.mp3). Só interface:
## as regras nunca citam som. Arquivo ausente ou id desconhecido = silêncio e um aviso.

const DIR := "res://assets/audio/sfx/"
const IDS := ["latido", "redemoinho", "fogo", "splash", "impacto", "derrota_invasor",
	"vitoria", "derrota", "botao", "estrela", "combo", "abducao"]
const VOICES := 6

var volume: int = 80      # 0..100; 0 = nada toca
var muted: bool = false
var spy: bool = false     # modo espião (testes): não usa AudioStreamPlayer, só registra
var spy_log: Array = []

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _cache := {}          # id -> AudioStream (ou null se ausente)
var play_count := {}      # id -> vezes que realmente tocou (fora do modo espião)
var _voice_of := {}       # id -> último player que tocou o id
var _last_frame := {}    # id -> quadro em que tocou por último
var _warned := {}


func has_sound(id: String) -> bool:
	if id == "":
		return false
	var path := DIR + id + ".mp3"
	return FileAccess.file_exists(path) or ResourceLoader.exists(path)


func play(id: String) -> void:
	if muted or volume <= 0:
		return
	if not has_sound(id):
		_warn_once(id)
		return
	if spy:
		spy_log.append(id)
		return
	var frame := Engine.get_process_frames()
	var db := linear_to_db(float(volume) / 100.0)
	if _last_frame.get(id, -1) == frame:
		# Repetição no mesmo quadro não toca de novo, mas o som que já saiu assume o volume novo.
		var prev: AudioStreamPlayer = _voice_of.get(id)
		if prev != null and prev.stream == _cache.get(id):
			prev.volume_db = db
		return
	_last_frame[id] = frame
	var stream := _stream(id)
	if stream == null:
		return
	var p := _voice()
	p.stream = stream
	p.volume_db = db
	p.play()
	_voice_of[id] = p
	play_count[id] = int(play_count.get(id, 0)) + 1


## Corta tudo o que está tocando (pular animação).
func stop_all() -> void:
	for p in _players:
		p.stop()


func _stream(id: String) -> AudioStream:
	if not _cache.has(id):
		var res: Variant = load(DIR + id + ".mp3")
		_cache[id] = res if res is AudioStream else null
		if _cache[id] == null:
			_warn_once(id)
	var s: AudioStream = _cache[id]
	return s


func _voice() -> AudioStreamPlayer:
	if _players.is_empty():
		for i in VOICES:
			var p := AudioStreamPlayer.new()
			add_child(p)
			_players.append(p)
	var v := _players[_next]
	_next = (_next + 1) % VOICES
	return v


func _warn_once(id: String) -> void:
	if id == "":
		return
	if not _warned.has(id):
		_warned[id] = true
		push_warning("Sfx: som ausente '%s'" % id)
