class_name FakeAdProvider
extends AdProvider
## Anúncio falso (PROGRESSAO §13.4): sem rede, sem SDK e sem plugin. Só existe no debug,
## onde "termina" na hora.

var debug: bool = false


func is_available() -> bool:
	return debug


func show_rewarded(on_done: Callable) -> void:
	if debug:
		on_done.call(true)
