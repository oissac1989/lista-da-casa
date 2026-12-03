#!/usr/bin/env python3
"""Cria os usuários de teste no Auth do Emulator Suite (ADR 0003).

Uso, com o emulador rodando (`firebase emulators:start`):

    python tool/seed_emulador.py

Só fala com o emulador local (localhost:9099). Se o endereço não for local,
o script para: nunca cria usuário em projeto de verdade. Rodar de novo é
seguro: quem já existe é atualizado, não duplicado.

Os mesmos e-mails e a senha estão em `lib/application/auth/auth_repository.dart`
(enum TestUser) e em `lib/infrastructure/auth/firebase_auth_repository.dart`.
"""

import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request

HOST = os.environ.get("FIREBASE_AUTH_EMULATOR_HOST", "127.0.0.1:9099")
PROJECT = os.environ.get("GCLOUD_PROJECT", "lista-da-casa-dev")
PASSWORD = "senha-de-teste-do-emulador"  # vale só no emulador

# uid fixo: os testes de Security Rules (fase 3) usam os mesmos ids.
USERS = [
    {"localId": "dono", "email": "dono@lista-da-casa.test", "displayName": "Dono da casa"},
    {"localId": "membro", "email": "membro@lista-da-casa.test", "displayName": "Membro da casa"},
    {"localId": "de-fora", "email": "de-fora@lista-da-casa.test", "displayName": "Pessoa de fora"},
]


def call(path: str, body: dict) -> dict:
    req = urllib.request.Request(
        f"http://{HOST}/identitytoolkit.googleapis.com/v1/{path}",
        data=json.dumps(body).encode(),
        # "owner" é o token de administrador que só o emulador aceita.
        headers={"Content-Type": "application/json", "Authorization": "Bearer owner"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=10) as resp:
        return json.loads(resp.read() or b"{}")


def main() -> int:
    # Parser de URL em vez de cortar o texto: "127.0.0.1:9099@outro.site"
    # tem host "outro.site" e precisa ser recusado.
    try:
        host = urllib.parse.urlsplit(f"http://{HOST}").hostname
    except ValueError:
        host = None
    if host not in {"127.0.0.1", "localhost", "::1"}:
        print(f"Recusado: {HOST} não é o emulador local.", file=sys.stderr)
        return 1

    for user in USERS:
        payload = {**user, "password": PASSWORD, "emailVerified": True}
        try:
            call(f"projects/{PROJECT}/accounts", payload)
            print(f"criado: {user['email']}")
        except urllib.error.HTTPError as err:
            detail = err.read().decode(errors="replace")
            if "DUPLICATE" not in detail and "EXISTS" not in detail:
                print(f"falhou {user['email']}: {detail}", file=sys.stderr)
                return 1
            try:
                call(f"projects/{PROJECT}/accounts:update", {**payload})
            except urllib.error.HTTPError as err2:
                detail2 = err2.read().decode(errors="replace")
                print(f"falhou ao atualizar {user['email']}: {detail2}", file=sys.stderr)
                return 1
            print(f"atualizado: {user['email']}")
        except urllib.error.URLError as err:
            print(f"Emulador fora do ar em {HOST} ({err.reason}). "
                  "Rode `firebase emulators:start` antes.", file=sys.stderr)
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
