class_name PurchaseProvider
extends RefCounted
## Ponto de entrada da compra de guardião pago (PROGRESSAO §15.5). A loja fala com o jogo por
## uma implementação injetada (`main.purchase_provider`); esta base não vende nada.

## `on_late(id)`: compra que a loja confirmou fora de um `purchase` em andamento (Pix que caiu
## depois, jogo fechado no meio).
var on_late := Callable()
## A última compra ficou esperando o pagamento (Pix, boleto): chega depois por `on_late`.
var waiting := false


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


## O jogo entregou e salvou o produto: a loja já pode fechar a compra.
func confirm(_id: String) -> void:
	pass


## A tela diz "(compra de teste)". Só a implementação que cobra de verdade devolve false.
func is_test() -> bool:
	return true
