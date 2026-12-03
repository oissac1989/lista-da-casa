#!/usr/bin/env python3
"""PreToolUse hook do subagente `agent-ux`: git de leitura e poucos comandos adb.

O adb só vale para emulador (`-s emulator-NNNN`), nunca para o celular de
alguém: capturar a tela, ler a árvore de elementos, tocar/digitar e trocar
tema ou tamanho da fonte. Instalar, apagar e limpar dados ficam bloqueados
(exit 2). Caminhos do aparelho usam `//sdcard/` para o Git Bash não os
converter em caminho do Windows.
"""

import io
import json
import re
import shlex
import sys

sys.dont_write_bytecode = True  # sem __pycache__ dentro de .claude/hooks
import readonly_git

DEVICE_FILE = r"//sdcard/ux-[\w-]+\.(png|xml)"
LOCAL_FILE = r"build/ux/[\w-]+\.(png|xml)"
ALLOWED_ADB = [
    rf"shell screencap -p {DEVICE_FILE}",
    rf"shell uiautomator dump {DEVICE_FILE}",
    rf"pull {DEVICE_FILE} {LOCAL_FILE}",
    r"shell input tap \d+ \d+",
    r"shell input swipe \d+ \d+ \d+ \d+( \d+)?",
    r"shell input keyevent [A-Z0-9_]+",
    r"shell input text [\w@.%-]+",
    r"shell settings put system font_scale (1\.0|1\.3|2\.0)",
    r"shell cmd uimode night (yes|no)",
]


def main() -> None:
    raw = sys.stdin.read()
    command = json.loads(raw).get("tool_input", {}).get("command", "")

    if not command.startswith("adb "):
        sys.stdin = io.StringIO(raw)
        readonly_git.main()  # encerra com 0 (permitido) ou 2 (bloqueado)

    if command == "adb devices":
        sys.exit(0)
    if not any(char in readonly_git.SHELL_METACHARS for char in command):
        # Sem metacaracteres nem aspas, separar por espaço é o que o shell faz.
        match = re.fullmatch(r"adb -s emulator-\d+ (.+)", " ".join(shlex.split(command)))
        if match and any(re.fullmatch(p, match[1], re.ASCII) for p in ALLOWED_ADB):
            sys.exit(0)
    print(
        "Bloqueado pelo hook do agent-ux: use `adb devices` ou "
        "`adb -s emulator-NNNN` com: " + " | ".join(ALLOWED_ADB),
        file=sys.stderr,
    )
    sys.exit(2)


if __name__ == "__main__":
    main()
