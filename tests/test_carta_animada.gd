extends "res://tests/base_test.gd"
## Carta animada, componente (P47): docs/PROMPTS.md "P47", docs/CARTAS_GUARDIOES.md §1,
## docs/PROGRESSAO.md §12, §15.6 e §22.
## Escrito antes do código (TDD): a API nova é acessada por load/has_method/call.
##
## CONTRATO
##
## data/cartas.json
##   {"format": 1, "guardians": {"<gid>": {"layers": {"<camada>": "res://...png", ...}}}}
##   Camadas: cenario, pose_carta, pose_ultimate, primeiro_plano, moldura, ornamento_epico,
##   prata_motivo, ouro_flora, platina_cristais. caramelo, saci, iara, curupira, batatao, boitata, cobra, boto, galafuz, mula, lobisomem e mae_de_ouro têm as 9.
##   (Nenhum dos 12 fica sem entrada.) (A geometria continua em
##   guardian_card_guardians.gd.)
##
## scripts/ui/guardian_card_data.gd (só estáticos)
##   const PATH, const LAYERS (as 9 chaves acima)
##   resolve_layers(gid: String, entry: Dictionary) -> Dictionary
##       entry = {camada: caminho}. Devolve as 9 chaves; ausente ou arquivo inexistente cai em:
##       cenario -> mata_manha_v3; pose_carta -> sprite base (<id>_base_v3.png; cobra usa a pasta
##       cobra_grande); pose_ultimate -> a pose_carta já resolvida; as demais -> "".
##   from_profile(profile, gid: String) -> Dictionary
##       {guardian, name, level, stars, power, fragments, fragments_needed}
##       fragments_needed: dono = Economy.star_cost(stars), 0 em 5 estrelas;
##       bloqueado = FRAGMENTS_TO_UNLOCK; pago bloqueado = 0 e power 1.
##   reach_of(gid: String) -> Dictionary
##       {"map": Array (6 linhas), "cell": Vector2i, "dir": int, "offsets": Array[Vector2i]}
##       offsets = Rules.reach_cells nesse mapa (sem invasores, só ele) menos "cell".
##
## scenes/ui/guardian_card.tscn (raiz Control com scripts/ui/guardian_card.gd)
##   var miniature := false        # atribuir ANTES de set_card
##   set_card(data)                # chaves de from_profile; "category" opcional (padrão
##                                 # stars - 1, saturado em 0..4); "layers" opcional substitui
##                                 # a entrada do cartas.json. Pode ser chamado de novo.
##   category() -> int             # 0..4
##   texts() -> Dictionary         # o que é desenhado: name, level, power, fragments, category
##                                 # (Strings; fragments "7/30", ou só "7" se needed = 0;
##                                 # category = Economy.tier_name em MAIÚSCULAS) e stars (int,
##                                 # estrelas cheias)
##   reach_offsets() -> Array      # casas acesas na mini grade, relativas ao guardião
##   layer(name) -> CanvasItem     # null se a camada não existe nesta carta. Nomes: "Aura",
##                                 # "Cenario", "Personagem", "PrimeiroPlano", "Moldura",
##                                 # "PrataMotivo", "OuroFlora", "PlatinaCristais", "Ornamento",
##                                 # "Textos", "Brilho" (holográfico)
##   layer_source(name) -> String  # res:// da textura de Cenario, Personagem, PrimeiroPlano,
##                                 # Moldura, Ornamento; "" = desenhado em código ou ausente
##
## Miniatura: nenhum ShaderMaterial (nem no nome em degradê), nenhum CPUParticles2D, sem
## _process (parada).

