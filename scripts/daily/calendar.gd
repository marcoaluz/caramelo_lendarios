extends RefCounted
## Calendário puro para o Desafio do Dia (P18). Só aritmética de inteiros: sem `Time`,
## sem fuso, sem relógio. A data entra sempre como texto "AAAA-MM-DD" (calendário
## gregoriano proléptico). Usado por tools/generate_daily.gd e LevelLoader.load_daily;
## scripts/daily/daily.gd pode usar o mesmo (sequência de dias, número do desafio).

## Dia 1 do Desafio: `n` = dias desde EPOCH + 1.
const EPOCH := "2027-01-01"
## Nomes curtos por dia da semana ISO (1 = segunda ... 7 = domingo).
const WEEKDAY_NAMES := ["", "seg", "ter", "qua", "qui", "sex", "sáb", "dom"]


static func is_leap(y: int) -> bool:
	return (y % 4 == 0 and y % 100 != 0) or y % 400 == 0


static func days_in_month(y: int, m: int) -> int:
	if m == 2:
		return 29 if is_leap(y) else 28
	return 30 if m in [4, 6, 9, 11] else 31


## "AAAA-MM-DD" -> [a, m, d]; [] se o texto não é uma data válida (formato estrito).
static func parse(date_str: String) -> Array:
	if date_str.length() != 10 or date_str[4] != "-" or date_str[7] != "-":
		return []
	var ys := date_str.substr(0, 4)
	var ms := date_str.substr(5, 2)
	var ds := date_str.substr(8, 2)
	for part in [ys, ms, ds]:
		for ch in String(part):
			if not ch in "0123456789":
				return []
	var y := int(ys)
	var m := int(ms)
	var d := int(ds)
	if y < 1 or m < 1 or m > 12 or d < 1 or d > days_in_month(y, m):
		return []
	return [y, m, d]


static func is_valid(date_str: String) -> bool:
	return not parse(date_str).is_empty()


static func format(y: int, m: int, d: int) -> String:
	return "%04d-%02d-%02d" % [y, m, d]


## Seed do dia: AAAAMMDD como inteiro (ex.: 20270101). -1 se a data é inválida.
static func seed_of(date_str: String) -> int:
	var p := parse(date_str)
	if p.is_empty():
		return -1
	return int(p[0]) * 10000 + int(p[1]) * 100 + int(p[2])


## Dias desde 1970-01-01 (algoritmo days_from_civil de H. Hinnant; inteiros, sem relógio).
static func to_days(date_str: String) -> int:
	var p := parse(date_str)
	assert(not p.is_empty(), "data inválida: " + date_str)
	var y: int = p[0]
	var m: int = p[1]
	var d: int = p[2]
	if m <= 2:
		y -= 1
	var era := (y if y >= 0 else y - 399) / 400
	var yoe := y - era * 400
	var mp := (m + 9) % 12  # março = 0
	var doy := (153 * mp + 2) / 5 + d - 1
	var doe := yoe * 365 + yoe / 4 - yoe / 100 + doy
	return era * 146097 + doe - 719468


## Inverso de to_days (civil_from_days de H. Hinnant).
static func from_days(z: int) -> String:
	z += 719468
	var era := (z if z >= 0 else z - 146096) / 146097
	var doe := z - era * 146097
	var yoe := (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
	var y := yoe + era * 400
	var doy := doe - (365 * yoe + yoe / 4 - yoe / 100)
	var mp := (5 * doy + 2) / 153
	var d := doy - (153 * mp + 2) / 5 + 1
	var m := mp + 3 if mp < 10 else mp - 9
	if m <= 2:
		y += 1
	return format(y, m, d)


static func add_days(date_str: String, k: int) -> String:
	return from_days(to_days(date_str) + k)


## Dia da semana ISO: 1 = segunda ... 7 = domingo (fórmula de Sakamoto).
static func weekday(date_str: String) -> int:
	var p := parse(date_str)
	assert(not p.is_empty(), "data inválida: " + date_str)
	var t := [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
	var y: int = p[0]
	var m: int = p[1]
	var d: int = p[2]
	if m < 3:
		y -= 1
	var s: int = (y + y / 4 - y / 100 + y / 400 + int(t[m - 1]) + d) % 7  # 0 = domingo
	return 7 if s == 0 else s


## Número do desafio: dias desde EPOCH + 1 (2027-01-01 = 1).
static func challenge_number(date_str: String) -> int:
	return to_days(date_str) - to_days(EPOCH) + 1
