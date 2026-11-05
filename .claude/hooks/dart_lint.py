#!/usr/bin/env python3
"""PostToolUse hook: formata e analisa o arquivo .dart que acabou de ser editado.

Roda `dart format <arquivo>` e `dart analyze <arquivo>`. Se o analyzer achar
algo, sai com código 2 e manda a saída no stderr, para o Claude corrigir na
hora. Arquivo que não é .dart, ou fora do projeto, é ignorado. Usa só a
biblioteca padrão; no Windows o `dart` é um .bat, achado pelo `shutil.which`.
"""

import json
import os
import shutil
import subprocess
import sys


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return 0

    path = (payload.get("tool_input") or {}).get("file_path") or ""
    if not path.endswith(".dart"):
        return 0

    # Windows não diferencia maiúsculas em caminhos (C:\ e c:\): normcase nos dois.
    project_dir = os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()
    project = os.path.realpath(project_dir)
    real = os.path.realpath(path)
    inside = os.path.normcase(real).startswith(os.path.normcase(project) + os.sep)
    if not inside or not os.path.isfile(real):
        return 0

    dart = shutil.which("dart")
    if dart is None:
        print("hook dart_lint: comando `dart` não encontrado no PATH.", file=sys.stderr)
        return 0

    def run(*args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [dart, *args],
            cwd=project,
            check=False,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=50,
        )

    try:
        run("format", real)
        result = run("analyze", real)
    except (OSError, subprocess.TimeoutExpired) as exc:
        print(f"hook dart_lint: falhou ao rodar o dart ({exc}).", file=sys.stderr)
        return 0

    output = (result.stdout + result.stderr).strip()
    has_issues = "issue" in output and "No issues found" not in output
    if result.returncode != 0 or has_issues:
        lines = output.splitlines()[-30:]
        print("dart analyze encontrou problemas:\n" + "\n".join(lines), file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