const SCENE := "res://scenes/ui/guardian_card.tscn"
const DATA := "res://scripts/ui/guardian_card_data.gd"
const JSON_PATH := "res://data/cartas.json"
const PREVIEW := "res://scenes/preview/card_preview.tscn"
const Econ = preload("res://scripts/progress/economy.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const ProfileData = preload("res://scripts/progress/profile.gd")

const MATA := "res://assets/backgrounds/mata/mata_manha_v3.png"
const ART := ["caramelo", "saci", "iara", "curupira", "batatao", "boitata", "cobra", "boto", "galafuz", "mula", "lobisomem", "mae_de_ouro"]
# Cartas so de pre-visualizacao (card_preview e pagina); nao sao guardioes do jogo.
const PREVIEW_ONLY := ["et_varginha", "cuca", "caipora", "boi_bumba"]
const LAYERS := [
	"cenario", "pose_carta", "pose_ultimate", "primeiro_plano", "moldura", "ornamento_epico",
	"prata_motivo", "ouro_flora", "platina_cristais",
]

## Mesmos hashes do P54 (tests/test_sensacao.gd): o P47 não muda regra nenhuma.
const RESOLVE_SHA := "e16ab2e3c7f3635562108bfd24a78a76ce2a65af4134f7c714d69954ceabbd1d"  # P67: só a c1-03 trocada (DECISOES 2026-12-21); antes: 068275e44773e42354619bd8cd29b979f93f8fdb1b4198583cdfe9adc375cd20
const GOLDEN := "res://tests/golden/prototipo.json"
const GOLDEN_SHA := "04ca1692848e5f4c2f369987da0f2911dba050cb4ae0a0606f43469579763a46"  # sem \r


# ---------------------------------------------------------------- helpers

func _data() -> GDScript:
	if not ResourceLoader.exists(DATA):
		ok(false, "falta scripts/ui/guardian_card_data.gd")
		return null
	var s: GDScript = load(DATA)
	var names := {}
	for m in s.get_script_method_list():
		names[str(m["name"])] = true
	for n in ["resolve_layers", "from_profile", "reach_of"]:
		if not names.has(n):
			ok(false, "guardian_card_data.gd sem a função " + n)
			return null
	return s


func _card(data: Dictionary, miniature := false) -> Control:
	if not ResourceLoader.exists(SCENE):
		ok(false, "falta scenes/ui/guardian_card.tscn")
		return null
	var card: Control = (load(SCENE) as PackedScene).instantiate()
	for n in ["set_card", "category", "texts", "reach_offsets", "layer", "layer_source"]:
		if not card.has_method(n):
			ok(false, "a carta não tem o método " + n)
			card.free()
			return null
	if miniature:
		card.set("miniature", true)
	card.size = Vector2(640, 864)
	(Engine.get_main_loop() as SceneTree).root.add_child(card)
	card.call("set_card", data)
	return card


func _has(card: Control, name: String) -> bool:
	return card.call("layer", name) != null


func _source(card: Control, name: String) -> String:
	return str(card.call("layer_source", name))


func _sprite_base(gid: String) -> String:
	var folder := "cobra_grande" if gid == "cobra" else gid
	return "res://assets/sprites/%s/%s_base_v3.png" % [folder, folder]


func _json_guardians() -> Dictionary:
	if not FileAccess.file_exists(JSON_PATH):
		ok(false, "falta data/cartas.json")
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(JSON_PATH))
	if not parsed is Dictionary or not (parsed as Dictionary).get("guardians") is Dictionary:
		ok(false, "data/cartas.json sem o objeto 'guardians'")
		return {}
	eq(int((parsed as Dictionary).get("format", 0)), 1, "format do cartas.json")
	return (parsed as Dictionary)["guardians"]


func _entry(gid: String) -> Dictionary:
	var all := _json_guardians()
	var e: Dictionary = all.get(gid, {})
	var layers: Dictionary = e.get("layers", {})
	return layers.duplicate()


func _walk(node: Node, out: Array) -> void:
	out.append(node)
	for c in node.get_children():
		_walk(c, out)


func _shaders_in(card: Node) -> int:
	var nodes: Array = []
	_walk(card, nodes)
	var n := 0
	for node in nodes:
		if node is CanvasItem and (node as CanvasItem).material is ShaderMaterial:
			n += 1
	return n


func _particles_in(card: Node) -> int:
	var nodes: Array = []
	_walk(card, nodes)
	var n := 0
	for node in nodes:
		if node is CPUParticles2D:
			n += 1
	return n


func _sorted(cells: Array) -> Array:
	var out := cells.duplicate()
	out.sort()
	return out


# ---------------------------------------------------------------- dados

