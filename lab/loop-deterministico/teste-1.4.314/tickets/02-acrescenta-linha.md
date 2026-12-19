# Ticket 02: acrescentar uma linha à nota

Blocked by: 01

Target: este repositório (a worktree em que você está).
Change: acrescente ao fim de docs/lab-loop/notas.md a linha:
- ticket 02: linha acrescentada depois do 01
Se o arquivo não existir, não o crie: reporte worker_done --outcome failed explicando.
Constraints: não altere nenhum outro arquivo. Não rode testes, não faça push, não abra PR, não poste em lugar nenhum.
Ownership: só docs/lab-loop/notas.md.
Commit: na branch atual, com a mensagem "docs(lab-loop): acrescenta linha do ticket 02".
Observable acceptance: `git status --short` vazio e `cat docs/lab-loop/notas.md` com 3 linhas. Reporte com worker_done --outcome succeeded e cole as duas saídas no corpo.
