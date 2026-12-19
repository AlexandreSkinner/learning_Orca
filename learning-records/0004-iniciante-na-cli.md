# Usa o Orca só pela IDE; a CLI precisava de uma lição própria

Em 2026-10-24, antes de rodar o ensaio 0003, o aluno disse que é iniciante no Orca e só usa a IDE. Os comandos `orca-ide orchestration run-list`, `worker-list` e `worktree ps` da 0003 não tinham sido explicados. As lições 0002 e 0003 supunham uma fluência de CLI que ele não tem. Nasceu a lição 0004 (CLI do Orca, só leitura), inserida antes do ensaio.

**Evidence:** "Sou iniciante na ferramenta Orca e utilizo a IDE da ferramenta apenas". Ele conduziu a 0002 copiando comandos, sem ler as saídas por conta própria.

**Implications:**
- Ensinar cada comando novo ancorado no que ele já vê na IDE (projeto = repo, card = worktree, aba = terminal) e mostrar o que não tem tela (Run, Dispatch).
- Usar saídas reais do ambiente dele, e não exemplos inventados. Na 0004 entraram o `run-list` e o `worker-list` da Run 0002.
- Achado ao preparar a 0004: `repo list` mostra o setup do Indices_Financeiros como `npm install` com `run-by-default`, o que contradiz a nota de que o campo estava vazio. Pedi ao aluno que confira no passo 3 da prática.
- Sem `jq` no WSL: não usar filtros jq nas lições sem antes instalá-lo.
