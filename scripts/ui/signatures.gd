extends RefCounted
## Assinaturas por código (docs/ESTILO_ARTE.md §14). Só dados e funções puras, sem nó.
##
## Corpo (`body.keys`): lista de [instante (s, 1×), pose]; entre duas chaves a pose é
## interpolada com o easing da assinatura (ou o `trans`/`ease` da chave de chegada).
## Campos da pose (ausente = neutro): `f` frente (fração da casa; a seta dos direcionais,
## +x nos demais; no invasor, +x = para trás), `u` para cima, `r` rotação em graus,
## `sx`/`sy` escala, `m` modulate, `a` alfa. Quem desenha é `board_art.gd` (punches).
##
## Rastro (`trail`): `shape` desenhada por `board_art.gd` em `effects`. `on` = evento que o
## dispara (`act` ou outro kind do mesmo guardião); com `peek`, o `act` usa o evento seguinte
## desse kind (para caber no tempo da assinatura). `cells`: `event` (casas do evento),
## `river` (só as de rio delas), `map_river` (todo rio do mapa), `grid` (tela), `pos` (casa
## de `pos`). `start`, `stagger`, `life` em segundos de 1×.

const SIGNATURE_MAX := 0.6
const VICTORY_MAX := 1.2
const DEFEAT_MAX := 1.0
const PHASE4_MAX := 5.0
const IMPACT_PAUSE := 0.07
const IMPACT_KINDS := ["bump"]
## Ritmo da resolução (14.7), em segundos de 1x. `game_screen.gd` usa estes valores.
const STEP := 0.15          # dano (hit, drown, bump, tonto, burn), pegadas, abduct, ricochet, fire_trail, blaze, e o "_" com fator 1,0
const ACT_WAIT := 0.24      # espera da cadeia depois do `act`
const DEFEAT_WAIT := 0.08   # espera da cadeia no `defeat`; o voo (0,5 s) segue em paralelo
const END_WAIT := 0.15      # fim de `_animate` (era 0,3)
const CHEER_WAIT := 0.45    # `_celebrate` na vitória (era 0,7)

const SINE := Tween.TRANS_SINE
const QUAD := Tween.TRANS_QUAD
const CUBIC := Tween.TRANS_CUBIC
const BACK := Tween.TRANS_BACK
const IN := Tween.EASE_IN
const OUT := Tween.EASE_OUT
const IN_OUT := Tween.EASE_IN_OUT

const WARM_BOITATA := Color(1.2, 1.1, 0.9)
const GOLD_GLOW := Color(1.3, 1.2, 0.9)
const BLUE_PULSE := Color(1.2, 1.3, 1.4)
const BURNT := Color(0.75, 0.65, 0.6)
const FLASH := Color(1.8, 1.8, 1.8)

