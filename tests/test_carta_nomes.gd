extends "res://tests/base_test.gd"
## Nome exibido nas cartas. Cuca, Boi-bumbá e Caipora são cartas só de pré-visualização (fora de
## GuardianData), mas mostram o nome em português; os ids internos não mudam.

const Data = preload("res://scripts/ui/guardian_card_data.gd")
const ProfileData = preload("res://scripts/progress/profile.gd")

const NAMES := {"cuca": "Cuca", "boi_bumba": "Boi-bumbá", "caipora": "Caipora"}


func test_nome_exibido_da_cuca_boi_bumba_e_caipora_tem_acento_e_hifen() -> void:
	for gid in NAMES:
		eq(Data.name_of(gid), NAMES[gid], "name_of(%s)" % gid)


func test_dados_da_carta_do_perfil_trazem_o_nome_exibido_e_mantem_o_id() -> void:
	var p = ProfileData.fresh("p01")
	for gid in NAMES:
		var data: Dictionary = Data.from_profile(p, gid)
		eq(str(data.get("name", "")), NAMES[gid], "name de from_profile(%s)" % gid)
		eq(str(data.get("guardian", "")), gid, "id interno de %s" % gid)


func test_guardiao_que_ja_existia_mantem_o_nome() -> void:
	var p = ProfileData.fresh("p01")
	eq(Data.name_of("saci"), "Saci", "name_of(saci)")
	eq(str(Data.from_profile(p, "saci").get("name", "")), "Saci", "name de from_profile(saci)")
