extends "res://tests/base_test.gd"
## Iara (RULES 4.6).


func _dano_do_primeiro(r: Dictionary, kind: String) -> int:
	for ev in r["events"]:
		if ev["kind"] == kind:
			return ev["dmg"]
	return -1


func test_iara_afoga_em_qualquer_rio_do_mapa() -> void:
	var lv := fase(["......", "..~...", "......", "......", ".....~", "......"], ["iara"],
		{"enemies": [{"type": "grileiro", "x": 5, "y": 4}]})
	var r := resolver(lv, [g("iara", 2, 1)])
	eq(r["win"], true, "rio distante e desconexo também afoga")
	tem_evento(r, "drown")


func test_iara_afoga_com_2_vezes_o_poder() -> void:
	var lv := fase(["......", "..~...", "..~...", "......", "......", "......"], ["iara"],
		{"enemies": [{"type": "trator", "x": 2, "y": 2}]})
	var r := resolver(lv, [g("iara", 2, 1)])
	eq(_dano_do_primeiro(r, "drown"), 2, "afogamento em Poder 1")
	eq(vida(r, 2, 2), 1, "trator 3 - 2")


func test_iara_acerta_colado_em_terra_com_poder() -> void:
	var lv := fase(["......", "..~G..", "......", "......", "......", "......"], ["iara"])
	var r := resolver(lv, [g("iara", 2, 1)])
	eq(vida(r, 3, 1), 1, "colado leva P = 1")
	sem_evento(r, "drown")


func test_iara_nao_acerta_diagonal() -> void:
	var lv := fase(["......", "..~...", "...G..", "......", "......", "......"], ["iara"])
	var r := resolver(lv, [g("iara", 2, 1)])
	eq(vida(r, 3, 2), 2, "diagonal não é colado")


func test_iara_invasor_nao_recebe_os_dois_efeitos() -> void:
	var lv := fase(["......", "..~...", "..~...", "......", "......", "......"], ["iara"],
		{"enemies": [{"type": "trator", "x": 2, "y": 2}]})
	var r := resolver(lv, [g("iara", 2, 1)])
	eq(vida(r, 2, 2), 1, "só o afogamento (2), não 2 + 1")
	sem_evento(r, "hit")


func test_iara_afoga_quem_o_caramelo_empurrou_para_o_rio() -> void:
	var lv := fase(["......", "......", "..~.~.", "..G...", "......", "......"], ["caramelo", "iara"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA), g("iara", 4, 2)])
	eq(r["win"], true, "grileiro: 1 do latido + 2 do afogamento")
	var ks := kinds(r)
	ok(ks.find("splash") < ks.find("drown"), "splash vem antes do drown")


func test_iara_poder_2_afoga_com_4() -> void:
	var lv := fase(["......", "..~...", "..~...", "......", "......", "......"], ["iara"],
		{"enemies": [{"type": "trator", "x": 2, "y": 2}]})
	var r := resolver(lv, [g("iara", 2, 1)], 2)
	eq(_dano_do_primeiro(r, "drown"), 4, "2 x Poder 2")
	eq(r["win"], true, "trator (3) afogado")
