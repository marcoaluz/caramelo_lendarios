class_name Profile
extends RefCounted
## Perfil do jogador (docs/PROGRESSAO.md §5-9). Modelo + arquivo user://perfil.cfg
## (ConfigFile, versão 6) + migração do progresso.cfg legado ("v0"). Sem Node e sem cena.

const Econ = preload("res://scripts/progress/economy.gd")
const GuardianData = preload("res://scripts/data/guardians.gd")
const Calendar = preload("res://scripts/daily/calendar.gd")
const InfiniteData = preload("res://scripts/infinite/infinite.gd")

const DEFAULT_PATH := "user://perfil.cfg"
const LEGACY_PATH := "user://progresso.cfg"
const BACKUP_PATH := "user://perfil_antigo.cfg"
## PROGRESSAO §9.4: `<arquivo>.tmp` recebe a gravação nova; `<arquivo>.bak` guarda a última boa.
const TMP_SUFFIX := ".tmp"
const GOOD_SUFFIX := ".bak"

const ERR_UNREADABLE := "Perfil ilegível: começando um perfil novo."
const ERR_NO_VERSION := "Perfil sem versão válida: começando um perfil novo."
const ERR_LEGACY_UNREADABLE := "Progresso antigo ilegível: começando um perfil novo."
const ERR_NEWER := "Perfil de versão mais nova (v%d); atualize o jogo. Nada será salvo nesta sessão."

var coins: int = 0
var mode: String = Econ.MODE_PROGRESSION
var test_power: int = 1
var evolution: bool = false
var liberadas: Array = []
var stars: Dictionary = {}
var gold: Dictionary = {}
var guardians: Dictionary = {}
# PROGRESSAO §9.1 (P18): Desafio do Dia.
var daily: Dictionary = {}
var streak: int = 0
var best_streak: int = 0
var daily_last: String = ""
# PROGRESSAO §9.1 e §13 (P25): dicas.
var hints: int = Econ.HINTS_START
var hints_used: int = 0
var ad_date: String = ""
var ad_count: int = 0
# PROGRESSAO §9.1 (P26): Modo Infinito.
var inf_seed: int = InfiniteData.SEED
var inf_current: int = 1
var inf_best: int = 0
var inf_stars: Dictionary = {}
# PROGRESSAO §19.3 (P42): energia do Modo Infinito.
var energy: int = Energy.ENERGY_MAX
var energy_anchor: int = 0
var energy_ad_date: String = ""
var energy_ad_count: int = 0
# PROGRESSAO §9.2 (v6): loja, passe, missões, presente do dia e enfeites.
var live := LiveState.new()
var read_only: bool = false


## Perfil novo: só a primeira fase liberada, só o Caramelo desbloqueado.
static func fresh(first_id: String) -> Profile:
	var p := Profile.new()
	p.liberadas = [first_id] if first_id != "" else []
	p.guardians = Econ.fresh_guardians()
	return p


## Tudo menos read_only (para comparar).
func to_dict() -> Dictionary:
	return {
		"coins": coins, "mode": mode, "test_power": test_power, "evolution": evolution,
		"liberadas": liberadas.duplicate(), "stars": stars.duplicate(), "gold": gold.duplicate(),
		"guardians": guardians.duplicate(true),
		"daily": daily.duplicate(true), "streak": streak, "best_streak": best_streak,
		"daily_last": daily_last,
		"hints": hints, "hints_used": hints_used, "ad_date": ad_date, "ad_count": ad_count,
		"inf_seed": inf_seed, "inf_current": inf_current, "inf_best": inf_best,
		"inf_stars": inf_stars.duplicate(),
		"energy": energy, "energy_anchor": energy_anchor, "energy_ad_date": energy_ad_date,
		"energy_ad_count": energy_ad_count, "live": live.to_dict(),
	}


# --- Jogo ---------------------------------------------------------------------

## PROGRESSAO §8: Poder por tipo da mão (bloqueado = emprestado em Poder 1).
func power_dict(hand: Array) -> Dictionary:
	return Econ.hand_power(guardians, hand)


