#!/usr/bin/env bash
# RASCUNHO v3 (2026-12-13): loop determinístico sobre a CLI. Formatos JSON confirmados no Orca
# 1.4.309 (app) / 1.4.308 (runtime do WSL) com lab/json-formato/teste-1.4.309.sh.
# Ainda não rodou de ponta a ponta: ver "Pendências" no fim. A v1 (1.4.240) está em lab/_arquivo-1.4.240/.
#
# O que é: um coordenador SEM agente. O script cria o grafo, inicia os workers (desenvolvedores),
# espera os worker_done e faz ele mesmo o papel do testador: merge, suíte e fast-forward.
# Nenhum julgamento: qualquer coisa fora do caminho feliz para e chama o humano.
#
# Uso: num TERMINAL DO ORCA no WSL, na raiz do repositório. Fora dele, o orca-ide fala com o
# Orca do Windows, que não tem os repositórios (o WSL é um servidor pareado próprio).
#   loop.sh <pasta-de-tickets> <branch-de-integração> [comando-de-verificação]
# Cada ticket é um arquivo NN-nome.md com o spec completo da Task (template do desenvolvedor
# já preenchido). Uma linha opcional
#   Blocked by: 01, 02
# declara as dependências pelo número do ticket (o formato do /to-issues).
set -euo pipefail
O=${ORCA_CLI_COMMAND:-orca-ide}   # no terminal do Orca: ~/.orca/cli/bin/orca (Linux nativo)   [confirmado]
L=(--environment local)          # no terminal do WSL, "local" é o runtime do WSL               [confirmado]
TICKETS=${1:?pasta de tickets}
INTEGRACAO=${2:?branch de integração}
CHECK=${3:-venv/bin/python -m pytest tests/ -q}   # roda na worktree do ticket (venv da lição 0007)
MODELO=sonnet
RECIBOS=$(mktemp -d)

campo() { python3 -I -c 'import json,sys; d=json.load(sys.stdin); print(eval(sys.argv[1]))' "$1"; }
falha() { echo "PARADA PARA O HUMANO: $*" >&2; echo "Recibos em $RECIBOS" >&2; exit 2; }

# O check só funciona no terminal vinculado à Run (consumer_fenced fora dele).        [confirmado]
[ -n "${ORCA_TERMINAL_HANDLE:-}" ] || falha "rode dentro de um terminal do Orca"
git rev-parse --verify -q "refs/heads/$INTEGRACAO" >/dev/null || git branch "$INTEGRACAO" master

# 1. A Run, vinculada a este terminal. 1.4.309: result.runId (era result.run.id).     [confirmado]
RUN=$($O orchestration run-create "${L[@]}" --objective "Loop determinístico: $TICKETS" --json | campo 'd["result"]["runId"]')
echo "Run $RUN"

# 2. Uma Task por ticket, em ordem de número, para que as dependências já existam.
#    1.4.309: spec de várias linhas vai por --spec-file, nunca por "$(cat ...)".       [guia]
declare -A TASK NOME          # número do ticket -> task_id, task_id -> nome da worktree
for f in $(ls "$TICKETS"/[0-9][0-9]-*.md | sort); do
  n=$(basename "$f" | cut -c1-2)
  ids=()
  for d in $(grep -i '^Blocked by:' "$f" | sed 's/^[^:]*://; s/[,#]/ /g' || true); do
    [ -n "${TASK[$d]:-}" ] || falha "ticket $n depende de $d, que não existe ou vem depois"
    ids+=("${TASK[$d]}")
  done
  deps_json=$(python3 -I -c 'import json,sys; print(json.dumps(sys.argv[1:]))' "${ids[@]}")
  T=$($O orchestration task-create "${L[@]}" --task-title "Ticket $n" --spec-file "$f" \
        --deps "$deps_json" --json | campo 'd["result"]["taskId"]')    # era result.task.id  [confirmado]
  TASK[$n]=$T; NOME[$T]="loop-t$n"
  echo "  ticket $n -> $T (deps $deps_json)"
done