func test_cartas_json_e_valido_e_os_tres_com_arte_tem_todas_as_camadas() -> void:
	var all := _json_guardians()
	if all.is_empty():
		return
	for gid in all:
		ok(Econ.GUARDIAN_ORDER.has(gid) or PREVIEW_ONLY.has(gid), "guardião conhecido: %s" % gid)
		var layers: Dictionary = (all[gid] as Dictionary).get("layers", {})
		for key in layers:
			ok(LAYERS.has(key), "%s: camada desconhecida '%s'" % [gid, key])
			ok(ResourceLoader.exists(str(layers[key])), "%s.%s: arquivo existe (%s)" % [gid, key, layers[key]])
	for gid in ART:
		var layers: Dictionary = (all.get(gid, {}) as Dictionary).get("layers", {})
		for key in LAYERS:
			ok(layers.has(key), "%s tem a camada %s" % [gid, key])
	for gid in PREVIEW_ONLY:
		ok(not Econ.GUARDIAN_ORDER.has(gid), "%s (preview) não entra no jogo" % gid)
		if not all.has(gid):
			continue
		var layers: Dictionary = (all[gid] as Dictionary).get("layers", {})
		for key in LAYERS:
			ok(layers.has(key), "%s (preview) tem a camada %s" % [gid, key])


func test_cada_camada_ausente_ou_quebrada_cai_no_fallback() -> void:
	var D := _data()
	var full := _entry("caramelo")
	if D == null or full.is_empty():
		return
	var base := _sprite_base("caramelo")
	var expected := {
		"cenario": MATA, "pose_carta": base, "pose_ultimate": str(full.get("pose_ultimate", "")),
		"primeiro_plano": "", "moldura": "", "ornamento_epico": "", "prata_motivo": "",
		"ouro_flora": "", "platina_cristais": "",
	}
	for key in LAYERS:
		for broken in [false, true]:
			var entry := full.duplicate()
			if broken:
				entry[key] = "res://assets/ui/cartas/nao_existe.png"
			else:
				entry.erase(key)
			var got: Dictionary = D.call("resolve_layers", "caramelo", entry)
			var want: String = expected[key]
			if key == "pose_ultimate":
				want = str(full["pose_carta"])
			eq(str(got.get(key, "?")), want, "fallback de %s (quebrada=%s)" % [key, broken])
			for other in LAYERS:
				if other != key:
					eq(str(got.get(other, "?")), str(full.get(other, "")), "sem %s, %s não muda" % [key, other])
	var empty: Dictionary = D.call("resolve_layers", "cobra", {})
	eq(str(empty.get("pose_carta", "?")), _sprite_base("cobra"), "cobra usa o sprite da cobra_grande")
	eq(str(empty.get("pose_ultimate", "?")), _sprite_base("cobra"), "sem pose nenhuma, Ultimate usa o sprite base")


func test_nenhum_guardiao_fica_sem_arte_montam_a_carta_com_sprite_base_mata_e_moldura_em_codigo() -> void:
	var count := 0
	for gid in Econ.GUARDIAN_ORDER:
		if ART.has(gid):
			continue
		count += 1
		for stars in [1, 5]:
			var card := _card({"guardian": gid, "stars": stars})
			if card == null:
				return
			eq(_source(card, "Cenario"), MATA, "%s %d★: cenário da Mata" % [gid, stars])
			eq(_source(card, "Personagem"), _sprite_base(gid), "%s %d★: sprite base" % [gid, stars])
			ok(_has(card, "Moldura"), "%s %d★: tem moldura" % [gid, stars])
			eq(_source(card, "Moldura"), "", "%s %d★: moldura desenhada em código" % [gid, stars])
			ok(not _has(card, "PrimeiroPlano"), "%s %d★: sem primeiro plano" % [gid, stars])
			ok(_has(card, "Textos"), "%s %d★: tem textos" % [gid, stars])
			eq(_has(card, "Aura"), stars == 5, "%s %d★: aura só na Ultimate" % [gid, stars])
			card.free()
	eq(count, 0, "nenhum guardião sem arte")


