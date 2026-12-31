extends RefCounted
## Texto flutuante e cor de cada `kind` de evento (RULES 8). Só dados da interface.
## `text` pode ter um %d (dano do evento). `act` usa o grito do guardião no lugar do texto.

const Guardians = preload("res://scripts/data/guardians.gd")
const SfxTable = preload("res://scripts/ui/audio.gd")

const FX := {
	"pegadas": {"text": "Pegadas!", "color": Color(0.95, 0.75, 0.55), "size": 30},
	"dirty": {"text": "Sujou!", "color": Color(0.72, 0.66, 0.45), "size": 26},
	"shield": {"text": "Escudo!", "color": Color(0.75, 0.88, 1.0), "size": 26},
	"act": {"text": "", "color": Color(1.0, 1.0, 1.0), "size": 34},
	"hit": {"text": "-%d", "color": Color(1.0, 0.33, 0.30), "size": 32},
	"drown": {"text": "Afogou! -%d", "color": Color(0.45, 0.82, 1.0), "size": 30},
	"bump": {"text": "Bateu! -1", "color": Color(1.0, 0.76, 0.20), "size": 30},
	"tonto": {"text": "Tonto! -1", "color": Color(0.88, 0.58, 1.0), "size": 30},
	"burn": {"text": "Queimou! -1", "color": Color(1.0, 0.45, 0.12), "size": 30},
	"shield_block": {"text": "Bloqueou!", "color": Color(0.55, 0.70, 1.0), "size": 28},
	"shield_lost": {"text": "Sem escudo!", "color": Color(0.62, 0.66, 0.78), "size": 24},
	"move": {"text": "Andou!", "color": Color(0.88, 0.90, 0.80), "size": 22},
	"pull": {"text": "Puxou!", "color": Color(0.55, 1.0, 0.72), "size": 28},
	"splash": {"text": "Splash!", "color": Color(0.35, 0.65, 1.0), "size": 28},
	"firm": {"text": "Nem se mexeu!", "color": Color(1.0, 0.92, 0.55), "size": 26},
	"fire_trail": {"text": "Fogo!", "color": Color(1.0, 0.30, 0.10), "size": 26},
	"blaze": {"text": "Trilha em chamas!", "color": Color(1.0, 0.62, 0.10), "size": 24},
	"ricochet": {"text": "Ricochete!", "color": Color(1.0, 0.55, 0.35), "size": 30},
	"charm": {"text": "Encantado!", "color": Color(1.0, 0.72, 0.88), "size": 28},
	"gold": {"text": "+ouro", "color": Color(1.0, 0.84, 0.20), "size": 28},
	"defeat": {"text": "Derrotado!", "color": Color(0.80, 0.80, 0.80), "size": 24},
	"abduct": {"text": "Abduzido!", "color": Color(0.65, 0.95, 0.20), "size": 28},  # RULES 4.13.12
	"drop": {"text": "Soltou!", "color": Color(0.40, 0.85, 0.55), "size": 28},
	"frog": {"text": "Virou sapo!", "color": Color(0.55, 0.85, 0.35), "size": 28},   # RULES 4.14.13
	"mark": {"text": "Marcado!", "color": Color(1.0, 0.84, 0.30), "size": 28},       # RULES 4.15.13
	"dance": {"text": "Na roda!", "color": Color(1.0, 0.62, 0.85), "size": 28},      # RULES 4.16.16
}

## Evento de um guardião que não fere ninguém nesta vez: o flutuante diz isso.
const NOBODY_TEXT := {
	"charm": "Ninguém perto!", "abduct": "Ninguém perto!", "frog": "Ninguém pra enfeitiçar!",
	"mark": "Ninguém pra marcar!", "dance": "Ninguém pra dançar!",
}
## Guardião cujo `act` promete um evento de alvo logo depois; sem ele, sai o NOBODY_TEXT.
const TARGET_EVENT := {"boto": "charm", "et_varginha": "abduct", "cuca": "frog"}
## Fase 0 dos passivos: o evento abre a vez do guardião, como o `act` dos outros.
const PASSIVE_TURN := {"pegadas": "curupira", "mark": "caipora", "dance": "boi_bumba"}

# P23: intensidade do tremor da tela por kind (0..1); kind fora da tabela não treme.
const SHAKE_BY_KIND := {"hit": 0.4, "tonto": 0.5, "burn": 0.5, "defeat": 0.6, "drown": 0.7, "bump": 1.0}

# P24: som por kind ("" = sem som próprio). `act` usa SOUND_BY_ACT. Ids = assets/audio/sfx.
const SOUND_BY_KIND := {
	"hit": "impacto", "bump": "impacto", "tonto": "impacto",
	"burn": "fogo", "fire_trail": "fogo", "blaze": "fogo",
	"splash": "splash", "drown": "splash", "pull": "splash",
	"abduct": "abducao", "defeat": "derrota_invasor", "frog": "redemoinho",
}

