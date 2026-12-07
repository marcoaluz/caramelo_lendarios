extends RefCounted
## P-ARTE: catálogo da arte (data/arte.json). Só interface (MIGRACAO_ARTE §5): responde o que
## tem arte, onde está o arquivo e qual quadro desenhar. Catálogo ou arquivo ausente = sem arte.

const DEFAULT_PATH := "res://data/arte.json"
const DIR_LEFT := 3
const ACT_EFFECTS := {"caramelo": "latido"}  # o Saci não: o redemoinho já está no sprite
const KIND_EFFECTS := {
	"splash": "splash", "drown": "afogar", "bump": "impacto", "tonto": "tonto",
	"hit": "impacto", "burn": "impacto",
}

var _chars: Dictionary = {}
var _tiles: Dictionary = {}
var _background: Dictionary = {}
var _border: Dictionary = {}
var _effects: Dictionary = {}
var _frames := {}  # id -> SpriteFrames
var _exists := {}  # caminho -> bool


static func load_from(path: String = DEFAULT_PATH) -> RefCounted:
	var cat: RefCounted = load("res://scripts/ui/art_catalog.gd").new()
	cat.call("_read", path)
	return cat


func _read(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return
	var data: Dictionary = json.data
	_chars = _section(data, "personagens")
	_tiles = _section(data, "terrenos")
	_background = _section(data, "fundo")
	_border = _section(data, "moldura")
	_effects = _section(data, "efeitos")


static func _section(data: Dictionary, key: String) -> Dictionary:
	var value: Variant = data.get(key, {})
	if value is Dictionary:
		return value
	return {}


## Com cache: é chamado dezenas de vezes por `_draw` do tabuleiro.
func _existing(path: String) -> String:
	if not _exists.has(path):
		_exists[path] = path != "" and ResourceLoader.exists(path)
	return path if _exists[path] else ""


func _entry(table: Dictionary, id: String) -> Dictionary:
	return _section(table, id)


func has_art(id: String) -> bool:
	if _chars.has(id):
		return texture_path(id) != "" and _existing(str(_entry(_chars, id).get("spriteframes", ""))) != ""
	var files: Array = _entry(_tiles, id).get("arquivos", [])
	for f in files:
		if _existing(str(f)) == "":
			return false
	return not files.is_empty()


## A fase só usa arte se tudo que aparece nela tem arte: nunca mistura estilos no tabuleiro.
func can_use_art(level: Dictionary, art_on: bool = true) -> bool:
	if not art_on or level.is_empty():
		return false
	var ids := {}
	for row in level.get("map", []):
		for ch in str(row):
			ids[ch] = true
	for gid in level.get("hand", []):
		ids[str(gid)] = true
	for e in level.get("enemies", []):
		ids[str(e["type"])] = true
	for id in ids:
		if not has_art(id):
			return false
	return true


## ESTILO 2.1: perfil virado para a direita; invasor sempre olha para a esquerda.
static func flip_h(is_enemy: bool, dir: int) -> bool:
	return is_enemy or dir == DIR_LEFT


static func tile_variant(x: int, y: int, n: int) -> int:
	return (x + 3 * y) % n if n > 1 else 0


func tile_path(sym: String, x: int, y: int) -> String:
	var files: Array = _entry(_tiles, sym).get("arquivos", [])
	if files.is_empty():
		return ""
	return _existing(str(files[tile_variant(x, y, files.size())]))


## Quantas casas (por lado) uma textura de piso cobre.
func tile_span(sym: String) -> int:
	return maxi(1, int(_entry(_tiles, sym).get("casas", 1)))


func texture_path(id: String) -> String:
	return _existing(str(_entry(_chars, id).get("arquivo", "")))


func frame_index(id: String, t: float) -> int:
	var e := _entry(_chars, id)
	var n := int(e.get("quadros", 0))
	if n <= 0:
		return 0
	return int(t * float(e.get("fps", 0))) % n


func frame_region(id: String, t: float) -> Rect2:
	if not _frames.has(id):
		var path := _existing(str(_entry(_chars, id).get("spriteframes", "")))
		if path == "":
			return Rect2()
		_frames[id] = load(path)
	var sf: SpriteFrames = _frames[id]
	var tex: AtlasTexture = sf.get_frame_texture("default", frame_index(id, t))
	return tex.region


func frame_size(id: String) -> Vector2:
	return _pair(_entry(_chars, id), "quadro")


func pivot(id: String) -> Vector2:
	return _pair(_entry(_chars, id), "pivo")


## Ponto do quadro que vai no meio da casa, na linha do chão: x do corpo, y dos pés.
func anchor(id: String) -> Vector2:
	var feet := pivot(id)
	return Vector2(float(_entry(_chars, id).get("centro", feet.x)), feet.y)


## Altura do quadro no tabuleiro, em casas.
func height_cells(id: String) -> float:
	return float(_entry(_chars, id).get("altura", 0.9))


## Alarga o sprite de personagens muito finos (1 = proporção original).
func width_scale(id: String) -> float:
	return float(_entry(_chars, id).get("largura", 1.0))


## Personagem que precisa de contorno claro para se destacar do piso.
func has_rim(id: String) -> bool:
	return bool(_entry(_chars, id).get("contorno", false))


static func _pair(e: Dictionary, key: String) -> Vector2:
	var v: Array = e.get(key, [0, 0])
	return Vector2(float(v[0]), float(v[1]))


func background_path() -> String:
	return _existing(str(_background.get("arquivo", "")))


func border_path() -> String:
	return _existing(str(_border.get("arquivo", "")))


## Medidas da moldura em px da textura: da borda até o vão (esq., cima, dir., baixo),
## espessura da madeira e lado do canto do 9-slice.
func border_metrics() -> Dictionary:
	var gap: Array = _border.get("vao", [0, 0, 0, 0])
	return {
		"left": float(gap[0]), "top": float(gap[1]), "right": float(gap[2]), "bottom": float(gap[3]),
		"wood": maxf(1.0, float(_border.get("madeira", 1))), "corner": float(_border.get("canto", 0)),
	}


func effect_for(kind: String, guardian: String = "") -> String:
	if kind == "act":
		return str(ACT_EFFECTS.get(guardian, ""))
	return str(KIND_EFFECTS.get(kind, ""))


func effect_path(effect_id: String) -> String:
	return _existing(str(_entry(_effects, effect_id).get("arquivo", "")))