func test_camada_ausente_na_carta_usa_o_fallback_sem_quebrar_em_nenhuma_categoria() -> void:
	var full := _entry("caramelo")
	if full.is_empty():
		return
	var nodes := {
		"cenario": "Cenario", "primeiro_plano": "PrimeiroPlano", "moldura": "Moldura",
		"ornamento_epico": "Ornamento", "prata_motivo": "PrataMotivo", "ouro_flora": "OuroFlora",
		"platina_cristais": "PlatinaCristais",
	}
	for key in LAYERS:
		var entry := full.duplicate()
		entry.erase(key)
		for stars in [1, 5]:
			var card := _card({"guardian": "caramelo", "stars": stars, "layers": entry})
			if card == null:
				return
			ok(_has(card, "Cenario") and _has(card, "Personagem") and _has(card, "Moldura"),
				"sem %s (%d★): cenário, personagem e moldura continuam" % [key, stars])
			if key == "cenario":
				eq(_source(card, "Cenario"), MATA, "sem cenário: Mata")
			elif key == "moldura":
				eq(_source(card, "Moldura"), "", "sem moldura: desenhada em código")
			elif key == "pose_carta" and stars == 1:
				eq(_source(card, "Personagem"), _sprite_base("caramelo"), "sem pose: sprite base")
			elif key == "pose_ultimate" and stars == 5:
				eq(_source(card, "Personagem"), str(full["pose_carta"]), "sem pose Ultimate: pose da carta")
			elif nodes.has(key):
				ok(not _has(card, nodes[key]), "sem %s (%d★): camada omitida" % [key, stars])
			card.free()


# ---------------------------------------------------------------- categoria e camadas

func test_categoria_certa_para_estrelas_de_1_a_5_e_satura_fora_da_faixa() -> void:
	var card := _card({"guardian": "caramelo", "stars": 1})
	if card == null:
		return
	for pair in [[1, 0], [2, 1], [3, 2], [4, 3], [5, 4], [0, 0], [9, 4]]:
		var stars: int = pair[0]
		card.call("set_card", {"guardian": "caramelo", "stars": stars})
		eq(int(card.call("category")), pair[1], "category() com %d estrelas" % stars)
		var t: Dictionary = card.call("texts")
		eq(str(t.get("category", "")), Econ.tier_name(stars).to_upper(), "nome da categoria com %d" % stars)
		eq(int(t.get("stars", -1)), clampi(stars, 1, 5), "estrelas cheias com %d" % stars)
	card.free()


func test_so_a_ultimate_tem_aura_e_ornamento_epico() -> void:
	for gid in ART:
		var card := _card({"guardian": gid, "stars": 1})
		if card == null:
			return
		# Ida e volta no mesmo nó: nada da categoria anterior pode sobrar.
		for stars in [1, 2, 3, 4, 5, 1]:
			card.call("set_card", {"guardian": gid, "stars": stars})
			eq(_has(card, "Aura"), stars == 5, "%s %d★: aura" % [gid, stars])
			eq(_has(card, "Ornamento"), stars == 5, "%s %d★: ornamento épico" % [gid, stars])
		card.free()


func test_pecas_da_moldura_e_efeitos_crescem_com_a_categoria() -> void:
	for stars in [1, 2, 3, 4, 5]:
		var card := _card({"guardian": "caramelo", "stars": stars})
		if card == null:
			return
		eq(_has(card, "PrataMotivo"), stars >= 2, "%d★: motivo de prata" % stars)
		eq(_has(card, "OuroFlora"), stars >= 3, "%d★: flora de ouro" % stars)
		eq(_has(card, "PlatinaCristais"), stars >= 4, "%d★: cristais de platina" % stars)
		eq(_has(card, "Brilho"), stars >= 2, "%d★: brilho holográfico" % stars)
		eq(_particles_in(card) > 0, stars >= 3, "%d★: partículas só do Ouro em diante" % stars)
		card.free()


func test_camadas_sao_desenhadas_de_tras_para_frente() -> void:
	var card := _card({"guardian": "caramelo", "stars": 5})
	if card == null:
		return
	var order := ["Aura", "Cenario", "Personagem", "PrimeiroPlano", "Moldura", "Textos"]
	var nodes: Array = []
	for name in order:
		var node: Node = card.call("layer", name)
		if node == null:
			ok(false, "falta a camada " + name)
			card.free()
			return
		nodes.append(node)
	for i in range(1, nodes.size()):
		var front: Node = nodes[i]
		ok(front.is_greater_than(nodes[i - 1]), "%s na frente de %s" % [order[i], order[i - 1]])
	eq(_source(card, "Cenario"), MATA, "cenário do Caramelo é a Mata")
	eq(_source(card, "Personagem"), str(_entry("caramelo").get("pose_ultimate", "")), "5★ usa a pose Ultimate")
	card.free()