## PROGRESSAO §6: "" se evoluiu; senão o motivo.
func evolve(gid: String) -> String:
	if not guardians.has(gid):
		return "Guardião desconhecido."
	var gd: Dictionary = guardians[gid]
	if not bool(gd["unlocked"]):
		return _locked_text(gid)
	var level := int(gd["level"])
	if level >= Econ.MAX_LEVEL:
		return "Nível máximo."
	var cost := Econ.level_cost(level)
	if coins < cost:
		return "Faltam %d moedas." % (cost - coins)
	coins -= cost
	gd["level"] = level + 1
	return ""


## PROGRESSAO §22.3: gasta fragmentos para subir uma estrela. "" se subiu; senão o motivo.
func raise_star(gid: String) -> String:
	if not Econ.visible_guardians().has(gid) or not guardians.has(gid):
		return "Guardião desconhecido."
	var gd: Dictionary = guardians[gid]
	if not bool(gd["unlocked"]):
		if Econ.is_paid(gid):
			return _guardian_text(gid, "%s %s está emprestado: só sobe de estrela quando for seu.",
				"%s %s está emprestada: só sobe de estrela quando for sua.")
		return _locked_text(gid)
	var star := int(gd["stars"])
	if star >= Econ.GUARDIAN_STARS_MAX:
		return "Já é Ultimate."
	var cost := Econ.star_cost(star)
	var missing := cost - int(gd["fragments"])
	if missing > 0:
		return "Falta 1 fragmento." if missing == 1 else "Faltam %d fragmentos." % missing
	gd["fragments"] = int(gd["fragments"]) - cost
	gd["stars"] = star + 1
	return ""


## PROGRESSAO §15.4: só registra a compra (o provedor decide se "pagou"). "" se deu certo.
func buy_guardian(gid: String) -> String:
	if not Econ.is_paid(gid):
		return "Este guardião não está à venda."
	var gd: Dictionary = guardians[gid]
	if bool(gd["unlocked"]):
		return _guardian_text(gid, "%s %s já é seu.", "%s %s já é sua.")
	gd["unlocked"] = true
	return ""


## PROGRESSAO §7: aplica uma resolução do modo Progressão.
func record_result(level_result: Dictionary, next_id: String, chapter_done: int) -> Dictionary:
	var r := Econ.rewards_for(level_result)
	var id := str(level_result.get("id", ""))
	var frags: Dictionary = r["fragments"]
	coins += int(r["coins"])
	Econ.add_fragments(guardians, frags)
	if int(r["best_stars"]) >= 1:
		stars[id] = int(r["best_stars"])
	if int(r["best_gold"]) >= 1:
		gold[id] = int(r["best_gold"])
	var win := bool(level_result.get("win", false))
	if win and next_id != "" and not liberadas.has(next_id):
		liberadas.append(next_id)
	var unlocked := Econ.apply_unlocks(guardians, chapter_done if win else -1)
	var before := hints
	hints = Econ.add_hints(hints, Econ.chapter_hint(level_result, chapter_done))
	return {"coins": int(r["coins"]), "fragments": frags, "unlocked": unlocked, "hints": hints - before}


## PROGRESSAO §17.3: abre, em ordem, os capítulos cuja chave já vale. `chapters[b]` = ids do
## capítulo b. Só acrescenta a primeira fase a `liberadas` (nunca tranca). Devolve os b abertos.
func open_chapters(chapters: Array, min_stars: Array) -> Array:
	var opened: Array = []
	for b in range(1, chapters.size()):
		var ids: Array = chapters[b]
		if ids.is_empty() or liberadas.has(ids[0]):
			continue
		if Econ.chapter_key_ok(stars, chapters[b - 1], int(min_stars[b])):
			liberadas.append(ids[0])
			opened.append(b)
	return opened


## PROGRESSAO §21.3: acrescenta ao fim de `liberadas` o que falta; devolve os acrescentados.
func ensure_open(ids: Array) -> Array:
	var added: Array = []
	for id in ids:
		if not liberadas.has(id):
			liberadas.append(id)
			added.append(id)
	return added


