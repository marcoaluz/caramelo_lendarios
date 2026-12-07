class_name FakePurchaseProvider
extends PurchaseProvider
## Compra falsa (PROGRESSAO §15.5): sem dinheiro, sem rede, sem SDK e sem plugin. Só existe
## no debug, onde "conclui" na hora.

var debug: bool = false


func is_available() -> bool:
	return debug


func purchase(_gid: String, on_done: Callable) -> void:
	if debug:
		on_done.call(true)
