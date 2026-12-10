extends "res://tests/base_test.gd"
## P-ARTE: integração da arte no tabuleiro (Capítulo 0 animado; resto do elenco em imagem parada).
## Especificação: docs/MIGRACAO_ARTE.md §5 e §5.1, com o recorte do Marco (2026-12-07).
## A arte é só interface: nada aqui muda regra, teste de regra ou golden.
##
## ====================================================================================
## CONTRATO PARA O DEV
##
## 1) data/arte.json (caminhos sempre "res://..." completos, nunca art/raw):
## {
##   "personagens": {                      // chaves = ids de guardians.gd / enemies.gd
##     "saci": {
##       "arquivo": "res://assets/sprites/saci/saci_parado_v3.png",  // folha
##       "spriteframes": "res://assets/sprites/saci/saci_parado_v3.tres",
##       "quadro": [476, 644],             // largura, altura de um quadro (px)
##       "quadros": 10, "fps": 8, "laco": true,
##       "pivo": [224, 630],               // pés, em px dentro do quadro; igual ao .tscn:
##                                         // (w/2 - offset.x, h/2 - offset.y)
##       "estilo": "v3", "pacote": "cap0"
##     }, ...                              // caramelo usa caramelo_idle_v3.*
##   },
##   "terrenos": {                         // chaves = símbolos de terrain.gd: ".", "~", "#"
##     ".": {"arquivos": ["res://assets/tiles/mata/....png"]}, ...   // 1 ou mais variações
##   },
##   "fundo":   {"arquivo": "res://assets/backgrounds/....png"},
##   "moldura": {"arquivo": "res://assets/ui/moldura/....png"},
##   "efeitos": {"latido": {"arquivo": "res://assets/fx/..."}, "splash": ..., "afogar": ...,
##               "impacto": ..., "tonto": ...}
## }
##
## 2) scripts/ui/art_catalog.gd (extends RefCounted; sem class_name obrigatório)
##   static func load_from(path := "res://data/arte.json") -> RefCounted
##       Nunca devolve null. Arquivo ausente ou JSON inválido = catálogo vazio.
##   func has_art(id: String) -> bool
##       id de guardião, de invasor ou símbolo de terreno. true só se há entrada E o(s)
##       arquivo(s) dela existe(m).
##   func can_use_art(level: Dictionary, art_on: bool = true) -> bool
##       Só o cenário decide (Marco, 2026-12-07): art_on E fase não vazia E moldura E piso de
##       Mata E piso dos símbolos "~"/"#" presentes em level["map"] ("=" não tem piso próprio
##       e não derruba a arte). Peça sem arte NÃO derruba: vira ficha (test_p29_ajustes.gd).
##   static func flip_h(is_enemy: bool, dir: int) -> bool
##       invasor: sempre true; guardião: true só com dir 3 (esquerda).
##   static func tile_variant(x: int, y: int, n: int) -> int
##       (x + 3*y) % n; n <= 1 devolve 0.
##   func tile_path(sym: String, x: int, y: int) -> String     // "" se não há arte
##   func texture_path(id: String) -> String                   // folha do personagem ou ""
##   func frame_index(id: String, t: float) -> int             // int(t * fps) % quadros
##   func frame_region(id: String, t: float) -> Rect2          // região do quadro na folha
##   func frame_size(id: String) -> Vector2
##   func pivot(id: String) -> Vector2
##   func background_path() -> String                          // "" se ausente
##   func border_path() -> String                              // moldura; "" se ausente
##   func effect_for(kind: String, guardian: String = "") -> String
##       id do efeito parado do evento: act+caramelo "latido", act+saci "" (o Saci já tem
##       o redemoinho no sprite), splash "splash", drown "afogar", bump "impacto",
##       tonto "tonto"; sem efeito "". (hit/burn: livre, desde que o id exista.)
##   func effect_path(effect_id: String) -> String             // "" se ausente
##
## 3) scripts/board.gd
##   var art: RefCounted      // catálogo (padrão: load_from()); trocável antes de desenhar
##   var art_enabled: bool    // a tela Jogo copia app.settings.arte ao abrir a fase
##   func uses_art() -> bool  // art.can_use_art(level, art_enabled); false sem fase
##
## 5) Elenco em imagem parada (o ET também tem arte). "personagens" ganha os ids de STILLS:
##    {"arquivo": ".../<pasta>/<pasta>_base_v3.png", "quadro": [w, h], "quadros": 1,
##     "pivo": [x, y], "estilo": "v3", ...}, SEM "spriteframes". has_art vale só com o arquivo;
##    frame_region devolve sempre Rect2(0, 0, quadro). Quem declara "spriteframes" ou tem
##    mais de 1 quadro continua precisando dele.
##    "terrenos" ganha "=" (assets/tiles/trilha/).
##    Nova seção "marcas": {"rio_sujo": {"arquivo": ".../tiles/rio_sujo/rio_sujo_v3.png"},
##    "pegada": {... overlay/pegada_v3.png}, "fogo_chao": {... overlay/fogo_chao_v3.png}}
##    art_catalog.gd: func mark_path(id: String) -> String        // "" se ausente
##    board.gd: func floor_path(cell: Vector2i) -> String         // piso pintado na casa;
##    rio em dirty_cells = mark_path("rio_sujo"); "" sem uses_art()
##
## 4) scripts/ui/settings.gd: var arte: bool = true, chave "arte" da seção "ajustes".
##    scripts/ui/settings_screen.gd: var art_btn: Button, texto "Arte: ligada" /
##    "Arte: desligada"; apertar alterna e salva.
## ====================================================================================

