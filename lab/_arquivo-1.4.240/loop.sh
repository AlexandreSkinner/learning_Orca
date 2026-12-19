#!/usr/bin/env bash
# RASCUNHO: loop determinístico sobre a CLI do Orca. Ainda NÃO é para rodar.
# O que está confirmado e o que não está: ver o bloco "Pendências" no fim.
#
# Uso (futuro): num TERMINAL DO ORCA, na raiz do repositório:
#   loop.sh <pasta-de-tickets> <branch-de-integração>
# Cada ticket é um arquivo NN-nome.md com o spec da Task. Uma linha opcional
#   Blocked by: 01, 02
# declara as dependências pelo número do ticket (o formato do /to-issues).
set -euo pipefail
O=orca-ide
TICKETS=${1:?pasta de tickets}
INTEGRACAO=${2:?branch de integração}
MODELO=sonnet

# Lê um campo de um JSON vindo pelo stdin. Ex.: echo "$R" | campo 'd["result"]["run"]["id"]'
campo() { python3 -I -c 'import json,sys; d=json.load(sys.stdin); print(eval(sys.argv[1]))' "$1"; }

falha() { echo "PARADA PARA O HUMANO: $*" >&2; exit 2; }

# 1. A Run. O terminal que a cria fica vinculado a ela (coordinator_handle);
#    por isso os comandos abaixo não precisam de --run.            [confirmado]
RUN=$($O orchestration run-create --objective "Loop determinístico: $TICKETS" --json | campo 'd["result"]["run"]["id"]')
echo "Run $RUN"

# 2. Uma Task por ticket, em ordem de número, para que as dependências já existam.
declare -A TASK                       # número do ticket -> task_id
for f in $(ls "$TICKETS"/[0-9][0-9]-*.md | sort); do
  n=$(basename "$f" | cut -c1-2)
  ids=()
  for d in $(grep -i '^Blocked by:' "$f" | sed 's/^[^:]*://; s/[,#]/ /g' || true); do
    [ -n "${TASK[$d]:-}" ] || falha "ticket $n depende de $d, que não existe ou vem depois"
    ids+=("${TASK[$d]}")
  done
  # --deps recebe uma lista JSON; no retorno, deps volta como texto com JSON.  [confirmado]
  deps_json=$(python3 -I -c 'import json,sys; print(json.dumps(sys.argv[1:]))' "${ids[@]}")
  TASK[$n]=$($O orchestration task-create --task-title "Ticket $n" --spec "$(cat "$f")" \
             --deps "$deps_json" --json | campo 'd["result"]["task"]["id"]')   # [confirmado]
  echo "  ticket $n -> ${TASK[$n]} (deps $deps_json)"
done

# 3. Integração: merge da worktree do ticket na branch de integração + checagem.
#    É aqui que mora a regra de aceite objetiva. Esboço, não implementado.
integrar() {
  local dispatch=$1
  # TODO: descobrir a branch da worktree do worker (worker-show --dispatch "$dispatch"),
  #       fazer o merge em $INTEGRACAO e rodar a suíte/check.sh. Conflito ou falha -> falha "...".
  :
}

# 4. O laço: pega a onda pronta, despacha, espera, valida, libera. Repete.
while :; do
  ONDA=$($O orchestration task-list --ready --json | campo '" ".join(t["id"] for t in d["result"]["tasks"])')
  [ -z "$ONDA" ] && break                                                  # [confirmado]
  echo "Onda: $ONDA"

  for T in $ONDA; do
    $O orchestration worker-start --task "$T" --agent claude --model "$MODELO" \
       --worktree new-top-level --base-branch "$INTEGRACAO" --setup skip --json >/dev/null
  done

  faltam=$(wc -w <<<"$ONDA")
  while [ "$faltam" -gt 0 ]; do
    LOTE=$($O orchestration check --wait --types worker_done,escalation,question --timeout-ms 900000 --json)
    [ "$(echo "$LOTE" | campo 'd["result"]["count"]')" = 0 ] && continue  # timeout vazio = checkpoint

    # Um lote (Delivery) pode trazer várias mensagens; trate todas antes do ack.
    while read -r TIPO DISP OUTCOME; do
      [ "$TIPO" = worker_done ] || falha "chegou '$TIPO': um script não sabe responder"
      [ "$OUTCOME" = succeeded ] || falha "Dispatch $DISP terminou com outcome=$OUTCOME"
      integrar "$DISP"
      $O orchestration worker-release --dispatch "$DISP" --json >/dev/null
      faltam=$((faltam - 1))
    done < <(echo "$LOTE" | python3 -I -c '
import json, sys
for m in json.load(sys.stdin)["result"]["messages"]:
    p = json.loads(m["payload"] or "{}")          # payload é texto com JSON   [confirmado]
    print(m["type"], p.get("dispatchId", "-"), p.get("outcome", "-"))')

    # PENDENTE: o campo com o id da Delivery ainda não foi observado. Este palpite
    # procura uma chave com "delivery" e "id" no nome; confirme no ensaio 0005.
    DELIVERY=$(echo "$LOTE" | campo 'next(v for k,v in d["result"].items() if "delivery" in k.lower() and "id" in k.lower())')
    $O orchestration check --ack "$DELIVERY" --json >/dev/null
  done
done

# 5. Contabilidade final: nenhum terminal pode ficar sem decisão.
SOBRAM=$($O orchestration worker-list --terminal-state reclaimable --json | campo 'len(d["result"]["workers"])')   # [confirmado]
[ "$SOBRAM" = 0 ] || falha "$SOBRAM terminal(is) ainda reclaimable"
echo "Frontier vazia. $INTEGRACAO pronta para /review e /pr."

# Pendências antes de rodar de verdade:
# - id da Delivery no check com mensagens (palpite acima);
# - integrar(): merge + check.sh, ainda vazio;
# - --base-branch numa worktree new-top-level e o setup do projeto (npm install no Indices_Financeiros);
# - o que fazer com escalation/question além de parar.
