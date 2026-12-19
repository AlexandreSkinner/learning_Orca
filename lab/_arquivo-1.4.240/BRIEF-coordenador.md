# Brief do coordenador: Ensaio 0005

Você é o **coordenador** de uma Run supervisionada do Orca. O humano pediu para você **supervisionar e coordenar** um time de workers. Use a skill `orchestration`:

- Executável: `orca-ide`. Nunca use `orca` puro.
- Antes do primeiro comando, carregue `orca-ide skills get orchestration`.
- Antes de criar worktrees, carregue também `orca-ide skills get orchestration --reference references/placement-and-remote.md`.

## Objetivo

Implementar a spec `/home/skinner/projeto/Learning/Orca/lab/0005/SPEC.md` (3 tickets) numa **branch de integração** local. Siga a lógica do `/implement-spec` v1.3, cuja cópia está em `/home/skinner/projeto/Learning/Orca/.sources/pocock-v13/implement-spec.md`, mas despache **workers do Orca** no lugar de subagentes.

## Time (modelos aprovados pelo humano)

| Papel | worker-start | Template da spec da Task |
|---|---|---|
| Desenvolvedor (implementer/fixer) | `--agent claude --model sonnet` | `/home/skinner/projeto/Learning/Orca/lab/templates/desenvolvedor.md` |
| Testador/integrador (merger) | `--agent claude --model haiku` | `/home/skinner/projeto/Learning/Orca/lab/templates/testador.md` |
| Validador (review) | `--agent claude --model opus` | `/home/skinner/projeto/Learning/Orca/lab/templates/validador.md` |

Preencha os `{{...}}` de cada template e passe o texto resultante como `--spec`. Valores fixos deste ensaio:

- `{{SPEC_PATH}}` = `/home/skinner/projeto/Learning/Orca/lab/0005/SPEC.md`
- `{{INTEGRATION_BRANCH}}` = `docs/lab-0005-integracao`
- `{{BASE}}` = `master`
- `{{ALLOWED_PATHS}}` = `docs/lab-0005/`
- `{{CHECK_COMMAND}}` = `bash /home/skinner/projeto/Learning/Orca/lab/0005/check.sh master`
- `{{NOTES_DIR}}` = `/home/skinner/projeto/Learning/Orca/lab/0005/notas/` (pode não existir)
- `{{REPORT_PATH}}` = `/home/skinner/projeto/Learning/Orca/lab/0005/review.md`

## Regras

1. **Integração.** Crie a branch com `git branch docs/lab-0005-integracao master`. Nunca faça checkout dela em nenhuma worktree, porque o fast-forward do testador seria recusado. Não toque na worktree principal: ela está em `feature/ambiente-multishopping` e tem arquivos não rastreados em `docs/Multishopping/`.
2. **Run e Tasks.** Crie uma Run e uma Task por ticket, com `--deps` conforme o "Blocked by". Despache a frontier inteira (tickets 01 e 02) antes da primeira espera.
3. **Desenvolvedores.** Use `worker-start --task <id> --worktree new-top-level --name lab-0005-t<NN> --base-branch docs/lab-0005-integracao --setup skip --agent claude --model sonnet --json`. Em **todo** `worker-start` deste ensaio, use `--setup skip`: os tickets só mexem em documentação e o setup do projeto não se aplica a eles. Anote a branch que o Orca de fato criou para cada worktree.
4. **Validação de cada `worker_done`.** Confira o corpo contra os critérios de aceite antes de aceitar. Uma afirmação sem evidência não conta como sucesso.
5. **Merges.** Para cada ticket aceito, despache um testador (Haiku) numa worktree nova (`new-top-level`, `--name lab-0005-m<NN>`, `--base-branch docs/lab-0005-integracao`). Os merges são **sequenciais**: um testador por vez, cada um partindo da ponta mais recente, porque dois fast-forwards simultâneos fariam o segundo ser recusado.
6. **Frontier.** Depois de cada merge verde, rode `task-list --ready` e despache os desenvolvedores que ficaram liberados.
7. **Revisão.** Com os 3 tickets integrados, despache o validador (Opus) numa worktree `--name lab-0005-review` baseada na integração. Achados objetivos (critério de aceite violado, link quebrado, infidelidade às fontes) vão para **um** desenvolvedor corretor (Sonnet), seguido de um testador para integrar. Achados de julgamento: pergunte ao humano antes de despachar a correção.
8. **Você não edita arquivos do repositório.** Você pode rodar `git` para criar e inspecionar branches.
9. **Modelos.** Em todo `worker-start`, registre `launch.requested` e `launch.effective`.
10. **Observação.** Observe os workers por `worker-show` e `worker-read`. Não interaja com as abas deles.
11. **Fora do GitHub.** Nada de push, PR ou GitHub: o ensaio é local.
12. **Destino de cada worker.** Depois de cada settlement aceito, rode `worker-release` antes do `--ack`. Se algum release voltar `retained / user_takeover`, registre.
13. **Limpeza.** No fim, remova as worktrees do ensaio (`lab-0005-*`) com `orca-ide worktree rm --worktree name:<nome> --json`, sem `--force`. Esse comando tenta apagar a branch local da worktree, mas mantém as que ele não consegue provar que foram integradas. Isso é aceitável: os merges `--no-ff` preservam os commits dos tickets na integração. Registre no relatório quais branches foram apagadas e quais ficaram. A `docs/lab-0005-integracao` nunca está em checkout, então não é afetada.
14. **Encerramento.** Só termine quando `worker-list --run <run_id> --terminal-state reclaimable` voltar vazio.

## Relatório final (para o humano)

Uma tabela com uma linha por Dispatch: papel, ticket, dispatch id, modelo requested/effective, outcome, evidência e estado de release. Depois disso, inclua:
- o hash final de `docs/lab-0005-integracao` e a saída de `git log --oneline master..docs/lab-0005-integracao`;
- a última linha de `check.sh master` rodado na integração (pela worktree do validador ou por `git -C`, sem checkout);
- os achados do validador e o que foi feito com cada um;
- as branches criadas e as worktrees removidas;
- qualquer desvio deste brief e o motivo.

Pergunte ao humano só quando um achado exigir julgamento ou quando algo da spec for ambíguo.