const CATALOG_SCRIPT := "res://scripts/ui/art_catalog.gd"
const CATALOG := "res://data/arte.json"
const SettingsScript = preload("res://scripts/ui/settings.gd")
const BoardScript = preload("res://scripts/board.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Terrain = preload("res://scripts/data/terrain.gd")
const UiDriver = preload("res://tools/ui_driver.gd")

const PROFILE := "user://teste_arte_perfil.cfg"
const SETTINGS := "user://teste_arte_ajustes.cfg"
const LEGACY := "user://teste_arte_sem_legado.cfg"
const TEMP_CATALOG := "user://teste_arte_catalogo.json"
const NO_CATALOG := "user://teste_arte_nao_existe.json"
const UNFINISHED := "o teste não chegou ao fim (erro de execução)"

## id -> [nome base dos arquivos, número de quadros]
const CHARACTERS := {
	"caramelo": ["caramelo_idle_v3", 12],
	"iara": ["iara_parado_v3", 12],
	"saci": ["saci_parado_v3", 10],
	"turista": ["turista_parado_v3", 12],
	"lenhador": ["lenhador_parado_v3", 12],
	"grileiro": ["grileiro_parado_v3", 12],
	"trator": ["trator_parado_v3", 12],
}
const ART_TERRAINS := [".", "~", "#", "="]
## Parados animados fora do pacote cap0 (sem .tscn): id -> [pasta em assets/sprites/, quadros]
const ANIMATED := {
	"curupira": ["curupira", 12], "batatao": ["batatao", 12], "boitata": ["boitata", 12],
	"boto": ["boto", 12], "galafuz": ["galafuz", 12], "cobra": ["cobra_grande", 12],
	"garimpeiro": ["garimpeiro", 12], "drone": ["drone", 12],
}
## Imagem parada: id -> pasta em assets/sprites/
const STILLS := {
	"mula": "mula", "lobisomem": "lobisomem", "mae_de_ouro": "mae_de_ouro",
	"influencer": "influencer", "et_varginha": "et_varginha",
}
## Só no catálogo, para pré-visualização (tools/preview_elenco.gd): ainda não são peças do jogo.
const PREVIEW_ONLY := {
	"cuca": "cuca/cuca_base_v3", "caipora": "caipora/caipora_base_v3",
	"boi_bumba": "boi_bumba/boi_bumba_base_v3",
	"negrinho_pastoreiro": "negrinho_pastoreiro/negrinho_pastoreiro_montado_base_v3",
}
const MARKS := {
	"rio_sujo": "res://assets/tiles/rio_sujo/rio_sujo_v3.png",
	"pegada": "res://assets/tiles/overlay/pegada_v3.png",
	"fogo_chao": "res://assets/tiles/overlay/fogo_chao_v3.png",
}


# ------------------------------------------------------------------ apoio
# `_begin`/`_end` impedem que um erro de execução no meio do teste conte como "ok".

func _begin() -> void:
	erros.append(UNFINISHED)


func _end() -> void:
	erros.erase(UNFINISHED)


func _script() -> GDScript:
	if not ResourceLoader.exists(CATALOG_SCRIPT):
		ok(false, "falta " + CATALOG_SCRIPT)
		return null
	var s: GDScript = load(CATALOG_SCRIPT)
	return s


func _catalog(path: String = CATALOG) -> RefCounted:
	var s := _script()
	if s == null:
		return null
	if path == CATALOG and not FileAccess.file_exists(CATALOG):
		ok(false, "falta " + CATALOG)
		return null
	var c: RefCounted = s.call("load_from", path)
	ok(c != null, "load_from nunca devolve null")
	return c


func _raw() -> Dictionary:
	if not FileAccess.file_exists(CATALOG):
		ok(false, "falta " + CATALOG)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	ok(parsed is Dictionary, "data/arte.json é um objeto JSON")
	if not parsed is Dictionary:
		return {}
	var d: Dictionary = parsed
	for k in ["personagens", "terrenos", "fundo", "moldura", "efeitos"]:
		ok(d.has(k), "arte.json sem a chave " + k)
		if not d.has(k):
			return {}
	return d


func _temp_catalog(text: String) -> RefCounted:
	var f := FileAccess.open(TEMP_CATALOG, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	var c := _catalog(TEMP_CATALOG)
	DirAccess.remove_absolute(TEMP_CATALOG)
	return c


## Todo personagem com folha animada: id -> [caminho sem extensão, número de quadros]
func _sheets() -> Dictionary:
	var out := {}
	for id in CHARACTERS:
		out[id] = ["res://assets/sprites/%s/%s" % [id, CHARACTERS[id][0]], CHARACTERS[id][1]]
	for id in ANIMATED:
		var folder: String = ANIMATED[id][0]
		out[id] = ["res://assets/sprites/%s/%s_parado_v3" % [folder, folder], ANIMATED[id][1]]
	return out


func _level(id: String) -> Dictionary:
	return LevelLoader.load_file(id)


func _check_file(path: String, prefix: String, msg: String) -> void:
	ok(path.begins_with(prefix), "%s: '%s' deveria começar com %s" % [msg, path, prefix])
	ok(ResourceLoader.exists(path), "%s: arquivo não existe (ou não importado): %s" % [msg, path])


func _clean() -> void:
	for f in [PROFILE, SETTINGS]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func _app() -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	app.set_mode("teste")
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


func _level_index(app: Control, id: String) -> int:
	for i in app.levels.size():
		if app.levels[i]["id"] == id:
			return i
	return -1


func _board_ready(app: Control) -> bool:
	var board: Control = app.game.board
	var ready: bool = board.has_method("uses_art") and board.get("art_enabled") != null
	ok(ready, "board.gd precisa de art, art_enabled e uses_art()")
	return ready


# ------------------------------------------------------------------ catálogo válido

func test_catalogo_tem_o_elenco_inteiro_menos_o_et_com_ids_validos() -> void:
	_begin()
	var d := _raw()
	if not d.is_empty():
		var chars: Dictionary = d["personagens"]
		var ids: Array = chars.keys()
		ids.sort()
		var expected: Array = CHARACTERS.keys() + ANIMATED.keys() + STILLS.keys() + PREVIEW_ONLY.keys()
		expected.sort()
		eq(ids, expected, "personagens do catálogo")
		for id in ids:
			if PREVIEW_ONLY.has(id):
				continue
			ok(Guardians.GUARDIANS.has(id) or Enemies.ENEMIES.has(id), "id desconhecido: " + str(id))
	_end()


func test_catalogo_personagens_apontam_para_as_folhas_paradas_aprovadas() -> void:
	_begin()
	var d := _raw()
	if not d.is_empty():
		var chars: Dictionary = d["personagens"]
		var sheets := _sheets()
		for id in sheets:
			ok(chars.has(id), "falta " + id)
			if not chars.has(id):
				continue
			var e: Dictionary = chars[id]
			var base: String = sheets[id][0]
			eq(str(e.get("arquivo", "")), base + ".png", id + ": arquivo")
			eq(str(e.get("spriteframes", "")), base + ".tres", id + ": spriteframes")
			ok(ResourceLoader.exists(base + ".png"), id + ": png existe")
			ok(ResourceLoader.exists(base + ".tres"), id + ": tres existe")
			eq(str(e.get("estilo", "")), "v3", id + ": estilo")
			if CHARACTERS.has(id):
				eq(str(e.get("pacote", "")), "cap0", id + ": pacote")
	_end()


func test_catalogo_quadro_quadros_fps_e_laco_conferem_com_o_spriteframes() -> void:
	_begin()
	var d := _raw()
	if not d.is_empty():
		var chars: Dictionary = d["personagens"]
		var sheets := _sheets()
		for id in sheets:
			var e: Dictionary = chars.get(id, {})
			var sf_path: String = str(e.get("spriteframes", ""))
			ok(ResourceLoader.exists(sf_path), id + ": spriteframes existe")
			if not ResourceLoader.exists(sf_path):
				continue
			var sf: SpriteFrames = load(sf_path)
			var n: int = sheets[id][1]
			eq(int(e.get("quadros", 0)), n, id + ": quadros no catálogo")
			eq(sf.get_frame_count("default"), n, id + ": quadros no .tres")
			eq(int(e.get("fps", 0)), 8, id + ": fps")
			eq(bool(e.get("laco", false)), true, id + ": laço")
			var first: AtlasTexture = sf.get_frame_texture("default", 0)
			var size: Array = e.get("quadro", [0, 0])
			eq(Vector2(size[0], size[1]), first.region.size, id + ": tamanho do quadro")
	_end()


func test_catalogo_pivo_fica_nos_pes_como_na_cena_aprovada() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		for id in CHARACTERS:
			var scene: PackedScene = load("res://assets/sprites/%s/%s.tscn" % [id, CHARACTERS[id][0]])
			var node: AnimatedSprite2D = scene.instantiate()
			var offset: Vector2 = node.offset
			node.free()
			var size: Vector2 = cat.call("frame_size", id)
			var pivot: Vector2 = cat.call("pivot", id)
			var feet := size / 2.0 - offset
			ok(pivot.distance_to(feet) <= 4.0, "%s: pivô %s longe dos pés %s" % [id, str(pivot), str(feet)])
			ok(pivot.y > size.y * 0.85 and pivot.y <= size.y, id + ": pivô na base do quadro")
	_end()


func test_catalogo_terrenos_mata_rio_pedra_com_arquivos_em_assets() -> void:
	_begin()
	var d := _raw()
	if not d.is_empty():
		var terr: Dictionary = d["terrenos"]
		var syms: Array = terr.keys()
		syms.sort()
		var expected: Array = ART_TERRAINS.duplicate()
		expected.sort()
		eq(syms, expected, "terrenos do catálogo")
		for sym in syms:
			ok(Terrain.TERRAIN.has(sym), "símbolo desconhecido: " + str(sym))
			var files: Array = terr[sym].get("arquivos", [])
			ok(not files.is_empty(), str(sym) + ": ao menos uma variação")
			for f in files:
				_check_file(str(f), "res://assets/tiles/", "terreno " + str(sym))
	_end()


func test_catalogo_fundo_moldura_e_efeitos_parados_existem() -> void:
	_begin()
	var d := _raw()
	var cat := _catalog()
	if not d.is_empty() and cat != null:
		_check_file(str(cat.call("background_path")), "res://assets/backgrounds/", "fundo")
		_check_file(str(cat.call("border_path")), "res://assets/ui/moldura/", "moldura")
		for id in ["latido", "splash", "afogar", "impacto", "tonto"]:
			_check_file(str(cat.call("effect_path", id)), "res://assets/fx/", "efeito " + id)
		var effects: Dictionary = d["efeitos"]
		for id in effects:
			_check_file(str(effects[id].get("arquivo", "")), "res://assets/fx/", "efeito " + str(id))
		eq(str(cat.call("effect_path", "nada")), "", "efeito desconhecido não tem arquivo")
	_end()


# ------------------------------------------------------------------ tem arte / fase usa arte

func test_tem_arte_so_para_o_que_existe_hoje() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		for id in CHARACTERS:
			eq(cat.call("has_art", id), true, "tem arte: " + id)
		for id in ANIMATED:
			eq(cat.call("has_art", id), true, "tem arte: " + id)
		for id in STILLS:
			eq(cat.call("has_art", id), true, "tem arte: " + id)
		for sym in ART_TERRAINS:
			eq(cat.call("has_art", sym), true, "tem arte: " + sym)
		for id in PREVIEW_ONLY:
			eq(cat.call("has_art", id), true, "pré-visualização tem arte: " + id)
		eq(cat.call("has_art", "nada"), false, "sem arte: nada")
	_end()


func test_pecas_so_de_previa_nao_entram_no_jogo() -> void:
	_begin()
	for id in PREVIEW_ONLY:
		ok(not Guardians.GUARDIANS.has(id) and not Enemies.ENEMIES.has(id), id + ": não é peça do jogo")
		ok(ResourceLoader.exists("res://assets/sprites/%s.png" % PREVIEW_ONLY[id]), id + ": png importado")
	var raw := FileAccess.get_file_as_string("res://data/capitulos.json")
	for id in PREVIEW_ONLY:
		ok(not raw.contains('"%s"' % id), id + ": fora de data/capitulos.json")
	_end()


func test_imagem_parada_sem_altura_nao_tem_arte() -> void:
	_begin()
	var d := _raw()
	if not d.is_empty():
		var data: Dictionary = d.duplicate(true)
		data["personagens"]["influencer"]["quadro"] = [512, 0]
		var cat := _temp_catalog(JSON.stringify(data))
		if cat != null:
			eq(cat.call("has_art", "influencer"), false, "quadro de altura 0")
			eq(cat.call("has_art", "mula"), true, "as outras seguem com arte")
	_end()


func test_todas_as_fases_do_capitulo_0_podem_usar_arte() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		for i in range(1, 11):
			var id := "p%02d" % i
			eq(cat.call("can_use_art", _level(id)), true, id + " usa arte")
	_end()


func test_peca_ou_trilha_sem_arte_nao_tira_o_tabuleiro_pintado() -> void:
	_begin()
	var d := _raw()
	var cat: RefCounted = null
	if not d.is_empty():
		var data: Dictionary = d.duplicate(true)
		data["personagens"].erase("drone")
		data["personagens"].erase("et_varginha")
		data["terrenos"].erase("=")
		cat = _temp_catalog(JSON.stringify(data))
	if cat != null:
		eq(cat.call("has_art", "drone"), false, "catálogo temporário: drone sem arte")
		eq(cat.call("has_art", "et_varginha"), false, "catálogo temporário: ET sem arte")
		eq(cat.call("has_art", "="), false, "catálogo temporário: Trilha sem arte")
		var plain := ["......", "..L...", "......", "......", "......", "......"]
		var trail := ["......", "..L...", "..=...", "......", "......", "......"]
		eq(cat.call("can_use_art", fase(plain, ["caramelo"])), true, "fase só com o que tem arte")
		eq(cat.call("can_use_art", fase(trail, ["caramelo"])), true, "uma casa de Trilha")
		eq(cat.call("can_use_art", fase(plain, ["caramelo", "et_varginha"])), true, "guardião da mão sem arte")
		var drone := ["......", "..L...", "...V..", "......", "......", "......"]
		eq(cat.call("can_use_art", fase(drone, ["caramelo"])), true, "um invasor sem arte")
	_end()


func test_arte_desligada_nao_usa_arte_em_fase_nenhuma() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		eq(cat.call("can_use_art", _level("p01"), false), false, "p01 com arte desligada")
		eq(cat.call("can_use_art", _level("p10"), false), false, "p10 com arte desligada")
	_end()


func test_sem_catalogo_ou_catalogo_invalido_nao_ha_arte() -> void:
	_begin()
	var missing := _catalog(NO_CATALOG)
	var broken := _temp_catalog("isto não é json {")
	for cat in [missing, broken]:
		if cat == null:
			continue
		eq(cat.call("has_art", "caramelo"), false, "catálogo vazio: sem personagem")
		eq(cat.call("has_art", "."), false, "catálogo vazio: sem terreno")
		eq(cat.call("can_use_art", _level("p01")), false, "catálogo vazio: fase sem arte")
		eq(str(cat.call("background_path")), "", "catálogo vazio: sem fundo")
		eq(str(cat.call("border_path")), "", "catálogo vazio: sem moldura")
		eq(str(cat.call("texture_path", "caramelo")), "", "catálogo vazio: sem folha")
		eq(str(cat.call("tile_path", ".", 0, 0)), "", "catálogo vazio: sem piso")
	_end()


func test_arquivo_ausente_conta_como_sem_arte() -> void:
	_begin()
	var d := _raw()
	if not d.is_empty():
		var copy: Dictionary = d.duplicate(true)
		copy["personagens"]["saci"]["arquivo"] = "res://assets/sprites/saci/nao_existe.png"
		copy["terrenos"]["~"]["arquivos"] = ["res://assets/tiles/rio/nao_existe.png"]
		var cat := _temp_catalog(JSON.stringify(copy))
		if cat != null:
			eq(cat.call("has_art", "saci"), false, "folha ausente")
			eq(cat.call("has_art", "~"), false, "piso ausente")
			eq(cat.call("has_art", "caramelo"), true, "os outros continuam")
			eq(cat.call("can_use_art", _level("p01")), true, "p01 não usa saci nem rio")
			eq(cat.call("can_use_art", _level("p04")), true, "p04: o Saci sem folha vira ficha")
			eq(cat.call("can_use_art", _level("p06")), false, "p06 usa o rio")
	_end()


# ------------------------------------------------------------------ espelho, piso, quadro, efeito

func test_guardiao_espelha_so_para_a_esquerda() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		eq(cat.call("flip_h", false, CIMA), false, "guardião para cima")
		eq(cat.call("flip_h", false, DIREITA), false, "guardião para a direita")
		eq(cat.call("flip_h", false, BAIXO), false, "guardião para baixo")
		eq(cat.call("flip_h", false, ESQUERDA), true, "guardião para a esquerda")
	_end()


func test_invasor_e_sempre_espelhado() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		for d in [CIMA, DIREITA, BAIXO, ESQUERDA]:
			eq(cat.call("flip_h", true, d), true, "invasor na direção %d" % d)
	_end()


func test_variacao_de_piso_e_deterministica_por_casa() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		for y in 6:
			for x in 6:
				eq(cat.call("tile_variant", x, y, 3), (x + 3 * y) % 3, "3 variações em (%d,%d)" % [x, y])
				eq(cat.call("tile_variant", x, y, 2), (x + 3 * y) % 2, "2 variações em (%d,%d)" % [x, y])
				eq(cat.call("tile_variant", x, y, 1), 0, "1 variação em (%d,%d)" % [x, y])
		eq(cat.call("tile_variant", 2, 3, 0), 0, "sem variação não divide por zero")
	_end()


func test_caminho_do_piso_segue_a_variacao() -> void:
	_begin()
	var d := _raw()
	var cat := _catalog()
	if not d.is_empty() and cat != null:
		for sym in ART_TERRAINS:
			var files: Array = d["terrenos"].get(sym, {}).get("arquivos", [])
			ok(not files.is_empty(), sym + ": sem arquivos")
			if files.is_empty():
				continue
			for cell in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 4), Vector2i(5, 5)]:
				var expected: String = files[(cell.x + 3 * cell.y) % files.size()]
				eq(str(cat.call("tile_path", sym, cell.x, cell.y)), expected, "%s em %s" % [sym, str(cell)])
		eq(str(cat.call("tile_path", "x", 0, 0)), "", "símbolo sem arte")
	_end()


