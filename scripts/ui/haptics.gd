extends RefCounted
## P54: vibração curta do aparelho nos acertos. Só interface; o ajuste "vibrar" desliga tudo.
## No PC e no headless `Input.vibrate_handheld` não faz nada.

## Duração (ms) por tipo de vibração; tipos fora da tabela não vibram.
const DURATIONS := {"bump": 30, "defeat": 45, "win": 100}

## Tipos que vibraram de verdade, em ordem (os testes leem e limpam).
static var spy_log: Array = []


## Vibra `kind` se `settings.vibrar` estiver ligado; devolve os ms (0 = não vibrou).
static func pulse(kind: String, settings: Object) -> int:
	if settings == null or not bool(settings.get("vibrar")) or not DURATIONS.has(kind):
		return 0
	var ms: int = DURATIONS[kind]
	Input.vibrate_handheld(ms)
	spy_log.append(kind)
	return ms