# P24/P38: som do `act` por guardião. P38: a voz (assets/audio/voz) é o som próprio do `act`; só o
# E.T. (sem voz) mantém "abducao". Antes: Curupira (só pegadas passivas, sem golpe), Lobisomem e
# Mãe-de-Ouro: "" explícito, pois o barulho já vem dos eventos que eles causam (hit, drown...);
# um som extra no `act` duplicaria o impacto.
const SOUND_BY_ACT := {
	"caramelo": "", "saci": "", "iara": "", "galafuz": "",
	"cobra": "", "boto": "", "batatao": "", "boitata": "",
	"mula": "", "et_varginha": "abducao",
	"curupira": "", "lobisomem": "", "mae_de_ouro": "",
	"cuca": "", "caipora": "", "boi_bumba": "",  # sem voz gravada: o som é o do efeito
}

const COMBO_KINDS := ["hit", "drown", "bump", "tonto", "burn"]
const ENV_DAMAGE_KINDS := ["bump", "tonto", "burn"]  # dano de ambiente: sempre Cadeia (CARTOES §5.5)
const MOVE_KINDS := ["move", "pull", "drop"]  # marcam o invasor como movido (CARTOES §5.5)

## ESTILO_ARTE §15.4: flutuante na cor do guardião da vez, clareada; tamanho por faixa de dano.
const FLOATER_LIGHTEN := 0.35
const FLOATER_SIZES := {"hit": [34, 42, 50], "drown": [30, 36, 42], "bump": [30], "tonto": [30], "burn": [30]}

const UNKNOWN := {"text": "?", "color": Color(1, 1, 1), "size": 24}


static func of(kind: String) -> Dictionary:
	if FX.has(kind):
		var row: Dictionary = FX[kind]
		return row
	return UNKNOWN


## Texto do evento (com o dano, quando o modelo tem %d).
static func text_for(ev: Dictionary) -> String:
	var row := of(str(ev["kind"]))
	var t: String = row["text"]
	if t.contains("%d"):
		return t % int(ev.get("dmg", 0))
	return t


## Ids de som na ordem em que o `_animate` os toca (função pura). Depois de cada golpe de
## combo >= 2 vem "combo". Não inclui vitória, derrota nem estrelas (tocadas no resultado).
static func sounds_for(events: Array) -> Array:
	var out: Array = []
	var combo := 0
	for ev: Dictionary in events:
		out.append_array(sound_of(ev))
		if str(ev["kind"]) in COMBO_KINDS:
			combo += 1
			if combo >= 2:
				out.append("combo")
	return out


## P38: arquivos de voz (um por `act`, na ordem). Guardião sem voz ou id desconhecido = nada.
static func voices_for(events: Array) -> Array:
	var out: Array = []
	for ev: Dictionary in events:
		var kind := str(ev["kind"])
		if kind == "act" or PASSIVE_TURN.has(kind):  # pegadas = voz do Curupira
			var gid := str(PASSIVE_TURN.get(kind, ev.get("guardian", "")))
			var f := str(SfxTable.VOICE_BY_GUARDIAN.get(gid, ""))
			if f != "":
				out.append(f)
	return out


## Sons do evento sozinho (sem o combo).
static func sound_of(ev: Dictionary) -> Array:
	var kind := str(ev["kind"])
	var id: String = ""
	if kind == "act":
		id = str(SOUND_BY_ACT.get(str(ev.get("guardian", "")), ""))
	else:
		id = str(SOUND_BY_KIND.get(kind, ""))
	return [] if id == "" else [id]


## CARTOES §5.5: índices (crescentes) dos eventos que mostram "Cadeia!". Bateu/Tonto/Queimou
## sempre; `hit`/`drown` só em invasor movido, puxado ou solto antes, nesta resolução.
static func chain_indices(events: Array) -> Array:
	var out: Array = []
	var moved := {}
	for i in events.size():
		var ev: Dictionary = events[i]
		var kind := str(ev["kind"])
		if kind in MOVE_KINDS:
			moved[int(ev["id"])] = true
		elif kind in ENV_DAMAGE_KINDS:
			out.append(i)
		elif kind in ["hit", "drown"] and moved.has(int(ev["id"])):
			out.append(i)
	return out


## CARTOES §5.4: gid "da vez" em cada índice de `events` ("" antes do primeiro act ou passivo).
static func turns(events: Array) -> Array:
	var out: Array = []
	var gid := ""
	for ev: Dictionary in events:
		var kind := str(ev["kind"])
		if PASSIVE_TURN.has(kind):
			gid = str(PASSIVE_TURN[kind])
		elif kind == "act":
			gid = str(ev["guardian"])
		out.append(gid)
	return out


## §15.4: cor do guardião da vez (`gid`, de `turns`) clareada; sem vez, a cor do evento.
static func floater_color(kind: String, gid: String) -> Color:
	if gid != "" and Guardians.GUARDIANS.has(gid):
		var base: Color = Guardians.GUARDIANS[gid]["color"]
		return base.lightened(FLOATER_LIGHTEN)
	var c: Color = of(kind)["color"]
	return c


## §15.4: tamanho do flutuante pela faixa de dano (1, 2, 3 ou mais); os demais como hoje.
static func floater_size(kind: String, dmg: int) -> int:
	if FLOATER_SIZES.has(kind):
		var sizes: Array = FLOATER_SIZES[kind]
		return int(sizes[clampi(dmg, 1, sizes.size()) - 1])
	return int(of(kind)["size"])
