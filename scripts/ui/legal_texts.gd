extends RefCounted
## Textos da tela "Sobre o jogo": privacidade e licenças. A política publicada na página do estúdio
## (docs/loja/politica_privacidade.html) precisa dizer o mesmo que PRIVACY.

const STUDIO := "GameDev.M Game Development Studio"
const PRIVACY_DATE := "31/12/2026"

const PRIVACY := """Caramelo e os Lendários é um jogo do estúdio %s.

O jogo não pede cadastro, não usa a internet, não mostra anúncios, não faz cobranças e não envia nenhum dado seu para o estúdio nem para outras empresas.

O que fica no seu celular
Seu progresso (fases, estrelas, moedas, guardiões e Desafio do Dia) e suas configurações ficam guardados só no aparelho.

Cópia de segurança do Android
Se o backup do Android estiver ligado no seu celular, o próprio Android pode guardar uma cópia do progresso na sua conta Google, para você não perder tudo ao trocar de aparelho. O estúdio não tem acesso a essa cópia. Você liga ou desliga isso nas configurações do Android.

Compartilhar o Desafio do Dia
O resultado só sai do jogo quando você toca em Compartilhar e escolhe para onde mandar. O texto tem o número do desafio, as estrelas e o desenho do tabuleiro, sem nenhum dado pessoal.

Vibração
É a única permissão usada, e dá para desligar em Configurações.

Crianças
O jogo pode ser jogado por crianças e não coleta dados de ninguém, de nenhuma idade.

Como apagar tudo
Desinstale o jogo ou limpe os dados dele nas configurações do Android.

Contato
Use o e-mail de contato que aparece na página do jogo na Google Play.

Se o jogo passar a ter anúncios, compras ou conta, este texto muda antes, e a versão nova avisa.

Atualizado em %s.""" % [STUDIO, PRIVACY_DATE]

const FONT_LICENSES := [
	["Fonte Baloo 2 (SIL Open Font License 1.1)", "res://assets/fonts/OFL-Baloo2.txt"],
	["Fonte Nunito (SIL Open Font License 1.1)", "res://assets/fonts/OFL-Nunito.txt"],
	["Fonte DejaVu Sans", "res://assets/fonts/LICENSE-DejaVu.txt"],
]


static func licenses() -> String:
	var out := "Este jogo usa o Godot Engine, distribuído com a licença abaixo.\n\n" + Engine.get_license_text()
	for row in FONT_LICENSES:
		out += "\n\n" + "—".repeat(12) + "\n" + str(row[0]) + "\n\n"
		out += FileAccess.get_file_as_string(str(row[1]))
	out += "\n\n" + "—".repeat(12) + "\nComponentes de terceiros do Godot Engine\n"
	for item: Dictionary in Engine.get_copyright_info():
		out += "\n" + str(item["name"]) + "\n"
		for part: Dictionary in item["parts"]:
			for owner in part["copyright"]:
				out += "  © " + str(owner) + "\n"
			out += "  Licença: " + str(part["license"]) + "\n"
	var texts := Engine.get_license_info()
	for id in texts:
		out += "\n\n" + str(id) + "\n\n" + str(texts[id])
	return out
