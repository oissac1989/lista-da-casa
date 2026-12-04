---
name: subir-git
description: Entrega o trabalho de Lista da Casa — valida, faz commit no branch, merge na main e push para o GitHub, com confirmação antes do merge e antes do push. Só roda quando o usuário digita /subir-git.
disable-model-invocation: true
---

# Subir para o Git — commit, merge e push

`$ARGUMENTS` (opcional) descreve a mudança; use na mensagem e no nome do branch.

**Pare e relate** quando um passo falhar. Nunca use `--force`, `--no-verify` (nem no `git push`), `git reset --hard`, e não apague branches.

## 1. Situação

```bash
git status -sb
git fetch origin
git log --oneline origin/main..main   # commits locais da main ainda não enviados
git log --oneline main..origin/main   # commits do remoto que faltam aqui
```

- Alterações soltas na `main`: proponha um nome de branch e crie com `git switch -c <nome>` (as alterações vão junto). Uma funcionalidade = um branch.
- `main` local e `origin/main` divergiram (as duas listas com commits): pare e explique.
- Só o remoto à frente: na `main`, `git pull --ff-only`.
- Nada para commitar, mas o branch tem commits fora da `main`: vá para o passo 4. Se só a `main` tem commits não enviados: passo 5.
- Nada em lugar nenhum: diga isso e encerre.

## 2. Validação

Siga a tabela "Validação, pelo tamanho da mudança" do `CLAUDE.md`, olhando `git diff` e os arquivos novos:

- Só docs: reler.
- Trivial: formatador.
- Média: skill `/verify`.
- Grande: subagente `agent-qa` até APROVADO; para telas, depois `agent-ux`.
- Antes de qualquer commit que não seja só de docs ou testes: `/verify`.
- Mudança relevante: `code-reviewer`. Login, Security Rules, Cloud Functions, upload ou comandos de sistema: `security-auditor`.

Reprovou: não faça commit.

Branch `fase-N-*`: confira versão nova no `pubspec.yaml`, `[x]` e pendências no `ROADMAP.md`. Mapa (`docs/mapa-do-codigo.md`) coerente com o diff.

## 3. Commit

- Adicione os arquivos pelo caminho (`git add <arquivos>`), sem `git add -A`. Arquivo que não faz parte da mudança fica de fora e é citado no relatório.
- Confira `git diff --cached --stat`. `.env`, `*.jks`, `*.keystore`, `key.properties` ou credencial no stage: pare.
- Mensagem em pt-BR, título no presente ("Adiciona…", "Corrige…"), com as linhas de atribuição que a sessão atual indicar. Passe por heredoc:

```bash
git commit -F - <<'EOF'
<título>

<o porquê, se não for óbvio>

<linhas de atribuição>
EOF
```

## 4. Merge (pede confirmação)

Pergunte com `AskUserQuestion`, informando branch, commits (`git log --oneline main..<branch>`) e resultado da validação. Sem "sim", pare aqui: o commit fica no branch.

```bash
git switch main
git pull --ff-only          # se a main local já estiver à frente, responde "Already up to date"
git merge --no-ff <branch> -m "Merge da <fase ou descrição>" -m "<linhas de atribuição>"
```

- Conflito: `git merge --abort` e relate os arquivos. Não resolva sem o usuário.
- A `main` tinha commits que o branch não tinha: rode `/verify` de novo após o merge (menos se for só docs). Falhou: não faça push e relate.

## 5. Push (pede confirmação)

O repositório é **público**. Antes de perguntar:

```bash
git log --oneline origin/main..main
git diff --stat origin/main..main
grep -n -i "antes do push" ROADMAP.md
```

Pergunte com `AskUserQuestion`, listando **todos** os commits que vão subir (inclusive os que já estavam na `main` antes desta entrega) e qualquer pendência do `ROADMAP.md` marcada para antes do push e ainda aberta.

```bash
git push origin main
git push -u origin <branch>   # só para branches fase-N-*
```

- Hook `pre-push` barrou (e-mail fora do noreply, gitleaks, termo pessoal): mostre a saída e pare.
- Push rejeitado porque o remoto avançou: pare e relate.

## 6. Conferência e relatório

```bash
git status -sb
git rev-parse main origin/main   # os dois hashes devem ser iguais
```

```
ENTREGA
validação <o que rodou e resultado>
commit <hash> <título> | merge <hash> | push OK (<n> commits) | parado em <passo>: <motivo>
pendências <lista ou "nenhuma">
```
