# TW3 Remastered Setup

Presets de ReShade para The Witcher 3 Remastered e um instalador que coloca no lugar certo os mods que **você** baixou das páginas oficiais.

## [Baixar TW3-Remastered-Setup-1.0.0.exe](https://github.com/IRANSCORDI2112/TW3-Remastered-Setup/releases/latest/download/TW3-Remastered-Setup-1.0.0.exe)

**Este pacote não contém mods de terceiros nem o ReShade.** Os links oficiais estão em [MODS.md](MODS.md).

## O que vem incluído

- **FrioTW3**: tons frios
- **SuaveTW3**: cores suaves
- **SkyrimTW3**: tons inspirados em Skyrim

## Como instalar

1. Instale o [ReShade](https://reshade.me) no jogo (DirectX 12), na versão com suporte a add-ons.
2. Baixe os mods que quiser em [MODS.md](MODS.md) e deixe os arquivos `.zip`, `.7z` ou `.rar` em uma pasta só para eles. Não precisa extrair.
3. Feche o jogo, execute o instalador, confira a pasta do jogo e escolha entre instalar só os presets ou também os mods baixados.
4. Leia o relatório no final. Ele mostra o que foi instalado, o que precisa ser instalado manualmente e o que falta.
5. Abra o jogo em DirectX 12, abra o menu do ReShade e escolha um dos presets.

## Observações

- Requer Windows 10 ou 11 de 64 bits. A configuração original usa o jogo na versão 5.02.
- O instalador não tem assinatura digital, então o Windows pode mostrar um aviso do SmartScreen.
- O que for substituído é guardado em `_TW3Setup\backup-<data>`, na pasta do jogo.
- Alguns mods oferecem variantes ou exigem ajustes. Siga a página de cada um. Conflitos de script precisam ser resolvidos com uma ferramenta própria.
- A desinstalação remove só os presets. Para remover mods, apague as pastas listadas em `_TW3Setup\relatorio.txt`.
- Os presets foram feitos para SDR. Com HDR, as cores saem erradas.
- Projeto de fã, sem vínculo com a CD PROJEKT RED nem com os autores dos mods.

SHA-256 do instalador: `DAB99F4BDF60A73A7A428662EF8FCE03B51F440F7B8A6F15784BA9C76DFE21AB`
