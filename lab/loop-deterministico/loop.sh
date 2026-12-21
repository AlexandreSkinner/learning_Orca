#!/usr/bin/env bash
# v4 (2026-12-19): loop determinístico sobre a CLI, revisado para o Orca 1.4.314.
# PRIMEIRO CICLO COMPLETO OK em 2026-12-19 (Run run_c72b1514e117, 2 tickets Haiku, 2 ondas,
# 2 fast-forwards, exit 0): ver lab/loop-deterministico/teste-1.4.314/.
# CAMINHOS DE PARADA OK em 2026-12-19 (failed, verificação vermelha, conflito, question): ver o fim
# do arquivo e teste-paradas/.
# LIMPEZA AO PARAR (limpar(); LIMPAR=0 desliga): libera workers, remove worktrees limpas,
# apaga branches sem trabalho e cancela as Tasks não integradas. Ctrl+C também limpa.
# NOTIFICAÇÃO: toda parada e o fim com sucesso viram um toast do Windows (notificar();
# NOTIFICAR=0 desliga). Parada testada na parada antes da Run e no cenário A (run_cd8421a4fbb1).
# Formatos JSON confirmados na 1.4.309 (lab/json-formato/teste-1.4.309.sh) e reconferidos na
# 1.4.314 com comandos só de leitura (run-list, task-list, worker-list, worker-show, inbox,
# worktree show) sobre a Run descartável run_e63a80dffc3d.
# v1 (1.4.240) e v3 (1.4.309) em
# lab/_arquivo-1.4.240/.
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
MODELO=${MODELO:-sonnet}            # ex.: MODELO=haiku para testes baratos
LOTE_MAX=4                       # 1.4.314: "Start independent workers ... up to about 4 at once" [guia]
RECIBOS=$(mktemp -d)