# --- Dicas (PROGRESSAO §13) -----------------------------------------------------

## §13.5: false sem saldo (nada muda).
func spend_hint() -> bool:
	if hints < 1:
		return false
	hints -= 1
	hints_used += 1
	return true


## §13.3: "" se comprou; senão o motivo.
func buy_hint() -> String:
	var error := Econ.buy_hint_error(coins, hints)
	if error == "":
		coins -= Econ.HINT_PRICE
		hints = Econ.add_hints(hints, 1)
	return error


## §13.4: chamado só depois de o anúncio terminar.
func reward_ad(date_str: String) -> String:
	if not Econ.can_watch_ad(self, date_str):
		return "Anúncios de hoje acabaram."
	if date_str != ad_date:
		ad_date = date_str
		ad_count = 0
	ad_count += 1
	hints = Econ.add_hints(hints, 1)
	return ""


# --- Energia (PROGRESSAO §19) ---------------------------------------------------

## §19.5: aplica a recarga, grava no perfil e devolve a energia.
func energy_now(now: int) -> int:
	var state := Energy.refresh(energy, energy_anchor, now)
	energy = state["energy"]
	energy_anchor = state["anchor"]
	return energy


## §19.5: false sem energia suficiente (só a recarga é aplicada).
func spend_energy(now: int, cost: int) -> bool:
	energy_now(now)
	if cost <= 0:
		return true
	if energy < cost:
		return false
	energy -= cost
	return true


## §19.6: chamado só depois de o anúncio terminar. "" se ganhou; senão o motivo.
func reward_energy_ad(date_str: String, now: int) -> String:
	if energy_now(now) >= Energy.ENERGY_MAX:
		return "Energia cheia."
	if not Energy.can_watch_ad(self, date_str, now):
		return "Anúncios de energia de hoje acabaram."
	if date_str != energy_ad_date:
		energy_ad_date = date_str
		energy_ad_count = 0
	energy_ad_count += 1
	energy = mini(Energy.ENERGY_MAX, energy + Energy.ENERGY_PER_AD)
	if energy == Energy.ENERGY_MAX:  # abaixo do teto a âncora fica
		energy_anchor = now
	return ""


func _locked_text(gid: String) -> String:
	return _guardian_text(gid, "%s %s ainda está bloqueado.", "%s %s ainda está bloqueada.")


## Frase com artigo maiúsculo e nome, no gênero do guardião (PROGRESSAO §6).
func _guardian_text(gid: String, male: String, female: String) -> String:
	var data: Dictionary = GuardianData.GUARDIANS.get(gid, {})
	var article := str(data.get("article", "o"))
	var template := female if article == "a" else male
	return template % [article.to_upper(), str(data.get("name", gid))]


# --- Arquivo (PROGRESSAO §9.2) --------------------------------------------------

func save_to(path: String) -> Error:
	if read_only:
		return ERR_UNAUTHORIZED
	var cf := ConfigFile.new()
	cf.set_value("perfil", "versao", Econ.FORMAT_VERSION)
	cf.set_value("perfil", "moedas", coins)
	cf.set_value("perfil", "modo", mode)
	cf.set_value("perfil", "nivel_teste", test_power)
	cf.set_value("perfil", "evolucao", evolution)
	cf.set_value("fases", "liberadas", liberadas)
	cf.set_value("fases", "estrelas", stars)
	cf.set_value("fases", "ouro", gold)
	for gid in Econ.ROSTER:
		var gd: Dictionary = guardians.get(gid, Econ.fresh_guardians()[gid])
		cf.set_value("guardioes", gid, {
			"desbloqueado": bool(gd["unlocked"]), "nivel": int(gd["level"]),
			"fragmentos": int(gd["fragments"]), "estrelas": int(gd["stars"]),
		})
	_write_daily(cf)
	_write_hints(cf)
	_write_infinite(cf)
	_write_energy(cf)
	live.write(cf)
	return _save_safely(cf, path)


