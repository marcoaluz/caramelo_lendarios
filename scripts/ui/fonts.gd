extends RefCounted
## Fontes do jogo (ESTILO_ARTE §15.1): Baloo 2 e Nunito. Tenta o estático; sem ele, usa a
## versão variável com `FontVariation` (eixo `wght`). A DejaVu Sans Bold fica na cadeia de
## fallback da fonte base (símbolos ★ ☆ ✓ ↶).

const DIR := "res://assets/fonts/"
const FALLBACK := DIR + "DejaVuSans-Bold.ttf"
## id -> [estático, variável, peso]
const WEIGHTS := {
	"title": ["Baloo2-ExtraBold.ttf", "Baloo2-Variable.ttf", 800],
	"bold": ["Baloo2-Bold.ttf", "Baloo2-Variable.ttf", 700],
	"medium": ["Baloo2-Medium.ttf", "Baloo2-Variable.ttf", 500],
	"body": ["Nunito-Bold.ttf", "Nunito-Variable.ttf", 700],
	"note": ["Nunito-Regular.ttf", "Nunito-Variable.ttf", 400],
}

static var _cache := {}


static func title_font() -> Font:
	return get_font("title")


static func bold_font() -> Font:
	return get_font("bold")


static func medium_font() -> Font:
	return get_font("medium")


static func body_font() -> Font:
	return get_font("body")


static func note_font() -> Font:
	return get_font("note")


## Fonte do peso `id` (chave de WEIGHTS), criada uma vez.
static func get_font(id: String) -> Font:
	if _cache.has(id):
		var cached: Font = _cache[id]
		return cached
	var row: Array = WEIGHTS[id]
	var font: Font = _make(str(row[0]), str(row[1]), int(row[2]))
	_cache[id] = font
	return font


## `get_font(id)` com a linha encurtada (`tight`), criada uma vez por (id, top, bottom).
static func tight_font(id: String, top: int, bottom: int) -> Font:
	var key := "%s|%d|%d" % [id, top, bottom]
	if not _cache.has(key):
		_cache[key] = tight(get_font(id), top, bottom)
	var f: Font = _cache[key]
	return f


## Variação de `base` com espaço extra (negativo encolhe) em cima e embaixo da linha.
static func tight(base: Font, top: int, bottom: int) -> Font:
	var fv := FontVariation.new()
	if base is FontVariation:
		var src: FontVariation = base
		fv.base_font = src.base_font
		fv.variation_opentype = src.variation_opentype.duplicate()
	else:
		fv.base_font = base
	fv.spacing_top = top
	fv.spacing_bottom = bottom
	return fv


static func _make(static_file: String, variable_file: String, weight: int) -> Font:
	if ResourceLoader.exists(DIR + static_file):
		return _with_fallback(load(DIR + static_file))
	var base := _with_fallback(load(DIR + variable_file))
	var fv := FontVariation.new()
	fv.base_font = base
	var tag := TextServerManager.get_primary_interface().name_to_tag("wght")
	fv.variation_opentype = {tag: weight}
	return fv


static func _with_fallback(f: FontFile) -> FontFile:
	if f.fallbacks.is_empty() and ResourceLoader.exists(FALLBACK):
		var fb: FontFile = load(FALLBACK)
		f.fallbacks = [fb]
	return f
