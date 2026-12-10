extends RefCounted
## P-ARTE: catálogo da arte (data/arte.json). Só interface (MIGRACAO_ARTE §5): responde o que
## tem arte, onde está o arquivo e qual quadro desenhar. Catálogo ou arquivo ausente = sem arte.

const DEFAULT_PATH := "res://data/arte.json"
const DIR_LEFT := 3
const ACT_EFFECTS := {"caramelo": "latido"}  # o Saci não: o redemoinho já está no sprite
## Efeito que cai nas casas alcançadas pelo `act` (nunca sobre quem age): o golpe do Saci.
const REACH_EFFECTS := {"saci": "redemoinho"}
const KIND_EFFECTS := {
	"splash": "splash", "drown": "afogar", "bump": "impacto", "tonto": "tonto",
	"hit": "impacto", "burn": "impacto",
}

## Momento (evento do jogo, mais "win"/"lose") -> animação do personagem. Quem não tem a
## animação em "animacoes" no catálogo continua no parado.
const EVENT_ANIMS := {
	"act": "acao", "move": "escorrega", "pull": "escorrega", "drop": "escorrega",
	"drown": "afogando", "firm": "firme", "win": "comemora", "lose": "assustado",
}

## P29: pacote da interface (ids do art/manifesto.json). Entra inteiro ou não entra.
const UI_PACK := [
	"fundo_menu", "logo_titulo_v3", "moldura_tabuleiro_v3",
	"ui_botao_primario", "ui_botao_secundario", "ui_botao_perigo", "ui_botao_redondo",
	"ui_painel", "ui_barra_mao", "ui_slot_guardiao", "ui_badge_ordem",
	"ui_estrela_cheia", "ui_estrela_vazia", "ui_cadeado",
	"icone_moeda", "icone_fragmento", "icone_dica", "icone_config", "icone_som",
	"icone_musica", "icone_voltar", "icone_fechar", "icone_compartilhar",
	"icone_calendario", "icone_video_anuncio", "icone_check", "icone_tentar_de_novo",
	"icone_velocidade",
]

var _ui: Dictionary = {}
var _chars: Dictionary = {}
var _tiles: Dictionary = {}
var _background: Dictionary = {}
var _border: Dictionary = {}
var _effects: Dictionary = {}
var _portraits: Dictionary = {}
var _marks: Dictionary = {}
var _effect_frames := {}  # id -> SpriteFrames ou null
var _frames := {}  # id -> SpriteFrames
var _anim_frames := {}  # caminho do .tres -> SpriteFrames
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
	_ui = _section(data, "ui")
	_chars = _section(data, "personagens")
	_tiles = _section(data, "terrenos")
	_background = _section(data, "fundo")
	_border = _section(data, "moldura")
	_effects = _section(data, "efeitos")
	_portraits = _section(data, "retratos")
	_marks = _section(data, "marcas")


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


func has_ui_pack() -> bool:
	for id in UI_PACK:
		if _existing(str(_entry(_ui, id).get("arquivo", ""))) == "":
			return false
	return true


func ui_path(id: String) -> String:
	if not _ui.has(id) or not has_ui_pack():
		return ""
	return _existing(str(_entry(_ui, id).get("arquivo", "")))


func has_art(id: String) -> bool:
	if _chars.has(id):
		if texture_path(id) == "":
			return false
		if is_still(id):  # quadro de altura 0 não desenha nada
			return frame_size(id).y > 0.0
		return _existing(str(_entry(_chars, id).get("spriteframes", ""))) != ""
	var files: Array = _entry(_tiles, id).get("arquivos", [])
	for f in files:
		if _existing(str(f)) == "":
			return false
	return not files.is_empty()


## Imagem parada: um quadro só e nenhum SpriteFrames declarado.
func is_still(id: String) -> bool:
	var e := _entry(_chars, id)
	return not e.has("spriteframes") and int(e.get("quadros", 0)) <= 1


## Marca de chão (rio sujo, pegada, fogo); "" se ausente.
func mark_path(id: String) -> String:
	return _existing(str(_entry(_marks, id).get("arquivo", "")))


## Quantas casas (por lado) a textura da marca cobre.
func mark_span(id: String) -> int:
	return maxi(1, int(_entry(_marks, id).get("casas", 1)))


## Uma chama solta dentro da marca de fogo (px), para o ícone pequeno da pré-visualização.
func flame_crop() -> Rect2:
	var v: Array = _entry(_marks, "fogo_chao").get("chama", [0, 0, 0, 0])
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))


## Só o cenário decide (MIGRACAO_ARTE §5): moldura, piso de Mata e pisos de rio/pedra usados.
## Trilha sem piso é pintada por cima da Mata; peça sem arte vira ficha.
func can_use_art(level: Dictionary, art_on: bool = true) -> bool:
	if not art_on or level.is_empty() or border_path() == "" or not has_art("."):
		return false
	for row in level.get("map", []):
		for ch in str(row):
			if ch in ["~", "#"] and not has_art(ch):
				return false
	return true


func portrait_path(id: String) -> String:
	return _existing(str(_entry(_portraits, id).get("arquivo", "")))


