class_name PurchaseProvider
extends RefCounted
## Ponto de entrada da compra de guardião pago (PROGRESSAO §15.5). A loja fala com o jogo por
## uma implementação injetada (`main.purchase_provider`); esta base não vende nada.


func is_available() -> bool:
	return false


## `on_done(bool)`: true = compra concluída. A base não faz nada.
func purchase(_gid: String, _on_done: Callable) -> void:
	pass
