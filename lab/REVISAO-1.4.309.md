# Revisão para o Orca 1.4.309 (2026-12-13)

Arquivos revisados: `0005/BRIEF-coordenador.md`, `templates/{desenvolvedor,testador,validador}.md` e `loop-deterministico/loop.sh`. As versões de outubro (1.4.240) estão em `_arquivo-1.4.240/`, para comparar com `diff`.

Fontes: `orca-ide skills get orchestration` e as referências (cópias em `.sources/orca-1.4.309/`), mais o `--help` de `send`, `check`, `worker-start`, `worker-release`, `worker-list`, `task-create` e `worktree rm` da 1.4.309.

## Mudanças do Orca que afetam o ensaio

| # | O que mudou | Onde está escrito | Efeito no que tínhamos |
|---|---|---|---|
| 1 | `succeeded` quer dizer “terminei”. *“finished work is succeeded even when results are bad (e.g. tests found bugs)”* | `send --help` | **O mais grave.** No brief antigo, o ticket 03 dependia dos tickets 01 e 02 e ficava pronto assim que os desenvolvedores terminavam, antes de qualquer merge. Agora os merges são Tasks do grafo, e o testador termina `failed` quando não avança a integração |
| 2 | *“A Task that succeeds unblocks its dependents even when its report lists problems; if a later Task should start only on good results, start it yourself”* | kernel, “Task spec” | Regra 5 do brief: o coordenador lê o corpo e, se o critério não fecha, não inicia o merge; manda a correção ao mesmo worker |
| 3 | *“A consuming check marks the batch it returns as handled […] no --ack is needed”* | `check --help` | Some a pendência do “id da Delivery” no `loop.sh` e a regra “release antes do --ack” no brief |
| 4 | Liberação automática ≈2 min após `worker_done` aceito; worktree nova pode vir `keepOpenByDefault` | `worker-release --help`, `worker-start --help` | O brief e o `loop.sh` só liberam explicitamente quando precisam. `already_released` não é erro |
| 5 | *“Never poll or run watch scripts”*: o agente termina o turno e o Orca o acorda | kernel, “Never” | Regra 4 nova no brief. O `loop.sh` continua com o `check --wait` porque ali o script **é** o coordenador e o único consumidor. O comentário avisa para nunca rodá-lo com um agente coordenando a mesma Run |
| 6 | Texto de várias linhas por `--spec-file`, nada de heredoc | kernel, “Recipe” | O brief manda gravar cada spec em `lab/0005/specs/`. O `loop.sh` passa `--spec-file "$f"` |
| 7 | Até ~4 `worker-start` em paralelo num comando de shell, com um recibo por start | `references/parallel-start.md` | Regra 3 do brief. No `loop.sh`, os starts rodam em segundo plano, cada um com o próprio recibo |
| 8 | `send --to dispatch:<id>` a um worker que já terminou vira Task de continuação | kernel | Correções pequenas não precisam de worker novo (regra 5) |
| 9 | `--environment local` em `run-create`, `task-create`, `task-list`, `worker-list` e `worker-start` | kernel, “Recipe” | Acrescentado em todos os comandos |
| 10 | `worktree rm` mantém a branch, a não ser que você passe `--delete-branch` | `worktree rm --help` | Regra 13 do brief |
| 11 | `new-child` aninha a worktree do worker sob a do coordenador | kernel; `placement-and-remote` | O brief e o `loop.sh` trocaram `new-top-level` por `new-child`: os workers aparecem agrupados sob o coordenador na barra lateral |
| 12 | Referências renomeadas: saíram `worker-contract` e `legacy-contract-migration`; entraram `worker-teardown` e `parallel-start` | `skills get orchestration --references` | O brief carrega `coordinator-loop`, `placement-and-remote` e `parallel-start` |

## Mudanças do ambiente

