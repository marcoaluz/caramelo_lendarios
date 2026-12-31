extends RefCounted
## Dados da carta de guardião (P47): camadas de data/cartas.json com fallback, textos tirados
## do perfil e a mini grade do alcance. Só estáticos; não muda regra nem economia.

const Econ = preload("res://scripts/progress/economy.gd")
const GuardianData = preload("res://scripts/data/guardians.gd")
const CardGuardians = preload("res://scripts/ui/guardian_card_guardians.gd")
const Rules = preload("res://scripts/rules.gd")

const PATH := "res://data/cartas.json"
const RECTS_PATH := "res://data/cartas_medidas.json"  # tools/bake_cards.gd
const LAYERS := [
	"cenario", "pose_carta", "pose_ultimate", "primeiro_plano", "moldura", "ornamento_epico",
	"prata_motivo", "ouro_flora", "platina_cristais",
]
const FALLBACK_SCENERY := "res://assets/backgrounds/mata/mata_manha_v3.png"
## Pasta do sprite quando não é igual ao id do guardião.
const SPRITE_FOLDERS := {"cobra": "cobra_grande"}

const _OPEN := ["......", "......", "......", "......", "......", "......"]
const _RIVER := ["....~.", "....~.", "....~.", "~~~~~.", "......", "......"]
const _TRAIL := ["......", "....=.", "....=.", "..===.", "..=...", "..=..."]
const _ROCK := ["......", ".#....", "......", "......", "......", "......"]

## Cena de exemplo em que o formato do golpe aparece bem: [mapa, casa do guardião]. Direção
## sempre para cima. Quem não está aqui usa o mapa aberto, na casa do meio.
const _REACH_SCENES := {
	"caramelo": [_OPEN, Vector2i(2, 5)],
	"mula": [_OPEN, Vector2i(2, 5)],
	"curupira": [_OPEN, Vector2i(2, 4)],
	"batatao": [_ROCK, Vector2i(1, 5)],  # a pedra mostra o ricochete
	"boitata": [_TRAIL, Vector2i(1, 3)],
	"iara": [_RIVER, Vector2i(2, 3)],
	"cobra": [_RIVER, Vector2i(2, 3)],
	"galafuz": [_RIVER, Vector2i(2, 3)],
}

static var _entries := {}  # gid -> {camada: caminho}


## Camadas do guardião em data/cartas.json ({} se não tiver entrada).
static func entry_of(gid: String) -> Dictionary:
	if _entries.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary:
			var all: Dictionary = (parsed as Dictionary).get("guardians", {})
			for id in all:
				var row: Dictionary = all[id]
				_entries[id] = row.get("layers", {})
	var entry: Dictionary = _entries.get(gid, {})
	return entry.duplicate()


## "caminho:alfa" -> Rect2 da parte visível de cada pose; {} sem o arquivo.
static func baked_rects() -> Dictionary:
	var out := {}
	if not FileAccess.file_exists(RECTS_PATH):
		return out
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(RECTS_PATH))
	if parsed is Dictionary:
		var rects: Dictionary = (parsed as Dictionary).get("rects", {})
		for key in rects:
			var r: Array = rects[key]
			out[key] = Rect2(r[0], r[1], r[2], r[3])
	return out


static func sprite_base(gid: String) -> String:
	var folder: String = SPRITE_FOLDERS.get(gid, gid)
	return "res://assets/sprites/%s/%s_base_v3.png" % [folder, folder]


## As 9 camadas, com o fallback no que faltar ou apontar para arquivo inexistente.
## "" = camada ausente (a moldura ausente é desenhada em código).
static func resolve_layers(gid: String, entry: Dictionary) -> Dictionary:
	var out := {}
	for key in LAYERS:
		var path := str(entry.get(key, ""))
		out[key] = path if path != "" and ResourceLoader.exists(path) else ""
	if out["cenario"] == "":
		out["cenario"] = FALLBACK_SCENERY
	if out["pose_carta"] == "":
		var base := sprite_base(gid)
		out["pose_carta"] = base if ResourceLoader.exists(base) else ""
	if out["pose_ultimate"] == "":
		out["pose_ultimate"] = out["pose_carta"]
	return out


## Guardiões só de prévia (fora de GuardianData) usam o nome do catálogo de cartas.
static func name_of(gid: String) -> String:
	var row: Dictionary = GuardianData.GUARDIANS.get(gid, CardGuardians.TABLE.get(gid, {}))
	return str(row.get("name", gid))


## Dados da carta tirados do perfil (PROGRESSAO §8, §15.6 e §22).
static func from_profile(profile: Profile, gid: String) -> Dictionary:
	var gd: Dictionary = profile.guardians.get(gid, Econ.fresh_guardians().get(gid, {}))
	var stars := int(gd.get("stars", 1))
	var needed := 0
	if bool(gd.get("unlocked", false)):
		needed = maxi(0, Econ.star_cost(stars))
	elif not Econ.is_paid(gid):
		needed = Econ.FRAGMENTS_TO_UNLOCK
	var power: Dictionary = profile.power_dict([gid])
	return {
		"guardian": gid,
		"name": name_of(gid),
		"level": int(gd.get("level", 1)),
		"stars": stars,
		"power": int(power[gid]),
		"fragments": int(gd.get("fragments", 0)),
		"fragments_needed": needed,
	}


## Alcance do golpe numa cena de exemplo, calculado pelas próprias regras:
## {map, cell, dir, offsets (relativos ao guardião)}.
static func reach_of(gid: String) -> Dictionary:
	var scene: Array = _REACH_SCENES.get(gid, [_OPEN, Vector2i(2, 2)])
	var map: Array = (scene[0] as Array).duplicate()
	var cell: Vector2i = scene[1]
	var dir := 0
	var level := {"map": map, "enemies": [], "period": "dia"}
	var place := {"type": gid, "cell": cell, "dir": dir}
	var offsets: Array[Vector2i] = []
	for c in Rules.reach_cells(level, [place], place):
		var at: Vector2i = c
		if at != cell:
			offsets.append(at - cell)
	return {"map": map, "cell": cell, "dir": dir, "offsets": offsets}
