extends RefCounted
## Miniatura de guardião (CARTOES 8.2, extraída da Galeria no P51): carta P47 em miniatura,
## nome, etiqueta "Emprestado" e cadeado. A Galeria e a Início usam as mesmas peças; só mudam o
## tamanho do cartão (`tile_size`), a área da carta (`mini_rect`) e a fonte do nome.

const Econ = preload("res://scripts/progress/economy.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const Data = preload("res://scripts/ui/guardian_card_data.gd")
const CardScene = preload("res://scenes/ui/guardian_card.tscn")

const SILHOUETTE := Color(0.07, 0.05, 0.04)  # retrato de guardião bloqueado
const TEXT_LIGHT := Color(1.0, 0.94, 0.78)  # texto sobre o fundo escuro da floresta
const TEXT_SOFT := Color(0.86, 0.80, 0.66)
const NAME_H := 28.0
const TAG_H := 24.0


## "aberto", "bloqueado" ou "pago" (emprestado), CARTOES 8.2.
static func state_of(profile: Profile, gid: String) -> String:
	if bool(profile.guardians[gid]["unlocked"]):
		return "aberto"
	return "pago" if Econ.is_paid(gid) else "bloqueado"


## Filhos: `Miniatura`, `Nome`, `Etiqueta` (só o emprestado) e `Cadeado` (só o bloqueado).
static func make(profile: Profile, gid: String, tile_size: Vector2, mini_rect: Rect2,
		name_font: int, cb: Callable) -> Button:
	var state := state_of(profile, gid)
	var tile := Kit.button("", cb, 0, int(tile_size.x))
	tile.flat = true
	tile.custom_minimum_size = tile_size
	tile.focus_mode = Control.FOCUS_NONE
	tile.add_child(_miniature(profile, gid, mini_rect, state == "bloqueado"))
	var name_label := Kit.label(Guardians.GUARDIANS[gid]["name"], name_font, "CardTitle", false)
	name_label.name = "Nome"
	name_label.clip_text = true
	name_label.add_theme_color_override("font_color", TEXT_LIGHT)
	place(name_label, Rect2(0, mini_rect.end.y, tile_size.x, NAME_H))
	tile.add_child(name_label)
	if state == "pago":
		var tag := Kit.label("Emprestado", maxi(name_font - 2, 14), "CardNote", false)
		tag.name = "Etiqueta"
		tag.add_theme_color_override("font_color", TEXT_SOFT)
		place(tag, Rect2(0, tile_size.y - TAG_H, tile_size.x, TAG_H))
		tile.add_child(tag)
	if state == "bloqueado":
		var side := minf(56.0, mini_rect.size.x * 0.35)
		var lock := Kit.image("ui_cadeado", Vector2(side, side))
		lock.name = "Cadeado"
		var center := mini_rect.position + mini_rect.size * Vector2(0.5, 0.4)
		place(lock, Rect2(center - Vector2(side, side) / 2.0, Vector2(side, side)))
		tile.add_child(lock)
	ignore_mouse(tile)
	return tile


## Ancora o nó no canto de cima à esquerda e o põe no retângulo `rect`.
static func place(c: Control, rect: Rect2) -> void:
	c.anchor_left = 0.0
	c.anchor_top = 0.0
	c.anchor_right = 0.0
	c.anchor_bottom = 0.0
	c.offset_left = rect.position.x
	c.offset_top = rect.position.y
	c.offset_right = rect.end.x
	c.offset_bottom = rect.end.y


## Os filhos da miniatura não pegam o toque: ele é do botão.
static func ignore_mouse(node: Node) -> void:
	for c in node.get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		ignore_mouse(c)


static func _miniature(profile: Profile, gid: String, mini_rect: Rect2, locked: bool) -> Control:
	var mini: Control
	if Kit.art_on():
		var card: Control = CardScene.instantiate()
		card.miniature = true
		card.set_card(Data.from_profile(profile, gid))
		card.custom_minimum_size = mini_rect.size
		if locked:
			silhouette(card)
		mini = card
	else:
		mini = plain_portrait(gid, mini_rect.size.x)
		if locked:
			mini.modulate = Color(0.45, 0.45, 0.45)
	mini.name = "Miniatura"
	place(mini, mini_rect)
	return mini


static func silhouette(card: Control) -> void:
	var body: CanvasItem = card.call("layer", "Personagem")
	if body != null:
		body.modulate = SILHOUETTE


## Sem arte: quadrado na cor do guardião com a letra.
static func plain_portrait(gid: String, side: float) -> Control:
	var data: Dictionary = Guardians.GUARDIANS[gid]
	var holder := Control.new()
	var square := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = data["color"]
	sb.set_corner_radius_all(14)
	square.add_theme_stylebox_override("panel", sb)
	square.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var letter := Kit.label(data["letter"], 72, "CardText", false)
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.add_theme_color_override("font_color", Color(0.08, 0.1, 0.07))
	square.add_child(letter)
	holder.add_child(square)
	holder.custom_minimum_size = Vector2(side, side)
	return holder