func test_quadro_atual_avanca_a_8_fps_e_volta_ao_inicio() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		var sheets := _sheets()
		for id in sheets:
			var n: int = sheets[id][1]
			eq(cat.call("frame_index", id, 0.0), 0, id + ": começo")
			eq(cat.call("frame_index", id, 0.12), 0, id + ": antes de 1/8 s")
			eq(cat.call("frame_index", id, 0.13), 1, id + ": depois de 1/8 s")
			eq(cat.call("frame_index", id, (n - 0.5) / 8.0), n - 1, id + ": último quadro")
			eq(cat.call("frame_index", id, (n + 0.5) / 8.0), 0, id + ": laço")
		eq(cat.call("frame_index", "saci", 10.5 / 8.0), 0, "saci volta com 10 quadros")
		eq(cat.call("frame_index", "iara", 10.5 / 8.0), 10, "iara segue até 12")
	_end()


func test_regiao_do_quadro_bate_com_a_folha() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		var sheets := _sheets()
		for id in sheets:
			var base: String = sheets[id][0]
			eq(str(cat.call("texture_path", id)), base + ".png", id + ": folha")
			var sf: SpriteFrames = load(base + ".tres")
			var sheet: Texture2D = load(base + ".png")
			eq(sf.get_frame_count("default"), sheets[id][1], id + ": quadros no .tres")
			for i in sf.get_frame_count("default"):
				var tex: AtlasTexture = sf.get_frame_texture("default", i)
				eq(tex.atlas.resource_path, base + ".png", "%s quadro %d: folha do .tres" % [id, i])
				ok(Rect2(Vector2.ZERO, sheet.get_size()).encloses(tex.region), "%s quadro %d fora da folha" % [id, i])
				eq(cat.call("frame_region", id, (i + 0.5) / 8.0), tex.region, "%s quadro %d" % [id, i])
		# Sem .tscn para comparar o pivô: vale a mesma faixa exigida das imagens paradas.
		for id in ANIMATED:
			var size: Vector2 = cat.call("frame_size", id)
			var pivot: Vector2 = cat.call("pivot", id)
			ok(size.x > 0 and size.y > 0, id + ": quadro com tamanho")
			ok(pivot.x > 0.0 and pivot.x < size.x and pivot.y > size.y * 0.5, "%s: pivô %s" % [id, str(pivot)])
	_end()


