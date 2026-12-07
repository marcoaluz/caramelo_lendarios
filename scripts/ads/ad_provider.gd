class_name AdProvider
extends RefCounted
## Ponto de entrada do anúncio com recompensa (PROGRESSAO §13.4). O app recebe uma
## implementação injetada (`main.ad_provider`); esta base não oferece anúncio nenhum.


func is_available() -> bool:
	return false


## `on_done(bool)`: true se o anúncio foi visto até o fim.
func show_rewarded(_on_done: Callable) -> void:
	pass