## gid -> {"time": float (1x), "body": {...}, "trail": {...}, "trans": int, "ease": int}
## As 12 linhas de 14.2 (a Cobra Grande é `cobra`; o ET é de temporada e usa o golpe genérico).
const SIGNATURES := {
	"caramelo": {
		"time": 0.50, "trans": QUAD, "ease": OUT,
		"body": {"keys": [[0.0, {}], [0.08, {"f": -0.04}], [0.22, {"f": 0.14, "sx": 1.10, "sy": 0.95}],
			[0.38, {"trans": BACK}]]},
		"trail": {"shape": "fx", "fx": "latido", "on": "act", "cells": "event", "start": 0.08,
			"stagger": 0.05, "life": 0.25, "scale": 0.8},
	},
	"saci": {
		"time": 0.55, "trans": SINE, "ease": IN_OUT,
		"body": {"keys": [[0.0, {}], [0.18, {"u": 0.12, "r": 180.0}], [0.36, {"r": 360.0}],
			[0.50, {"r": 360.0}]]},
		"trail": {"shape": "fx", "fx": "redemoinho", "on": "act", "cells": "event", "start": 0.0,
			"stagger": 0.05, "life": 0.25},
	},
	"iara": {
		"time": 0.55, "trans": SINE, "ease": IN_OUT,
		"body": {"keys": [[0.0, {}], [0.10, {"r": 6.0, "u": 0.02}], [0.30, {"r": -6.0, "u": 0.04}],
			[0.40, {}]]},
		"trail": {"shape": "water", "color": Color("#2BB3B1"), "on": "act", "cells": "river",
			"start": 0.0, "stagger": 0.06, "life": 0.3},
	},
	"galafuz": {
		"time": 0.50, "trans": SINE, "ease": IN_OUT,
		"body": {"keys": [[0.0, {}], [0.175, {"sx": 1.10, "sy": 1.10, "m": BLUE_PULSE, "u": 0.03}],
			[0.35, {"u": 0.03}], [0.45, {}]]},
		"trail": {"shape": "glow", "color": Color("#5FD9F5"), "on": "act", "cells": "map_river",
			"start": 0.1, "stagger": 0.0, "life": 0.4},
	},
	"cobra": {
		"time": 0.45, "trans": QUAD, "ease": OUT,
		"body": {"keys": [[0.0, {}], [0.15, {"r": -8.0, "f": -0.06}], [0.35, {"trans": BACK}]]},
		"trail": {"shape": "curve", "on": "pull", "bend": 0.2},  # desvio do `_slide` (game_screen)
	},
	"boto": {
		"time": 0.60, "trans": SINE, "ease": IN_OUT,
		"body": {"keys": [[0.0, {}], [0.15, {"u": 0.15, "r": 10.0}], [0.30, {"u": 0.05, "r": -10.0}],
			[0.40, {}]]},
		"trail": {"shape": "heart", "color": Color("#F2A7C3"), "on": "charm", "peek": true,
			"cells": "pos", "start": 0.1, "stagger": 0.08, "life": 0.3, "count": 3, "size": 0.12},
	},
	"batatao": {
		"time": 0.45, "trans": QUAD, "ease": OUT,
		"body": {"keys": [[0.0, {}], [0.06, {"sx": 1.12, "sy": 0.88}], [0.36, {"r": 360.0}],
			[0.44, {"r": 360.0, "trans": BACK}]]},
		"trail": {"shape": "spark", "color": Color("#FFD05A"), "on": "ricochet", "cells": "event",
			"start": 0.0, "stagger": 0.0, "life": 0.2, "count": 5, "radius": 0.3},
	},
	"boitata": {
		"time": 0.55, "trans": SINE, "ease": IN_OUT,
		"body": {"keys": [[0.0, {}], [0.05, {"u": 0.05, "m": WARM_BOITATA}], [0.10, {"m": WARM_BOITATA}],
			[0.15, {"u": -0.05, "m": WARM_BOITATA}], [0.20, {"m": WARM_BOITATA}],
			[0.25, {"u": 0.05, "m": WARM_BOITATA}], [0.30, {"m": WARM_BOITATA}],
			[0.35, {"u": -0.05, "m": WARM_BOITATA}], [0.40, {}]]},
		"trail": {"shape": "flame", "color": Color("#FF7A2E"), "core": Color("#FFD05A"), "on": "blaze",
			"peek": true, "cells": "event", "start": 0.05, "stagger": 0.04, "life": 0.25},
	},
	"mula": {
		"time": 0.45, "trans": CUBIC, "ease": OUT,
		"body": {"keys": [[0.0, {}], [0.08, {"f": -0.08}], [0.20, {"f": 0.22}], [0.25, {"f": 0.18, "u": -0.04}],
			[0.30, {"f": 0.12}], [0.35, {"f": 0.06, "u": -0.04}], [0.40, {}]]},
		"trail": {"shape": "fire_in", "color": Color("#FF7A2E"), "on": "fire_trail", "cells": "event",
			"start": 0.0, "stagger": 0.0, "life": 0.15},
	},
	"lobisomem": {
		"time": 0.45, "trans": SINE, "ease": OUT,
		"body": {"keys": [[0.0, {}], [0.12, {"r": -8.0}], [0.22, {"r": -8.0}], [0.40, {}]]},
		"trail": {"shape": "night", "color": Color("#22325A"), "on": "act", "cells": "grid",
			"start": 0.1, "stagger": 0.0, "life": 0.3, "alpha": 0.25, "rise": 0.05, "hold": 0.1},
	},
	"mae_de_ouro": {
		"time": 0.50, "trans": SINE, "ease": IN_OUT,
		"body": {"keys": [[0.0, {}], [0.30, {"u": 0.06, "m": GOLD_GLOW}], [0.50, {}]]},
		"trail": {"shape": "coin", "color": Color("#E8B64A"), "on": "gold", "cells": "pos",
			"start": 0.0, "stagger": 0.06, "life": 0.35, "count": 3, "size": 0.08, "arc": 0.3},
	},
	"curupira": {  # passivo: a assinatura toca no evento `pegadas` (RULES 4.3, sem `act`)
		"time": 0.50, "trans": QUAD, "ease": OUT,
		"body": {"keys": [[0.0, {}], [0.10, {"f": -0.06, "r": 4.0}], [0.20, {"f": -0.06, "r": -4.0}],
			[0.30, {}]]},
		"trail": {"shape": "footprint", "on": "pegadas", "cells": "event", "start": 0.0,
			"stagger": 0.06, "life": 0.15},
	},
}