func test_efeito_parado_por_evento() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		eq(str(cat.call("effect_for", "act", "caramelo")), "latido", "latido do Caramelo")
		eq(str(cat.call("effect_for", "splash")), "splash", "splash")
		eq(str(cat.call("effect_for", "drown")), "afogar", "afogar")
		eq(str(cat.call("effect_for", "bump")), "impacto", "bateu")
		eq(str(cat.call("effect_for", "tonto")), "tonto", "tonto")
		eq(str(cat.call("effect_for", "move")), "", "andar não tem efeito")
		eq(str(cat.call("effect_for", "defeat")), "", "derrota é tween")
		for kind in ["hit", "burn"]:
			var id: String = cat.call("effect_for", kind)
			ok(id == "" or str(cat.call("effect_path", id)) != "", kind + ": efeito sem arquivo")
	_end()


func test_saci_nao_recebe_redemoinho_por_cima() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		eq(str(cat.call("effect_for", "act", "saci")), "", "o sprite do Saci já tem o redemoinho")
	_end()


# ------------------------------------------------------------------ ajuste "Arte"

func test_ajuste_arte_vem_ligado_por_padrao() -> void:
	_begin()
	_clean()
	var s: RefCounted = SettingsScript.load_from(SETTINGS)
	eq(s.get("arte"), true, "sem arquivo: arte ligada")
	var cf := ConfigFile.new()
	cf.set_value("ajustes", "velocidade", 2)  # arquivo antigo, sem a chave
	cf.save(SETTINGS)
	eq(SettingsScript.load_from(SETTINGS).get("arte"), true, "arquivo antigo: arte ligada")
	cf.set_value("ajustes", "arte", "sim")
	cf.save(SETTINGS)
	eq(SettingsScript.load_from(SETTINGS).get("arte"), true, "valor de tipo errado: padrão")
	_clean()
	_end()


