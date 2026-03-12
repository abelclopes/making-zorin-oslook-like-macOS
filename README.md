# making-zorin-oslook-like-macOS

Scripts para deixar o Zorin OS com visual semelhante ao macOS, incluindo tema WhiteSur, extensoes do GNOME, ajustes de dock, teclado, tela de login LightDM e instalacao opcional de Zsh + Oh My Zsh.

## Scripts principais

- `zorin-to-macos.sh`: menu principal com instalacao completa ou parcial
- `keyboard-pc-to-mac.sh`: wrapper para abrir o mapeador de teclado em modo terminal

## Estrutura interna

- `lib/keyboard.sh`: concentra a logica de mapeamento de teclado em modo terminal
- `lib/theme.sh`: instala WhiteSur para sessao do usuario e tambem para a tela de login LightDM
- `keyboard-pc-to-mac.sh` apenas carrega essa biblioteca
- o menu principal de `zorin-to-macos.sh` tambem expõe essa opcao

## Como executar

```bash
chmod +x zorin-to-macos.sh
./zorin-to-macos.sh
```

## Tela de login estilo macOS

O menu principal agora inclui a opcao `Login screen only - LightDM`. Esse fluxo:

- instala `lightdm`, `lightdm-gtk-greeter` e `lightdm-gtk-greeter-settings`
- instala o WhiteSur em `/usr/share/themes` e `/usr/share/icons`
- faz backup de `/etc/lightdm/lightdm-gtk-greeter.conf` em `/etc/lightdm/lightdm-gtk-greeter.conf.bak`
- aplica tema, icones, cursor e fonte no greeter

Se quiser definir o fundo da tela de login, exporte `LOGIN_BACKGROUND` antes de executar:

```bash
export LOGIN_BACKGROUND="/usr/share/backgrounds/seu-wallpaper.jpg"
./zorin-to-macos.sh
```

Opcionalmente, voce pode trocar a fonte do greeter com `LOGIN_FONT_NAME`:

```bash
export LOGIN_FONT_NAME="SF Pro Display 11"
```

## Observacoes importantes

- O tema padrao do sistema funciona corretamente com o menu de Wi-Fi.
- Ao aplicar o tema dark do macOS, quase tudo pode funcionar bem, mas houve caso em que o menu de selecao de Wi-Fi sumia ao tentar escolher uma rede.
- Isso indica que o problema nao era o Wi-Fi em si, e sim a customizacao visual aplicada ao GNOME Shell.
- O ponto mais suspeito e a aplicacao do tema Shell em `org.gnome.shell.extensions.user-theme`.
- Outro possivel causador e a extensao `blur-my-shell`, que pode interferir em menus e popups do painel superior.

## Recomendacao

Para manter mais estabilidade:

- usar tema GTK, icones e cursor
- testar a tela de login com reboot apos alterar o LightDM
- evitar aplicar o tema do GNOME Shell por padrao
- considerar deixar `blur-my-shell` desativado por padrao

Se o menu de Wi-Fi ou outros menus do painel apresentarem comportamento estranho, volte temporariamente para o tema padrao para confirmar se a falha e visual.
