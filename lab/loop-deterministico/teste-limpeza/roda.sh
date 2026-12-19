#!/usr/bin/env bash
# Testa a limpeza ao parar (limpar()) com os cenários B, C e D de teste-paradas/.
L=/home/skinner/projeto/Learning/Orca/lab/loop-deterministico
D=$L/teste-limpeza
cd /home/skinner/projeto/Indices_Financeiros || exit 1
roda() { # cenário check
  MODELO=haiku bash "$L/loop.sh" "$L/teste-paradas/$1" "test/lab-loop-limpeza-$1" "$2" > "$D/saida-$1.log" 2>&1
  echo "FIM exit=$?" >> "$D/saida-$1.log"
}
roda b 'test -f docs/lab-loop/nao-existe.md'
roda c 'git log --oneline -1'
roda d 'git log --oneline -1'
echo TUDO-FIM > "$D/fim.txt"