func test_ajuste_arte_e_salvo_e_lido() -> void:
	_begin()
	_clean()
	var s: RefCounted = SettingsScript.new()
	s.set("arte", false)
	eq(s.call("save_to", SETTINGS), OK, "salvou")
	var cf := ConfigFile.new()
	eq(cf.load(SETTINGS), OK, "arquivo lido")
	eq(cf.get_value("ajustes", "arte", true), false, "chave arte gravada")
	eq(SettingsScript.load_from(SETTINGS).get("arte"), false, "arte desligada volta desligada")
	_clean()
	_end()


func test_botao_de_arte_na_tela_de_ajustes_alterna_e_salva() -> void:
	_begin()
	var app := _app()
	app.open_settings()
	var btn: Variant = app.settings_screen.get("art_btn")
	ok(btn is Button, "tela de Ajustes sem art_btn")
	if btn is Button:
		var b: Button = btn
		eq(b.text, "Arte: ligada", "texto inicial")
		b.pressed.emit()
		eq(b.text, "Arte: desligada", "texto depois de apertar")
		eq(SettingsScript.load_from(SETTINGS).get("arte"), false, "salvo desligado")
		b.pressed.emit()
		eq(b.text, "Arte: ligada", "ligada de novo")
		eq(SettingsScript.load_from(SETTINGS).get("arte"), true, "salvo ligado")
	_close(app)
	_end()


