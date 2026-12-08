extends Control
## Raiz do jogo (P19): carrega fases, perfil e ajustes e troca de tela.
## Telas: Início → Capítulos → Fases → Jogo (com o painel de Resultado); Guardiões; Ajustes.
## Desafio do Dia e Modo Infinito abrem o Jogo no modo deles. Nenhuma regra mora aqui.

const Econ = preload("res://scripts/progress/economy.gd")
const Daily = preload("res://scripts/daily/daily.gd")
const Settings = preload("res://scripts/ui/settings.gd")
const GuardiansScreen = preload("res://scripts/guardians_screen.gd")
const HomeScreen = preload("res://scripts/ui/home_screen.gd")
const ChaptersScreen = preload("res://scripts/ui/chapters_screen.gd")
const LevelsScreen = preload("res://scripts/ui/levels_screen.gd")
const SettingsScreen = preload("res://scripts/ui/settings_screen.gd")
const GameScreen = preload("res://scripts/ui/game_screen.gd")

const SANDBOX_DIR := "res://data/levels/sandbox"
const SANDBOX_INFO := {"name": "Sandbox", "win": "Sandbox vencido!"}
const INFINITE_UNAVAILABLE := "Modo Infinito indisponível. Atualize o jogo."

var levels: Array = []      # fases do jogo (cap0..cap3) e, no fim, o sandbox
var game_count := 0         # fases do jogo em `levels`
var ranges: Array = []      # [início, fim) de cada capítulo em `levels`; o último é o sandbox
var min_stars: Array = []   # PROGRESSAO §17: estrelas mínimas por capítulo (índice = book)
## Perfil (PROGRESSAO §9) e ajustes. O playtest e os testes trocam os caminhos antes de entrar na árvore.
var profile: Profile
var profile_path := Profile.DEFAULT_PATH
var legacy_path := Profile.LEGACY_PATH
var settings: Settings
var settings_path := Settings.DEFAULT_PATH
var today_override := ""    # DESAFIO §7: data fixa só para playtest e testes
var ad_provider: AdProvider = FakeAdProvider.new()  # PROGRESSAO §13.4: injetado, sem rede
var purchase_provider: PurchaseProvider = FakePurchaseProvider.new()  # PROGRESSAO §15.5: idem

var current := ""           # nome da tela visível
var screens := {}           # nome -> Control
var home: Control
var chapters: Control
var level_list: Control
var game: Control
var guardians_screen: Control
var settings_screen: Control


func _ready() -> void:
	_load_levels()
	min_stars = LevelLoader.load_min_stars(LevelLoader.game_chapters())
	_build_theme()
	settings = Settings.load_from(settings_path)
	apply_audio()
	var startup_msg := _load_profile()
	if not open_due_chapters().is_empty():  # PROGRESSAO §17.3: também ao carregar
		save()
	_build_screens()
	open_home()
	home.set_msg(startup_msg)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:  # botão Voltar do Android
		go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		go_back()


# ------------------------------------------------------------------ fases e capítulos

func _load_levels() -> void:
	levels = LevelLoader.load_game()
	game_count = levels.size()
	ranges = []
	var start := 0
	for b in game_chapter_count():
		var end := start
		while end < game_count and int(levels[end]["book"]) == b:
			end += 1
		ranges.append([start, end])
		start = end
	var n := 0
	for lv in LevelLoader.valid_only(LevelLoader.load_chapter(SANDBOX_DIR)):
		n += 1
		lv["book"] = game_chapter_count()
		lv["number"] = n
		levels.append(lv)
	ranges.append([game_count, levels.size()])


func game_chapter_count() -> int:
	return LevelLoader.game_chapters().size()


## Capítulos visíveis: os do jogo e, no debug, o sandbox.
func chapter_count() -> int:
	return ranges.size() if settings.debug else game_chapter_count()


func chapter_info(book: int) -> Dictionary:
	if book < game_chapter_count():
		var info: Dictionary = LevelLoader.game_chapters()[book]
		return info
	return SANDBOX_INFO


func chapter_range(book: int) -> Array:
	var r: Array = ranges[book]
	return r