campo() { python3 -I -c 'import json,sys; d=json.load(sys.stdin); print(eval(sys.argv[1]))' "$1"; }
# Toast do Windows a partir do WSL (testado em 2026-12-19). Título e texto viajam em base64
# (UTF-8) para que aspas, acentos e $ da mensagem não quebrem o comando do PowerShell. Nunca
# falha: um aviso que não sai não pode impedir a parada. NOTIFICAR=0 desliga.
notificar() { # titulo texto
  [ "${NOTIFICAR:-1}" = 1 ] && command -v powershell.exe >/dev/null 2>&1 || return 0
  local t x
  t=$(printf '%s' "$1" | base64 -w0); x=$(printf '%s' "$2" | base64 -w0)
  timeout 30 powershell.exe -NoProfile -NonInteractive -Command "
    \$d = { param(\$b) [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String(\$b)) }
    [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] > \$null
    \$x = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
    \$e = \$x.GetElementsByTagName('text')
    \$e.Item(0).AppendChild(\$x.CreateTextNode((& \$d '$t'))) > \$null
    \$e.Item(1).AppendChild(\$x.CreateTextNode((& \$d '$x'))) > \$null
    \$app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier(\$app).Show([Windows.UI.Notifications.ToastNotification]::new(\$x))
  " >/dev/null 2>&1 || true
}
# Limpeza ao parar (2026-12-19). Desfaz o que o script criou sem perder trabalho:
#  1. worker-stop nos workers ainda ativos (fence: um worker sem resposta não fecha mais a
#     Task sozinho) e worker-release em todos; [worker-stop --help: "Never deletes the worktree"]
#  2. remove as worktrees LIMPAS; uma com alteração sem commit fica e é listada;
#  3. apaga a branch do ticket só se ela não tiver commit fora da integração; com commit, fica;
#  4. marca como failed/"cancelado" toda Task não integrada. Visto: "completed" NÃO quer dizer
#     integrada (o 2º ticket do conflito e o da pergunta ficaram completed). É o "cancelar" do
#     task-update --help: "stop or abandon its worker, then set --status failed --result
#     cancelled"; um worker-start --retry-of reabre. Só o coordenador da Run consegue
#     (fora dele: consumer_fenced), e o coordenador aqui é este script.
# A branch de integração nunca é tocada. Nunca chama falha() e ignora o erro de cada passo.
# LIMPAR=0 desliga (para inspecionar tudo como ficou).
declare -A INTEGRADA          # task_id -> 1 quando integrar() avançou a integração
limpar() {
  [ "${LIMPAR:-1}" = 1 ] && [ -n "${RUN:-}" ] || return 0
  local d st wt br t ficou=""
  echo "Limpando a Run $RUN (LIMPAR=0 desliga)..." >&2
  while read -r -u 4 d st wt; do
    case "$st" in
      succeeded|failed) ;;
      *) $O orchestration worker-stop "${L[@]}" --dispatch "$d" --json >/dev/null 2>&1 || true ;;
    esac
    $O orchestration worker-release "${L[@]}" --dispatch "$d" --json >/dev/null 2>&1 || true
    [ -d "$wt" ] || continue
    br=$(git -C "$wt" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "?")
    if [ -n "$(git -C "$wt" status --porcelain 2>/dev/null)" ]; then
      ficou+="  worktree com alterações sem commit: $wt"$'\n'; continue
    fi
    $O worktree rm "${L[@]}" --worktree "path:$wt" --force --json >/dev/null 2>&1 \
      || { ficou+="  worktree que o rm recusou: $wt"$'\n'; continue; }
    if [ "$(git rev-list --count "$INTEGRACAO..$br" 2>/dev/null || echo x)" = 0 ]; then
      git branch -D "$br" >/dev/null 2>&1 || true
    else
      ficou+="  branch com commits fora de $INTEGRACAO: $br"$'\n'
    fi
  done 4< <($O orchestration worker-list "${L[@]}" --run "$RUN" --json 2>/dev/null | python3 -I -c '
import json, sys
for w in json.load(sys.stdin)["result"]["workers"]:      # workspace = "<repoId>::<caminho>" [confirmado 1.4.314]
    print(w["dispatchId"], w.get("state", "-"), (w.get("workspace") or "-").split("::")[-1])' || true)
  for t in $($O orchestration task-list "${L[@]}" --run "$RUN" --json 2>/dev/null \
             | campo '" ".join(t["id"] for t in d["result"]["tasks"] if t["status"] != "failed")' || true); do
    [ -n "${INTEGRADA[$t]:-}" ] && continue
    $O orchestration task-update "${L[@]}" --run "$RUN" --id "$t" --status failed \
       --result 'cancelado: o loop.sh parou antes de integrar' --json >/dev/null 2>&1 \
      || ficou+="  Task que não deu para cancelar: $t"$'\n'
  done
  if [ -n "$ficou" ]; then echo "Ficou para você:"$'\n'"$ficou" >&2; else echo "Limpeza completa." >&2; fi
}
PARANDO=""
falha() {
  [ -z "$PARANDO" ] || exit 2           # uma 2ª parada (Ctrl+C durante a limpeza) só sai
  PARANDO=1; set +e
  echo "PARADA PARA O HUMANO: $*" >&2; echo "Recibos em $RECIBOS" >&2
  limpar
  notificar "loop.sh parou (${RUN:-antes da Run})" "$*"
  exit 2
}
# Ctrl+C ou kill também passam pela limpeza e pelo aviso.
trap 'falha "interrompido (Ctrl+C ou kill)"' INT TERM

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
  INTEGRADA[$T]=1
  echo "  integrado: $br -> $INTEGRACAO $(git -C "$wt" rev-parse --short "$INTEGRACAO")"
}

