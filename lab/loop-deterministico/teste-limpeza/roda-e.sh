#!/usr/bin/env bash
# Cenário E: Ctrl+C no meio do ciclo de 2 tickets (teste-1.4.314/tickets).
L=/home/skinner/projeto/Learning/Orca/lab/loop-deterministico
cd /home/skinner/projeto/Indices_Financeiros || exit 1
MODELO=haiku bash "$L/loop.sh" "$L/teste-1.4.314/tickets" test/lab-loop-limpeza-e \
  'test -f docs/lab-loop/notas.md' > "$L/teste-limpeza/saida-e.log" 2>&1
echo "FIM exit=$?" >> "$L/teste-limpeza/saida-e.log"
