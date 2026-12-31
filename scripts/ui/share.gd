class_name Share
extends RefCounted
## Folha de compartilhar do Android (DESAFIO §3.4), pela ponte Java do próprio Godot: sem plugin,
## sem rede e sem permissão. O texto já foi copiado antes; aqui só se tenta abrir a folha.

const RUNTIME := "AndroidRuntime"


## true se a folha foi pedida ao sistema.
static func send(text: String) -> bool:
	if text == "" or not Engine.has_singleton(RUNTIME):
		return false
	var runtime := Engine.get_singleton(RUNTIME)
	var activity: Variant = runtime.call("getActivity")
	var intent_class: Variant = JavaClassWrapper.wrap("android.content.Intent")
	if activity == null or intent_class == null:
		return false
	var intent: Variant = intent_class.Intent()
	if intent == null:
		return false
	intent.setAction("android.intent.action.SEND")
	intent.putExtra("android.intent.extra.TEXT", text)
	intent.setType("text/plain")
	activity.startActivity(intent_class.createChooser(intent, "Compartilhar"))
	return JavaClassWrapper.get_exception() == null