# ---------------------------------------------------------------- textos do perfil

func test_textos_vem_do_perfil_nome_nivel_poder_e_fragmentos() -> void:
	var D := _data()
	if D == null:
		return
	var p = ProfileData.fresh("p01")
	p.guardians["saci"] = {"unlocked": true, "level": 12, "fragments": 7, "stars": 3}
	var data: Dictionary = D.call("from_profile", p, "saci")
	eq(str(data.get("guardian", "")), "saci", "guardian")
	eq(int(data.get("stars", 0)), 3, "stars")
	var card := _card(data)
	if card == null:
		return
	var t: Dictionary = card.call("texts")
	eq(str(t.get("name", "")), "Saci", "nome")
	eq(str(t.get("level", "")), "12", "nível")
	eq(str(t.get("power", "")), "2", "Poder do nível 12")
	eq(str(t.get("fragments", "")), "7/80", "fragmentos para a 4ª estrela")
	eq(int(card.call("category")), 2, "3★ = Ouro")
	p.guardians["mae_de_ouro"] = {"unlocked": true, "level": 20, "fragments": 215, "stars": 5}
	card.call("set_card", D.call("from_profile", p, "mae_de_ouro"))
	t = card.call("texts")
	eq(str(t.get("name", "")), "Mãe-de-Ouro", "nome com acento")
	eq(str(t.get("level", "")), "20", "nível 20")
	eq(str(t.get("power", "")), "3", "Poder 3")
	eq(str(t.get("fragments", "")), "215", "5★: só o saldo, sem meta")
	card.free()


func test_guardiao_bloqueado_mostra_meta_de_desbloqueio_e_o_pago_joga_em_poder_1() -> void:
	var D := _data()
	if D == null:
		return
	var p = ProfileData.fresh("p01")
	p.guardians["iara"] = {"unlocked": false, "level": 1, "fragments": 4, "stars": 1}
	var iara: Dictionary = D.call("from_profile", p, "iara")
	eq(int(iara.get("fragments_needed", -1)), Econ.FRAGMENTS_TO_UNLOCK, "bloqueado: meta de desbloqueio")
	eq(int(iara.get("fragments", -1)), 4, "saldo")
	p.guardians["curupira"] = {"unlocked": false, "level": 1, "fragments": 3, "stars": 1}
	var cur: Dictionary = D.call("from_profile", p, "curupira")
	eq(int(cur.get("fragments_needed", -1)), 0, "pago: sem meta de fragmentos")
	eq(int(cur.get("power", -1)), 1, "pago emprestado: Poder 1")


# ---------------------------------------------------------------- alcance

func test_mini_grade_de_alcance_igual_a_das_regras_para_os_12() -> void:
	var D := _data()
	if D == null:
		return
	eq(Econ.GUARDIAN_ORDER.size(), 12, "12 guardiões")
	for gid in Econ.GUARDIAN_ORDER:
		var r: Dictionary = D.call("reach_of", gid)
		if not (r.has("map") and r.has("cell") and r.has("dir") and r.has("offsets")):
			ok(false, "%s: reach_of sem map/cell/dir/offsets" % gid)
			continue
		var cell: Vector2i = r["cell"]
		var level := {"name": "carta", "map": r["map"], "enemies": [], "hand": [gid], "par": 1, "period": "dia"}
		var place := g(gid, cell.x, cell.y, int(r["dir"]))
		var want: Array = []
		for c in Rules.reach_cells(level, [place], place):
			want.append((c as Vector2i) - cell)
		var offsets: Array = r["offsets"]
		ok(not offsets.is_empty(), "%s: a mini grade acende alguma casa" % gid)
		eq(_sorted(offsets), _sorted(want), "%s: mesmo alcance das regras" % gid)
		var card := _card({"guardian": gid, "stars": 1})
		if card == null:
			return
		eq(_sorted(card.call("reach_offsets")), _sorted(want), "%s: a carta desenha esse alcance" % gid)
		card.free()


