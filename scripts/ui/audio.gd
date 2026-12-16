extends Node
## Autoload `Sfx` (P24): efeitos sonoros por id (assets/audio/sfx/<id>.mp3). Só interface:
## as regras nunca citam som. Arquivo ausente ou id desconhecido = silêncio e um aviso.

const DIR := "res://assets/audio/sfx/"
const IDS := ["latido", "redemoinho", "fogo", "splash", "impacto", "derrota_invasor",
	"vitoria", "derrota", "botao", "estrela", "combo", "abducao"]
const VOICES := 6
# P38: só os efeitos listados em data/audio_aprovados.json ("sfx") tocam de verdade; os demais
# ficam em silêncio (mas continuam no spy_log). Aprovou um efeito? Acrescente o id na lista.
const APPROVED_FILE := "res://data/audio_aprovados.json"

# P38: música e ambiente por cena, voz por guardião. Ids sem pasta e sem .mp3.
const MUSIC_DIR := "res://assets/audio/musica/"
const AMBIENT_DIR := "res://assets/audio/ambiente/"
const VOICE_DIR := "res://assets/audio/voz/"
const MUSIC_BY_BOOK := {0: "cap1_mata", 1: "cap1_mata", 2: "cap2_rio", 3: "cap3_interior"}  # 0 = Treino
const MUSIC_MENU := "menu"
const MUSIC_CHALLENGE := "cap1_mata"  # provisório: Desafio do Dia e Infinito usam a Mata
const AMBIENT_BY_BOOK := {0: "mata", 1: "mata", 2: "rio", 3: "interior"}
const AMBIENT_SOFT := "vento_leve"
# id do guardião (Guardians.GUARDIANS) -> arquivo em voz/; et_varginha fica de fora (sem voz).
const VOICE_BY_GUARDIAN := {
	"caramelo": "caramelo", "saci": "saci", "iara": "iara", "curupira": "curupira",
	"batatao": "batatao", "boitata": "boitata", "cobra": "cobra_grande", "boto": "boto",
	"galafuz": "galafuz", "mula": "mula", "lobisomem": "lobisomem", "mae_de_ouro": "mae_de_ouro",
}
const DUCK_FACTOR := 0.4      # multiplicador de música e ambiente durante a resolução
const MUSIC_TRIM_DB := -3.0   # música ~3 dB abaixo dos efeitos para não cansar
const AMBIENT_TRIM_DB := -6.0 # ambiente ainda mais discreto

var volume: int = 80      # 0..100; 0 = nada toca (Efeitos)
var muted: bool = false:
	set(v):
		muted = v
		_apply_gains()
var music_volume: int = 70:   # 0..100; independente de `volume`
	set(v):
		music_volume = v
		_apply_gains()
var spy: bool = false     # modo espião (testes): não usa AudioStreamPlayer, só registra
var spy_log: Array = []
var current_music: String = ""
var current_ambient: String = ""
var ducked: bool = false
var duck_log: Array = []

var _music_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _cache := {}          # id -> AudioStream (ou null se ausente)
var play_count := {}      # id -> vezes que realmente tocou (fora do modo espião)
var _voice_of := {}       # id -> último player que tocou o id
var _last_frame := {}    # id -> quadro em que tocou por último
var _warned := {}
var _approved: Array = []
var _approved_loaded := false


## Efeito aprovado pelo Marco (único tipo que toca de verdade).
func is_approved(id: String) -> bool:
	if not _approved_loaded:
		_approved_loaded = true
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(APPROVED_FILE))
		if j is Dictionary:
			var a: Variant = (j as Dictionary).get("sfx", [])
			if a is Array:
				_approved = a
	return _approved.has(id)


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
	if not is_approved(id):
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


## Corta os efeitos e vozes que estão tocando (pular animação). Música e ambiente continuam.
func stop_all() -> void:
	for p in _players:
		p.stop()


