extends "res://tests/base_test.gd"
## Tabelas de dados (scripts/data/*.gd) e Poder por guardião (P02).

const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Terrain = preload("res://scripts/data/terrain.gd")
const Actions = preload("res://scripts/rules/actions.gd")

const G_FIELDS := ["name", "article", "order", "aquatic", "directional", "passive", "letter", "color", "shout", "enabled"]
const E_FIELDS := ["name", "hp", "slides", "immovable", "flying", "letter", "color", "enabled"]
const T_FIELDS := ["name", "land_guardian", "water_guardian", "enemy", "color", "deny"]


func test_guardioes_tem_campos_obrigatorios() -> void:
	eq(Guardians.GUARDIANS.size(), 16, "16 guardiões cadastrados (12 de lançamento + ET, Cuca, Caipora e Boi-bumbá)")
	for id in Guardians.GUARDIANS:
		var row: Dictionary = Guardians.GUARDIANS[id]
		for f in G_FIELDS:
			ok(row.has(f), "guardião %s tem campo %s" % [id, f])


func test_invasores_e_terrenos_tem_campos_obrigatorios() -> void:
	eq(Enemies.ENEMIES.size(), 7, "7 invasores cadastrados")
	for id in Enemies.ENEMIES:
		var row: Dictionary = Enemies.ENEMIES[id]
		for f in E_FIELDS:
			ok(row.has(f), "invasor %s tem campo %s" % [id, f])
	for sym in Terrain.TERRAIN:
		var row: Dictionary = Terrain.TERRAIN[sym]
		for f in T_FIELDS:
			ok(row.has(f), "terreno %s tem campo %s" % [sym, f])


func test_ordens_de_guardioes_sao_unicas() -> void:
	var seen := {}
	for id in Guardians.GUARDIANS:
		var o: int = Guardians.GUARDIANS[id]["order"]
		ok(not seen.has(o), "ordem %d repetida (%s)" % [o, id])
		seen[o] = true


func test_letras_sao_unicas() -> void:
	var gl := {}
	for id in Guardians.GUARDIANS:
		var l: String = Guardians.GUARDIANS[id]["letter"]
		ok(not gl.has(l), "letra de guardião repetida: " + l)
		gl[l] = true
	for id in Enemies.ENEMIES:
		var l: String = Enemies.ENEMIES[id]["letter"]
		ok(not gl.has(l), "letra de invasor repetida ou igual à de guardião: " + l)
		gl[l] = true


func test_guardiao_habilitado_tem_acao_ou_passivo() -> void:
	var s: Script = Actions
	var names := []
	for m in s.get_script_method_list():
		names.append(m["name"])
	var n_enabled := 0
	for id in Guardians.GUARDIANS:
		var row: Dictionary = Guardians.GUARDIANS[id]
		if not row["enabled"]:
			continue
		n_enabled += 1
		if row["passive"]:
			ok(names.has("phase0_" + id), "passivo %s sem phase0_" % id)
			ok(Rules._phase0.has(id), "passivo %s sem phase0 despachado" % id)
		else:
			ok(names.has("act_" + id) and names.has("reach_" + id), "guardião %s sem act_/reach_" % id)
	ok(n_enabled >= 3, "ao menos 3 guardiões habilitados")


func test_poder_dictionary_uniforme_igual_a_int() -> void:
	var lv := fase([
		"....L.",
		"......",
		"......",
		"......",
		"..G...",
		"......",
	], ["saci", "caramelo"])
	var pos := [g("caramelo", 0, 4, DIREITA), g("saci", 3, 1)]
	for poder in [1, 2, 3]:
		var a := resolver(lv, pos, poder)
		var b: Dictionary = Rules.resolve(lv, pos, {"caramelo": poder, "saci": poder, "iara": poder})
		eq(a["events"], b["events"], "eventos iguais no Poder %d" % poder)
		eq(a["combo"], b["combo"], "combo igual no Poder %d" % poder)
		eq(a["win"], b["win"], "vitória igual no Poder %d" % poder)


