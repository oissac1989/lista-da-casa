#!/usr/bin/env python3
"""Cria os usuários de teste e uma casa de teste no Emulator Suite (ADR 0003).

Uso, com o emulador rodando (`firebase emulators:start`):

    python tool/seed_emulador.py

A casa "casa-teste" tem o dono e o membro; "de fora" fica sem casa.

Só fala com o emulador local (localhost:9099 e :8085). Se o endereço não for local,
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
from datetime import datetime, timezone

HOST = os.environ.get("FIREBASE_AUTH_EMULATOR_HOST", "127.0.0.1:9099")
DB_HOST = os.environ.get("FIRESTORE_EMULATOR_HOST", "127.0.0.1:8085")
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


def is_local(address: str) -> bool:
    # Parser de URL em vez de cortar o texto: "127.0.0.1:9099@outro.site"
    # tem host "outro.site" e precisa ser recusado.
    try:
        host = urllib.parse.urlsplit(f"http://{address}").hostname
    except ValueError:
        return False
    return host in {"127.0.0.1", "localhost", "::1"}


def seed_house() -> None:
    """Grava a casa de teste com o token de administrador do emulador."""
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    text = lambda value: {"stringValue": value}
    when = {"timestampValue": now}
    members = [u for u in USERS if u["localId"] != "de-fora"]
    fields = {
        "nome": text("Casa de teste"),
        "donoUid": text("dono"),
        "membros": {"arrayValue": {"values": [text(u["localId"]) for u in members]}},
        "perfis": {"mapValue": {"fields": {
            u["localId"]: {"mapValue": {"fields": {
                "nome": text(u["displayName"]), "entrouEm": when}}}
            for u in members}}},
        "criadoEm": when,
    }
    req = urllib.request.Request(
        f"http://{DB_HOST}/v1/projects/{PROJECT}/databases/(default)"
        "/documents/households/casa-teste",
        data=json.dumps({"fields": fields}).encode(),
        headers={"Content-Type": "application/json", "Authorization": "Bearer owner"},
        method="PATCH",
    )
    with urllib.request.urlopen(req, timeout=10):
        pass


def main() -> int:
    for address in (HOST, DB_HOST):
        if not is_local(address):
            print(f"Recusado: {address} não é o emulador local.", file=sys.stderr)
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
    try:
        seed_house()
    except urllib.error.URLError as err:
        print(f"Não deu para criar a casa no emulador em {DB_HOST}: {err}",
              file=sys.stderr)
        return 1
    print("casa de teste pronta: dono e membro")
    return 0


if __name__ == "__main__":
    sys.exit(main())
