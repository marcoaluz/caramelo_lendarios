extends "res://tests/base_test.gd"
## Animações de ação, comemoração, susto e reação do invasor: evento -> animação, arquivos,
## fallback e o estado no tabuleiro. Só visual.

const ArtCatalog = preload("res://scripts/ui/art_catalog.gd")
const BoardArt = preload("res://scripts/ui/board_art.gd")
const BoardScript = preload("res://scripts/board.gd")

const ANIMS := {
	"caramelo": ["acao", "comemora", "assustado"], "saci": ["acao", "comemora"],
	"iara": ["acao", "comemora"], "turista": ["escorrega", "afogando"],
	"lenhador": ["afogando"], "grileiro": ["afogando"], "trator": ["firme"],
}
const CELL := Vector2i(2, 2)


func test_cada_momento_aponta_para_a_sua_animacao() -> void:
	var expected := {
		"act": "acao", "move": "escorrega", "pull": "escorrega", "drop": "escorrega",
		"drown": "afogando", "firm": "firme", "win": "comemora", "lose": "assustado",
		"hit": "", "bump": "", "defeat": "", "splash": "", "kind_novo": "",
	}
	for kind in expected:
		eq(ArtCatalog.anim_for(kind), expected[kind], kind)


func test_as_12_animacoes_existem_e_o_quadro_confere_com_a_folha() -> void:
	var cat: RefCounted = ArtCatalog.load_from()
	var total := 0
	for id in ANIMS:
		for anim in ANIMS[id]:
			total += 1
			var tag := "%s %s" % [id, anim]
			var e: Dictionary = cat.anim_entry(id, anim)
			ok(not e.is_empty(), tag + ": no catálogo, com os arquivos")
			if e.is_empty():
				continue
			var base := "res://assets/sprites/%s/%s_%s_v3" % [id, id, anim]
			eq(e["arquivo"], base + ".png", tag + ": folha")
			eq(e["spriteframes"], base + ".tres", tag + ": quadros")
			var sf: SpriteFrames = load(base + ".tres")
			eq(sf.get_animation_loop("default"), false, tag + ": sem laço")
			var frame: Dictionary = cat.pose(id, anim, 0.0, 0.0)
			eq(frame["size"], (frame["region"] as Rect2).size, tag + ": tamanho do quadro")
	eq(total, 12, "doze animações")


## Escala: o pé fica na mesma linha e a altura em casas acompanha a célula da folha, sem o
## personagem mudar de tamanho (px de tela por px de desenho perto do parado).
func test_escala_e_chao_acompanham_o_parado() -> void:
	var cat: RefCounted = ArtCatalog.load_from()
	for id in ANIMS:
		for anim in ANIMS[id]:
			var tag := "%s %s" % [id, anim]
			var frame: Dictionary = cat.pose(id, anim, 0.0, 0.0)
			var size: Vector2 = frame["size"]
			var anchor: Vector2 = frame["anchor"]
			ok(anchor.x > 0.0 and anchor.x < size.x, tag + ": âncora x dentro do quadro")
			ok(anchor.y > size.y * 0.7 and anchor.y <= size.y, tag + ": âncora no chão")
			var used := _used_rect(frame)
			var idle := _used_rect(cat.pose(id, "", 0.0, 0.0))
			var tall: float = used.size.y / size.y * float(frame["height"])
			var idle_tall: float = idle.size.y / cat.frame_size(id).y * cat.height_cells(id)
			ok(absf(tall / idle_tall - 1.0) < 0.08, "%s: altura do 1º quadro %.2f x parado %.2f" % [tag, tall, idle_tall])
			var gap: float = (anchor.y - used.end.y) / size.y * float(frame["height"])
			ok(absf(gap) < 0.04, "%s: pés na linha do chão (folga %.3f casa)" % [tag, gap])


## Parte desenhada (opaca) do quadro, em px relativos ao canto do quadro.
func _used_rect(frame: Dictionary) -> Rect2:
	var tex: Texture2D = load(frame["texture"])
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	var region: Rect2 = frame["region"]
	return Rect2(img.get_region(Rect2i(region)).get_used_rect())


func test_quem_nao_tem_a_animacao_fica_no_parado() -> void:
	var cat: RefCounted = ArtCatalog.load_from()
	for pair in [["curupira", "acao"], ["garimpeiro", "afogando"], ["lenhador", "escorrega"],
			["caramelo", ""], ["ninguem", "acao"]]:
		eq(cat.anim_entry(pair[0], pair[1]), {}, "%s sem '%s'" % pair)
		eq(cat.anim_duration(pair[0], pair[1]), 0.0, "%s sem duração" % pair[0])
	var idle: Dictionary = cat.pose("curupira", "acao", 0.5, 0.0)
	eq(idle["texture"], cat.texture_path("curupira"), "folha do parado")
	eq(idle["height"], cat.height_cells("curupira"), "altura do parado")
	var painter := BoardArt.new()
	painter.catalog = cat
	eq(painter.play("g", "curupira", "acao"), false, "não toca")
	eq(painter.poses, {}, "sem pose")