## PROGRESSAO §9.4: nunca escreve por cima do único arquivo bom. Grava ao lado, guarda o atual
## como última cópia boa e só então troca (a troca é um rename: ou acontece inteira ou não acontece).
static func _save_safely(cf: ConfigFile, path: String) -> Error:
	var tmp := path + TMP_SUFFIX
	var err := cf.save(tmp)
	if err != OK or not _has_version(tmp):  # disco cheio ou gravação cortada: o atual fica intacto
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return err if err != OK else ERR_FILE_CANT_WRITE
	if _has_version(path):  # um arquivo estragado nunca substitui a última cópia boa
		backup(path, path + GOOD_SUFFIX)
	return _swap(tmp, path)


static func _swap(tmp: String, path: String) -> Error:
	var from := ProjectSettings.globalize_path(tmp)
	var to := ProjectSettings.globalize_path(path)
	var err := DirAccess.rename_absolute(from, to)
	if err != OK and FileAccess.file_exists(path):  # sistema que não troca por cima de arquivo existente
		DirAccess.remove_absolute(to)
		err = DirAccess.rename_absolute(from, to)
	return err


## PROGRESSAO §9.4: app fechado no meio da troca (sem o principal, com o `.tmp` completo): termina a troca.
static func finish_swap(path: String) -> void:
	if not FileAccess.file_exists(path) and _has_version(path + TMP_SUFFIX):
		_swap(path + TMP_SUFFIX, path)


