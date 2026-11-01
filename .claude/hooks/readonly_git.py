#!/usr/bin/env python3
"""PreToolUse hook: só deixa o Bash rodar comandos git de leitura.

Usado pelo subagente `code-reviewer` (frontmatter `hooks`). Bloqueia (exit 2,
motivo no stderr) tudo que não for um único `git <subcomando permitido> ...`:
sem pipes, redirecionamentos, `&&`/`;`, substituição de comando nem opções que
escrevem arquivos ou executam programas externos. Aceita `git -C <pasta>` só
para as pastas listadas em ALLOWED_REPOS (vazio por padrão: use pathspec).
"""

import json
import shlex
import sys

ALLOWED_SUBCOMMANDS = {"diff", "log", "show", "status", "blame", "ls-files"}
ALLOWED_REPOS: set[str] = set()  # ex.: {"api", "web"} se o projeto tiver subpastas com git -C
# Opções que escrevem em disco, chamam programas configurados no repositório
# ou (--no-index) comparam arquivos quaisquer do disco, como o .env.
FORBIDDEN_OPTION_PREFIXES = (
    "--output",
    "--ext-diff",
    "--textconv",
    "--exec",
    "--no-index",
)
SHELL_METACHARS = set(";&|<>`$(){}\n\\")


def points_outside_repo(token: str) -> bool:
    """Caminho absoluto, ``~`` ou que sobe com ``..``.

    Necessário além do ``--no-index``: ``git diff <a> <b>`` com um caminho
    fora da working tree vira ``--no-index`` sozinho. Intervalos de revisão
    (``main..HEAD``) continuam permitidos.
    """
    path = token.split("=", 1)[1] if token.startswith("-") and "=" in token else token
    return (
        path.startswith(("/", "~"))
        or path == ".."
        or path.startswith("../")
        or "/../" in path
        or path.endswith("/..")
    )


def deny(reason: str) -> None:
    print(f"Bloqueado pelo hook do code-reviewer: {reason}", file=sys.stderr)
    sys.exit(2)


def main() -> None:
    payload = json.load(sys.stdin)
    command = payload.get("tool_input", {}).get("command", "")

    if any(char in SHELL_METACHARS for char in command):
        deny("use um único comando git, sem pipes, redirecionamentos ou encadeamento.")
    try:
        tokens = shlex.split(command)
    except ValueError:
        deny("comando malformado.")
    if len(tokens) < 2 or tokens[0] != "git":
        deny("só comandos `git` de leitura são permitidos.")
    if tokens[1] == "-C":
        if len(tokens) < 4 or tokens[2].rstrip("/") not in ALLOWED_REPOS:
            deny(f"`-C` só aceita: {', '.join(sorted(ALLOWED_REPOS))}.")
        tokens = ["git", *tokens[3:]]
    if tokens[1] not in ALLOWED_SUBCOMMANDS:
        deny(f"subcomandos permitidos: {', '.join(sorted(ALLOWED_SUBCOMMANDS))}.")
    for token in tokens[2:]:
        if token.startswith(FORBIDDEN_OPTION_PREFIXES):
            deny(f"opção não permitida: {token}.")
        if points_outside_repo(token):
            deny(f"caminho fora do repositório não permitido: {token}.")
    sys.exit(0)


if __name__ == "__main__":
    main()
