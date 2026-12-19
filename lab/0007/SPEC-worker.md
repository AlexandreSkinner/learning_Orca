Lição 0007: verificar se uma worktree nova do Indices_Financeiros sai do setup pronta para testes.

Target: a worktree em que você está. Ela foi criada para esta tarefa a partir da master.

Change: nenhuma. Esta tarefa só lê e roda a suíte.
1. Rode `git status --short` e guarde a saída.
2. Rode `venv/bin/python -m pytest tests/ -q` e guarde a última linha.
3. Rode `ls -a .claude` e diga se o arquivo `settings.local.json` existe.

Constraints:
- Não edite, crie nem apague arquivos.
- Não instale pacotes. Se o `venv/` não existir, não tente criá-lo: termine com `--outcome failed` e diga isso.
- Não faça commit nem push, não abra PR e não comente no GitHub.

Ownership: só leitura, nesta worktree.

Observable acceptance: um `worker_done` com `--outcome succeeded` cujo corpo traz, em linhas separadas:
- PYTEST: a última linha do pytest (por exemplo, `192 passed ... in 1.1s`)
- GIT STATUS: a saída do passo 1, ou `limpo` se vier vazia
- PERMISSOES: `settings.local.json presente` ou `ausente`
Uma suíte vermelha também é resultado: reporte como succeeded, com a linha vermelha.
