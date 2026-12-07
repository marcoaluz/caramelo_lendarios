extends RefCounted
## Texto flutuante e cor de cada `kind` de evento (RULES 8). Só dados da interface.
## `text` pode ter um %d (dano do evento). `act` usa o grito do guardião no lugar do texto.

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
}

# P23: intensidade do tremor da tela por kind (0..1); kind fora da tabela não treme.
const SHAKE_BY_KIND := {"hit": 0.4, "tonto": 0.5, "burn": 0.5, "defeat": 0.6, "drown": 0.7, "bump": 1.0}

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
