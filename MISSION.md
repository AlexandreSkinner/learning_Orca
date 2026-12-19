# Mission: Orquestração com Orca usando o fluxo Matt Pocock (v1.3)

## Why
Rodar a metade de trás do fluxo do Matt Pocock v1.3 (`/implement-spec` → `/pr` → `/retro`) como um time de agentes supervisionado no Orca. O coordenador despacha desenvolvedores, testador/integrador e validador a partir dos tickets do `/to-tickets`, em vez de eu abrir e acompanhar cada sessão manualmente ou depender de subagentes invisíveis.

## Success looks like
- A partir de uma spec e dos tickets dela, monto a Run, as Tasks com `--deps` e as ondas da frontier sem consultar a referência.
- Tenho specs reutilizáveis para os quatro papéis (coordenador = orquestrador, desenvolvedor = implementer/fixer, testador = merger, validador = code-review), cada um com o modelo escolhido entre Opus, Sonnet e Haiku e confirmado em `launch.effective`.
- Conduzo uma Run real de ponta a ponta no Indices_Financeiros, terminando numa branch de integração revisada, com o PR escrito no formato do `/pr` v1.3 (Summary, Evidence, Merge Danger) e uma retrospectiva no espírito do `/retro`. Essas duas skills não estão instaladas, então os templates vêm de `.sources/pocock-v13/`.
- Depois do PR: um bot do Orca acompanha o PR (`watch-pr`) e, depois do merge na `master`, publica sozinho o build Windows do Indices_Financeiros (`C:\TM_EXECUTAVEL`), sem que eu aprove cada comando, e me informa a versão e o commit. (Acrescentado em 2026-12-18; ver LR-0005.)

## Constraints
- Orca roda no Windows; os repositórios ficam no WSL. O executável é `orca-ide`.
- Agentes: Claude Code, com modelos Opus, Sonnet e Haiku nos papéis.
- O v1.3 é a referência conceitual. A instalação atual (pré-v1.1, customizada: gate do `prd-reviewer`, regra de DDL, modo AFK do `tdd`) **fica como está**. Na prática, os workers usam `/to-issues`, `/tdd` e `/review` instalados, e o laboratório mantém o `CONTEXT.md`.
- Laboratório: Indices_Financeiros. Mudanças de código sempre numa branch nova a partir da master.
- Equilíbrio entre teoria e prática em cada lição.

## Out of scope
- SSH, servidores remotos e app mobile do Orca.
- Construir o loop determinístico (script/Sandcastle) antes de dominar o loop de agente no Orca.
