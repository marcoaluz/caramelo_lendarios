extends RefCounted
## Moldura de reserva, desenhada em código para quem não tem arte (P47): madeira com a janela em
## arco vazada, placa do nome e pergaminho, nas mesmas posições dos textos da carta.

const CANVAS := Vector2i(640, 864)
const BODY := Rect2(134, 98, 372, 686)
const PLANK := Rect2(166, 492, 310, 62)
const PARCHMENT := Rect2(176, 566, 290, 196)

const OUTLINE := Color(0.20, 0.10, 0.04)
const WOOD := Color(0.45, 0.27, 0.13)
const WOOD_LIGHT := Color(0.66, 0.44, 0.22)
const PAPER := Color(0.90, 0.80, 0.60)

static var _cache := {}  # janela -> ImageTexture


static func texture(window: Rect2) -> ImageTexture:
	if _cache.has(window):
		return _cache[window]
	var image := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	_rounded(image, BODY.grow(5), 34.0, OUTLINE)
	_rounded(image, BODY, 30.0, WOOD)
	# Veios da madeira.
	for i in range(int(BODY.position.x) + 14, int(BODY.end.x) - 14, 22):
		image.fill_rect(Rect2i(i, int(BODY.position.y) + 20, 3, int(BODY.size.y) - 40), WOOD.darkened(0.18))
	_arch(image, window.grow(18), OUTLINE)
	_arch(image, window.grow(14), WOOD_LIGHT)
	_arch(image, window.grow(4), OUTLINE)
	_arch(image, window, Color(0, 0, 0, 0))
	_rounded(image, PLANK.grow(4), 18.0, OUTLINE)
	_rounded(image, PLANK, 15.0, WOOD_LIGHT)
	_rounded(image, PARCHMENT.grow(4), 22.0, OUTLINE)
	_rounded(image, PARCHMENT, 19.0, PAPER)
	image.generate_mipmaps()
	_cache[window] = ImageTexture.create_from_image(image)
	return _cache[window]


static func _rounded(image: Image, rect: Rect2, radius: float, color: Color) -> void:
	for row in int(rect.size.y):
		var edge := minf(row + 0.5, rect.size.y - row - 0.5)
		var inset := 0.0
		if edge < radius:
			inset = radius - sqrt(radius * radius - (radius - edge) * (radius - edge))
		_span(image, rect, row, inset, color)


## Retângulo com o topo em meia elipse.
static func _arch(image: Image, rect: Rect2, color: Color) -> void:
	var half := rect.size.x * 0.5
	var rise := half * 0.9
	for row in int(rect.size.y):
		var inset := 0.0
		if row < rise:
			var t := (rise - row - 0.5) / rise
			inset = half * (1.0 - sqrt(maxf(0.0, 1.0 - t * t)))
		_span(image, rect, row, inset, color)


static func _span(image: Image, rect: Rect2, row: int, inset: float, color: Color) -> void:
	var left := roundi(rect.position.x + inset)
	var width := roundi(rect.end.x - inset) - left
	if width > 0:
		image.fill_rect(Rect2i(left, int(rect.position.y) + row, width, 1), color)
