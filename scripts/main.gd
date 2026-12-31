extends Control
## Raiz do jogo (P19): carrega fases, perfil e ajustes e troca de tela.
## No jogo completo há ainda Loja, Passe, Missões e Convidados (escondidas no lançamento).
## Telas: Início → Trilha (capítulos 1 a 3, P52) → Jogo (com o painel de Resultado); Treino e
## Sandbox pela lista de fases; Guardiões; Configurações; Sobre o jogo.
## Desafio do Dia e Modo Infinito abrem o Jogo no modo deles. Nenhuma regra mora aqui.

const Econ = preload("res://scripts/progress/economy.gd")
const Daily = preload("res://scripts/daily/daily.gd")
const Settings = preload("res://scripts/ui/settings.gd")
const GuardiansScreen = preload("res://scripts/guardians_screen.gd")
const HomeScreen = preload("res://scripts/ui/home_screen.gd")
const TrailScreen = preload("res://scripts/ui/trail_screen.gd")
const LevelsScreen = preload("res://scripts/ui/levels_screen.gd")
const SettingsScreen = preload("res://scripts/ui/settings_screen.gd")
const GameScreen = preload("res://scripts/ui/game_screen.gd")
const AboutScreen = preload("res://scripts/ui/about_screen.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const TrailState = preload("res://scripts/map/trail_state.gd")
const Telemetry = preload("res://scripts/ui/telemetry.gd")
const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const HomeData = preload("res://scripts/ui/home_data.gd")
const Shop = preload("res://scripts/live/shop.gd")
const Rewards = preload("res://scripts/live/rewards.gd")
const ShopScreen = preload("res://scripts/ui/shop_screen.gd")
const PassScreen = preload("res://scripts/ui/pass_screen.gd")
const MissionsScreen = preload("res://scripts/ui/missions_screen.gd")
const Looks = preload("res://scripts/live/looks.gd")
const GuestsScreen = preload("res://scripts/ui/guests_screen.gd")
const PurchaseGate = preload("res://scripts/ui/purchase_gate.gd")

const SANDBOX_DIR := "res://data/levels/sandbox"
const GUEST_DIR := "res://data/levels/convidados"
const GUEST_INFO := {"name": "Convidados", "win": "Os convidados agradecem!"}
const SANDBOX_INFO := {"name": "Sandbox", "win": "Sandbox vencido!"}
const INFINITE_UNAVAILABLE := "Modo Infinito indisponível. Atualize o jogo."
const MSG_RECOVERED := "Recuperei seu progresso da última cópia boa."  # PROGRESSAO §9.4
const MSG_SAVE_FAILED := "Não consegui salvar seu progresso. Libere espaço no celular."
const SAFE_RECHECK := 1.0  # o Android só informa o recorte da câmera depois da primeira tela
const TRANSITION_TIME := 0.2  # P54: fade entre telas (só visual; a troca é imediata)
const FADE_COLOR := Color(0.0, 0.0, 0.0, 0.45)

var levels: Array = []      # fases do jogo (cap0..cap3) e, no fim, o sandbox
var game_count := 0         # fases do jogo em `levels`
var ranges: Array = []      # [início, fim) de cada capítulo em `levels`; depois o sandbox e os convidados
var guest_start := 0        # índice da primeira Fase dos Convidados (= levels.size() sem elas)
var min_stars: Array = []   # PROGRESSAO §17: estrelas mínimas por capítulo (índice = book)
## Perfil (PROGRESSAO §9) e ajustes. O playtest e os testes trocam os caminhos antes de entrar na árvore.
var profile: Profile
var profile_path := Profile.DEFAULT_PATH
var legacy_path := Profile.LEGACY_PATH
var settings: Settings
var settings_path := Settings.DEFAULT_PATH
var today_override := ""    # DESAFIO §7: data fixa só para playtest e testes
var clock_override := -1    # CARTOES 9.4: segundos desde a meia-noite local; -1 = relógio (só testes e playtest)
var news_path := "res://data/novidades.json"  # CARTOES 9.9: novidades da Início
var art_catalog_path := "res://data/arte.json"  # P29: catálogo do kit de interface
var telemetry_path := ""    # P27: vazio = deriva de settings_path (testes ficam isolados)
var telemetry: Telemetry    # P27: dados do teste, só no aparelho
var feature_check: Callable = OS.has_feature
var quit_handler: Callable = func(): get_tree().quit()
var share_handler: Callable = Share.send  # DESAFIO §3.4: injetado nos testes
var ad_provider: AdProvider = FakeAdProvider.new()  # PROGRESSAO §13.4: injetado, sem rede
var purchase_provider: PurchaseProvider = FakePurchaseProvider.new()  # PROGRESSAO §15.5: idem

var current := ""           # nome da tela visível
var screens := {}           # nome -> Control
var save_failed := false    # PROGRESSAO §9.4: a última gravação falhou (a Início avisa)
var home: Control
var trail: Control
var trail_walk_from := ""   # PROGRESSAO §23.5: 1ª vitória da fase (só em memória); a trilha consome e zera
var level_list: Control
var game: Control
var guardians_screen: Control
var settings_screen: Control
var about_screen: Control
var shop_screen: Control
var pass_screen: Control
var missions_screen: Control
var guests_screen: Control
var purchase_gate: Control    # porta dos responsáveis, por cima de qualquer tela
var live_given: Array = []    # recompensas entregues sozinhas na virada do dia (a Início avisa)
## P54: camada por cima de todas as telas que some em TRANSITION_TIME; nunca pega toque.
var fade: ColorRect
var transition_running := false
var _transition_t := 0.0


func _ready() -> void:
	_load_levels()
	min_stars = LevelLoader.load_min_stars(LevelLoader.game_chapters())
	settings = Settings.load_from(settings_path)
	_setup_telemetry()
	Kit.safe_insets = measure_safe_area()
	_build_theme()
	apply_audio()
	var startup_msg := _load_profile()
	if not open_due_chapters().is_empty():  # PROGRESSAO §17.3: também ao carregar
		save()
	_build_screens()
	open_home()
	if startup_msg != "":
		home.set_msg(startup_msg)
	_start_google_play()
	purchase_provider.on_late = _on_late_purchase
	purchase_provider.restore(_on_purchases_restored)
	get_viewport().size_changed.connect(update_safe_area)
	get_tree().create_timer(SAFE_RECHECK).timeout.connect(update_safe_area)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:  # botão Voltar do Android
		go_back()
		return
	if what == NOTIFICATION_APPLICATION_RESUMED and is_inside_tree():
		update_safe_area()
	if telemetry == null:
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		telemetry.pause()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		telemetry.resume()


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
	guest_start = levels.size()
	if not LevelLoader.is_launch() and DirAccess.dir_exists_absolute(GUEST_DIR):
		var counts := {}  # cada convidado conta as próprias fases, de 1 a 5
		for lv in LevelLoader.valid_only(LevelLoader.load_chapter(GUEST_DIR)):
			var guest := str(lv.get("guest", ""))
			counts[guest] = int(counts.get(guest, 0)) + 1
			lv["book"] = guest_book()
			lv["number"] = counts[guest]
			levels.append(lv)
	ranges.append([guest_start, levels.size()])


## Índice, em `ranges`, das Fases dos Convidados (logo depois do sandbox).
func guest_book() -> int:
	return game_chapter_count() + 1


func is_guest(i: int) -> bool:
	return i >= guest_start and i < levels.size()


func game_chapter_count() -> int:
	return LevelLoader.game_chapters().size()


## Capítulos visíveis: os do jogo e, no debug, o sandbox.
func chapter_count() -> int:
	return game_chapter_count() + (1 if settings.debug else 0)


func chapter_info(book: int) -> Dictionary:
	if book < game_chapter_count():
		var info: Dictionary = LevelLoader.game_chapters()[book]
		return info
	return GUEST_INFO if book == guest_book() else SANDBOX_INFO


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
	var opened: Array = []
	# PROGRESSAO §21.3: A Mata (book 1) abre sempre, sem chave de estrelas
	if ids.size() > 1 and not profile.ensure_open(ids[1].slice(0, 1)).is_empty():
		opened.append(1)
	opened.append_array(profile.open_chapters(ids, min_stars))
	return opened


func is_sandbox(i: int) -> bool:
	return i >= game_count and i < guest_start


## Fase navegável: no Teste e no debug, todas; na Progressão, as liberadas.
func is_open(i: int) -> bool:
	if i < 0 or i >= levels.size():
		return false
	if is_sandbox(i):
		return settings.debug
	if is_guest(i):
		return testing() or settings.debug or _guest_open(i)
	return testing() or settings.debug or profile.liberadas.has(levels[i]["id"])


## PROGRESSAO §27: as fases de cada convidado abrem depois de A Mata, uma depois da outra.
func _guest_open(i: int) -> bool:
	if not guests_unlocked():
		return false
	var before := i - 1
	if before < guest_start or guest_of(before) != guest_of(i):
		return true
	return int(profile.stars.get(levels[before]["id"], 0)) >= 1


## Guardião de quem é a fase (o arquivo diz em `guest`).
func guest_of(i: int) -> String:
	return str(levels[i].get("guest", ""))


func guests_unlocked() -> bool:
	var last := str(chapter_last_ids()[1]) if game_chapter_count() > 1 else ""
	return last != "" and int(profile.stars.get(last, 0)) >= 1


# ------------------------------------------------------------------ navegação

func _build_screens() -> void:
	home = HomeScreen.new()
	trail = TrailScreen.new()
	level_list = LevelsScreen.new()
	settings_screen = SettingsScreen.new()
	game = GameScreen.new()
	about_screen = AboutScreen.new()
	shop_screen = ShopScreen.new()
	pass_screen = PassScreen.new()
	missions_screen = MissionsScreen.new()
	guests_screen = GuestsScreen.new()
	for pair in [["home", home], ["trail", trail], ["levels", level_list],
			["settings", settings_screen], ["game", game], ["about", about_screen],
			["shop", shop_screen], ["pass", pass_screen], ["missions", missions_screen], ["guests", guests_screen]]:
		var scr: Control = pair[1]
		add_child(scr)
		scr.setup(self)
		scr.visible = false
		screens[pair[0]] = scr
	guardians_screen = GuardiansScreen.new()
	guardians_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	guardians_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	guardians_screen.visible = false
	guardians_screen.closed.connect(go_back)
	add_child(guardians_screen)
	screens["guardians"] = guardians_screen
	purchase_gate = PurchaseGate.new()
	add_child(purchase_gate)
	purchase_gate.setup(self)
	_build_fade()


func _build_fade() -> void:
	fade = ColorRect.new()
	fade.name = "Fade"
	fade.color = FADE_COLOR
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.visible = false
	add_child(fade)


func _process(delta: float) -> void:
	if transition_running:
		advance_transition(delta)


## A tela nova aparece na hora; o fade só cobre e some por cima dela.
func _show(name: String) -> void:
	for k in screens:
		var scr: Control = screens[k]
		scr.visible = k == name
	current = name
	_start_transition()


func _start_transition() -> void:
	if fade == null:
		return
	move_child(fade, get_child_count() - 1)
	_transition_t = 0.0
	transition_running = true
	fade.modulate.a = 1.0
	fade.visible = true
	set_process(true)


## Avança o fade em `dt` segundos reais; em TRANSITION_TIME ele some e para.
func advance_transition(dt: float) -> void:
	if not transition_running:
		return
	_transition_t += dt
	var left := 1.0 - _transition_t / TRANSITION_TIME
	if left <= 0.0:
		fade.modulate.a = 0.0
		fade.visible = false
		transition_running = false
		set_process(false)
		return
	fade.modulate.a = left


func open_home() -> void:
	home.energy_panel.close()
	sync_live()
	apply_looks()
	home.refresh()
	var news := _live_message()
	if news != "":
		home.set_msg(news)
	if save_failed:
		home.set_msg(MSG_SAVE_FAILED)
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.call("set_scene", "menu")  # P38
	_show("home")


## PROGRESSAO §23.1: a antiga tela Capítulos virou a trilha; o nome fica para quem já chama.
func open_chapters() -> void:
	open_trail()


## A trilha com a rolagem no `focus_id` (uma fase) ou, sem ele, no token do Caramelo.
func open_trail(focus_id := "") -> void:
	trail.refresh(focus_id)
	_show("trail")
	trail.apply_focus()


## Capítulos 1 a 3 abrem a trilha; o Treino (book 0) e o Sandbox, a lista de fases.
func open_levels(book: int) -> void:
	if book == guest_book():
		open_guests()
		return
	if book < 0 or book >= chapter_count():
		return
	if book >= 1 and book < game_chapter_count():
		var r: Array = chapter_range(book)
		open_trail(str(levels[int(r[0])]["id"]) if int(r[1]) > int(r[0]) else "")
		return
	level_list.show_book(book)
	_show("levels")


func play_level(i: int) -> void:
	if not is_open(i):
		return
	game.start_level(i)
	_show("game")


## CARTOES 9.3: o alvo do Continuar (lê o perfil, não muda nada).
func trail_target() -> Dictionary:
	return TrailState.continue_target(levels, profile, profile.mode, LevelLoader.is_launch())


## CARTOES 9.3: abre a fase do Continuar direto; sem fase aberta, a lista de capítulos.
## Não gasta energia e não salva.
func continue_game() -> void:
	var target := trail_target()
	var index := int(target["index"])
	if index >= 0 and is_open(index):
		play_level(index)
	else:
		open_chapters()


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
## É a entrada do Infinito: só ela gasta energia (§19.7).
func open_infinite() -> void:
	var n := profile.inf_current
	var locked := Infinite.lock_message(profile, n, chapter_last_ids())
	if locked != "":
		home.set_msg(locked)
		return
	var lv := LevelLoader.load_infinite(n)
	if lv.has("error"):
		_infinite_unavailable(str(lv["error"]))
		return
	if energy_on() and not profile.spend_energy(now(), Energy.ENERGY_COST_INFINITE):
		home.set_msg("")
		home.update_energy()
		home.energy_panel.open()
		return
	save()
	_start_infinite(lv)


## Fase `n` dentro da sessão do Infinito ("Próxima"): não gasta nada.
func play_infinite(n: int) -> void:
	var lv := LevelLoader.load_infinite(n)
	if lv.has("error"):
		_infinite_unavailable(str(lv["error"]))
		return
	_start_infinite(lv)


func _infinite_unavailable(error: String) -> void:
	push_warning(error)
	game.leave()
	open_home()
	home.set_msg(INFINITE_UNAVAILABLE)


func _start_infinite(lv: Dictionary) -> void:
	home.set_msg("")
	game.start_infinite(lv)
	_show("game")


## CARTOES 9.7: a Galeria já com a carta grande de `gid` aberta.
func open_gallery(gid: String) -> void:
	open_guardians()
	guardians_screen.open_card(gid)


func open_guardians() -> void:
	prepare_provider()
	guardians_screen.buy_handler = buy_product if live_on() else Callable()
	guardians_screen.setup(profile, save, purchase_provider, testing())
	_show("guardians")


## PROGRESSAO §15.8: devolve ao perfil o que a loja diz que já foi comprado. Só acrescenta: uma
## resposta vazia ou sem rede nunca tira um guardião do jogador.
func _on_purchases_restored(ids: Array) -> void:
	var changed := false
	restored_count = 0
	for id in ids:
		var done := false
		if live_on():
			done = Shop.is_once(str(id)) and LiveOps.deliver(profile, str(id)) == ""
		else:  # sem loja (lançamento): só o guardião pago pode ser devolvido
			done = Econ.is_paid(str(id)) and profile.buy_guardian(str(id)) == ""
		if done:
			restored_count += 1
			changed = true
	if changed:
		save()
		home.refresh()
	for id in ids:
		_confirm_paid(str(id))


## MONETIZACAO §6: só avisa a loja depois que o item está no perfil salvo.
func _confirm_paid(id: String) -> void:
	if save_failed or profile.read_only:
		return
	if not Shop.is_once(id) or LiveOps.owns_product(profile, id):
		purchase_provider.confirm(id)


## Compra que a loja confirmou fora da hora (Pix que caiu depois, jogo fechado no meio).
func _on_late_purchase(id: String) -> void:
	if profile.read_only:
		return
	if LiveOps.deliver(profile, id) == "":
		save()
		home.refresh()
		home.set_msg("Sua compra chegou: %s." % str(Shop.product(id)["name"]))
	_confirm_paid(id)


## MONETIZACAO §6: cobrança de verdade só com o plugin instalado e a feature `loja_google` no preset.
func _start_google_play() -> void:
	if not live_on() or not bool(feature_check.call("loja_google")) or not GooglePlayProvider.installed():
		return
	var client: Object = (load(GooglePlayProvider.CLIENT_PATH) as GDScript).new()
	if client is Node:
		add_child(client as Node)
	var google := GooglePlayProvider.new()
	purchase_provider = google
	var ids := Shop.all_ids()
	google.start(client, ids.filter(Shop.is_once), ids.filter(func(id): return not Shop.is_once(id)))


# ------------------------------------------------------------------ loja, passe e missões

var restored_count := 0  # compras devolvidas na última restauração


## MONETIZACAO §1: Loja, Passe, Missões e Convidados existem? Nunca na versão de lançamento.
func live_on() -> bool:
	return HomeData.shop_enabled()


## PROGRESSAO §15.5: a compra de teste só funciona com Debug num build de debug ou na versão de
## teste do jogo completo (feature `compra_teste`), que avisa em toda tela que nada é cobrado.
func prepare_provider() -> void:
	var fake := purchase_provider as FakePurchaseProvider
	if fake != null:
		fake.debug = bool(feature_check.call("compra_teste")) or (settings.debug and OS.is_debug_build())


## Missões do dia, temporada em andamento e o que ficou pronto e não foi recebido.
func sync_live() -> void:
	if not live_on() or testing() or profile.read_only:
		return
	var before := str(profile.live.to_dict())
	live_given.append_array(LiveOps.sync(profile, today(), open_modes()))
	if str(profile.live.to_dict()) != before:
		save()


## Modos que já dá para jogar hoje (as missões só pedem o que está aberto).
func open_modes() -> Array:
	var out: Array = []
	if not Daily.level_for(today()).has("error"):
		out.append("desafio")
	if Infinite.lock_message(profile, profile.inf_current, chapter_last_ids()) == "":
		out.append("infinito")
	return out


## Uma fase terminou (formato em missions.gd): XP do passe e missões; devolve os fragmentos em dobro
## da trilha premium (LiveOps.on_result). Quem chama salva.
func on_stage_result(result: Dictionary) -> Dictionary:
	if not live_on() or testing():
		return {}
	live_given.append_array(LiveOps.sync(profile, today(), open_modes()))
	return LiveOps.on_result(profile, result)


## Enfeites em uso para quem desenha o Caramelo e as cartas.
func apply_looks() -> void:
	Looks.apply(profile.live, live_on())


func _live_message() -> String:
	if live_given.is_empty():
		return ""
	var parts: Array = live_given.slice(0, 3).map(func(r): return Rewards.text(r))
	var more := live_given.size() - parts.size()
	live_given = []
	return "Guardamos para você: %s%s." % [", ".join(parts), " e mais %d" % more if more > 0 else ""]


func open_shop() -> void:
	prepare_provider()
	shop_screen.refresh()
	_show("shop")


func open_pass() -> void:
	sync_live()
	prepare_provider()
	pass_screen.refresh()
	_show("pass")


func open_missions() -> void:
	sync_live()
	missions_screen.refresh()
	_show("missions")


func open_guests() -> void:
	guests_screen.refresh()
	_show("guests")


## Compra de um produto do catálogo: porta dos responsáveis, provedor, entrega e gravação.
## `on_done(done: bool, message: String)`.
func buy_product(id: String, on_done: Callable) -> void:
	prepare_provider()
	var product := Shop.product(id)
	var error := LiveOps.purchase_error(profile, id)
	if testing():
		on_done.call(false, "Modo Teste: nada é comprado.")
	elif product.is_empty() or not purchase_provider.is_available():
		on_done.call(false, "A loja não está disponível agora.")
	elif error != "":
		on_done.call(false, error)
	elif profile.read_only and not purchase_provider.is_test():
		on_done.call(false, "O perfil não está sendo salvo: a compra se perderia.")
	else:
		purchase_gate.open(product, Shop.price_text(id, purchase_provider.price_label(id)),
			purchase_provider.is_test(), func(): purchase_provider.purchase(id, _on_product_paid.bind(id, on_done)))


func _on_product_paid(done: bool, id: String, on_done: Callable) -> void:
	if not done:
		on_done.call(false, "Pagamento pendente: o item chega assim que ele cair." if purchase_provider.waiting
			else "Compra não concluída: nada mudou.")
		return
	var error := LiveOps.deliver(profile, id)
	if error == "":
		save()
	_confirm_paid(id)
	on_done.call(error == "", error if error != "" else "Pronto! %s já é seu." % str(Shop.product(id)["name"]))


## Botão "Restaurar compras". `on_done(message)`.
func restore_purchases(on_done: Callable) -> void:
	prepare_provider()
	purchase_provider.restore(func(ids: Array):
		_on_purchases_restored(ids)
		on_done.call("Nenhuma compra nova para restaurar." if restored_count == 0
			else "Compras restauradas: %d." % restored_count))


func open_settings() -> void:
	settings_screen.refresh()
	_show("settings")


func open_about() -> void:
	about_screen.refresh()
	_show("about")


## "Sair" não existe onde o sistema não deixa o app se fechar.
func can_quit() -> bool:
	return not (feature_check.call("ios") or feature_check.call("web") or feature_check.call("android"))


## P68 (CARTOES 7.10): Modo de jogo, Arte e Modo debug no editor e na versão de teste do jogo
## completo; somem nas exportações de teste humano, de lançamento e em qualquer uma `publicado`.
func dev_options_visible() -> bool:
	return not (feature_check.call("teste_humano") or feature_check.call("lancamento") or feature_check.call("publicado"))


## Telemetria local do teste com pessoas (P27): só no editor e na versão de teste humano. A versão
## da loja não registra nada e não mostra o cartão.
func telemetry_visible() -> bool:
	return bool(feature_check.call("teste_humano")) or dev_options_visible()


## PROGRESSAO §19.14: sem anúncio real, a energia só faria esperar; na versão de lançamento o
## Modo Infinito é livre. O jogo completo de teste (feature `completo`) segue igual.
func energy_on() -> bool:
	return not (feature_check.call("lancamento") or feature_check.call("completo"))


## DESAFIO §3.4: manda `text` para a folha de compartilhar do sistema; false = não há uma.
func share_text(text: String) -> bool:
	return bool(share_handler.call(text))


func can_share() -> bool:
	return bool(feature_check.call("android"))


## Recorte da câmera e da barra de gestos, só no celular (no PC a "área segura" é a do monitor).
func measure_safe_area() -> Vector4:
	if not (feature_check.call("android") or feature_check.call("ios")):
		return Vector4.ZERO
	return Kit.insets_from(Vector2(DisplayServer.window_get_size()),
		Rect2(DisplayServer.get_display_safe_area()), get_viewport_rect().size)


func update_safe_area() -> void:
	if not is_inside_tree():
		return
	var insets := measure_safe_area()
	if insets != Kit.safe_insets:
		Kit.safe_insets = insets
		Kit.apply_safe(self)


func quit_game() -> void:
	quit_handler.call()


## Volta uma tela (Voltar da tela, Esc ou botão Voltar do Android).
func go_back() -> void:
	if purchase_gate.visible:
		purchase_gate.close()
		return
	match current:
		"home":
			if home.energy_panel.visible:
				home.energy_panel.close()
			elif feature_check.call("android"):  # na tela inicial o Voltar do sistema sai
				quit_game()
		"guardians":
			if not guardians_screen.handle_back():  # CARTOES 8.3: primeiro fecha a carta
				open_home()
		"about":
			if not about_screen.handle_back():  # primeiro fecha o texto aberto
				open_home()
		"trail", "settings", "shop", "pass", "missions", "guests":
			open_home()
		"levels":
			open_trail()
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
				var book := int(levels[game.level_index]["book"])
				if book >= 1 and book < game_chapter_count():  # PROGRESSAO §23.1
					open_trail(str(levels[game.level_index]["id"]))
				else:
					open_levels(book)


# ------------------------------------------------------------------ perfil, modo e ajustes

## PROGRESSAO §9.3: carrega, migra ou começa um perfil novo. Devolve a mensagem para mostrar.
func _load_profile() -> String:
	var ids: Array = []
	for i in game_count:
		ids.append(levels[i]["id"])
	Profile.finish_swap(profile_path)
	var res: Dictionary = Profile.load_from(profile_path, ids, legacy_path)
	profile = res["profile"]
	var err: String = res["error"]
	if err == Profile.ERR_LEGACY_UNREADABLE:
		save()  # §9.3: o legado fica intacto e não é copiado; o perfil novo é salvo
	elif not bool(res["ok"]) and not profile.read_only:
		var good := Profile.recover_from(profile_path, ids)
		if not good.is_empty():  # §9.4: o jogador volta para a última cópia boa
			profile = good["profile"]
			err = MSG_RECOVERED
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
	save_failed = profile.save_to(profile_path) != OK


## P24: copia volume e mudo dos ajustes para o autoload Sfx.
func apply_audio() -> void:
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.set("volume", settings.volume)
		sfx.set("muted", settings.mudo)
		sfx.set("music_volume", settings.musica)


func save_settings() -> void:
	settings.save_to(settings_path)


## P27: arquivo próprio; com ajustes de teste (settings_path trocado) o arquivo também é trocado.
func _setup_telemetry() -> void:
	var path := telemetry_path
	if path == "":
		path = Telemetry.DEFAULT_PATH if settings_path == Settings.DEFAULT_PATH else settings_path.get_basename() + "_telemetria.cfg"
	telemetry = Telemetry.new()
	telemetry.enabled = settings.telemetria and telemetry_visible()
	telemetry.setup(path, func() -> float: return Time.get_ticks_msec() / 1000.0,
		func() -> String: return today())


func testing() -> bool:
	return profile.mode == Econ.MODE_TEST


func set_mode(m: String) -> void:
	if m == profile.mode:
		return
	profile.mode = m
	save()


## DESAFIO §7: o único lugar que lê a data; passa a data local como "AAAA-MM-DD".
func today() -> String:
	if today_override != "":
		return today_override
	return Time.get_date_string_from_system()


## CARTOES 9.4: segundos desde a meia-noite local; o único lugar que lê a hora do dia.
func seconds_of_day() -> int:
	if clock_override >= 0:
		return clock_override
	var t := Time.get_time_dict_from_system()
	return int(t["hour"]) * 3600 + int(t["minute"]) * 60 + int(t["second"])


## PROGRESSAO §19: instante atual em segundos Unix, para a recarga da energia.
func now() -> int:
	return int(Time.get_unix_time_from_system())


# ------------------------------------------------------------------ tema

func _build_theme() -> void:
	Kit.set_art(settings.arte, art_catalog_path)
	theme = UiTheme.build()


## P29: ligar ou desligar "Arte" vale na hora, sem reiniciar.
func apply_art() -> void:
	_build_theme()
	Kit.apply_art(self)
	home.refresh()
