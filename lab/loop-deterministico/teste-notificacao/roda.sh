#!/usr/bin/env bash
# Cenário A dos testes de parada, para conferir o toast do Windows numa parada real.
cd /home/skinner/projeto/Indices_Financeiros || exit 1
MODELO=haiku bash /home/skinner/projeto/Learning/Orca/lab/loop-deterministico/loop.sh /home/skinner/projeto/Learning/Orca/lab/loop-deterministico/teste-paradas/a test/lab-loop-notificacao 'git log --oneline -1' > /home/skinner/projeto/Learning/Orca/lab/loop-deterministico/teste-notificacao/saida.log 2>&1
echo "FIM exit=$?" >> /home/skinner/projeto/Learning/Orca/lab/loop-deterministico/teste-notificacao/saida.log
