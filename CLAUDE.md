# CLAUDE.md

Orientações para o Claude Code neste projeto. Responda sempre em pt-BR.

## Projeto

**Lista da Casa**: Lista de compras compartilhada da casa, Android, offline

TODO: em 2–3 linhas, para quem é, onde roda e o que NÃO é objetivo. Decisões e motivos ficam em `docs/decisions/` (ADRs); quando uma decisão mudar, crie um ADR novo em vez de reescrever o antigo.

## Stack e comandos

TODO: stack, versão do runtime e os comandos de `check`, `test`, `build` e `dev`.

## Princípios

- TODO: 3–6 princípios do projeto (ex.: leveza, segurança, acessibilidade, o que nunca fazer).
- **Segurança**: segredos só em `.env` (negado ao agente em `.claude/settings.json`); toda rota/ação nova declara quem pode usá-la; nenhuma credencial real em instância de teste.
- **Código de terceiros no agente** (skills, plugins, MCP): só depois da `/vetar-skill` e registrado em `docs/skills-instaladas.md`; política em `docs/politica-skills-de-terceiros.md`.

## Validação, pelo tamanho da mudança

- **Trivial**: só o lint/formatador.
- **Média** (poucos arquivos, sem fluxo, tela ou migração nova): skill `/verify`.
- **Grande** (domínio, rotas, telas, migrações): subagente `agent-qa` com um resumo curto (o que mudou e por quê, arquivos, fluxos, riscos); corrija o que ele reportar e rode de novo até APROVADO. Depois, para telas, `agent-ux`.
- `code-reviewer` (somente leitura) antes do commit de mudança relevante; `security-auditor` ao mexer em autenticação, upload, ações de arquivo, rotas ou comandos de sistema, e antes de expor na rede.
- O navegador (Playwright) é compartilhado: `agent-qa` e `agent-ux` rodam **um de cada vez**.

## Git

- Uma funcionalidade = um branch criado a partir da `main`; merge só com confirmação.
- Commits em pt-BR, título no presente ("Adiciona…", "Corrige…"). Nunca `--force` nem `--no-verify`.
- `.env` e credenciais nunca vão para o git (conferir o `.gitignore`).