func test_animacao_toca_uma_vez_e_volta_ao_parado_ou_segura_o_ultimo_quadro() -> void:
	var cat: RefCounted = ArtCatalog.load_from()
	var painter := BoardArt.new()
	painter.catalog = cat
	var d: float = cat.anim_duration("lenhador", "afogando")
	ok(d > 0.0, "tem duração")
	painter.play("vivo", "lenhador", "afogando")
	painter.play("caido", "lenhador", "afogando", true)
	painter.advance(d * 0.5)
	painter.play("vivo", "lenhador", "afogando")
	eq(painter.poses["vivo"]["t"], d * 0.5, "a mesma animação em andamento não recomeça")
	painter.advance(d)
	eq(painter.poses.has("vivo"), false, "volta ao parado")
	eq(painter.poses.has("caido"), true, "quem caiu fica")
	var last: Rect2 = cat.pose("lenhador", "afogando", d * 10.0, 0.0)["region"]
	var sf: SpriteFrames = load(cat.anim_entry("lenhador", "afogando")["spriteframes"])
	eq(last, ArtCatalog.region_of(sf.get_frame_texture("default", sf.get_frame_count("default") - 1)), "último quadro")
	painter.reset()
	eq(painter.poses, {}, "reset limpa")


func _board(art_enabled: bool) -> Control:
	var board: Control = BoardScript.new()
	board.art_enabled = art_enabled
	var lv := fase(["......", "......", "......", "......", "......", "T..R.L"], ["caramelo", "saci"])
	lv["map"] = ["......", "......", "......", "......", "......", "......"]
	board.set_level(lv)
	board.placements = [g("caramelo", CELL.x, CELL.y, ESQUERDA), g("saci", 4, 2)]
	return board


func _anim_of(board: Control, key: String) -> String:
	var p: Dictionary = board.painter.poses.get(key, {})
	return p.get("anim", "")


func test_tabuleiro_liga_cada_evento_a_peca_certa() -> void:
	var board := _board(true)
	eq(board.uses_art(), true, "fase de teste com arte")
	var guard := BoardArt.guardian_key(CELL)
	var turista := BoardArt.enemy_key(board.enemies[0]["id"])
	var trator := BoardArt.enemy_key(board.enemies[1]["id"])
	var lenhador := BoardArt.enemy_key(board.enemies[2]["id"])
	board.art_act("caramelo", CELL)
	eq(_anim_of(board, guard), "acao", "act")
	board.art_react("move", board.enemies[0]["id"])
	eq(_anim_of(board, turista), "escorrega", "move do turista")
	board.art_react("move", board.enemies[2]["id"])
	eq(_anim_of(board, lenhador), "", "lenhador não escorrega")
	board.art_react("firm", board.enemies[1]["id"])
	eq(_anim_of(board, trator), "firme", "firm")
	board.enemies[2]["hp"] = 0
	board.art_hit("drown", board.enemies[2]["id"])
	eq(_anim_of(board, lenhador), "afogando", "drown")
	eq(board.painter.poses[lenhador]["hold"], true, "afogado derrotado segura o quadro")
	eq(board.painter.effects.map(func(f): return f["id"]).has("afogar"), true, "o efeito continua")
	board.art_cheer()
	eq(_anim_of(board, guard), "comemora", "vitória")
	eq(_anim_of(board, BoardArt.guardian_key(Vector2i(4, 2))), "comemora", "vitória: todos")
	ok(board.painter.cheer_t == 0.0, "o pulo continua")
	eq(board.art_scare(), true, "derrota: alguém se assusta")
	eq(_anim_of(board, guard), "assustado", "derrota")
	board.art_clear()
	eq(board.painter.poses, {}, "pular animação limpa")
	board.placements = [g("saci", 4, 2)]
	eq(board.art_scare(), false, "sem o Caramelo ninguém se assusta")
	board.free()


func test_arte_desligada_nao_anima() -> void:
	var board := _board(false)
	board.art_act("caramelo", CELL)
	board.art_react("move", board.enemies[0]["id"])
	board.art_cheer()
	eq(board.art_scare(), false, "sem susto")
	eq(board.painter.poses, {}, "sem poses")
	board.free()
