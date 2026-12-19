#!/usr/bin/env bash
# Roda o ciclo de teste do loop.sh v4 (1.4.314). Executar num terminal do Orca na raiz do Indices_Financeiros.
D=/home/skinner/projeto/Learning/Orca/lab/loop-deterministico
LOG=$D/teste-1.4.314/saida.log
cd /home/skinner/projeto/Indices_Financeiros || exit 1
MODELO=haiku bash "$D/loop.sh" "$D/teste-1.4.314/tickets" test/lab-loop-integracao \
  'test -f docs/lab-loop/notas.md && git log --oneline -3' > "$LOG" 2>&1
echo "FIM exit=$?" >> "$LOG"
