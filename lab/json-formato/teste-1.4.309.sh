#!/usr/bin/env bash
# Teste descartável (1.4.309): formatos JSON que o loop.sh e o brief da 0005 usam.
# Roda num TERMINAL DO ORCA no checkout principal do Indices_Financeiros.
# Rastro: uma Run "Teste 1.4.309 (descartável)", duas Tasks encerradas e uma terceira
# Task de um worker Haiku que só lê (git status / git log) em --worktree current.
set -uo pipefail
O=orca-ide
D="$(cd "$(dirname "$0")" && pwd)/saidas-1.4.309/terminal"
mkdir -p "$D"; rm -f "$D"/*
p() { local n=$1; shift; "$@" > "$D/$n.json" 2> "$D/$n.err"; echo "$n exit $?" >> "$D/00-exits.txt"; }
id_de() { python3 -I -c '
import json, sys
def walk(x, pre):
    if isinstance(x, str) and x.startswith(pre): yield x
    elif isinstance(x, dict):
        for v in x.values(): yield from walk(v, pre)
    elif isinstance(x, list):
        for v in x: yield from walk(v, pre)
print(next(walk(json.load(open(sys.argv[1])).get("result"), sys.argv[2]), ""))' "$1" "$2"; }

# A. O ambiente do terminal
env | grep -E '^ORCA_|^WSL_DISTRO' | sed -E 's/(PAIRING_CODE|TOKEN|SECRET)=.*/\1=<omitido>/' | sort > "$D/A-env.txt"
p A-runlist-sem-flag      $O orchestration run-list --json
p A-runlist-env-local     $O orchestration run-list --environment local --json

# B. Run, Tasks, ready, check (como o teste de outubro)
p B1-run-create   $O orchestration run-create --objective "Teste 1.4.309 (descartável)" --json
p B2-run-current  $O orchestration run-current --json
p B3-task-create-1 $O orchestration task-create --task-title "Teste T1" --spec "Não executar. Task de teste de formato." --json
T1=$(id_de "$D/B3-task-create-1.json" task_)
p B4-task-create-2 $O orchestration task-create --task-title "Teste T2" --spec "Não executar. Task de teste de formato." --deps "[\"$T1\"]" --json
T2=$(id_de "$D/B4-task-create-2.json" task_)
p B5-ready-antes  $O orchestration task-list --ready --json
p B6-check-peek   $O orchestration check --peek --json
p B7-t1-completed $O orchestration task-update --id "$T1" --status completed --result "teste de formato" --json
p B8-ready-depois $O orchestration task-list --ready --json
p B9-t2-cancel    $O orchestration task-update --id "$T2" --status failed --result cancelled --json

# C. Um worker de verdade, só leitura
cat > "$D/C-spec.md" <<'SPEC'
Teste de formato do curso (descartável). Só leitura.

Target: o repositório em que você está.
Change: nenhuma. Rode `git status --short` e `git log --oneline -1`.
Constraints: não edite, não crie e não apague arquivos; não faça commit, push nem PR.
Observable acceptance: um worker_done com --outcome succeeded cujo corpo traz as duas saídas.
SPEC
p C1-worker-start $O orchestration worker-start --spec-file "$D/C-spec.md" --task-title "Teste worker 1.4.309" --worktree current --agent claude --model haiku --json
DISP=$(id_de "$D/C1-worker-start.json" dispatch_)
echo "$DISP" > "$D/C-dispatch.txt"
p C2-check-wait   $O orchestration check --wait --types worker_done,escalation --timeout-ms 300000 --json
p C3-check-again  $O orchestration check --json
p C4-worker-show-full $O orchestration worker-show --dispatch "$DISP" --full --json
p C5-worker-list  $O orchestration worker-list --json
p C6-worker-release $O orchestration worker-release --dispatch "$DISP" --json
p C7-worker-list-depois $O orchestration worker-list --json
p C8-task-list    $O orchestration task-list --json
echo FIM > "$D/ZZ-DONE"