## Recorte (px) do busto dentro da imagem do retrato; Rect2() = imagem inteira.
func portrait_crop(id: String) -> Rect2:
	var v: Array = _entry(_portraits, id).get("recorte", [0, 0, 0, 0])
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))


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
	if is_still(id):
		return Rect2(Vector2.ZERO, frame_size(id))
	if not _frames.has(id):
		var path := _existing(str(_entry(_chars, id).get("spriteframes", "")))
		if path == "":
			return Rect2()
		_frames[id] = load(path)
	var sf: SpriteFrames = _frames[id]
	return region_of(sf.get_frame_texture("default", frame_index(id, t)))


## Região de um quadro: o recorte do atlas, ou a textura inteira se for imagem solta.
static func region_of(tex: Texture2D) -> Rect2:
	if tex is AtlasTexture:
		return (tex as AtlasTexture).region
	return Rect2() if tex == null else Rect2(Vector2.ZERO, tex.get_size())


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


## Personagem de rio: pisa numa poça com ondas em vez de fazer sombra.
func in_water(id: String) -> bool:
	return bool(_entry(_chars, id).get("agua", false))


## Personagem que precisa de contorno claro para se destacar do piso.
func has_rim(id: String) -> bool:
	return bool(_entry(_chars, id).get("contorno", false))


static func _pair(e: Dictionary, key: String) -> Vector2:
	var v: Array = e.get(key, [0, 0])
	return Vector2(float(v[0]), float(v[1]))


static func anim_for(kind: String) -> String:
	return str(EVENT_ANIMS.get(kind, ""))


## Entrada da animação `anim` de `id` (arquivo, spriteframes, quadro, pivo, centro, altura);
## {} se o personagem não tem arte, não declara a animação ou falta arquivo.
func anim_entry(id: String, anim: String) -> Dictionary:
	var e := _section(_section(_entry(_chars, id), "animacoes"), anim)
	if e.is_empty() or not has_art(id) or _pair(e, "quadro").y <= 0.0:
		return {}
	for key in ["arquivo", "spriteframes"]:
		if _existing(str(e.get(key, ""))) == "":
			return {}
	return e


func _anim_sheet(e: Dictionary) -> SpriteFrames:
	var path := str(e["spriteframes"])
	if not _anim_frames.has(path):
		_anim_frames[path] = load(path)
	return _anim_frames[path]


## Segundos da animação inteira; 0 sem ela.
func anim_duration(id: String, anim: String) -> float:
	var e := anim_entry(id, anim)
	if e.is_empty():
		return 0.0
	var sf := _anim_sheet(e)
	return sf.get_frame_count("default") / sf.get_animation_speed("default")


## O que desenhar no instante `t`: {texture, region, size, anchor, height}. Sem `anim` (ou sem
## a animação) é o parado em laço; a animação não tem laço e para no último quadro.
func pose(id: String, anim: String, t: float, idle_t: float) -> Dictionary:
	var e := anim_entry(id, anim)
	if e.is_empty():
		return {
			"texture": texture_path(id), "region": frame_region(id, idle_t),
			"size": frame_size(id), "anchor": anchor(id), "height": height_cells(id),
		}
	var sf := _anim_sheet(e)
	var index := clampi(int(t * sf.get_animation_speed("default")), 0, sf.get_frame_count("default") - 1)
	return {
		"texture": str(e["arquivo"]), "region": region_of(sf.get_frame_texture("default", index)),
		"size": _pair(e, "quadro"), "anchor": Vector2(float(e["centro"]), _pair(e, "pivo").y),
		"height": float(e["altura"]),
	}


## Fundo da fase: o do capítulo em "capitulos", se houver o arquivo; senão o padrão.
func background_path(chapter: int = -1) -> String:
	var own := _existing(str(_section(_background, "capitulos").get(str(chapter), "")))
	return own if own != "" else _existing(str(_background.get("arquivo", "")))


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


func reach_effect_for(guardian: String) -> String:
	return str(REACH_EFFECTS.get(guardian, ""))


## Animação do efeito; null = só a imagem parada.
func effect_frames(effect_id: String) -> SpriteFrames:
	if not _effect_frames.has(effect_id):
		var path := _existing(str(_entry(_effects, effect_id).get("spriteframes", "")))
		_effect_frames[effect_id] = null if path == "" else load(path)
	return _effect_frames[effect_id]


func effect_duration(effect_id: String) -> float:
	var sf := effect_frames(effect_id)
	if sf == null:
		return 0.0
	return sf.get_frame_count("default") / sf.get_animation_speed("default")


## Quadro do efeito no instante `t`, sem laço (para no último); null sem animação.
func effect_frame(effect_id: String, t: float) -> Texture2D:
	var sf := effect_frames(effect_id)
	if sf == null:
		return null
	var index := mini(int(t * sf.get_animation_speed("default")), sf.get_frame_count("default") - 1)
	return sf.get_frame_texture("default", index)


func effect_region(effect_id: String, t: float) -> Rect2:
	return region_of(effect_frame(effect_id, t))
