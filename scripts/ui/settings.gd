extends RefCounted
## Preferências da interface (P19) em `user://ajustes.cfg`, separadas do perfil para não
## mudar o formato dele (PROGRESSAO §9). Arquivo ausente ou ilegível = valores padrão.

const DEFAULT_PATH := "user://ajustes.cfg"
const SPEEDS := [1, 2]
const VOLUME_STEP := 10

var speed: int = 1          # velocidade padrão da resolução (1× ou 2×)
var show_reach: bool = true # pré-visualização de alcance no tabuleiro
var debug: bool = false     # libera todas as fases e o sandbox
var arrastar: bool = false  # P23: arrastar o guardião para posicionar (o toque-toque sempre vale)
var tremor: bool = true     # P23: tremor da tela nos acertos
var volume: int = 80        # P24: 0..100 em passos de VOLUME_STEP
var musica: int = 70        # P38: 0..100, música e ambiente (`volume` = Efeitos)
var mudo: bool = false      # P24: padrão = som ligado
var arte: bool = true       # P-ARTE: sprites e pisos pintados (fases com o pacote completo)
var telemetria: bool = true # P27: registrar dados do teste (só no aparelho)
var vibrar: bool = true     # P54: vibração curta nos acertos e na vitória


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
	var drag: Variant = cf.get_value("ajustes", "arrastar", false)
	if drag is bool:
		s.arrastar = drag
	var shk: Variant = cf.get_value("ajustes", "tremor", true)
	if shk is bool:
		s.tremor = shk
	var vol: Variant = cf.get_value("ajustes", "volume", 80)
	if vol is int:
		s.volume = clampi(vol, 0, 100)
	var mus: Variant = cf.get_value("ajustes", "musica", 70)
	if mus is int:
		s.musica = clampi(mus, 0, 100)
	var mute: Variant = cf.get_value("ajustes", "mudo", false)
	if mute is bool:
		s.mudo = mute
	var art: Variant = cf.get_value("ajustes", "arte", true)
	if art is bool:
		s.arte = art
	var tel: Variant = cf.get_value("ajustes", "telemetria", true)
	if tel is bool:
		s.telemetria = tel
	var vib: Variant = cf.get_value("ajustes", "vibrar", true)
	if vib is bool:
		s.vibrar = vib
	return s


func save_to(path: String) -> Error:
	var cf := ConfigFile.new()
	cf.set_value("ajustes", "velocidade", speed)
	cf.set_value("ajustes", "alcance", show_reach)
	cf.set_value("ajustes", "debug", debug)
	cf.set_value("ajustes", "arrastar", arrastar)
	cf.set_value("ajustes", "tremor", tremor)
	cf.set_value("ajustes", "volume", volume)
	cf.set_value("ajustes", "musica", musica)
	cf.set_value("ajustes", "mudo", mudo)
	cf.set_value("ajustes", "arte", arte)
	cf.set_value("ajustes", "telemetria", telemetria)
	cf.set_value("ajustes", "vibrar", vibrar)
	return cf.save(path)