# ------------------------------------------------------------------ tabuleiro

func test_tabuleiro_usa_arte_no_cap0_e_obedece_o_ajuste() -> void:
	_begin()
	var app := _app()
	if _board_ready(app):
		var board: Control = app.game.board
		app.play_level(_level_index(app, "p01"))
		eq(board.call("uses_art"), true, "p01 com arte ligada")
		app.settings.set("arte", false)
		app.play_level(_level_index(app, "p01"))
		eq(board.call("uses_art"), false, "p01 com arte desligada")
		app.settings.set("arte", true)
		app.play_level(_level_index(app, "p10"))
		eq(board.call("uses_art"), true, "p10 com arte de novo")
	_close(app)
	_end()


func test_tabuleiro_pintado_em_todas_as_fases_dos_capitulos_1_a_3() -> void:
	_begin()
	var app := _app()
	if _board_ready(app):
		var board: Control = app.game.board
		var played := 0
		for chapter in [1, 2, 3]:
			var span: Array = app.chapter_range(chapter)
			for index in range(span[0], span[1]):
				app.play_level(index)
				played += 1
				eq(board.call("uses_art"), true, "%s com tabuleiro pintado" % app.levels[index]["id"])
		ok(played >= 60, "jogou os três capítulos (%d fases)" % played)
	_close(app)
	_end()


func test_tabuleiro_sem_catalogo_fica_no_desenho_atual() -> void:
	_begin()
	var app := _app()
	var cat := _catalog(NO_CATALOG)
	if _board_ready(app) and cat != null:
		var board: Control = app.game.board
		board.set("art", cat)
		app.play_level(_level_index(app, "p01"))
		eq(board.call("uses_art"), false, "sem catálogo não há arte")
	var loose: Control = BoardScript.new()
	if loose.has_method("uses_art"):
		eq(loose.call("uses_art"), false, "tabuleiro sem fase não usa arte")
	loose.free()
	_close(app)
	_end()