static func _has_version(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var cf := ConfigFile.new()
	return cf.load(path) == OK and cf.get_value("perfil", "versao", 0) is int \
			and int(cf.get_value("perfil", "versao", 0)) >= 1


func _write_daily(cf: ConfigFile) -> void:
	var days := {}
	for date in daily:
		var e: Dictionary = daily[date]
		days[date] = {"venceu": bool(e["won"]), "estrelas": int(e["stars"]),
			"combo": int(e["combo"]), "texto": str(e["text"])}
	cf.set_value("desafio", "sequencia", streak)
	cf.set_value("desafio", "melhor_sequencia", best_streak)
	cf.set_value("desafio", "ultimo_dia", daily_last)
	cf.set_value("desafio", "dias", days)


func _write_hints(cf: ConfigFile) -> void:
	cf.set_value("dicas", "saldo", hints)
	cf.set_value("dicas", "usadas", hints_used)
	cf.set_value("dicas", "anuncio_data", ad_date)
	cf.set_value("dicas", "anuncio_qtd", ad_count)


func _write_infinite(cf: ConfigFile) -> void:
	cf.set_value("infinito", "semente", inf_seed)
	cf.set_value("infinito", "atual", inf_current)
	cf.set_value("infinito", "melhor", inf_best)
	cf.set_value("infinito", "estrelas", inf_stars)


func _write_energy(cf: ConfigFile) -> void:
	cf.set_value("energia", "atual", energy)
	cf.set_value("energia", "ancora", energy_anchor)
	cf.set_value("energia", "anuncio_data", energy_ad_date)
	cf.set_value("energia", "anuncio_qtd", energy_ad_count)


## PROGRESSAO §9.3: só lê. {"ok", "profile" (nunca nulo), "error", "migrated"}.
static func load_from(path: String, level_ids: Array, legacy_path := LEGACY_PATH) -> Dictionary:
	var first_id: String = str(level_ids[0]) if not level_ids.is_empty() else ""
	if not FileAccess.file_exists(path):
		if FileAccess.file_exists(legacy_path):
			var legacy := ConfigFile.new()
			if legacy.load(legacy_path) != OK:  # §9.3: legado intacto, sem cópia
				return _result(false, fresh(first_id), ERR_LEGACY_UNREADABLE, false)
			var migrated := _migrate_v0(legacy, level_ids)
			if migrated != null:
				return _result(true, migrated, "", true)
		return _result(true, fresh(first_id), "", false)
	var cf := ConfigFile.new()
	if cf.load(path) != OK:
		return _result(false, fresh(first_id), ERR_UNREADABLE, false)
	var version: Variant = cf.get_value("perfil", "versao", "") if cf.has_section_key("perfil", "versao") else ""
	if not version is int or int(version) < 1:
		return _result(false, fresh(first_id), ERR_NO_VERSION, false)
	if int(version) > Econ.FORMAT_VERSION:
		var p := fresh(first_id)
		p.read_only = true
		return _result(false, p, ERR_NEWER % int(version), false)
	var p := _from_v1(cf, first_id)
	if int(version) == 1:
		_migrate_v1_to_v2(p)
	else:
		_read_daily(cf, p)
	if int(version) <= 2:
		_migrate_v2_to_v3(p)
	else:
		_read_hints(cf, p)
	if int(version) <= 3:
		_migrate_v3_to_v4(p)
	else:
		_read_infinite(cf, p)
	if int(version) <= 4:
		_migrate_v4_to_v5(p)
	else:
		_read_energy(cf, p)
	if int(version) >= 6:  # v5 e anteriores não têm loja nem passe: começam vazios
		p.live = LiveState.read(cf)
	return _result(true, p, "", false)


## PROGRESSAO §9.4: o perfil da última cópia boa de `path`, no formato de load_from; {} se não há.
static func recover_from(path: String, level_ids: Array) -> Dictionary:
	var good := path + GOOD_SUFFIX
	if not _has_version(good):
		return {}
	var res := load_from(good, level_ids, "")
	return res if bool(res["ok"]) else {}


## PROGRESSAO §9.3: a v1 não tem [desafio]; campos no padrão (o arquivo vira v2 no save_to).
static func _migrate_v1_to_v2(p: Profile) -> void:
	p.daily = {}
	p.streak = 0
	p.best_streak = 0
	p.daily_last = ""


## PROGRESSAO §9.3: a v2 não tem [dicas]; saldo inicial, sem dica retroativa.
static func _migrate_v2_to_v3(p: Profile) -> void:
	p.hints = Econ.HINTS_START
	p.hints_used = 0
	p.ad_date = ""
	p.ad_count = 0


## PROGRESSAO §9.3: a v3 não tem [infinito]; começa na fase 1, sem nada retroativo.
static func _migrate_v3_to_v4(p: Profile) -> void:
	p.inf_seed = InfiniteData.SEED
	p.inf_current = 1
	p.inf_best = 0
	p.inf_stars = {}


## PROGRESSAO §19.10: a v4 não tem [energia]; começa cheia e sem relógio.
static func _migrate_v4_to_v5(p: Profile) -> void:
	p.energy = Energy.ENERGY_MAX
	p.energy_anchor = 0
	p.energy_ad_date = ""
	p.energy_ad_count = 0


## PROGRESSAO §19.10: lê [energia] saturando valores ruins. Não aplica a recarga.
static func _read_energy(cf: ConfigFile, p: Profile) -> void:
	var amount := _int_or(cf.get_value("energia", "atual", Energy.ENERGY_MAX), Energy.ENERGY_MAX)
	p.energy = clampi(amount, 0, Energy.ENERGY_MAX)
	p.energy_anchor = maxi(0, _int_or(cf.get_value("energia", "ancora", 0), 0))
	var date: Variant = cf.get_value("energia", "anuncio_data", "")
	p.energy_ad_date = str(date) if date is String and Calendar.is_valid(str(date)) else ""
	var count := _int_or(cf.get_value("energia", "anuncio_qtd", 0), 0)
	p.energy_ad_count = clampi(count, 0, Energy.ENERGY_ADS_PER_DAY) if p.energy_ad_date != "" else 0


## PROGRESSAO §9.2: lê [infinito] saturando valores ruins (seção ausente = padrões).
static func _read_infinite(cf: ConfigFile, p: Profile) -> void:
	var block_seed := _int_or(cf.get_value("infinito", "semente", InfiniteData.SEED), InfiniteData.SEED)
	p.inf_best = clampi(_int_or(cf.get_value("infinito", "melhor", 0), 0), 0, InfiniteData.TOTAL)
	var stars_read := _read_counts(cf.get_value("infinito", "estrelas", {}), 3)
	p.inf_stars = {}
	if block_seed == InfiniteData.SEED:  # bloco trocado: estrelas zeram, a posição fica
		for id: String in stars_read:
			var n := id.trim_prefix("inf-").to_int()
			if n >= 1 and n <= InfiniteData.TOTAL and id == InfiniteData.level_id(n):
				p.inf_stars[id] = stars_read[id]
	p.inf_seed = InfiniteData.SEED
	p.inf_current = mini(p.inf_best + 1, InfiniteData.total())


## PROGRESSAO §9.2: lê [dicas] saturando valores ruins (seção ausente = padrões).
static func _read_hints(cf: ConfigFile, p: Profile) -> void:
	var balance := _int_or(cf.get_value("dicas", "saldo", Econ.HINTS_START), Econ.HINTS_START)
	p.hints = Econ.add_hints(balance, 0)
	p.hints_used = maxi(0, _int_or(cf.get_value("dicas", "usadas", 0), 0))
	var date: Variant = cf.get_value("dicas", "anuncio_data", "")
	p.ad_date = str(date) if date is String and Calendar.is_valid(str(date)) else ""
	var count := clampi(_int_or(cf.get_value("dicas", "anuncio_qtd", 0), 0), 0, Econ.ADS_PER_DAY)
	p.ad_count = count if p.ad_date != "" else 0


## PROGRESSAO §9.2: lê [desafio] saturando valores ruins.
static func _read_daily(cf: ConfigFile, p: Profile) -> void:
	var raw: Variant = cf.get_value("desafio", "dias", {})
	if raw is Dictionary:
		var d: Dictionary = raw
		for k in d:
			var entry: Variant = d[k]
			if k is String and Calendar.is_valid(str(k)) and entry is Dictionary:
				p.daily[str(k)] = _read_day(entry)
	p.streak = maxi(0, _int_or(cf.get_value("desafio", "sequencia", 0), 0))
	p.best_streak = maxi(0, _int_or(cf.get_value("desafio", "melhor_sequencia", 0), 0))
	var last: Variant = cf.get_value("desafio", "ultimo_dia", "")
	if last is String and Calendar.is_valid(str(last)):
		p.daily_last = str(last)
	else:
		p.daily_last = ""
		p.streak = 0
	p.best_streak = maxi(p.best_streak, p.streak)


static func _read_day(raw: Dictionary) -> Dictionary:
	var won_v: Variant = raw.get("venceu", false)
	var won: bool = bool(won_v) if won_v is bool else false
	var stars_n := clampi(_int_or(raw.get("estrelas", 0), 0), 0, 3) if won else 0
	var text_v: Variant = raw.get("texto", "")
	return {
		"won": won, "stars": stars_n,
		"combo": maxi(0, _int_or(raw.get("combo", 0), 0)),
		"text": str(text_v) if text_v is String else "",
	}


## PROGRESSAO §9.3: copia o perfil ruim para `backup_path` (sobrescreve). A interface só
## salva o perfil novo se isto devolver OK; senão o arquivo ruim seria perdido.
static func backup(path: String, backup_path := BACKUP_PATH) -> Error:
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	return DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(backup_path))