## Ids de música e ambiente de cada modo (função pura).
static func scene_ids(mode: String, book: int = -1) -> Dictionary:
	match mode:
		"campanha":
			return {"music": MUSIC_BY_BOOK.get(book, MUSIC_CHALLENGE), "ambient": AMBIENT_BY_BOOK.get(book, "mata")}
		"desafio", "infinito":
			return {"music": MUSIC_CHALLENGE, "ambient": AMBIENT_SOFT}
	return {"music": MUSIC_MENU, "ambient": AMBIENT_SOFT}


func set_scene(mode: String, book: int = -1) -> void:
	ducked = false
	var ids := scene_ids(mode, book)
	play_music(str(ids["music"]))
	play_ambient(str(ids["ambient"]))
	_apply_gains()


func stop_scene() -> void:
	ducked = false
	current_music = ""
	current_ambient = ""
	if _music_player != null:
		_music_player.stop()
	if _ambient_player != null:
		_ambient_player.stop()
	_apply_gains()


func play_music(id: String) -> void:
	current_music = _play_loop(id, MUSIC_DIR, "Music", current_music)


func play_ambient(id: String) -> void:
	current_ambient = _play_loop(id, AMBIENT_DIR, "Ambient", current_ambient)


## Abaixa música e ambiente durante a resolução (volta com duck(false)).
func duck(on: bool) -> void:
	ducked = on
	duck_log.append(on)
	_apply_gains()


func music_gain() -> float:
	if muted or music_volume <= 0:
		return 0.0
	return float(music_volume) / 100.0 * (DUCK_FACTOR if ducked else 1.0)


func ambient_gain() -> float:
	return music_gain()


## Voz do guardião ao agir: mesmo filtro de mudo/volume dos Efeitos. Sem voz = nada.
func play_voice(guardian_id: String) -> void:
	var file := str(VOICE_BY_GUARDIAN.get(guardian_id, ""))
	if file == "" or muted or volume <= 0:
		return
	var path := VOICE_DIR + file + ".mp3"
	if not (FileAccess.file_exists(path) or ResourceLoader.exists(path)):
		return
	if spy:
		spy_log.append("voz_" + file)
		return
	var stream := _load_cached(path)
	if stream == null:
		return
	var p := _voice()
	p.stream = stream
	p.volume_db = linear_to_db(float(volume) / 100.0)
	p.play()


func _play_loop(id: String, dir: String, node_name: String, current: String) -> String:
	var path := dir + id + ".mp3"
	if id == "" or not (FileAccess.file_exists(path) or ResourceLoader.exists(path)):
		_stop_loop(node_name)
		return ""
	if spy:
		return id
	var player := _loop_player(node_name)
	if id == current and player.stream == _load_cached(path):
		return id
	var stream := _load_cached(path)
	if stream == null:
		player.stop()
		return ""
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	player.stream = stream
	player.play()
	_apply_gains()
	return id


func _stop_loop(node_name: String) -> void:
	var p := _music_player if node_name == "Music" else _ambient_player
	if p != null:
		p.stop()


func _loop_player(node_name: String) -> AudioStreamPlayer:
	if node_name == "Music":
		if _music_player == null:
			_music_player = AudioStreamPlayer.new()
			_music_player.name = "Music"
			add_child(_music_player)
		return _music_player
	if _ambient_player == null:
		_ambient_player = AudioStreamPlayer.new()
		_ambient_player.name = "Ambient"
		add_child(_ambient_player)
	return _ambient_player


func _apply_gains() -> void:
	if _music_player != null:
		_music_player.volume_db = linear_to_db(maxf(music_gain(), 0.0001)) + MUSIC_TRIM_DB
		_music_player.stream_paused = music_gain() <= 0.0
	if _ambient_player != null:
		_ambient_player.volume_db = linear_to_db(maxf(ambient_gain(), 0.0001)) + AMBIENT_TRIM_DB
		_ambient_player.stream_paused = ambient_gain() <= 0.0


func _load_cached(path: String) -> AudioStream:
	if not _cache.has(path):
		var res: Variant = load(path)
		_cache[path] = res if res is AudioStream else null
	var s: AudioStream = _cache[path]
	return s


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