## Id da última fase de cada capítulo do jogo (liberação do Infinito, INFINITO §6).
func chapter_last_ids() -> Array:
	var out: Array = []
	for b in game_chapter_count():
		var r: Array = ranges[b]
		out.append(str(levels[int(r[1]) - 1]["id"]) if int(r[1]) > int(r[0]) else "")
	return out


## Ids das fases do capítulo do jogo `book`, em ordem.
func chapter_ids(book: int) -> Array:
	var r: Array = ranges[book]
	return levels.slice(int(r[0]), int(r[1])).map(func(lv): return str(lv["id"]))


## PROGRESSAO §17: estrelas somadas no capítulo anterior a `book` e quantas ele pede.
func chapter_key(book: int) -> Dictionary:
	var prev := chapter_ids(book - 1)
	return {
		"have": Econ.chapter_stars(profile.stars, prev),
		"need": clampi(int(min_stars[book]), 0, 3 * prev.size()),
	}


## PROGRESSAO §17.3: libera os capítulos devidos no perfil (quem salva é o chamador).
func open_due_chapters() -> Array:
	var ids: Array = []
	for b in game_chapter_count():
		ids.append(chapter_ids(b))
	return profile.open_chapters(ids, min_stars)


func is_sandbox(i: int) -> bool:
	return i >= game_count


## Fase navegável: no Teste e no debug, todas; na Progressão, as liberadas.
func is_open(i: int) -> bool:
	if i < 0 or i >= levels.size():
		return false
	if is_sandbox(i):
		return settings.debug
	return testing() or settings.debug or profile.liberadas.has(levels[i]["id"])


# ------------------------------------------------------------------ navegação

func _build_screens() -> void:
	home = HomeScreen.new()
	chapters = ChaptersScreen.new()
	level_list = LevelsScreen.new()
	settings_screen = SettingsScreen.new()
	game = GameScreen.new()
	for pair in [["home", home], ["chapters", chapters], ["levels", level_list],
			["settings", settings_screen], ["game", game]]:
		var scr: Control = pair[1]
		add_child(scr)
		scr.setup(self)
		scr.visible = false
		screens[pair[0]] = scr
	guardians_screen = GuardiansScreen.new()
	guardians_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	guardians_screen.visible = false
	guardians_screen.closed.connect(go_back)
	add_child(guardians_screen)
	screens["guardians"] = guardians_screen


func _show(name: String) -> void:
	for k in screens:
		var scr: Control = screens[k]
		scr.visible = k == name
	current = name


func open_home() -> void:
	home.refresh()
	_show("home")


func open_chapters() -> void:
	chapters.refresh()
	_show("chapters")


func open_levels(book: int) -> void:
	if book < 0 or book >= chapter_count():
		return
	level_list.show_book(book)
	_show("levels")


func play_level(i: int) -> void:
	if not is_open(i):
		return
	game.start_level(i)
	_show("game")


## DESAFIO §7: abre o desafio de hoje; se já foi jogado, só o painel com o resultado.
func open_daily() -> void:
	var date := today()
	var lv: Dictionary = Daily.level_for(date)
	if lv.has("error"):
		home.set_msg(str(lv["error"]))
		open_home()
		return
	if profile.daily.has(date):
		game.show_daily_saved(date, lv)
	else:
		game.start_daily(date, lv)
	_show("game")


## PROGRESSAO §16.1: abre a fase atual do Infinito, ou diz na Início por que não.
func open_infinite() -> void:
	var n := profile.inf_current
	var locked := Infinite.lock_message(profile, n, chapter_last_ids())
	if locked != "":
		home.set_msg(locked)
		return
	play_infinite(n)


func play_infinite(n: int) -> void:
	var lv := LevelLoader.load_infinite(n)
	if lv.has("error"):
		push_warning(str(lv["error"]))
		game.leave()
		open_home()
		home.set_msg(INFINITE_UNAVAILABLE)
		return
	home.set_msg("")
	game.start_infinite(lv)
	_show("game")


func open_guardians() -> void:
	var fake := purchase_provider as FakePurchaseProvider
	if fake != null:  # PROGRESSAO §15.5: compra falsa só com Debug num build de debug
		fake.debug = settings.debug and OS.is_debug_build()
	guardians_screen.setup(profile, save, purchase_provider, testing())
	_show("guardians")