static func _result(ok: bool, p: Profile, error: String, migrated: bool) -> Dictionary:
	return {"ok": ok, "profile": p, "error": error, "migrated": migrated}


## Lê a v1 saturando valores fora da faixa e trocando tipos errados pelo padrão (§9.2).
static func _from_v1(cf: ConfigFile, first_id: String) -> Profile:
	var p := fresh(first_id)
	p.coins = maxi(0, _int_or(cf.get_value("perfil", "moedas", 0), 0))
	var m: Variant = cf.get_value("perfil", "modo", "")
	if m is String and str(m) in [Econ.MODE_PROGRESSION, Econ.MODE_TEST]:
		p.mode = str(m)
	p.test_power = clampi(_int_or(cf.get_value("perfil", "nivel_teste", 1), 1), 1, 3)
	var ev: Variant = cf.get_value("perfil", "evolucao", false)
	p.evolution = bool(ev) if ev is bool else false
	p.liberadas = _read_liberadas(cf.get_value("fases", "liberadas", []), first_id)
	p.stars = _read_counts(cf.get_value("fases", "estrelas", {}), 3)
	p.gold = _read_counts(cf.get_value("fases", "ouro", {}), -1)
	for gid in Econ.ROSTER:
		if not cf.has_section_key("guardioes", gid):
			continue
		var raw: Variant = cf.get_value("guardioes", gid)
		if raw is Dictionary:
			p.guardians[gid] = _read_guardian(raw)
	var caramelo: Dictionary = p.guardians["caramelo"]
	caramelo["unlocked"] = true
	return p


