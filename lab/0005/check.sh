#!/usr/bin/env bash
# Verificação do ensaio 0005, rodada pelo testador/integrador na worktree após o merge.
# Uso: bash check.sh <base>   (ex.: bash check.sh master)
# Falha se: algum arquivo alterado desde <base> estiver fora de docs/lab-0005/,
#           ou algum link relativo em docs/lab-0005/*.md apontar para arquivo inexistente.
set -uo pipefail
base="${1:-master}"
dir="docs/lab-0005"
fail=0

echo "== Arquivos alterados desde $base"
changed=$(git diff --name-only "$base"...HEAD)
echo "${changed:-(nenhum)}"
outside=$(printf '%s\n' "$changed" | grep -v "^$dir/" | grep -v '^$' || true)
if [ -n "$outside" ]; then
  echo "FALHA: arquivos fora de $dir/:"; echo "$outside"; fail=1
fi

echo "== Links relativos em $dir"
if [ -d "$dir" ]; then
  for f in "$dir"/*.md; do
    [ -e "$f" ] || continue
    grep -oE '\]\([^)#]+\)' "$f" | sed -E 's/^\]\(//; s/\)$//' | grep -vE '^[a-z]+://' | while read -r link; do
      if [ -e "$(dirname "$f")/$link" ]; then echo "ok   $f -> $link"
      else echo "FALHA $f -> $link (não existe)"; echo x >> /tmp/.check-0005-$$; fi
    done
  done
  if [ -e /tmp/.check-0005-$$ ]; then fail=1; rm -f /tmp/.check-0005-$$; fi
else
  echo "(pasta $dir ainda não existe)"
fi

[ "$fail" -eq 0 ] && echo "RESULTADO: VERDE" || echo "RESULTADO: VERMELHO"
exit "$fail"