# 4. O laço. Este script É o coordenador e o único consumidor da caixa da Run.
#    Por isso ele pode usar o check que consome. Nunca rode isto com um agente
#    coordenando a mesma Run: o check do script tomaria as mensagens dele.        [check --help]
while :; do
  # No máximo LOTE_MAX por vez; as outras Tasks prontas continuam ready e entram na volta seguinte.
  ONDA=$($O orchestration task-list "${L[@]}" --ready --json \
         | campo '" ".join(t["id"] for t in d["result"]["tasks"][:'"$LOTE_MAX"'])')
  [ -z "$ONDA" ] && break                                     # result.tasks[].id   [confirmado 1.4.314]
  echo "Onda: $ONDA"

  # Até ~4 starts em paralelo, cada um com o próprio recibo; ler todos, inclusive os de falha.  [parallel-start]
  pids=()
  for T in $ONDA; do
    $O orchestration worker-start "${L[@]}" --task "$T" --agent claude --model "$MODELO" \
       --worktree new-child --name "${NOME[$T]}" --base-branch "$INTEGRACAO" --setup run --json \
       > "$RECIBOS/start-$T.json" 2> "$RECIBOS/start-$T.err" & pids+=($!)
  done
  for p in "${pids[@]}"; do wait "$p" || falha "um worker-start falhou: leia $RECIBOS/start-*.{json,err}. Com failedStage, não repita; sem ele (ex.: runtime_unavailable), siga o que a CLI imprimiu"; done
  # Todo recibo precisa de um dispatchId. O "next" de um start bem-sucedido é só o lembrete
  # "Orca wakes you when workers report; end your turn…" (visto em 2026-12-19): o script
  # registra e segue. keptOpen: true é o normal em worktree nova (o release no fim trata). [confirmado 1.4.314]
  for T in $ONDA; do
    disp=$(campo 'd["result"].get("dispatchId") or ""' < "$RECIBOS/start-$T.json")
    [ -n "$disp" ] || falha "o worker-start de $T não devolveu dispatchId: leia $RECIBOS/start-$T.json"
    echo "  $T -> $disp ($(campo 'd["result"].get("next") or "sem next"' < "$RECIBOS/start-$T.json"))"
  done

  faltam=$(echo "$ONDA" | wc -w)
  while [ "$faltam" -gt 0 ]; do
    # 1.4.314: --full. A visão concisa "keep[s] only payload ids" (visto no inbox: o outcome some
    # do payload). Com --full, o payload vem como texto com JSON; o parser abaixo aceita os dois. [inbox --help]
    # O check que consome já marca o lote como tratado; o --ack é só para Orca antigo.   [check --help]
    # Se a resposta se perder, o check imprime um --retry-request para pedir o MESMO lote de novo.
    $O orchestration check --wait --types worker_done,escalation,question --timeout-ms 900000 \
       --full --json > "$RECIBOS/lote.json" 2> "$RECIBOS/lote.err" \
      || falha "o check falhou; veja $RECIBOS/lote.err e repita com o --retry-request impresso, nunca sem ele"
    LOTE=$(cat "$RECIBOS/lote.json"); cp "$RECIBOS/lote.json" "$RECIBOS/lote-$(date +%s%N).json"
    [ "$(echo "$LOTE" | campo 'len(d["result"]["messages"])')" = 0 ] && continue   # timeout vazio = checkpoint

    # fd 3: o pytest, o git e a CLI dentro do laço não podem ler a lista de mensagens pelo stdin.
    while read -r -u 3 TIPO TASKID DISP OUTCOME MSGID; do
      case "$TIPO" in
        status) continue ;;                       # status não pede ação
        worker_done) ;;
        # escalation inclui o worker parado num pedido de permissão (1.4.314: approve/deny com o
        # approval id da mensagem). Decidir isso é julgamento: fica com o humano.
        *) falha "chegou '$TIPO' (mensagem $MSGID, Dispatch $DISP): um script não sabe responder. Leia com: $O orchestration inbox --terminal run:$RUN --limit 20 --full --json" ;;
      esac
      # Fallback: se o payload vier sem outcome, o estado do worker diz o mesmo.  [worker-show, confirmado 1.4.314]
      [ "$OUTCOME" != - ] || OUTCOME=$($O orchestration worker-show "${L[@]}" --dispatch "$DISP" --json | campo 'd["result"]["state"]')
      # 1.4.309: succeeded = "terminei", não "deu certo". Quem decide é a verificação em integrar().
      [ "$OUTCOME" = succeeded ] || falha "Dispatch $DISP terminou com outcome=$OUTCOME"
      integrar "$TASKID"
      # Worktree nova pode vir com keepOpenByDefault: libera explicitamente.
      # already_released (a liberação automática chegou antes) também sai com 0.   [worker-release --help]
      $O orchestration worker-release --dispatch "$DISP" --json >/dev/null \
        || falha "release_unknown no Dispatch $DISP: veja worker-show antes de agir"
      faltam=$((faltam - 1))
    done 3< <(echo "$LOTE" | python3 -I -c '
import json, sys
for m in json.load(sys.stdin)["result"]["messages"]:
    p = m.get("payload") or {}          # concisa: objeto; --full: texto com JSON   [confirmado 1.4.314]
    if isinstance(p, str): p = json.loads(p) if p.strip() else {}
    print(m["type"], p.get("taskId", "-"), p.get("dispatchId", "-"), p.get("outcome", "-"), m.get("id", "-"))')
  done
done

# 5. Contabilidade final: siga o "next" de cada worker; nada pode ficar sem decisão.
SOBRAM=$($O orchestration worker-list "${L[@]}" --run "$RUN" --json \
  | campo 'sum(1 for w in d["result"]["workers"] if w.get("next") or w.get("terminalState") in ("release_unknown",))')
[ "$SOBRAM" = 0 ] || falha "$SOBRAM worker(s) com next ou release_unknown: rode worker-list --run $RUN"
echo "Frontier vazia. $INTEGRACAO pronta para /review e /pr."
notificar "loop.sh terminou ($RUN)" \
  "${#TASK[@]} ticket(s) integrados em $INTEGRACAO ($(git rev-parse --short "$INTEGRACAO")). Pronta para /review e /pr."

# Reconferido em 2026-12-19 (1.4.314, só leitura): run-list result.runs[].id; task-list
# result.{tasks[].{id,status,title}, runId}; worker-list result.workers[].{dispatchId, taskId,
# state, liveness, terminalState}; worker-show result.state; worktree show result.worktree.{path,
# branch}; inbox --full: payload texto com JSON contendo outcome; inbox concisa: só os ids.
# Confirmado em 2026-12-13: runId, taskId, tasks[].id, messages[] com payload objeto
# {taskId, dispatchId, outcome}, dispatchId com prefixo ctx_, worker-list com terminalState e
# autoReleaseAt (next só aparece quando há ação), worktree show em result.worktree.{path,branch},
# liberação automática ≈2 min após worker_done e worker-release depois dela = already_released.
#
# Pendências antes de rodar de verdade:
# Visto no ciclo de 2026-12-19: check --full traz payload como TEXTO com JSON
#   {taskId, dispatchId, outcome, workerSettings}; recibo do start com keptOpen: true e next =
#   lembrete; new-child cria /home/skinner/orca/workspaces/<repo>/<nome> na branch
#   "<usuário GitHub>/<nome>" (ex.: AlexandreSkinner/loop-t01); worker-release -> released.
#   O script NÃO remove as worktrees no fim (fica para depois do /review):
#   worktree rm --worktree path:<wt> --delete-branch apagou as duas branches (integradas).
# CAMINHOS DE PARADA TESTADOS em 2026-12-19 (lab/loop-deterministico/teste-paradas/, Haiku):
#   A outcome=failed ........ "Dispatch ... terminou com outcome=failed"            exit 2  OK
#   B verificação vermelha .. "verificação vermelha em <branch> (log: ...)"          exit 2  OK
#   C conflito add/add ...... t31 integrado, t32 "conflito entre ... e ..."; merge --abort
#                             deixou a worktree limpa (sem MERGE_HEAD)               exit 2  OK
#   D question .............. "chegou 'question' (mensagem ..., Dispatch ...)" e o
#                             comando inbox impresso funciona                       exit 2  OK
#   Observado (antes da limpeza automática): (1) numa parada nada era liberado nem removido;
#   workers new-child têm keptOpen: true e não se liberam sozinhos; (2) no C a integração fica
#   PARCIAL (o 1º ticket a chegar já está na branch de integração); (3) no D, quando o script
#   saía, o worker sem resposta fechava a Task como succeeded sozinho; (4) o recibo do release
#   traz archive {source: transcript, status: captured}, que é a transcrição do agente.
# LIMPEZA AO PARAR TESTADA em 2026-12-19 (teste-limpeza/, Haiku):
#   B verificação vermelha: worktree removida, branch do ticket MANTIDA (tem o commit), Task
#     completed -> failed;
#   C conflito: o ticket integrado perdeu worktree e branch; o que conflitou ficou só com a
#     branch; Task integrada continua completed, a outra -> failed;
#   D question: worker-stop -> state stopped (não fecha mais sozinho), Task -> failed. O Orca
#     deixa uma escalation "Mail did not reach the stopped worker" (resposta que chegou depois);
#   E Ctrl+C real (\x03 pelo terminal send) com 1 worker trabalhando: "interrompido", worker
#     stopped, as 2 Tasks (inclusive a pendente) -> failed, worktree e branch removidas.
#   Visto: "completed" no task-list NÃO quer dizer integrada; o task-update de cancelamento só
#   funciona do terminal coordenador (fora dele: consumer_fenced).
# CONFERIDO NA 1.4.317 em 2026-12-21, só com leitura (run_af0d57359135): task-list, worker-list e
#   inbox --full têm os mesmos campos; as flags usadas aqui seguem no --help. Nenhum ciclo rodado.
#   Run concluída é apagada pelo Orca ~24 h depois da última atividade (stablyai/orca#43322). Uma
#   Run com Task pendente fica para sempre: mais um motivo para o passo 4 da limpar().
# - --setup run também libera os comandos de um orca.yaml ainda não aprovado (1.4.317,
#   worker-start --help): revise o orca.yaml antes de rodar o loop num repositório que tenha um;
# - o worker-start sem --repo, com new-child, supõe que este terminal está na worktree do
#   próprio repositório (o guia só exige --repo para bots e pastas com vários repositórios);
# - o lote de até 4 espera a onda inteira terminar antes de puxar as próximas prontas
#   (mais simples que o "start the rest as those return" do guia, porém mais lento);
# - --setup run supõe o hook da lição 0007 com setupAgentStartupPolicy = wait-for-setup
#   (no teste o setup estava vazio, e o CHECK padrão com pytest precisa do venv dele);
# - integrar() faz fast-forward da branch do ticket (sem commit de merge --no-ff); trocar
#   por um testador-worker se quiser o histórico com um merge por ticket.
