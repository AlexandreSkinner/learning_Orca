# Papel: Testador / integrador (merger) · modelo: Haiku

> Modelo de spec de Task. O coordenador substitui cada `{{...}}` e passa o texto em `worker-start --spec`.
> Ancorado no passo 5 do `/implement-spec` v1.3 (merger subagent). A worktree é criada pelo coordenador a partir da ponta de `{{INTEGRATION_BRANCH}}`.
> Revisado para o Orca 1.4.309 (2026-12-13): o coordenador grava este texto num arquivo e passa `--spec-file`. O seu entregável é a integração **avançada**; por isso, não avançar é `failed`, e isso bloqueia os merges e tickets que dependem de você no grafo.

**Target:** branch `{{TICKET_BRANCH}}` (ticket {{TICKET_ID}}) → branch de integração `{{INTEGRATION_BRANCH}}`.

**Change:**
1. Confirme que o seu HEAD é a ponta atual da integração: `git rev-parse HEAD` deve ser igual a `git rev-parse {{INTEGRATION_BRANCH}}`. Se não for, termine com `--outcome failed`.
2. Faça o merge: `git merge --no-ff {{TICKET_BRANCH}} -m "chore(integracao): merge do ticket {{TICKET_ID}}"`.
3. Rode a verificação: `{{CHECK_COMMAND}}`. Quando houver script DDL, ele precisa rodar num banco descartável.
4. Só se a verificação ficar verde, avance a integração, sempre por fast-forward: `git push . HEAD:refs/heads/{{INTEGRATION_BRANCH}}`.

**Constraints:**
- Não resolva conflitos e não edite arquivos para fazer a verificação passar. Em caso de conflito ou resultado vermelho, rode `git merge --abort` se houver merge em andamento e termine com `--outcome failed`, colando a saída relevante no corpo.
- Nunca use `--force` e nunca faça checkout de `{{INTEGRATION_BRANCH}}`. Se o push for recusado, termine com `failed`.
- Não faça push para o remoto, não abra PR e não comente no GitHub.

**Ownership:** só a sua worktree. A única escrita fora dela é o fast-forward da integração.

**Observable acceptance:** um `worker_done` cujo corpo traz **o hash novo da ponta de `{{INTEGRATION_BRANCH}}`**, o comando de verificação e a última linha da saída dele (`RESULTADO: VERDE`/`VERMELHO`).
- `--outcome succeeded` só quando o push de fast-forward foi aceito.
- `--outcome failed` em qualquer outro caso: HEAD fora da ponta, conflito, verificação vermelha ou push recusado. Aqui, `failed` é a resposta certa, porque o seu entregável (a integração avançada) não existe.
