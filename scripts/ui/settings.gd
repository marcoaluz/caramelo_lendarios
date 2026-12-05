extends RefCounted
## Preferências da interface (P19) em `user://ajustes.cfg`, separadas do perfil para não
## mudar o formato dele (PROGRESSAO §9). Arquivo ausente ou ilegível = valores padrão.

const DEFAULT_PATH := "user://ajustes.cfg"
const SPEEDS := [1, 2]

var speed: int = 1          # velocidade padrão da resolução (1× ou 2×)
var show_reach: bool = true # pré-visualização de alcance no tabuleiro
var debug: bool = false     # libera todas as fases e o sandbox


static func load_from(path: String) -> RefCounted:
	var s: RefCounted = load("res://scripts/ui/settings.gd").new()
	var cf := ConfigFile.new()
	if cf.load(path) != OK:
		return s
	var sp: Variant = cf.get_value("ajustes", "velocidade", 1)
	if (sp is int) and SPEEDS.has(sp):
		s.speed = sp
	var reach: Variant = cf.get_value("ajustes", "alcance", true)
	if reach is bool:
		s.show_reach = reach
	var dbg: Variant = cf.get_value("ajustes", "debug", false)
	if dbg is bool:
		s.debug = dbg
	return s


func save_to(path: String) -> Error:
	var cf := ConfigFile.new()
	cf.set_value("ajustes", "velocidade", speed)
	cf.set_value("ajustes", "alcance", show_reach)
	cf.set_value("ajustes", "debug", debug)
	return cf.save(path)
