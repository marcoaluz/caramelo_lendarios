class_name PurchaseProvider
extends RefCounted
## Ponto de entrada da compra de guardião pago (PROGRESSAO §15.5). A loja fala com o jogo por
## uma implementação injetada (`main.purchase_provider`); esta base não vende nada.


func is_available() -> bool:
	return false


## `on_done(bool)`: true = compra concluída. A base não faz nada.
func purchase(_gid: String, _on_done: Callable) -> void:
	pass


## PROGRESSAO §15.8: `on_done(Array)` com os ids já comprados nesta conta da loja (reinstalou o
## jogo ou trocou de celular). A base não tem nenhum.
func restore(on_done: Callable) -> void:
	on_done.call([])


## Preço no texto e na moeda da loja; "" = usar Economy.PRICE_LABELS.
func price_label(_gid: String) -> String:
	return ""


## A tela diz "(compra de teste)". Só a implementação que cobra de verdade devolve false.
func is_test() -> bool:
	return true
