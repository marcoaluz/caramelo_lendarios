class_name Energy
extends RefCounted
## Energia do Modo Infinito (docs/PROGRESSAO.md §19). Funções puras: o instante (segundos Unix)
## e a data ("AAAA-MM-DD") entram por parâmetro.

const Calendar = preload("res://scripts/daily/calendar.gd")

const ENERGY_MAX := 5
const ENERGY_REGEN_SECONDS := 1800
const ENERGY_COST_INFINITE := 1
const ENERGY_COST_DAILY := 0
const ENERGY_ADS_PER_DAY := 2
const ENERGY_PER_AD := 1


## §19.4: {"energy", "anchor"} depois da recarga até `now`.
static func refresh(energy: int, anchor: int, now: int) -> Dictionary:
	if now <= 0:  # relógio inválido
		return {"energy": energy, "anchor": anchor}
	if energy >= ENERGY_MAX:
		return {"energy": ENERGY_MAX, "anchor": now}
	if anchor == 0 or now < anchor:  # sem relógio ainda, ou o relógio voltou
		return {"energy": energy, "anchor": now}
	var gained := (now - anchor) / ENERGY_REGEN_SECONDS
	if energy + gained >= ENERGY_MAX:
		return {"energy": ENERGY_MAX, "anchor": now}
	# a âncora guarda a fração de tempo já passada
	return {"energy": energy + gained, "anchor": anchor + gained * ENERGY_REGEN_SECONDS}


## §19.4: 0 com a energia cheia; senão de 1 a ENERGY_REGEN_SECONDS.
static func seconds_to_next(energy: int, anchor: int, now: int) -> int:
	var state := refresh(energy, anchor, now)
	if int(state["energy"]) >= ENERGY_MAX:
		return 0
	var left := ENERGY_REGEN_SECONDS - (now - int(state["anchor"]))
	return clampi(left, 1, ENERGY_REGEN_SECONDS)


## §19.6: só consulta, não muda o perfil.
static func can_watch_ad(profile: Profile, date_str: String, now: int) -> bool:
	if not Calendar.is_valid(date_str):
		return false
	if int(refresh(profile.energy, profile.energy_anchor, now)["energy"]) >= ENERGY_MAX:
		return false
	if date_str > profile.energy_ad_date:
		return true
	# data anterior à gravada não zera o limite
	return date_str == profile.energy_ad_date and profile.energy_ad_count < ENERGY_ADS_PER_DAY