## Convidados (loja e temporada), fora da campanha: mesmo formato, em tabela à parte porque a de
## cima é fechada em 14.2. O ET flutua, a Cuca bate o cajado, a Caipora aponta, o Boi roda.
const GUESTS := {
	"et_varginha": {
		"time": 0.55, "trans": SINE, "ease": IN_OUT,
		"body": {"keys": [[0.0, {}], [0.18, {"u": 0.14, "sx": 0.94, "sy": 1.08, "m": BLUE_PULSE}],
			[0.40, {"u": 0.10}], [0.55, {}]]},
		"trail": {"shape": "glow", "color": Color("#A6F23A"), "on": "abduct", "peek": true,
			"cells": "pos", "start": 0.05, "stagger": 0.0, "life": 0.4},
	},
	"cuca": {
		"time": 0.55, "trans": QUAD, "ease": OUT,
		"body": {"keys": [[0.0, {}], [0.14, {"u": 0.08, "r": -8.0}], [0.24, {"r": 6.0, "sx": 1.06, "sy": 0.94}],
			[0.50, {"trans": BACK}]]},
		"trail": {"shape": "fx", "fx": "redemoinho", "on": "frog", "peek": true, "cells": "pos",
			"start": 0.15, "stagger": 0.0, "life": 0.35, "scale": 0.9},
	},
	"caipora": {
		"time": 0.45, "trans": QUAD, "ease": OUT,
		"body": {"keys": [[0.0, {}], [0.10, {"f": -0.05, "u": 0.03}], [0.22, {"f": 0.12, "sx": 1.05, "sy": 0.96}],
			[0.40, {"trans": BACK}]]},
		"trail": {"shape": "spark", "color": Color("#FFD05A"), "on": "mark", "cells": "event",
			"start": 0.05, "stagger": 0.0, "life": 0.3, "count": 6, "radius": 0.42},
	},
	"boi_bumba": {
		"time": 0.60, "trans": SINE, "ease": IN_OUT,
		"body": {"keys": [[0.0, {}], [0.12, {"u": 0.08, "r": -9.0}], [0.24, {"r": 0.0}], [0.36, {"u": 0.08, "r": 9.0}],
			[0.55, {}]]},
		"trail": {"shape": "spark", "color": Color("#F26BB8"), "on": "dance", "cells": "event",
			"start": 0.05, "stagger": 0.08, "life": 0.35, "count": 8, "radius": 0.45},
	},
}

