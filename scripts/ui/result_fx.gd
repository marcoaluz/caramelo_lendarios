extends RefCounted
## Linha do tempo do Resultado animado da vitória (CARTOES §7.5). Puro: tempos em segundos
## de 1× contados da abertura do painel; quem desenha é a tela Jogo.

const STAR_GAP := 0.30      # entre o início de uma estrela e o da próxima
const STAR_FALL := 0.40     # queda de cada estrela
const STAR_DROP := 220.0    # px acima do lugar final
const STAR_TILT := -30.0    # graus no início; 0 no pouso
const STAR_FROM := 1.4      # escala no início; 1,0 no pouso
const LAND_TIME := 0.12     # assentar do pouso (estrela, contador, miniatura)
const COIN_GAP := 0.06
const COIN_FLY := 0.45
const COINS_PER_ICON := 10
const COIN_ICONS_MAX := 8
const FRAG_DELAY := 0.15
const FRAG_GAP := 0.06
const FRAG_SPREAD := 0.66   # teto do espalhamento dos fragmentos
const FRAG_FLY := 0.50
const ARC_RISE := 140.0     # px: o voo sobe em arco
const RESULT_MAX := 2.5
const STAR_FLOOR := 0.15    # largura mínima da estrela de perfil (scale_x)
const SETTLE_FROM := Vector2(1.12, 0.88)


static func coin_icons(coins: int) -> int:
	if coins <= 0:
		return 0
	return clampi(ceili(coins / float(COINS_PER_ICON)), 1, COIN_ICONS_MAX)


## Um gid por fragmento, na ordem do dicionário.
static func frag_icons(fragments: Dictionary) -> Array:
	var out: Array = []
	for gid in fragments:
		for i in int(fragments[gid]):
			out.append(str(gid))
	return out


## Início e pouso de cada peça: `stars`, `coins` e `frags` são listas de {start, land}
## (`frags` com `gid`); `total` = maior pouso + LAND_TIME.
static func timeline(stars: int, coins: int, fragments: Dictionary) -> Dictionary:
	var star_list: Array = []
	for i in stars:
		star_list.append({"start": i * STAR_GAP, "land": i * STAR_GAP + STAR_FALL})
	var r := (stars - 1) * STAR_GAP + STAR_FALL if stars > 0 else 0.0
	var coin_list: Array = []
	for j in coin_icons(coins):
		var start := r + j * COIN_GAP
		coin_list.append({"start": start, "land": start + COIN_FLY})
	var icons := frag_icons(fragments)
	var gap := minf(FRAG_GAP, FRAG_SPREAD / maxf(1.0, icons.size() - 1.0))
	var frag_list: Array = []
	for k in icons.size():
		var start := r + FRAG_DELAY + k * gap
		frag_list.append({"gid": icons[k], "start": start, "land": start + FRAG_FLY})
	var last := 0.0
	for list in [star_list, coin_list, frag_list]:
		for it in list:
			last = maxf(last, float(it["land"]))
	return {"stars": star_list, "coins": coin_list, "frags": frag_list, "release": r,
		"total": last + LAND_TIME}


static func total(stars: int, coins: int, fragments: Dictionary, speed: float) -> float:
	var t: float = timeline(stars, coins, fragments)["total"]
	return t / maxf(speed, 0.001)


## Pose da estrela que cai em `u` ∈ [0, 1] (CARTOES §7.5).
static func star_pose(u: float) -> Dictionary:
	var k := clampf(u, 0.0, 1.0)
	var scale_y := lerpf(STAR_FROM, 1.0, k)
	var turn := cos(TAU * k)
	return {
		"offset_y": -STAR_DROP * (1.0 - k * k),
		"rot": STAR_TILT * (1.0 - sin(k * PI / 2.0)),
		"scale_y": scale_y,
		"scale_x": scale_y * maxf(STAR_FLOOR, absf(turn)),
		"dark": turn < 0.0,
	}


## Bézier quadrática de `from` a `to`, com o controle no meio do caminho subido ARC_RISE.
static func arc_point(from: Vector2, to: Vector2, u: float) -> Vector2:
	var ctrl := (from + to) / 2.0 + Vector2(0, -ARC_RISE)
	var a := from.lerp(ctrl, u)
	var b := ctrl.lerp(to, u)
	return a.lerp(b, u)


## Contador depois de `landed` de `n` ícones (divisão inteira; landed = n dá o exato).
static func counter_at(before: int, amount: int, landed: int, n: int) -> int:
	if n <= 0:
		return before + amount
	return before + amount * clampi(landed, 0, n) / n


## QUAD in-out para o voo das moedas e dos fragmentos.
static func ease_in_out(u: float) -> float:
	var k := clampf(u, 0.0, 1.0)
	return 2.0 * k * k if k < 0.5 else 1.0 - pow(-2.0 * k + 2.0, 2.0) / 2.0


## Assentar do pouso: escala de SETTLE_FROM a (1, 1) com BACK out (pico ≤ 10 %).
static func settle_scale(u: float) -> Vector2:
	var k := clampf(u, 0.0, 1.0)
	var c1 := 0.6
	var c3 := c1 + 1.0
	var back := 1.0 + c3 * pow(k - 1.0, 3.0) + c1 * pow(k - 1.0, 2.0)
	return SETTLE_FROM.lerp(Vector2.ONE, back)