func test_poder_dictionary_muda_so_o_dano_do_guardiao() -> void:
	# Trator (3 de vida) em (4,0): o Saci em (3,1) o acerta. Turista em (2,4): o Caramelo em (0,4) o acerta.
	var lv := fase([
		"....R.",
		"......",
		"......",
		"......",
		"..T...",
		"......",
	], ["saci", "caramelo"])
	var pos := [g("saci", 3, 1), g("caramelo", 0, 4, DIREITA)]
	eq(_danos(resolver(lv, pos, 1)), {"caramelo": 1, "saci": 1}, "danos no Poder 1")
	var forte: Dictionary = Rules.resolve(lv, pos, {"saci": 2})
	eq(_danos(forte), {"caramelo": 1, "saci": 2}, "só o Saci passa a causar 2")


## Dano de cada guardião (evento `hit`, campo `source`).
func _danos(r: Dictionary) -> Dictionary:
	var out := {}
	for ev in r["events"]:
		if ev["kind"] == "hit":
			out[ev["source"]] = ev["dmg"]
	return out


func test_stars_com_poder_dictionary() -> void:
	eq(Rules.stars(true, {"saci": 1, "caramelo": 1}, 2, 2), 3, "tudo em 1 e dentro do par = 3 estrelas")
	eq(Rules.stars(true, {"saci": 2, "caramelo": 1}, 2, 2), 1, "algum Poder > 1 = 1 estrela")
	eq(Rules.stars(false, {"saci": 1}, 2, 2), 0, "derrota = 0")


func test_relative_order_e_placement_error_por_tabela() -> void:
	eq(Rules.relative_order(["iara", "saci", "caramelo"], "caramelo"), "1", "Caramelo é o 1o")
	eq(Rules.relative_order(["iara", "saci"], "iara"), "2", "sem Caramelo a Iara é a 2a")
	eq(Rules.relative_order(["curupira", "saci"], "curupira"), "P", "passivo mostra P")
	var lv := fase(["~.....", "......", "......", "......", "......", "#....."], ["iara"])
	eq(Rules.placement_error(lv, [], "iara", Vector2i(1, 1)), "A Iara só fica no rio.", "aquático fora do rio")
	eq(Rules.placement_error(lv, [], "saci", Vector2i(0, 0)), "Só a Iara fica no rio.", "terrestre no rio")
	eq(Rules.placement_error(lv, [], "saci", Vector2i(0, 5)), "Pedra não dá para ocupar.", "pedra")


func test_solucionador_nao_hardcoda_caramelo() -> void:
	var f := FileAccess.open("res://scripts/rules.gd", FileAccess.READ)
	var src := f.get_as_text()
	ok(not src.contains('== "caramelo"'), "solucionador deve usar a tabela (directional), não o id")
	ok(src.contains('["directional"]'), "solucionador consulta o campo directional")
	# Caramelo só vence virado para a direita: o solucionador precisa testar as 4 direções.
	var lv := fase(["......", "L.....", "......", "......", "......", "......"], ["caramelo"])
	eq(Rules.solve(lv)["par"], 1, "solucionador acha a solução direcional")


func test_escudo_absorve_so_1_ponto() -> void:
	var lv := fase(["......", "......", "......", "......", "......", "......"], [])
	var st := ResolveState.new(lv, [], 1)
	st.enemies = Rules.new_enemies(fase(["G....."], [])) 
	var e: Dictionary = st.enemies[0]
	st.escudos = {e["id"]: 1}
	st.damage(e, 2, "hit", "saci")
	eq(e["hp"], 1, "golpe de 2 com escudo 1 tira 1")
	var st2 := ResolveState.new(lv, [], 1)
	st2.enemies = Rules.new_enemies(fase(["G....."], []))
	var e2: Dictionary = st2.enemies[0]
	st2.escudos = {e2["id"]: 1}
	st2.damage(e2, 1, "bump")
	eq(e2["hp"], 2, "golpe de 1 com escudo 1 não tira vida")
	eq(st2.escudos[e2["id"]], 0, "escudo gasto")
	tem_evento_st(st2, "shield_block")


func tem_evento_st(st: ResolveState, kind: String) -> void:
	var found := false
	for ev in st.events:
		if ev["kind"] == kind:
			found = true
	ok(found, "esperava evento " + kind)
