extends "res://scripts/ui/game_screen.gd"
## Só testes (tests/test_assinaturas.gd, P37): a tela Jogo de verdade com um relógio simulado.
## Toda espera da cadeia (`_step`, `_slide`, `defeat_fly`, `_roll_ball`) vira uma espera no
## relógio `now` (segundos de 1×: o `Engine.time_scale` só acelera o relógio real), e o teste
## avança o relógio com `advance()` / `run_all()` sem depender de quadros. Esperas em paralelo
## (duas corrotinas ao mesmo tempo) contam uma vez só, como no jogo.
## Contrato com o código: as esperas da resolução passam por estes quatro métodos (nenhum
## `create_timer` solto entre RESOLVER e `_show_result`); se a assinatura deles mudar, este
## arquivo precisa acompanhar.


class Wait:
	signal done


var now := 0.0
var steps: Array = []    # cada `_step` pedido: {t, scale, at}
var marks := {}          # "animate_end", "result" -> instante em `now`
var _queue: Array = []   # {at, seq, w}
var _seq := 0


func _wait(t: float) -> void:
	var w := Wait.new()
	_queue.append({"at": now + t, "seq": _seq, "w": w})
	_seq += 1
	await w.done


## Acorda a próxima espera; false se não há nenhuma.
func advance() -> bool:
	if _queue.is_empty():
		return false
	var best := 0
	for i in _queue.size():
		var a: Dictionary = _queue[i]
		var b: Dictionary = _queue[best]
		if float(a["at"]) < float(b["at"]) or (float(a["at"]) == float(b["at"]) and int(a["seq"]) < int(b["seq"])):
			best = i
	var it: Dictionary = _queue[best]
	_queue.remove_at(best)
	now = maxf(now, float(it["at"]))
	var w: Wait = it["w"]
	w.done.emit()
	return true


## Avança até `cond` valer (true) ou acabar a fila (false).
func advance_until(cond: Callable, limit := 100000) -> bool:
	for i in limit:
		if cond.call():
			return true
		if not advance():
			return bool(cond.call())
	return false


func run_all(limit := 100000) -> void:
	for i in limit:
		if not advance():
			return


func _step(t: float) -> void:
	if skipping:
		return
	steps.append({"t": t, "scale": Engine.time_scale, "at": now})
	await _wait(t)


func _slide(e: Dictionary, from: Vector2, to: Vector2) -> void:
	if skipping:
		e["vis"] = to
		return
	e["vis"] = from
	await _wait(0.14)
	e["vis"] = to


func defeat_fly(e: Dictionary) -> void:
	if skipping or instant:
		e["alpha"] = 0.0
		return
	await _wait(0.5)
	e["alpha"] = 0.0
	e["rot"] = 0.0


func _roll_ball(_start: Vector2i, cells: Array) -> void:
	if skipping:
		return
	for c in cells:
		if skipping:
			break
		await _wait(0.07)


func _animate(events: Array) -> void:
	await super(events)
	marks["animate_end"] = now


## Sem som e sem o timer real entre as estrelas (ficaria pendurado depois do teste).
func _play_result_sounds(_win: bool, _stars: int) -> void:
	pass


func _show_result(result: Dictionary, s: int) -> void:
	marks["result"] = now
	super(result, s)
