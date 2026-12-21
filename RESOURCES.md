# Orca + Matt Pocock Resources

## Knowledge

- Guia de orquestração embutido no binário: `orca skills get orchestration` (cópias em `.sources/`: 1.4.237 e `orchestration-kernel-1.4.240.md`)
  Fonte primária, sempre na mesma versão do executável. Use para: Run/Task/Dispatch, loop do coordenador, obrigações do worker, regras de segurança. Referências: `--reference references/<nome>.md` (coordinator-loop, worker-contract, messaging-and-gates, placement-and-remote, recovery-and-cleanup, low-level-topology, legacy-contract-migration).
- Guia da CLI embutido: `orca-ide skills get orca-cli` (cópia em `.sources/orca-cli-guide.md`). Também `orca-ide <substantivo> [<verbo>] --help`.
  Fonte primária para worktrees, terminais, repos e seletores. Use para: a lição 0003 e qualquer comando fora da orquestração.
- [Orca: repositório (stablyai/orca)](https://github.com/stablyai/orca)
  Visão geral do produto, worktrees paralelos, CLI e agentes suportados. Use para: recursos do app e changelog.
- [Orca: docs da CLI · Orchestration](https://www.onorca.dev/docs/cli/orchestration)
  Página oficial da orquestração: modelo Run/Task/Dispatch e o aviso de que `run`, `run-stop`, `coordinator-start` e `coordinator-stop` foram aposentados (sem efeito). Use para: lição 0004.
- Stub da skill: `~/.claude/skills/orchestration/SKILL.md` ([upstream](https://github.com/stablyai/orca/blob/main/skills/orchestration/SKILL.md)). Use para: o que a skill faz antes de carregar o guia (gatilho, escolha do executável).
- [Orca: docs da CLI](https://www.onorca.dev/docs/cli/overview) · [Worktrees](https://www.onorca.dev/docs/model/worktrees)
  Use para: comandos fora da orquestração (worktree, terminal, browser).
- [mattpocock/skills (upstream, v1.3.2)](https://github.com/mattpocock/skills) · cópias de SKILL.md em `.sources/pocock-v13/` (v1.3.1) e `.sources/pocock-v132/` (v1.3.2, 2026-12-19) · [release v1.3.2](https://github.com/mattpocock/skills/releases/tag/v1.3.2)
  Fonte primária do fluxo atual. Principal: `engineering/implement-spec/SKILL.md` (o coordenador do Matt: grafo de tarefas, frontier, implementer/merger/code-review/fixer). Também `ask-matt`, `to-spec`, `to-tickets`, `tdd`, `code-review`, `pr`, `retro`.
- [Changelog v1.3: implement-spec, pr, retro e GLOSSARY.md (AI Hero)](https://www.aihero.dev/skills-changelog-v13-implement-spec-pr-retro-and-glossary-md)
  Explica os três loops (manual, determinístico, agente), os limites conhecidos do `/implement-spec` e a renomeação de CONTEXT.md para GLOSSARY.md. Use para: o *porquê* das mudanças.
- [CHANGELOG.md do repositório](https://github.com/mattpocock/skills/blob/main/CHANGELOG.md)
  Lista de renomeações e remoções de v1.0 a v1.3.1.
- Skills instaladas localmente: `~/.claude/skills/` (anteriores ao v1.1, customizadas)
  Use só para saber o que o aluno tem hoje e quais customizações precisam ser portadas (gate do prd-reviewer em `to-prd`, regra de DDL em `to-issues`, modo AFK em `tdd`).

- [Orca docs: Bots quickstart](https://orca.dev/docs/bots) · [Bot security](https://orca.dev/docs/bots/security) · [Bot connectors](https://orca.dev/docs/bots/connectors)
  Fonte oficial para o usuário: criar bot, Home Chat, Who can ask, permissões, conectores, Orca Cloud, limites (Windows, PC ligado). Use para: lição 0006 e futuras de conectores/automações. Obs.: onorca.dev agora redireciona para orca.dev (2026-12).
- Guia embutido, referências de bots (1.4.309): `orca-ide skills get orca-cli --reference bots|automations|slack-cards|composio|google-setup|bot-import` (cópias em `.sources/orca-1.4.309/`).
  Escrito *para o bot* (regras de identidade, comandos `bot reply`, `slack`, `automations watch-pr`, eventos do GitHub). Use para: o que o bot faz por dentro.
- [Release v1.4.265: Introducing Orca Bots (Beta)](https://github.com/stablyai/orca/releases/tag/v1.4.265)
  Data e status beta do recurso. Use para: contexto histórico.

- Guia embutido 1.4.314: `orca skills get orca-cli --reference automations` (seção *Bot automations and events*: `watch-pr`, eventos `github.*`, prompt de 2 tentativas), `orca automations watch-pr --help`, `orca automations trigger-options --source github --json` (campo `guide`). Cópias em `.sources/orca-1.4.314/`.
  Única fonte completa do `watch-pr` (a página orca.dev/docs/bots/automations dá 404). Use para: lição 0008.

- [Orca docs: orca.yaml](https://orca.dev/docs/model/orca-yaml) · [Settings](https://orca.dev/docs/settings) · [Supported agents](https://orca.dev/docs/agents/supported) · [WSL hosts](https://orca.dev/docs/wsl-hosts)
  Setup/archive de worktree (orca.yaml × hook local, `setupAgentStartupPolicy`), Agent Permissions (Manual/Auto/Yolo). Use para: lição 0007 e o futuro orca.yaml por PR.
- [Claude Code docs: Settings](https://code.claude.com/docs/en/settings) · [Permissions](https://code.claude.com/docs/en/permissions) · [Permission modes](https://code.claude.com/docs/en/permission-modes)
  Escopos de settings, sintaxe de regras, confiança na pasta, "Deny rules block in every mode". Use para: permissões de workers.

## Wisdom (Communities)

- [Discord do Orca](https://discord.gg/fzjDKHxv8Q)
  Comunidade oficial do Orca (link do site). Use para: dúvidas de orquestração, bugs de WSL/Windows, setups de time de agentes.
- [Issues do stablyai/orca](https://github.com/stablyai/orca/issues)
  Use para: reportar comportamentos inesperados da CLI.

## Gaps

- Não há documentação pública (no site) da orquestração supervisionada. A fonte é o guia do binário.
- Falta um exemplo oficial de time multipapel (dev/teste/validação) no Orca. O site traz só depoimentos de usuários.
- Bots no WSL: a doc não diz se a pasta do bot pode ficar no WSL nem como o `gh` do bot enxerga os repositórios do WSL. Confirmar na prática (lição 0006, passo 4).
- Integração Orca Windows ↔ repositórios no WSL: falta confirmar como o CLI é exposto em sessões WSL (`ORCA_CLI_COMMAND`).
- Guia embutido 1.4.317 (2026-12-21): cópias em `.sources/orca-1.4.317/` (guias, `help.txt` com o `--help` de 33 comandos, `trigger-options-github.json`). Para comparar versões: `diff -r .sources/orca-1.4.314 .sources/orca-1.4.317`.
- [Releases do Orca](https://github.com/stablyai/orca/releases) e os PRs citados nelas
  Fonte primária do que mudou por versão; a descrição do PR diz o antes e o depois. Use para: revisar as lições a cada atualização. Lidas: 1.4.315 a 1.4.317. Retenção de Runs: [PR #43322](https://github.com/stablyai/orca/pull/43322).