func open_settings() -> void:
	settings_screen.refresh()
	_show("settings")


## Volta uma tela (Voltar da tela, Esc ou botão Voltar do Android).
func go_back() -> void:
	match current:
		"chapters", "guardians", "settings":
			open_home()
		"levels":
			open_chapters()
		"game":
			if game.busy:
				return
			if game.hint_panel.visible:  # Voltar fecha o painel "Sem dicas" primeiro
				game.hint_panel.close()
				return
			if game.daily_mode or game.daily_saved or game.infinite_mode:
				game.leave()
				open_home()
			else:
				game.leave()
				open_levels(int(levels[game.level_index]["book"]))


# ------------------------------------------------------------------ perfil, modo e ajustes

## PROGRESSAO §9.3: carrega, migra ou começa um perfil novo. Devolve a mensagem para mostrar.
func _load_profile() -> String:
	var ids: Array = []
	for i in game_count:
		ids.append(levels[i]["id"])
	var res: Dictionary = Profile.load_from(profile_path, ids, legacy_path)
	profile = res["profile"]
	var err: String = res["error"]
	if err == Profile.ERR_LEGACY_UNREADABLE:
		save()  # §9.3: o legado fica intacto e não é copiado; o perfil novo é salvo
	elif not bool(res["ok"]) and not profile.read_only:
		# ilegível ou sem versão: guarda o arquivo ruim antes de salvar o novo; se a cópia
		# falhar, não salva nada nesta sessão para não perder o arquivo ruim
		if Profile.backup(profile_path) == OK:
			save()
		else:
			profile.read_only = true
			err += "\nNão foi possível guardar uma cópia do perfil antigo. Nada será salvo nesta sessão."
	elif bool(res["migrated"]):
		save()
	return err


func save() -> void:
	if profile.read_only:
		return
	profile.save_to(profile_path)


## P24: copia volume e mudo dos ajustes para o autoload Sfx.
func apply_audio() -> void:
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.set("volume", settings.volume)
		sfx.set("muted", settings.mudo)


func save_settings() -> void:
	settings.save_to(settings_path)


func testing() -> bool:
	return profile.mode == Econ.MODE_TEST


func set_mode(m: String) -> void:
	if m == profile.mode:
		return
	profile.mode = m
	save()


## DESAFIO §7: o único lugar que lê o relógio; passa a data local como "AAAA-MM-DD".
func today() -> String:
	if today_override != "":
		return today_override
	return Time.get_date_string_from_system()


# ------------------------------------------------------------------ tema

func _build_theme() -> void:
	var th := Theme.new()
	th.default_font_size = 28
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.20, 0.28, 0.18)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	var sb_h := sb.duplicate()
	sb_h.bg_color = Color(0.27, 0.37, 0.24)
	var sb_p := sb.duplicate()
	sb_p.bg_color = Color(0.85, 0.55, 0.20)
	var sb_d := sb.duplicate()
	sb_d.bg_color = Color(0.16, 0.20, 0.15)
	th.set_stylebox("normal", "Button", sb)
	th.set_stylebox("hover", "Button", sb_h)
	th.set_stylebox("pressed", "Button", sb_p)
	th.set_stylebox("hover_pressed", "Button", sb_p)
	th.set_stylebox("disabled", "Button", sb_d)
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", Color(0.95, 0.95, 0.9))
	th.set_color("font_pressed_color", "Button", Color.WHITE)
	th.set_color("font_disabled_color", "Button", Color(0.5, 0.5, 0.5))
	th.set_color("font_color", "Label", Color(0.95, 0.95, 0.9))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.08, 0.11, 0.07, 0.96)
	panel.set_corner_radius_all(22)
	panel.border_color = Color(0.85, 0.55, 0.20)
	panel.set_border_width_all(4)
	panel.content_margin_left = 30
	panel.content_margin_right = 30
	panel.content_margin_top = 26
	panel.content_margin_bottom = 26
	th.set_stylebox("panel", "PanelContainer", panel)
	theme = th