func test_resultado_da_fase_e_igual_com_arte_ligada_e_desligada() -> void:
	_begin()
	var app := _app()
	if _board_ready(app):
		var game: Control = app.game
		var snapshots: Array = []
		for on in [true, false]:
			app.settings.set("arte", on)
			app.play_level(_level_index(app, "p10"))
			eq(game.board.call("uses_art"), on, "modo da arte")
			var sol: Array = Rules.solve(game.level, 1)["example"]
			UiDriver.place(game, sol)
			game.resolve()
			ok(not game.busy, "resolução instantânea terminou")
			var state: Array = [game.overlay_title.text]
			for e in game.board.enemies:
				state.append([e["type"], e["alive"], e["hp"], e["vis"], e["alpha"]])
			snapshots.append(state)
		eq(snapshots[0], snapshots[1], "a arte não muda o resultado")
	_close(app)
	_end()


# ------------------------------------------------------------------ arte fora das regras

func test_regras_e_dados_nao_conhecem_a_arte() -> void:
	_begin()
	if _script() != null:
		var files: Array = ["res://scripts/rules.gd"]
		for dir in ["res://scripts/rules", "res://scripts/data"]:
			for f in DirAccess.get_files_at(dir):
				if f.ends_with(".gd"):
					files.append(dir.path_join(f))
		for path in files:
			var src := FileAccess.get_file_as_string(path)
			ok(not src.contains("art_catalog") and not src.contains("arte.json"), path + " cita a arte")
	_end()


# ------------------------------------------------------------------ animação da arte

func _art_calls(board: Control, cell: Vector2i) -> void:
	board.call("art_act", "caramelo", cell)
	board.call("art_hit", "bump", board.enemies[0]["id"])
	board.call("art_cheer")


func test_animacoes_da_arte_mudam_o_estado_e_art_clear_zera() -> void:
	_begin()
	var app := _app()
	if _board_ready(app):
		var board: Control = app.game.board
		var painter: RefCounted = board.painter
		var cell := Vector2i(2, 2)
		app.play_level(_level_index(app, "p01"))
		board.placements = [{"type": "caramelo", "cell": cell, "dir": DIREITA}]
		_art_calls(board, cell)
		var g_key: String = painter.guardian_key(cell)
		var e_key: String = painter.enemy_key(board.enemies[0]["id"])
		eq(painter.punches.get(g_key, {}).get("kind", ""), "act", "guardião avança")
		eq(painter.punches.get(e_key, {}).get("kind", ""), "hit", "invasor leva o golpe")
		eq(painter.effects.map(func(f): return f["id"]), ["latido", "impacto"], "efeitos")
		eq(painter.cheer_t, 0.0, "comemoração começou")
		eq(painter.advance(0.1), true, "pede redesenho")
		eq(painter.cheer_t, 0.1, "comemoração avança")
		for f in painter.effects:
			eq(f["t"], 0.1, f["id"] + ": tempo do efeito")
		for key in [g_key, e_key]:
			eq(painter.punches.get(key, {}).get("t", -1.0), 0.1, key + ": tempo do golpe")
		board.call("art_clear")
		eq(painter.effects, [], "sem efeitos")
		eq(painter.punches, {}, "sem golpes")
		eq(painter.cheer_t, -1.0, "sem comemoração")

		app.settings.set("arte", false)
		app.play_level(_level_index(app, "p01"))
		eq(board.call("uses_art"), false, "arte desligada")
		board.placements = [{"type": "caramelo", "cell": cell, "dir": DIREITA}]
		_art_calls(board, cell)
		eq(painter.effects, [], "sem arte: sem efeitos")
		eq(painter.punches, {}, "sem arte: sem golpes")
		eq(painter.cheer_t, -1.0, "sem arte: sem comemoração")
	_close(app)
	_end()


func test_efeito_para_a_esquerda_e_espelhado_sem_girar() -> void:
	_begin()
	var app := _app()
	if _board_ready(app):
		var board: Control = app.game.board
		var cell := Vector2i(2, 2)
		app.play_level(_level_index(app, "p01"))
		for d in [CIMA, DIREITA, BAIXO, ESQUERDA]:
			board.call("art_clear")
			board.placements = [{"type": "caramelo", "cell": cell, "dir": d}]
			board.call("art_act", "caramelo", cell)
			eq(board.painter.effects.size(), 1, "um efeito na direção %d" % d)
			if board.painter.effects.size() != 1:
				continue
			var f: Dictionary = board.painter.effects[0]
			eq(f.get("flip", null), d == ESQUERDA, "espelho na direção %d" % d)
			eq(f["rot"], 0.0 if d == ESQUERDA else (d - 1) * PI / 2.0, "giro na direção %d" % d)
	_close(app)
	_end()


# ------------------------------------------------------------------ elenco parado, pisos, Saci

