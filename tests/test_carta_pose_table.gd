extends "res://tests/base_test.gd"
## Guarda da TABLE real das cartas: quem tem caixa/margem de Ultimate e quem não tem.

const Guardians = preload("res://scripts/ui/guardian_card_guardians.gd")


func _tem_chave_ultimate(geo: Dictionary) -> bool:
	for k in geo.keys():
		if String(k).ends_with("_ultimate"):
			return true
	return false


func test_sem_chaves_ultimate_a_pose_da_ultimate_e_igual_a_comum() -> void:
	var ids: Array = Guardians.TABLE.keys()
	ok(ids.size() > 0, "a TABLE tem guardiões")
	for id in ids:
		var geo: Dictionary = Guardians.TABLE[id]
		if _tem_chave_ultimate(geo):
			continue
		eq(Guardians.pose_fit(geo, true), Guardians.pose_fit(geo, false),
				"%s sem chaves _ultimate: Ultimate igual à comum" % id)


func test_guardioes_ajustados_tem_caixa_da_ultimate() -> void:
	for id in ["saci", "batatao", "mula", "lobisomem", "cuca", "boi_bumba"]:
		ok(Guardians.TABLE.has(id), "%s existe na TABLE" % id)
		var geo: Dictionary = Guardians.TABLE.get(id, {})
		ok(geo.has("pose_box_ultimate"), "%s tem pose_box_ultimate" % id)


func test_guardioes_ajustados_tem_margem_da_ultimate() -> void:
	for id in ["cuca", "mula", "batatao", "boi_bumba"]:
		var geo: Dictionary = Guardians.TABLE.get(id, {})
		ok(geo.has("pose_margin_ultimate"), "%s tem pose_margin_ultimate" % id)


func test_caipora_nao_tem_chaves_ultimate() -> void:
	ok(Guardians.TABLE.has("caipora"), "caipora existe na TABLE")
	var geo: Dictionary = Guardians.TABLE.get("caipora", {})
	ok(not _tem_chave_ultimate(geo), "caipora sem nenhuma chave _ultimate")
