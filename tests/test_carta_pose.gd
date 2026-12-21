extends "res://tests/base_test.gd"
## Caixa da pose da carta: a Ultimate pode ter caixa e margem próprias; sem elas, usa as comuns.

const Guardians = preload("res://scripts/ui/guardian_card_guardians.gd")


func test_ultimate_sem_chave_usa_a_caixa_comum() -> void:
	var geo := {"pose_box": Vector2(0.9, 0.8), "pose_margin": 0.05}
	var fit: Dictionary = Guardians.pose_fit(geo, true)
	eq(fit["box"], Vector2(0.9, 0.8), "caixa")
	eq(fit["margin"], 0.05, "margem")


func test_chaves_da_ultimate_so_valem_na_ultimate() -> void:
	var geo := {"pose_box": Vector2(0.9, 0.8), "pose_margin": 0.05,
			"pose_box_ultimate": Vector2(1.0, 0.9), "pose_margin_ultimate": -0.2}
	var ultimate: Dictionary = Guardians.pose_fit(geo, true)
	var common: Dictionary = Guardians.pose_fit(geo, false)
	eq(ultimate["box"], Vector2(1.0, 0.9), "caixa da Ultimate")
	eq(ultimate["margin"], -0.2, "margem da Ultimate")
	eq(common["box"], Vector2(0.9, 0.8), "caixa comum")
	eq(common["margin"], 0.05, "margem comum")
