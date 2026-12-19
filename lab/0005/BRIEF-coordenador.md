# Brief do coordenador: Ensaio 0005

> Revisado para o Orca 1.4.309 em 2026-12-13. A versão anterior (1.4.240) está em `lab/_arquivo-1.4.240/`. O que mudou e por quê: `lab/REVISAO-1.4.309.md`.

Você é o **coordenador** de uma Run supervisionada do Orca. O humano pediu para você **supervisionar e coordenar** um time de workers. Use a skill `orchestration`:

- Executável: o que a skill escolher. Num terminal do Orca no WSL, é o `ORCA_CLI_COMMAND` (`~/.orca/cli/bin/orca`, CLI Linux nativa). Fora de um terminal do Orca, nunca use `orca` puro.
- Rode tudo de um terminal **do Orca** no Indices_Financeiros. Ali, `--environment local` é o runtime do WSL, onde o repositório está registrado. Fora do Orca, o `orca-ide` fala com o Orca do Windows, que não tem os repositórios.
- Antes do primeiro comando, carregue `orca-ide skills get orchestration`.
- Carregue também estas referências antes de usá-las:
  - `references/coordinator-loop.md` (grafo de Tasks);
  - `references/placement-and-remote.md` (worktrees novas);
  - `references/parallel-start.md` (vários workers de uma vez).
  
  Use a forma `orca-ide skills get orchestration --reference references/<nome>.md`.

## Objetivo

Implementar a spec `/home/skinner/projeto/Learning/Orca/lab/0005/SPEC.md` (3 tickets) numa **branch de integração** local. Siga a lógica do `/implement-spec` v1.3, cuja cópia está em `/home/skinner/projeto/Learning/Orca/.sources/pocock-v13/implement-spec.md`, mas despache **workers do Orca** no lugar de subagentes.

## Time (modelos aprovados pelo humano)

| Papel | worker-start | Template da spec da Task |
|---|---|---|
| Desenvolvedor (implementer/fixer) | `--agent claude --model sonnet` | `/home/skinner/projeto/Learning/Orca/lab/templates/desenvolvedor.md` |
| Testador/integrador (merger) | `--agent claude --model haiku` | `/home/skinner/projeto/Learning/Orca/lab/templates/testador.md` |
| Validador (review) | `--agent claude --model opus` | `/home/skinner/projeto/Learning/Orca/lab/templates/validador.md` |

Para cada Task, preencha os `{{...}}` do template e **grave o resultado num arquivo** em `/home/skinner/projeto/Learning/Orca/lab/0005/specs/<task>.md` com a sua ferramenta de arquivos. Passe esse arquivo com `--spec-file`. Não use heredoc nem `--spec` com texto de várias linhas.

Valores fixos deste ensaio:

- `{{SPEC_PATH}}` = `/home/skinner/projeto/Learning/Orca/lab/0005/SPEC.md`
- `{{INTEGRATION_BRANCH}}` = `docs/lab-0005-integracao`
- `{{BASE}}` = `master`
- `{{ALLOWED_PATHS}}` = `docs/lab-0005/`
- `{{CHECK_COMMAND}}` = `bash /home/skinner/projeto/Learning/Orca/lab/0005/check.sh master`
- `{{NOTES_DIR}}` = `/home/skinner/projeto/Learning/Orca/lab/0005/notas/` (pode não existir)
- `{{REPORT_PATH}}` = `/home/skinner/projeto/Learning/Orca/lab/0005/review.md`

## O grafo de Tasks

Os merges também são Tasks do grafo. Assim, `task-list --ready` só libera um ticket dependente depois que os tickets de que ele depende **entraram na integração**, e não apenas depois que o desenvolvedor terminou.

| Task | Papel | `--deps` |
|---|---|---|
| `dev-01` | desenvolvedor | — |
| `dev-02` | desenvolvedor | — |
| `merge-01` | testador | `dev-01` |
| `merge-02` | testador | `dev-02`, `merge-01` (merges em série) |
| `dev-03` | desenvolvedor | `merge-01`, `merge-02` |
| `merge-03` | testador | `dev-03`, `merge-02` |
| `review` | validador | `merge-03` |

Crie todas com `task-create --environment local --spec-file <arquivo> --task-title <nome> --deps '<lista JSON de task ids>'`. Crie na ordem da tabela, para que as dependências já existam.

## Regras

1. **Integração.** Crie a branch com `git branch docs/lab-0005-integracao master`. Nunca faça checkout dela em nenhuma worktree, porque o fast-forward do testador seria recusado. A worktree principal está na `master`: não faça commit nela e não altere os arquivos dela.
2. **Run.** Crie a Run com `run-create --environment local` antes das Tasks.
3. **Início dos workers.** Para cada Task da frontier, rode:

   `worker-start --environment local --task <id> --worktree new-child --name lab-0005-<task> --base-branch docs/lab-0005-integracao --setup skip --agent claude --model <modelo> --json`

   Quando houver mais de uma Task pronta, inicie todas de uma vez, num único comando de shell, na forma de `parallel-start` (até 4). Leia todos os recibos, inclusive os de falha. Em **todo** `worker-start` deste ensaio, use `--setup skip`: os tickets só mexem em documentação, e o setup Python do projeto (lição 0007) não se aplica a eles. Anote a branch que o Orca de fato criou para cada worktree.