func test_mini_grade_mostra_o_formato_do_golpe() -> void:
	var D := _data()
	if D == null:
		return
	var line: Array = (D.call("reach_of", "caramelo") as Dictionary).get("offsets", [])
	ok(line.size() >= 2, "Caramelo: linha de pelo menos 2 casas")
	var straight := true
	for o in line:
		straight = straight and ((o as Vector2i).x == 0 or (o as Vector2i).y == 0)
	ok(straight, "Caramelo: linha reta")
	var diag: Array = (D.call("reach_of", "saci") as Dictionary).get("offsets", [])
	eq(diag.size(), 8, "Saci: 2 casas em cada uma das 4 diagonais")
	for o in diag:
		eq(absi((o as Vector2i).x), absi((o as Vector2i).y), "Saci: só diagonais")
	var around: Array = (D.call("reach_of", "lobisomem") as Dictionary).get("offsets", [])
	eq(around.size(), 8, "Lobisomem: as 8 casas em volta")


# ---------------------------------------------------------------- tamanhos

func test_miniatura_nao_usa_shader_nem_particulas_e_fica_parada() -> void:
	for gid in ["caramelo", "saci", "iara", "boto"]:
		for stars in [1, 3, 5]:
			var card := _card({"guardian": gid, "stars": stars}, true)
			if card == null:
				return
			eq(_shaders_in(card), 0, "%s %d★ miniatura: sem shader" % [gid, stars])
			eq(_particles_in(card), 0, "%s %d★ miniatura: sem partículas" % [gid, stars])
			ok(not card.is_processing(), "%s %d★ miniatura: parada" % [gid, stars])
			ok(_has(card, "Personagem") and _has(card, "Textos"), "%s %d★ miniatura: personagem e textos" % [gid, stars])
			eq(int(card.call("category")), stars - 1, "%s miniatura: categoria" % gid)
			card.free()


func test_carta_grande_usa_shader_e_se_mexe() -> void:
	var card := _card({"guardian": "caramelo", "stars": 5})
	if card == null:
		return
	ok(_shaders_in(card) > 0, "carta grande: com shader")
	ok(card.is_processing(), "carta grande: balança")
	card.free()


# ---------------------------------------------------------------- o que não muda

func test_previa_continua_trocando_guardiao_e_categoria() -> void:
	var preview: Control = (load(PREVIEW) as PackedScene).instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(preview)
	var card: Control = preview.get("card")
	if card == null or not card.has_method("category") or not card.has_method("texts"):
		ok(false, "a prévia não usa a carta nova (category/texts)")
		preview.free()
		return
	var names := {"caramelo": "Caramelo", "saci": "Saci", "iara": "Iara"}
	for gid in names:
		preview.call("show_guardian", gid)
		for i in 5:
			preview.call("show_category", i)
			eq(int(card.call("category")), i, "prévia %s: categoria %d" % [gid, i])
			eq(str((card.call("texts") as Dictionary).get("name", "")), names[gid], "prévia: nome")
	ok(load("res://tools/shot_cards.gd") != null, "shot_cards.gd compila")
	preview.free()


func test_resolve_das_70_fases_e_golden_iguais_com_a_carta() -> void:
	ok(FileAccess.file_exists(JSON_PATH), "a carta do P47 existe (data/cartas.json)")
	var hints: Dictionary = HintExamples.load_all()
	var hasher := HashingContext.new()
	hasher.start(HashingContext.HASH_SHA256)
	var n := 0
	for lv in LevelLoader.load_all():
		if lv.has("error") or not hints.has(lv["id"]):
			continue
		n += 1
		for p in [1, 2, 3]:
			var r: Dictionary = Rules.resolve(lv, (hints[lv["id"]] as Array).duplicate(true), p)
			hasher.update(("## %s p%d\n%s\n" % [lv["id"], p, var_to_str(r)]).to_utf8_buffer())
	eq(n, 70, "as 70 fases do jogo")
	eq(hasher.finish().hex_encode(), RESOLVE_SHA, "Rules.resolve igual ao de antes do P47")
	var txt := FileAccess.get_file_as_string(GOLDEN).replace("\r", "")
	eq(txt.sha256_text(), GOLDEN_SHA, "golden do protótipo igual")
