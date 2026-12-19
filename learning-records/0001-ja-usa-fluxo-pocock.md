# Já usa o fluxo Matt Pocock no Claude Code; o novo é a orquestração no Orca

O aluno já tem as skills do Matt instaladas e customizadas: um `prd-reviewer` em português como gate entre `/to-prd` e `/to-issues`, uma regra de DDL executado em banco descartável no `/to-issues` e o modo AFK no `/tdd`. Não é preciso ensinar o fluxo grill → PRD → issues → implement. O foco é traduzir esse fluxo para Run/Task/Dispatch e para os quatro papéis no Orca.

**Evidence:** declarou "gostaria de utilizar o fluxo de Matt Pocock nesta ferramenta"; customizações encontradas em `~/.claude/skills/` e `~/.claude/agents/prd-reviewer.md`.

**Implications:** as lições podem citar as skills pelo nome sem explicá-las. O ponto de atrito provável está nas costuras entre os dois mundos: perguntas locais vs `orchestration ask`, o `/review` embutido no `/implement` e o placement de worktree por issue.
