# Política para skills, plugins e MCP de terceiros

Skill, plugin e servidor MCP são **código e instruções de terceiros rodando com as permissões do agente**: uma linha de Markdown pode induzir o agente a ler segredos ou executar comandos (injeção de prompt), e um script ou `npx` roda com o seu usuário. Pesquisas citadas pela Snyk (2026) indicam que uma fração relevante das skills públicas tem problemas; trate números de artigo como indicativos, não como medição própria. Princípio: **confie, mas verifique — e fixe a versão que verificou.**

## Antes de instalar (todos os itens)
1. Rodar `/vetar-skill <repo> [caminho]` e guardar o parecer.
2. Ler `SKILL.md` e **todos** os arquivos que acompanham (scripts, hooks, `.mcp.json`, `package.json`).
3. Conferir `allowed-tools`: `Bash` amplo, `Edit`/`Write` e MCP de navegador pedem justificativa; cortar o que não for necessário.
4. **Recusar ou fixar** o que muda sem você saber: conteúdo buscado em tempo de execução de URL móvel (`/main/`, `latest`) e `npx -y pacote@latest` / `uvx` / `pip install` sem versão. Fixar = commit SHA para conteúdo e versão exata + lockfile para pacote.
5. Origem: organização conhecida e mantida > mantenedor pequeno; licença clara; último push recente; repositório não arquivado. Estrelas não são auditoria.
6. Se houver script ou MCP: passar o `security-auditor` sobre o código antes de instalar.
7. Registrar em `docs/skills-instaladas.md`: origem, commit, SHA-256 do `SKILL.md`, data, quem revisou, permissões concedidas.

## Ao instalar
- **No projeto** (`.claude/skills/`, versionado), copiando a pasta **do commit fixado**; nunca `git clone` direto dentro de `.claude/` nem instalação automática por marketplace sem fixar versão.
- **Global** (`~/.claude/skills/`) só depois de a skill provar valor em um projeto, e só as de uso amplo.
- Nunca com credenciais reais no ambiente da sessão; testar primeiro em projeto descartável.
- Não aprovar servidores MCP de projeto automaticamente (`enableAllProjectMcpServers: false`).

## Depois
- Atualizar é **uma revisão nova** (repetir o fluxo com o commit novo), não um `git pull`.
- Rever o registro a cada trimestre: remover o que não usa, reverificar o que mudou.
- Skill que se comportar de modo inesperado (pedir segredo, tentar acessar a rede, ignorar regras do projeto): parar, remover e registrar.

## Alternativa preferida
Muitas vezes o melhor uso é **absorver o conhecimento**: ler a skill, copiar as regras úteis para `.claude/rules/` e `docs/` do projeto, com texto próprio e compatível com a stack, e não instalar nada.
