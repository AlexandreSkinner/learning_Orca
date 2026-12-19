# Conduziu uma Run supervisionada à mão, de ponta a ponta

Em 2026-10-23, no Indices_Financeiros, o aluno conduziu a Run `run_d37dc0aa6fd8`: `run-create` → `worker-start` (Claude, `--model haiku`) → `check --wait` → validação do `worker_done` contra os critérios de aceite → `worker-release` → `check --ack` → `worker-list --terminal-state reclaimable` vazio. O loop do coordenador agora é prática real, não só teoria. A próxima lição pode entregar a coordenação ao Opus.

**Evidence:** saídas coladas de cada passo. A banner do worker mostrou "Haiku 5.5". O recibo do `worker-start` com `launch.effective` **não** foi colado, então a confirmação formal do modelo continua pendente.

**Implications:**
- O `worker-release` voltou `retained / user_takeover` e o terminal não fechou. Quando um humano interage com a aba do worker (provavelmente aprovando uma permissão; ainda não confirmado), o Orca passa a posse dele para o humano. Para workers AFK no time, investigar a capacidade `settings.agent-launch.auto-permissions.v1` para evitar prompts.
- Distinguiu bem o relato na aba do worker (invisível ao coordenador) da mensagem `worker_done` na Delivery. Reforçar isso no papel do desenvolvedor (usar `ask`).

**Atualização (preamble completo colado):**
- O worker não pediu permissão nenhuma (leu arquivos e rodou comandos sem parar), então "aprovar permissão" provavelmente **não** causou o `user_takeover`. Nova hipótese, ainda não confirmada: o aluno interagiu com a aba do worker para copiar o texto. Teste: na próxima Run, ler a saída só por `worker-read` e ver se o release volta `released`.
- O preamble proíbe postar no GitHub durante a Run e substitui `AskUserQuestion` por `orchestration ask`. Isso conflita com o `/implement` do aluno (reivindicar a issue com comentário, `Closes #N` via PR). Decidir na 0003 quem faz as operações de GitHub: proposta, o coordenador ou o aluno, fora dos workers.

**Atualização (2026-10-24, via `worker-show`):** `startOptions.launch.effective.model = haiku`. O modelo da 0002 está confirmado pelo Orca. Já o `worker-read` dessa Dispatch falha com `worker_identity_changed`: o processo original não existe mais, e o `user_takeover` impediu o arquivamento (`archive.status: null`). Consequência: um takeover faz o coordenador perder a saída do worker.
