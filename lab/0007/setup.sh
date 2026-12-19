# Setup de worktree do Indices_Financeiros (lição 0007).
# Cole este texto em Settings → Repository → setup do Orca (hook local).
# O Orca roda com bash e set -e: qualquer linha que falhar interrompe o setup.
cd "$ORCA_WORKTREE_PATH"

# 1. Ambiente Python: o venv/ é ignorado pelo git, então toda worktree nova nasce sem ele.
"$HOME/.local/bin/python3.14" -m venv venv
venv/bin/pip install -q -r requirements-dev.txt

# 2. .env FICTÍCIO: os testes só exigem que as variáveis existam.
#    Nunca copie o .env real: um worker não deve enxergar a senha do Oracle.
printf 'ORACLE_USER=teste\nORACLE_PASSWORD=teste\nORACLE_DSN=localhost/teste\n' > .env

# 3. Permissões mínimas do worker. Arquivo fora do git: as regras allow valem sem
#    esperar a confiança na pasta, e as deny valem em qualquer modo, inclusive no Yolo.
mkdir -p .claude
cat > .claude/settings.local.json <<'JSON'
{
  "permissions": {
    "allow": [
      "Bash(venv/bin/python -m pytest *)",
      "Bash(git status *)",
      "Bash(git diff *)",
      "Bash(git log *)",
      "Bash(orca-ide orchestration *)"
    ],
    "deny": [
      "Bash(git push *)"
    ]
  }
}
JSON

echo "SETUP OK: $(venv/bin/python --version), $(venv/bin/pip list 2>/dev/null | wc -l) pacotes"