func test_imagem_parada_e_um_quadro_so_da_base_aprovada() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		for id in STILLS:
			var path := "res://assets/sprites/%s/%s_base_v3.png" % [STILLS[id], STILLS[id]]
			eq(str(cat.call("texture_path", id)), path, id + ": imagem (rodou o import?)")
			if not ResourceLoader.exists(path):
				ok(false, id + ": não importado: " + path)
				continue
			var tex: Texture2D = load(path)
			var size: Vector2 = cat.call("frame_size", id)
			var region := Rect2(Vector2.ZERO, size)
			ok(size.x > 0 and size.y > 0 and Rect2(Vector2.ZERO, tex.get_size()).encloses(region),
				"%s: quadro %s fora da imagem %s" % [id, str(size), str(tex.get_size())])
			for t in [0.0, 0.2, 3.7]:
				eq(cat.call("frame_region", id, t), region, "%s parado em %.1f s" % [id, t])
			var pivot: Vector2 = cat.call("pivot", id)
			ok(pivot.x > 0.0 and pivot.x < size.x and pivot.y > size.y * 0.5, "%s: pivô %s" % [id, str(pivot)])
	_end()


func test_todo_guardiao_e_invasor_dos_capitulos_0_a_3_e_desenhado_com_sprite() -> void:
	_begin()
	var app := _app()
	if _board_ready(app):
		var board: Control = app.game.board
		var seen := {}
		for chapter in [0, 1, 2, 3]:
			var span: Array = app.chapter_range(chapter)
			for index in range(span[0], span[1]):
				app.play_level(index)
				var level: Dictionary = app.levels[index]
				var ids: Array = (level["hand"] as Array) + level["enemies"].map(func(e): return e["type"])
				for id in ids:
					if not seen.has(id):
						seen[id] = true
						eq(board.call("piece_look", id), "sprite", "%s em %s" % [id, level["id"]])
		ok(seen.size() >= 19, "viu o elenco (%d peças)" % seen.size())
	_close(app)
	_end()


func test_marcas_de_chao_apontam_para_os_arquivos_aprovados() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		if not cat.has_method("mark_path"):
			ok(false, "art_catalog.gd sem mark_path()")
		else:
			for id in MARKS:
				eq(str(cat.call("mark_path", id)), MARKS[id], id)
			eq(str(cat.call("mark_path", "nada")), "", "marca desconhecida")
	_end()


func test_piso_pintado_de_trilha_rio_e_rio_sujo() -> void:
	_begin()
	var board: Control = BoardScript.new()
	if not board.has_method("floor_path"):
		ok(false, "board.gd sem floor_path()")
	else:
		board.call("set_level", fase(["=~~...", "..L...", "......", "......", "......", "......"], ["caramelo"]))
		ok(str(board.call("floor_path", Vector2i(0, 0))).begins_with("res://assets/tiles/trilha/"), "Trilha")
		ok(str(board.call("floor_path", Vector2i(1, 0))).begins_with("res://assets/tiles/rio/"), "rio limpo")
		var dirty: Dictionary = board.get("dirty_cells")
		dirty[Vector2i(1, 0)] = true
		eq(str(board.call("floor_path", Vector2i(1, 0))), MARKS["rio_sujo"], "rio sujo")
		var plain: Dictionary = _raw().duplicate(true)
		plain["marcas"]["rio_sujo"]["arquivo"] = "res://assets/tiles/rio_sujo/nao_existe.png"
		board.set("art", _temp_catalog(JSON.stringify(plain)))
		ok(str(board.call("floor_path", Vector2i(1, 0))).begins_with("res://assets/tiles/rio/"),
			"sem o arquivo da marca: piso do rio (tingido na hora de desenhar)")
		board.set("art", _catalog())
		ok(str(board.call("floor_path", Vector2i(2, 0))).begins_with("res://assets/tiles/rio/"), "o vizinho segue limpo")
		board.set("art_enabled", false)
		eq(str(board.call("floor_path", Vector2i(0, 0))), "", "sem arte não há piso pintado")
	board.free()
	_end()


## Casas (ordenadas) em que `art_act` põe o redemoinho.
func _whirls(board: Control, gid: String, cell: Vector2i, reached: Array) -> Array:
	board.call("art_clear")
	board.placements = [{"type": gid, "cell": cell, "dir": CIMA}]
	board.call("art_act", gid, cell, reached)
	var out: Array = board.painter.effects.filter(func(f): return f["id"] == "redemoinho") \
		.map(func(f): return Vector2i(f["cell"]))
	out.sort()
	return out


func test_redemoinho_do_saci_aparece_em_cada_casa_do_evento_menos_na_dele() -> void:
	_begin()
	var app := _app()
	if _board_ready(app):
		var board: Control = app.game.board
		app.play_level(_level_index(app, "p01"))
		var cell := Vector2i(2, 2)
		var lv := fase(["......", ".G....", "......", "......", "......", "......"], ["saci"])
		var cells: Array = []
		for ev in resolver(lv, [g("saci", cell.x, cell.y)])["events"]:
			if ev["kind"] == "act":
				cells = (ev["cells"] as Array).duplicate()
		ok(cells.size() > 1, "o Saci alcança casas vazias além da do invasor")
		var expected: Array = cells.duplicate()
		expected.sort()
		eq(_whirls(board, "saci", cell, cells + [cell]), expected, "uma por casa, nunca na do Saci")
		eq(_whirls(board, "caramelo", cell, cells), [], "outro guardião não gera redemoinho")
	_close(app)
	_end()