- O checkout principal do Indices_Financeiros está na `master` (916e91b), limpo e sem worktrees extras. A `feature/ambiente-multishopping` e o `docs/Multishopping/` não rastreado sumiram. A regra 1 do brief foi atualizada.
- O setup Python da lição 0007 existe agora. O ensaio 0005 continua com `--setup skip`, porque os tickets só mexem em documentação. O `loop.sh`, pensado para tickets de código, usa `--setup run`.

## O `integrar()` do loop.sh

Antes era um TODO. Agora o próprio script faz o papel de testador, na worktree do ticket, que já tem `venv` graças ao setup:

1. Exige a worktree limpa (o worker commitou tudo).
2. Se a ponta da integração não está na branch do ticket (outro ticket da mesma onda entrou antes), faz o merge. Em caso de conflito, roda `merge --abort` e para.
3. Roda a verificação (padrão: `venv/bin/python -m pytest tests/ -q`). Se ficar vermelha, para.
4. Avança a integração com `git push . HEAD:refs/heads/<integração>`, só por fast-forward.

Testei num repositório descartável:
- um ticket baseado na ponta entra por fast-forward;
- um ticket atrasado recebe o merge e entra;
- um conflito para o script, desfaz o merge e deixa a integração intacta.

Diferença em relação ao ensaio: não há commit `--no-ff` por ticket, e o histórico fica linear. Ainda falta confirmar os campos do JSON de `worktree show`: o script procura as chaves `path` e `branch` em qualquer nível, e para se não as encontrar.

## Verificado com o app aberto (2026-12-13)

Com `lab/json-formato/teste-1.4.309.sh`, num terminal temporário do Orca. Saídas em `lab/json-formato/saidas-1.4.309/`.

- **Três formatos mudaram e quebravam o `loop.sh`** (corrigido na v3):
  - `run-create` devolve `result.runId`, e não mais `result.run.id`;
  - `task-create` devolve `result.taskId`;
  - o `check` não tem mais `count`, e o `payload` agora é objeto, e não texto com JSON.
- O `payload` do `worker_done` traz `taskId`, `dispatchId` e `outcome`.
- Os ids de Dispatch começam com `ctx_`.
- O `worker-list` traz `terminalState`, `liveness` e `autoReleaseAt`, e o `agent` com o modelo efetivo (`claude/claude-haiku-5-5`). O `next` só aparece quando há o que fazer.
- O recibo conciso do `worker-start` **não** traz `launch.effective`. Ele está em `worker-show --full`, em `result.worker.startOptions.launch.effective`. A regra 10 do brief foi atualizada.
- O `worktree show` traz `result.worktree.path` e `result.worktree.branch`. O `integrar()` agora lê esses caminhos exatos.
- A liberação automática funcionou: 2 minutos depois, `released`. O `worker-release` posterior devolveu `already_released` com exit 0.
- O `check` que consome esvaziou a caixa: o seguinte voltou vazio, sem `--ack`.

**Mudança de ambiente descoberta:** o WSL virou um servidor pareado (“Ubuntu-24.04 (WSL)”), com runtime próprio, na versão 1.4.308.
- Num terminal do Orca no WSL, `ORCA_CLI_COMMAND=~/.orca/cli/bin/orca` (Linux nativo), e `--environment local` aponta para o WSL. Por isso o brief e o `loop.sh` exigem rodar de um terminal do Orca.
- Fora dele, o `orca-ide` cai no Orca do Windows, que não tem repositórios.
- As Runs de outubro não aparecem mais. Só restam `run_unbound` e `run_legacy_local`.

**Ainda falta:** um ciclo completo do `loop.sh`, ou seja, `new-child` com `keepOpenByDefault` e `integrar()` contra o Orca real.

## Para você, antes de rodar

Responda sem olhar a tabela:
1. Por que, com o grafo antigo, o desenvolvedor do ticket 03 poderia começar numa integração sem os tickets 01 e 02?
2. Por que o testador termina `failed` com a suíte vermelha, se o validador termina `succeeded` com achados?
3. Por que o `loop.sh` pode usar o `check` que consome, e um agente coordenador não deve fazer um laço com ele?