# 3. O testador determinístico. Roda na worktree do ticket, que já tem venv (setup da 0007).
#    Avança a integração só por fast-forward: nunca reescreve o que outro merge fez.
integrar() {
  local T=$1 info wt br
  info=$($O worktree show --worktree "name:${NOME[$T]}" --json)
  wt=$(echo "$info" | campo 'd["result"]["worktree"]["path"]')                     # [confirmado]
  br=$(echo "$info" | campo 'd["result"]["worktree"]["branch"]')     # "refs/heads/…" [confirmado]
  br=${br#refs/heads/}
  [ -z "$(git -C "$wt" status --porcelain)" ] || falha "$br tem alterações sem commit em $wt"

  # Outro ticket da mesma onda pode ter entrado antes: traz a ponta da integração.
  if ! git -C "$wt" merge-base --is-ancestor "$INTEGRACAO" HEAD; then
    git -C "$wt" merge --no-edit -m "chore(integracao): atualiza $br com a ponta de $INTEGRACAO" "$INTEGRACAO" \
      || { git -C "$wt" merge --abort || true; falha "conflito entre $br e $INTEGRACAO"; }
  fi
  ( cd "$wt" && eval "$CHECK" ) > "$RECIBOS/check-$T.log" 2>&1 \
    || falha "verificação vermelha em $br (log: $RECIBOS/check-$T.log)"
  git -C "$wt" push . "HEAD:refs/heads/$INTEGRACAO" \
    || falha "fast-forward de $INTEGRACAO recusado para $br"
  echo "  integrado: $br -> $INTEGRACAO $(git -C "$wt" rev-parse --short "$INTEGRACAO")"
}

# 4. O laço. Este script É o coordenador e o único consumidor da caixa da Run.
#    Por isso ele pode usar o check que consome. Nunca rode isto com um agente
#    coordenando a mesma Run: o check do script tomaria as mensagens dele.        [check --help]
while :; do
  ONDA=$($O orchestration task-list "${L[@]}" --ready --json | campo '" ".join(t["id"] for t in d["result"]["tasks"])')
  [ -z "$ONDA" ] && break                                     # result.tasks[].id   [confirmado]
  echo "Onda: $ONDA"

  # Até ~4 starts em paralelo, cada um com o próprio recibo; ler todos, inclusive os de falha.  [parallel-start]
  pids=()
  for T in $ONDA; do
    $O orchestration worker-start "${L[@]}" --task "$T" --agent claude --model "$MODELO" \
       --worktree new-child --name "${NOME[$T]}" --base-branch "$INTEGRACAO" --setup run --json \
       > "$RECIBOS/start-$T.json" 2> "$RECIBOS/start-$T.err" & pids+=($!)
  done
  for p in "${pids[@]}"; do wait "$p" || falha "um worker-start falhou: leia $RECIBOS/start-*.{json,err}; não repita às cegas"; done

  faltam=$(wc -w <<<"$ONDA")
  while [ "$faltam" -gt 0 ]; do
    LOTE=$($O orchestration check --wait --types worker_done,escalation,question --timeout-ms 900000 --json)
    # 1.4.309: não há mais result.count; só result.messages[].                    [confirmado]
    [ "$(echo "$LOTE" | campo 'len(d["result"]["messages"])')" = 0 ] && continue   # timeout vazio = checkpoint

    # O lote inteiro é tratado aqui. 1.4.309: o check que consome já marca o lote como tratado;
    # não existe mais --ack a fazer (resolve a pendência do id da Delivery).        [check --help]
    while read -r TIPO TASKID DISP OUTCOME; do
      case "$TIPO" in
        status) continue ;;                       # status não pede ação
        worker_done) ;;
        *) falha "chegou '$TIPO' (Dispatch $DISP): um script não sabe responder" ;;
      esac
      # 1.4.309: succeeded = "terminei", não "deu certo". Quem decide é a verificação em integrar().
      [ "$OUTCOME" = succeeded ] || falha "Dispatch $DISP terminou com outcome=$OUTCOME"
      integrar "$TASKID"
      # Worktree nova pode vir com keepOpenByDefault: libera explicitamente.
      # already_released (a liberação automática chegou antes) também sai com 0.   [worker-release --help]
      $O orchestration worker-release --dispatch "$DISP" --json >/dev/null \
        || falha "release_unknown no Dispatch $DISP: veja worker-show antes de agir"
      faltam=$((faltam - 1))
    done < <(echo "$LOTE" | python3 -I -c '
import json, sys
for m in json.load(sys.stdin)["result"]["messages"]:
    p = m.get("payload") or {}                    # 1.4.309: objeto (era texto com JSON) [confirmado]
    if isinstance(p, str): p = json.loads(p)
    print(m["type"], p.get("taskId", "-"), p.get("dispatchId", "-"), p.get("outcome", "-"))')
  done
done

# 5. Contabilidade final: siga o "next" de cada worker; nada pode ficar sem decisão.
SOBRAM=$($O orchestration worker-list "${L[@]}" --run "$RUN" --json \
  | campo 'sum(1 for w in d["result"]["workers"] if w.get("next") or w.get("terminalState") in ("release_unknown",))')
[ "$SOBRAM" = 0 ] || falha "$SOBRAM worker(s) com next ou release_unknown: rode worker-list --run $RUN"
echo "Frontier vazia. $INTEGRACAO pronta para /review e /pr."

# Confirmado em 2026-12-13: runId, taskId, tasks[].id, messages[] com payload objeto
# {taskId, dispatchId, outcome}, dispatchId com prefixo ctx_, worker-list com terminalState e
# autoReleaseAt (next só aparece quando há ação), worktree show em result.worktree.{path,branch},
# liberação automática ≈2 min após worker_done e worker-release depois dela = already_released.
#
# Pendências antes de rodar de verdade:
# - nenhum ciclo completo ainda (Run com tickets, new-child, integrar() contra o Orca real);
# - --setup run supõe o hook da lição 0007 com setupAgentStartupPolicy = wait-for-setup;
# - worker em worktree nova (new-child) com keepOpenByDefault: não testado;
# - integrar() faz fast-forward da branch do ticket (sem commit de merge --no-ff); trocar
#   por um testador-worker se quiser o histórico com um merge por ticket.