static func _int_or(v: Variant, fallback: int) -> int:
	return int(v) if v is int else fallback


static func _read_liberadas(raw: Variant, first_id: String) -> Array:
	var out: Array = []
	if raw is Array:
		var list: Array = raw
		for v in list:
			if v is String and not out.has(v):
				out.append(str(v))
	if first_id != "" and not out.has(first_id):
		out.push_front(first_id)
	return out


## id -> int; satura em [0, top] (top < 0 = sem teto) e remove os zeros.
static func _read_counts(raw: Variant, top: int) -> Dictionary:
	var out := {}
	if not raw is Dictionary:
		return out
	var d: Dictionary = raw
	for k in d:
		var v: Variant = d[k]
		if not v is int:
			continue
		var n := maxi(0, int(v))
		if top >= 0:
			n = mini(n, top)
		if n > 0:
			out[str(k)] = n
	return out


static func _read_guardian(raw: Dictionary) -> Dictionary:
	var unlocked: Variant = raw.get("desbloqueado", false)
	return {
		"unlocked": bool(unlocked) if unlocked is bool else false,
		"level": clampi(_int_or(raw.get("nivel", 1), 1), 1, Econ.MAX_LEVEL),
		"fragments": maxi(0, _int_or(raw.get("fragmentos", 0), 0)),
		"stars": clampi(_int_or(raw.get("estrelas", 1), 1), Econ.GUARDIAN_STARS_MIN, Econ.GUARDIAN_STARS_MAX),
	}


## PROGRESSAO §9.3: progresso.cfg do P12b (índices) -> perfil v1. Não altera o legado.
## null se não há fases (nada para migrar).
static func _migrate_v0(cf: ConfigFile, level_ids: Array) -> Profile:
	if level_ids.is_empty():
		return null
	var p := fresh(str(level_ids[0]))
	var top := clampi(_int_or(cf.get_value("progresso", "liberada", 0), 0), 0, level_ids.size() - 1)
	p.liberadas = level_ids.slice(0, top + 1)
	var total := 0
	if cf.has_section("estrelas"):
		for key in cf.get_section_keys("estrelas"):
			var v: Variant = cf.get_value("estrelas", key, 0)
			if not key.is_valid_int() or not v is int:
				continue
			var i := key.to_int()
			var n := int(v)
			if i < 0 or i >= level_ids.size() or n < 1 or n > 3:
				continue
			p.stars[str(level_ids[i])] = n
			total += n
	p.coins = Econ.COINS_PER_STAR * total
	var last_ids := _chapter_last_ids()
	for b in last_ids.size():
		if int(p.stars.get(last_ids[b], 0)) >= 1:
			Econ.apply_unlocks(p.guardians, b)
	return p


## Id da última fase de cada capítulo do jogo (índice = LevelLoader.GAME_CHAPTERS).
static func _chapter_last_ids() -> Array:
	var out: Array = []
	for lv in LevelLoader.load_game():
		var b := int(lv["book"])
		while out.size() <= b:
			out.append("")
		out[b] = str(lv["id"])
	return out
