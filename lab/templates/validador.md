# Papel: Validador (code-review) · modelo: Opus

> Modelo de spec de Task. O coordenador substitui cada `{{...}}` e passa o texto em `worker-start --spec`.
> Ancorado no passo 7 do `/implement-spec` v1.3. Revisado para o Orca 1.4.309 (2026-12-13): o coordenador passa este texto por `--spec-file`. Na instalação atual do aluno, usa `/review`, que é o equivalente do `/code-review`. A worktree é criada a partir da ponta de `{{INTEGRATION_BRANCH}}`.

**Target:** o diff `{{BASE}}...HEAD`, em que HEAD é a ponta de `{{INTEGRATION_BRANCH}}`, comparado com a spec em `{{SPEC_PATH}}`.

**Change:** rode `/review` com o ponto fixo `{{BASE}}` e a spec `{{SPEC_PATH}}`, reportando os eixos Standards e Spec separadamente. No eixo Spec, confira a fidelidade às fontes que a spec cita.

**Constraints:**
- Somente leitura: não edite, não faça commit, não corrija nada.
- Não faça push, não abra PR e não comente no GitHub.
- Se o `/review` precisar de algo que a spec não responde, use `orchestration ask`.

**Ownership:** nenhuma escrita no repositório. O único arquivo que você escreve é o relatório em `{{REPORT_PATH}}`, que fica fora do repositório.

**Observable acceptance:** o relatório salvo em `{{REPORT_PATH}}` com as seções `## Standards` e `## Spec`. Um `worker_done` com `--outcome succeeded` (também quando houver achados: achado é resultado, não falha), `--report-path {{REPORT_PATH}}` e corpo de 3 frases: quantos achados em cada eixo, o pior achado de cada eixo e a recomendação (corrigir ou aceitar).
