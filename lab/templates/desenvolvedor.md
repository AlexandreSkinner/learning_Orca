# Papel: Desenvolvedor (implementer / fixer) · modelo: Sonnet

> Modelo de spec de Task. O coordenador substitui cada `{{...}}` e passa o texto em `worker-start --spec`.
> Ancorado no passo 4 do `/implement-spec` v1.3 e no contrato de Task do Orca.
> Revisado para o Orca 1.4.309 (2026-12-13): o coordenador grava este texto num arquivo e passa `--spec-file`; semântica nova de `succeeded`.

**Target:** ticket {{TICKET_ID}} da spec em `{{SPEC_PATH}}`. Leia só a spec e esse ticket. Se existir, leia também as notas de exploração em `{{NOTES_DIR}}`.

**Change:** implemente o ticket na sua worktree, na sua própria branch.
1. Confirme que a sua branch parte da ponta de `{{INTEGRATION_BRANCH}}`: `git merge-base --is-ancestor {{INTEGRATION_BRANCH}} HEAD`. Se não partir, **não corrija**: mande uma `escalation`.
2. Se o ticket tem comportamento testável, use `/tdd` nas seams da spec. Os critérios de aceite são o plano aprovado (modo AFK). Seam não confirmada ou ambiguidade → `orchestration ask` e termine o seu turno; o Orca acorda você com a resposta. Se o ticket for só de documentação, verifique cada critério de aceite à mão contra as fontes.
3. Faça commits pequenos, com mensagens em Conventional Commits e em português.
4. Antes do `worker_done`, faça merge da ponta atual de `{{INTEGRATION_BRANCH}}` na sua branch (`git merge {{INTEGRATION_BRANCH}}`). Se der conflito, mande uma `escalation` e não resolva por conta própria.

**Constraints:**
- Não rode `/review` nem `/implement`: o validador revisa uma vez, na integração.
- Não faça push, não abra PR e não comente no GitHub.
- Não edite fora de `{{ALLOWED_PATHS}}`.
- Nunca faça checkout de `{{INTEGRATION_BRANCH}}`.

**Ownership:** só a sua worktree e a sua branch.

**Observable acceptance:** cada critério de aceite do ticket verificado. Um `worker_done` com corpo de 3 frases citando **o nome da sua branch e o hash do último commit**, e `--files-modified` com os arquivos reais.
- `--outcome succeeded` quando você terminou o trabalho, **mesmo que algum critério não feche**: nesse caso, liste no corpo cada critério que falhou e por quê. O coordenador decide o que fazer.
- `--outcome failed` só quando você não conseguiu trabalhar (sem acesso ao repositório, branch na base errada, ferramenta ausente).