## kind -> {"time": float (1x), ...}. `keys` = corpo do invasor (mesmo formato do guardião);
## `fx` = forma desenhada em `effects` (anel do escudo, fumaça). 14.3.
const REACTIONS := {
	"hit": {"time": 0.30, "trans": QUAD, "ease": OUT,
		"keys": [[0.0, {"m": FLASH}], [0.06, {"f": 0.04}], [0.12, {"f": 0.08}], [0.24, {}]]},
	"firm": {"time": 0.30, "trans": SINE, "ease": IN_OUT,
		"keys": [[0.0, {}], [0.0375, {"f": 0.03}], [0.075, {"f": -0.03}], [0.1125, {"f": 0.0225}],
			[0.15, {"f": -0.0225}], [0.1875, {"f": 0.015}], [0.225, {"f": -0.015}],
			[0.2625, {"f": 0.0075}], [0.30, {}]]},
	"shield": {"time": 0.25, "fx": {"shape": "ring_in", "life": 0.25}},
	"shield_block": {"time": 0.20, "fx": {"shape": "ring_pulse", "life": 0.20}},
	"shield_lost": {"time": 0.25, "fx": {"shape": "ring_burst", "life": 0.25, "count": 4, "radius": 0.25}},
	"drown": {"time": 0.40, "trans": QUAD, "ease": OUT,
		"keys": [[0.0, {}], [0.25, {"u": -0.20, "a": 0.6, "ease": IN}], [0.40, {}]]},
	"tonto": {"time": 0.50, "trans": SINE, "ease": IN_OUT,
		"keys": [[0.0, {}], [0.125, {"r": 6.0}], [0.25, {"r": -6.0}], [0.375, {"r": 6.0}], [0.50, {}]]},
	"burn": {"time": 0.50, "trans": SINE, "ease": IN_OUT,
		"keys": [[0.0, {}], [0.15, {"m": BURNT}], [0.35, {"m": BURNT}], [0.50, {}]],
		"fx": {"shape": "smoke", "color": Color("#8F8A80"), "life": 0.34, "count": 3, "stagger": 0.08}},
	"bump": {"time": 0.30, "as": "hit"},  # pausa de impacto (IMPACT_PAUSE) e depois o `hit`
}


## Assinatura do guardião, da campanha ou convidado; {} se não tiver.
static func sig_of(gid: String) -> Dictionary:
	return SIGNATURES.get(gid, GUESTS.get(gid, {}))


static func duration(gid: String, speed: int) -> float:
	return float(sig_of(gid).get("time", 0.0)) / maxf(1.0, float(speed))


static func reaction_duration(kind: String, speed: int) -> float:
	var row: Dictionary = REACTIONS.get(kind, {})
	return (float(row.get("time", 0.0)) + impact_pause(kind, 1)) / maxf(1.0, float(speed))


static func impact_pause(kind: String, speed: int) -> float:
	return IMPACT_PAUSE / maxf(1.0, float(speed)) if kind in IMPACT_KINDS else 0.0


static func should_animate(skipping: bool, instant: bool) -> bool:
	return not skipping and not instant


## Linha de REACTIONS com corpo, seguindo `as` (o `bump` usa o `hit`); {} sem corpo.
static func reaction_body(kind: String) -> Dictionary:
	var row: Dictionary = REACTIONS.get(kind, {})
	if row.has("as"):
		row = REACTIONS.get(str(row["as"]), {})
	return row if row.has("keys") else {}


static func trail(gid: String) -> Dictionary:
	return sig_of(gid).get("trail", {})


## Atraso de cada casa de um rastro escalonado (14.1: cabe no tempo total).
static func stagger_for(gid: String, n: int) -> float:
	var tr := trail(gid)
	var st := float(tr.get("stagger", 0.0))
	if n <= 1 or st <= 0.0:
		return st
	var room := float(sig_of(gid)["time"]) - float(tr.get("start", 0.0)) - float(tr.get("life", 0.0))
	return clampf(room / float(n), 0.0, st)


## Pose de `keys` no instante `t` (segundos de 1×). Devolve {f, u, r, sx, sy, m, a}.
static func pose(keys: Array, t: float, trans: int, ease: int) -> Dictionary:
	var out := _neutral()
	if keys.is_empty():
		return out
	var prev: Array = keys[0]
	if t <= float(prev[0]):
		return _merge(out, prev[1])
	for i in range(1, keys.size()):
		var cur: Array = keys[i]
		var t1 := float(cur[0])
		if t <= t1:
			var t0 := float(prev[0])
			var to: Dictionary = cur[1]
			var x := (t - t0) / maxf(0.0001, t1 - t0)
			var k: float = Tween.interpolate_value(0.0, 1.0, x, 1.0, int(to.get("trans", trans)), int(to.get("ease", ease)))
			var a := _merge(_neutral(), prev[1])
			var b := _merge(_neutral(), to)
			for key in a:
				out[key] = lerp(a[key], b[key], k)
			return out
		prev = cur
	return _merge(out, prev[1])


static func _neutral() -> Dictionary:
	return {"f": 0.0, "u": 0.0, "r": 0.0, "sx": 1.0, "sy": 1.0, "m": Color(1, 1, 1), "a": 1.0}


static func _merge(base: Dictionary, over: Dictionary) -> Dictionary:
	for key in over:
		if base.has(key):
			base[key] = over[key]
	return base
