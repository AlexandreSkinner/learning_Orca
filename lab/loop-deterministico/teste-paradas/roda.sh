#!/usr/bin/env bash
# Testa os caminhos de parada do loop.sh v4. Executar num terminal do Orca.
L=/home/skinner/projeto/Learning/Orca/lab/loop-deterministico
D=$L/teste-paradas
cd /home/skinner/projeto/Indices_Financeiros || exit 1
roda() { # cenário integração check
  MODELO=haiku bash "$L/loop.sh" "$D/$1" "test/lab-loop-parada-$1" "$3" > "$D/saida-$1.log" 2>&1
  echo "FIM exit=$?" >> "$D/saida-$1.log"
}
roda a x 'git log --oneline -1'
roda b x 'test -f docs/lab-loop/nao-existe.md'
roda c x 'git log --oneline -1'
roda d x 'git log --oneline -1'
echo TUDO-FIM > "$D/fim.txt"
