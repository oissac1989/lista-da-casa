# 0001 — Desenvolvimento no Windows nativo, sem WSL

**Status:** aceita (2026-11-01)

## Contexto
O kit de projetos e a Videoteca são desenvolvidos no WSL (o Linux rodando dentro do Windows). A Lista da Casa é um app Android: o emulador do Android precisa de virtualização de hardware, e o celular por USB precisa do `adb` (a ponte de depuração do Android) enxergando a porta USB. No WSL, as duas coisas exigem gambiarras (repasse de USB com usbipd, emulador rodando no Windows e `adb` conectado pela rede). A máquina tem Windows 10 Home, Ryzen 5 5600G e 16 GB de RAM, com Git, Node e Python já instalados.

## Decisão
O projeto vive em `C:\Projetos\lista_da_casa` e tudo roda nativo no Windows: Flutter, Android Studio, emulador, `adb`, Firebase CLI e Claude Code (aberto pelo VS Code do Windows, sem o modo WSL). Os comandos do Claude Code passam pelo Git Bash.

Ajustes de compatibilidade (feitos na criação do projeto):
- `.gitattributes` com `* text=auto eol=lf`, para não misturar fim de linha CRLF e LF.
- `git config core.filemode false`, porque o NTFS não guarda permissão de execução.
- Hooks chamados como `python "<caminho>"` em vez de depender de `#!/usr/bin/env python3`, que no Windows cai no atalho da Microsoft Store.

Alternativa descartada: continuar no WSL com usbipd e `adb` pela rede. Mais peças para quebrar e emulador mais lento.

## Consequências
- Scripts e hooks precisam funcionar no Git Bash do Windows (caminhos com `/c/...`, `python` em vez de `python3`).
- Depois de instalar ferramentas que mexem no PATH, é preciso reiniciar o VS Code para o Claude Code enxergá-las.
- O kit continua no WSL; levá-lo para o Windows fica como pendência opcional (ver `ROADMAP.md`).
- O emulador em CPU AMD depende do recurso "Plataforma do Hipervisor do Windows" (WHPX) e da virtualização (SVM) ligada na BIOS.
