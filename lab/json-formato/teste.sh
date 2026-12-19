#!/usr/bin/env bash
# Teste descartável: confirma o formato JSON de run-create, task-create, task-list --ready e check.
# Rodar num TERMINAL DO ORCA (o check exige o terminal vinculado à Run).
# Não inicia worker, não cria worktree, não toca em repositório.
# Rastro que fica: uma Run "Teste de formato JSON (descartável)" com duas Tasks encerradas.
set -uo pipefail
O=orca-ide
D="$(cd "$(dirname "$0")" && pwd)/saidas"
mkdir -p "$D"

# Primeiro "task_..." que aparecer em result (o caminho exato é o que estamos descobrindo).
task_id() { python3 -I -c '
import json, sys
def walk(x):
    if isinstance(x, str) and x.startswith("task_"): yield x
    elif isinstance(x, dict):
        for v in x.values(): yield from walk(v)
    elif isinstance(x, list):
        for v in x: yield from walk(v)
print(next(walk(json.load(open(sys.argv[1])).get("result")), ""))' "$1"; }

passo() { echo "== $1"; shift; "$@" --json > "$D/$NOME.json" 2>&1; echo "   -> saidas/$NOME.json (exit $?)"; }

NOME=01-run-create   passo "1. run-create"  $O orchestration run-create --objective "Teste de formato JSON (descartável)"
NOME=02-run-current  passo "2. run-current" $O orchestration run-current

NOME=03-task-create-1 passo "3. task-create T1" $O orchestration task-create --task-title "Teste JSON T1" --spec "Não executar. Task de teste de formato."
T1=$(task_id "$D/03-task-create-1.json"); echo "   T1=$T1"
[ -z "$T1" ] && { echo "Não achei o id da T1. Pare aqui e mostre saidas/ ao professor."; exit 1; }

NOME=04-task-create-2 passo "4. task-create T2 (depende de T1)" $O orchestration task-create --task-title "Teste JSON T2" --spec "Não executar. Task de teste de formato." --deps "[\"$T1\"]"
T2=$(task_id "$D/04-task-create-2.json"); echo "   T2=$T2"

NOME=05-ready-antes   passo "5. task-list --ready (espera-se só T1)" $O orchestration task-list --ready
NOME=06-check-peek    passo "6. check --peek (caixa vazia)"         $O orchestration check --peek

NOME=07-t1-completed  passo "7. marca T1 como concluída"            $O orchestration task-update --id "$T1" --status completed --result "teste de formato"
NOME=08-ready-depois  passo "8. task-list --ready (espera-se só T2)" $O orchestration task-list --ready

NOME=09-t2-cancel     passo "9. cancela T2"                          $O orchestration task-update --id "$T2" --status failed --result cancelled
NOME=10-task-list     passo "10. task-list final"                    $O orchestration task-list

echo "Pronto. Avise o professor: as saídas estão em $D"
