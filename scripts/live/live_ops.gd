class_name LiveOps
extends RefCounted
## Ações do presente do dia, das missões, do passe, dos enfeites e das compras sobre um perfil.
## Sem Node, sem `Time` e sem sorteio: quem chama passa a data e salva o perfil depois.

const Econ = preload("res://scripts/progress/economy.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const DailyGift = preload("res://scripts/live/daily_gift.gd")
const Missions = preload("res://scripts/live/missions.gd")
const Rewards = preload("res://scripts/live/rewards.gd")
const Season = preload("res://scripts/live/season.gd")
const Shop = preload("res://scripts/live/shop.gd")


# ------------------------------------------------------------------ recompensas

## Soma `reward` ao perfil. Devolve os guardiões que ficaram do jogador.
static func grant(p: Profile, reward: Dictionary) -> Array:
	p.coins += maxi(0, int(reward.get("coins", 0)))
	p.hints = Econ.add_hints(p.hints, maxi(0, int(reward.get("hints", 0))))
	p.live.wild += maxi(0, int(reward.get("wild", 0)))
	Econ.add_fragments(p.guardians, reward.get("fragments", {}))
	for id in reward.get("cosmetics", []):
		if not p.live.cosmetics.has(id):
			p.live.cosmetics.append(id)
	var unlocked: Array = []
	var gid := str(reward.get("guardian", ""))
	if p.guardians.has(gid):
		var gd: Dictionary = p.guardians[gid]
		if bool(gd["unlocked"]):
			gd["fragments"] = int(gd["fragments"]) + Rewards.OWNED_GUARDIAN_FRAGMENTS
		else:
			gd["unlocked"] = true
			unlocked.append(gid)
	unlocked.append_array(Econ.apply_unlocks(p.guardians, -1))
	return unlocked


# ------------------------------------------------------------------ virada do dia e da temporada

## Põe o perfil na data: missões do dia e temporada em andamento. O que estava pronto e não foi
## recebido é entregue sozinho (nada se perde). Relógio voltado não muda nada. Devolve as
## recompensas entregues aqui.
static func sync(p: Profile, date: String, open_modes: Array) -> Array:
	var given: Array = []
	var season := Season.current(date)
	if not season.is_empty() and str(season["id"]) != p.live.season_id and _is_newer(season, p.live.season_id):
		given.append_array(claim_all_pass(p))
		p.live.season_id = str(season["id"])
		p.live.season_xp = 0
		p.live.claimed = {"free": [], "premium": []}
		p.live.bonus = {"free": 0, "premium": 0}
	var saved := str(p.live.missions["date"])
	if date > saved:
		for id: String in Missions.ready(p.live.missions):
			given.append(claim_mission(p, id))
		p.live.missions = Missions.fresh(date, open_modes)
	return given


static func _is_newer(season: Dictionary, old_id: String) -> bool:
	var old := Season.by_id(old_id)
	return old.is_empty() or str(season["start"]) > str(old["start"])


## Uma fase terminou: XP do passe e andamento das missões (formato em missions.gd e season.gd).
## Com a premium, os fragmentos ganhos (`result.fragments`) vêm em dobro: devolve
## {"fragments": o que somou a mais, "unlocked": guardiões que ficaram do jogador}.
static func on_result(p: Profile, result: Dictionary) -> Dictionary:
	if p.live.season_id != "":
		p.live.season_xp += Season.xp_for(result)
	p.live.missions = Missions.after(p.live.missions, result)
	var frags: Dictionary = result.get("fragments", {})
	if frags.is_empty() or not p.live.has_premium():
		return {"fragments": {}, "unlocked": []}
	Econ.add_fragments(p.guardians, frags)
	return {"fragments": frags.duplicate(), "unlocked": Econ.apply_unlocks(p.guardians, -1)}


# ------------------------------------------------------------------ presente e missões

static func claim_gift(p: Profile, date: String) -> Dictionary:
	if not DailyGift.can_claim(p.live.gift, date):
		return {}
	var reward := DailyGift.gift(DailyGift.next_index(p.live.gift))
	p.live.gift = DailyGift.claimed(p.live.gift, date)
	grant(p, reward)
	return reward


static func claim_mission(p: Profile, id: String) -> Dictionary:
	if not Missions.ready(p.live.missions).has(id):
		return {}
	(p.live.missions["claimed"] as Array).append(id)
	grant(p, Missions.REWARD)
	if p.live.season_id != "":
		p.live.season_xp += Missions.XP
	return Missions.REWARD


# ------------------------------------------------------------------ passe

## Níveis prontos para receber em `track`, em ordem.
static func pass_ready(p: Profile, track: String) -> Array:
	var out: Array = []
	if p.live.season_id == "" or (track == "premium" and not p.live.has_premium()):
		return out
	for n in range(1, Season.level_of(p.live.season_xp) + 1):
		if not (p.live.claimed[track] as Array).has(n):
			out.append(n)
	return out


static func claim_pass(p: Profile, track: String, n: int) -> Dictionary:
	if not pass_ready(p, track).has(n):
		return {}
	(p.live.claimed[track] as Array).append(n)
	var reward := Season.reward(Season.by_id(p.live.season_id), track, n)
	grant(p, reward)
	return reward


static func claim_all_pass(p: Profile) -> Array:
	var out: Array = []
	for track: String in Season.TRACKS:
		for n: int in pass_ready(p, track):
			var r := claim_pass(p, track, n)
			if not r.is_empty():
				out.append(r)
		for i in bonus_ready(p, track):
			p.live.bonus[track] = int(p.live.bonus[track]) + 1
			grant(p, Season.BONUS[track])
			out.append(Season.BONUS[track])
	return out


## Prêmios extras (depois do nível 30) prontos em `track`.
static func bonus_ready(p: Profile, track: String) -> int:
	if p.live.season_id == "" or (track == "premium" and not p.live.has_premium()):
		return 0
	return maxi(0, Season.bonus_count(p.live.season_xp) - int(p.live.bonus[track]))


# ------------------------------------------------------------------ curingas

## Quantos curingas um toque usa: o que falta para a próxima estrela, até o que o jogador tem.
static func wild_needed(p: Profile, gid: String) -> int:
	if not p.guardians.has(gid) or not bool(p.guardians[gid]["unlocked"]):
		return 0
	var cost := Econ.star_cost(int(p.guardians[gid]["stars"]))
	return clampi(cost - int(p.guardians[gid]["fragments"]), 0, p.live.wild) if cost > 0 else 0


## Troca curingas por fragmentos de um guardião do jogador. "" se trocou; senão o motivo.
static func use_wild(p: Profile, gid: String) -> String:
	if not p.guardians.has(gid) or not bool(p.guardians[gid]["unlocked"]):
		return "Curinga só serve para carta que já é sua."
	if p.live.wild <= 0:
		return "Você não tem curingas."
	var n := wild_needed(p, gid)
	if n <= 0:
		return "Já é Ultimate." if Econ.star_cost(int(p.guardians[gid]["stars"])) < 0 else "Já dá para subir a estrela."
	p.live.wild -= n
	p.guardians[gid]["fragments"] = int(p.guardians[gid]["fragments"]) + n
	return ""


# ------------------------------------------------------------------ enfeites

## "" se comprou com moedas; senão o motivo.
static func buy_cosmetic(p: Profile, id: String) -> String:
	var price := Cosmetics.price(id)
	if price <= 0:
		return "Este enfeite não se compra com moedas."
	if p.live.owns(id):
		return "Você já tem este enfeite."
	if p.coins < price:
		var lack := price - p.coins
		return "Falta 1 moeda." if lack == 1 else "Faltam %d moedas." % lack
	p.coins -= price
	p.live.cosmetics.append(id)
	return ""


## Usa um enfeite do jogador; `id` "" volta ao padrão do jogo.
static func equip(p: Profile, slot: String, id: String) -> bool:
	if id == "":
		p.live.equipped.erase(slot)
		return true
	var row := Cosmetics.item(id)
	if row.is_empty() or str(row["slot"]) != slot or not p.live.owns(id):
		return false
	p.live.equipped[slot] = id
	return true


# ------------------------------------------------------------------ compras

static func owns_product(p: Profile, id: String) -> bool:
	var product := Shop.product(id)
	if str(product.get("kind", "")) == "guardiao":
		var gid := str((product["gives"] as Dictionary)["guardian"])
		return p.guardians.has(gid) and bool(p.guardians[gid]["unlocked"])
	return bool(product.get("once", false)) and p.live.products.has(id)


## "" se dá para vender agora; senão o motivo. Vem antes do pagamento, para que nada pago se perca
## no teto de dicas.
static func purchase_error(p: Profile, id: String) -> String:
	var product := Shop.product(id)
	if product.is_empty():
		return "Produto desconhecido."
	if owns_product(p, id):
		return "Você já tem este item."
	var hints := int((product["gives"] as Dictionary).get("hints", 0))
	if hints > 0 and p.hints + hints > Econ.HINTS_MAX:
		return "Limite de %d dicas: use algumas antes de comprar." % Econ.HINTS_MAX
	return ""


## Entrega um produto que a loja confirmou. "" se entregou; senão o motivo. Produto único nunca é
## entregue duas vezes, então a mesma compra restaurada não soma nada.
static func deliver(p: Profile, id: String) -> String:
	var product := Shop.product(id)
	if product.is_empty():
		return "Produto desconhecido."
	if owns_product(p, id):
		return "Você já tem este item."
	if str(product["kind"]) == "guardiao":
		return p.buy_guardian(str((product["gives"] as Dictionary)["guardian"]))
	if bool(product["once"]):
		p.live.products.append(id)
	grant(p, product["gives"])
	return ""