4. **Espera.** Depois de iniciar uma onda, **termine o seu turno**. O Orca acorda você quando chegar mensagem. Não rode `check` em laço, não use scripts de observação e não leia nem escreva nas abas dos workers. Para ler um worker, use `worker-read --dispatch <id>`. Para falar com ele, use `send --to dispatch:<id>`.
5. **Validação de cada `worker_done`.** Na 1.4.309, `succeeded` significa “terminei”, não “deu certo”. Um worker que terminou com problemas também reporta `succeeded` e lista os problemas no corpo. Por isso, leia o corpo e confira contra os critérios de aceite.
   - Se o critério não fecha, **não** inicie o merge daquele ticket. Mande a correção ao mesmo worker com `send --to dispatch:<id>`: ele recebe uma Task de continuação e responde com outro `worker_done`.
   - Uma afirmação sem evidência não conta como sucesso.
6. **Merges.** Os merges já são sequenciais pelo grafo (`merge-02` depende de `merge-01`). O testador termina com `failed` quando não avança a integração: conflito, verificação vermelha ou push recusado. Isso bloqueia os dependentes. Se acontecer, pare e traga o caso ao humano.
7. **Frontier.** A cada vez que acordar, depois de tratar as mensagens, rode `task-list --environment local --ready` e inicie as Tasks que aparecerem. Antes, aplique a regra 5 à Task de que elas dependem.
8. **Revisão.** O validador roda na Task `review`. Os achados objetivos vão para **um** desenvolvedor corretor (Sonnet), numa Task nova com dependência em `review`, e depois para um testador. São achados objetivos: critério de aceite violado, link quebrado, infidelidade às fontes. Nos achados de julgamento, pergunte ao humano antes de despachar a correção.
9. **Você não edita arquivos do repositório.** Você pode rodar `git` para criar e inspecionar branches.
10. **Modelos.** Registre `launch.requested` e `launch.effective` de cada worker. O recibo conciso do `worker-start` só traz `model` (o pedido). O efetivo está em `worker-show --dispatch <id> --full`, no campo `result.worker.startOptions.launch.effective`. O `agent` do `worker-list` também mostra o efetivo, por exemplo `claude/claude-haiku-5-5`. Os ids de Dispatch começam com `ctx_`.
11. **Fora do GitHub.** Nada de push, PR ou GitHub: o ensaio é local.
12. **Destino de cada worker.** Depois de aceitar um `worker_done`, o Orca libera o terminal sozinho, cerca de 2 minutos depois (`autoReleaseAt`). Nenhum `--ack` é necessário: o `check` que trouxe a mensagem já a marcou como tratada.
    - Workers em worktree nova podem vir com `keepOpenByDefault`: nesse caso, rode `worker-release --dispatch <id>` depois de aceitar.
    - Se algum release voltar `retained / user_takeover`, registre no relatório.
13. **Limpeza.** No fim, remova as worktrees do ensaio (`lab-0005-*`) com `orca-ide worktree rm --worktree name:<nome> --delete-branch --json`, sem `--force`.
    - Sem `--delete-branch`, a branch local fica. Com ele, o Orca só apaga a branch se provar que ela foi integrada à base.
    - As que ficarem são aceitáveis: os merges `--no-ff` preservam os commits dos tickets na integração. Registre quais foram apagadas (`result.branchDeleted`) e quais ficaram.
    - A `docs/lab-0005-integracao` nunca está em checkout, então não é afetada.
14. **Encerramento.** Rode `worker-list --environment local --run <run_id>` e siga o `next` de cada linha que trouxer um. Só termine quando nenhum worker da Run estiver `reclaimable` sem `autoReleaseAt`, `retained` sem motivo registrado ou `release_unknown`.

## Relatório final (para o humano)

Uma tabela com uma linha por Dispatch, com estas colunas: papel, Task, dispatch id, modelo requested/effective, outcome, evidência e estado de release. Depois dela:

- o hash final de `docs/lab-0005-integracao` e a saída de `git log --oneline master..docs/lab-0005-integracao`;
- a última linha de `check.sh master` rodado na integração (pela worktree do validador ou por `git -C`, sem checkout);
- os achados do validador e o que foi feito com cada um;
- as correções mandadas por `send` (regra 5) e o resultado delas;
- as branches criadas e as worktrees removidas;
- qualquer desvio deste brief e o motivo.

Pergunte ao humano só quando um achado exigir julgamento, quando algo da spec for ambíguo ou quando um testador terminar `failed`.
