extends RefCounted
## Arte da trilha (PROGRESSAO §23.11): só carrega textura de vaga com `approved == true`, com a
## arte ligada e o arquivo existente. As vagas não aprovadas NUNCA são carregadas (nem para
## pré-carregar): a trilha desenha uma forma de reserva em código. Aprovar uma vaga = o Marco
## aprova no manifesto e a linha daqui troca `false` por `true` (registro em docs/DECISOES.md).

const Kit = preload("res://scripts/ui/ui_kit.gd")

## vaga -> {"path", "manifest" (id em art/manifesto.json, "" = fora do manifesto), "approved"}
const SLOTS := {
	"fundo_mata_f1": {"path": "res://assets/backgrounds/mata/mata_manha_v3.png", "manifest": "fundo_cap1_v3", "approved": true},
	"fundo_mata_f2": {"path": "res://assets/backgrounds/trilha/trilha_mata_f2_v3.png", "manifest": "trilha_mata_f2", "approved": true},
	"fundo_mata_f3": {"path": "res://assets/backgrounds/trilha/trilha_mata_f3_v3.png", "manifest": "trilha_mata_f3", "approved": false},
	"fundo_rio_f1": {"path": "res://assets/backgrounds/trilha/trilha_rio_f1_v3.png", "manifest": "trilha_rio_f1", "approved": true},
	"fundo_rio_f2": {"path": "res://assets/backgrounds/rio/rio_tarde_v3.png", "manifest": "fundo_cap2", "approved": true},
	"fundo_rio_f3": {"path": "res://assets/backgrounds/trilha/trilha_rio_f3_v3.png", "manifest": "trilha_rio_f3", "approved": true},
	"caminho": {"path": "res://assets/tiles/trilha/trilha_1_v3.png", "manifest": "tile_trilha", "approved": true},
	"no_pedra": {"path": "res://assets/ui/trilha/no_pedra_v3.png", "manifest": "trilha_no_pedra", "approved": true},
	"no_musgo": {"path": "res://assets/ui/trilha/no_musgo_v3.png", "manifest": "trilha_no_musgo", "approved": true},
	"no_prova": {"path": "res://assets/ui/trilha/no_prova_v3.png", "manifest": "trilha_no_prova", "approved": true},
	"marco": {"path": "res://assets/ui/trilha/marco_v3.png", "manifest": "trilha_marco", "approved": true},
	"pegada": {"path": "res://assets/ui/icones/pegada_atual_v3.png", "manifest": "icone_pegada_atual", "approved": true},
	"lanterna": {"path": "res://assets/ui/icones/lanterna_desafio_v3.png", "manifest": "icone_lanterna_desafio", "approved": true},
	"portal_mata": {"path": "res://assets/ui/trilha/portal_mata_v3.png", "manifest": "trilha_portal_mata", "approved": true},
	"portal_rio": {"path": "res://assets/ui/trilha/portal_rio_v3.png", "manifest": "trilha_portal_rio", "approved": true},
	"cipo_fechado": {"path": "res://assets/ui/trilha/cipo_fechado_v3.png", "manifest": "trilha_cipo_fechado", "approved": true},
}


## Caminho da vaga se ela pode ser carregada agora; "" se não (arte desligada, vaga não aprovada ou sem arquivo).
static func path(slot: String) -> String:
	if not Kit.art_on() or not SLOTS.has(slot):
		return ""
	var row: Dictionary = SLOTS[slot]
	if not bool(row["approved"]):
		return ""
	var file := str(row["path"])
	return file if ResourceLoader.exists(file) else ""


## Textura da vaga, ou null (a trilha desenha a reserva em código).
static func texture(slot: String) -> Texture2D:
	var file := path(slot)
	if file == "":
		return null
	return load(file) as Texture2D
