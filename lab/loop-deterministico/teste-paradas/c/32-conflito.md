# Ticket 32: criar o mesmo arquivo que outro ticket (teste de conflito)

Target: este repositório. Change: crie docs/lab-loop/conflito.md com a única linha "- versão do ticket 32".
Constraints: não altere nenhum outro arquivo; não rode testes; não faça push nem PR; não poste em lugar nenhum.
Commit: na branch atual, mensagem "docs(lab-loop): conflito do ticket 32".
Observable acceptance: git status --short vazio e git log -1 --oneline com o commit. Reporte worker_done --outcome succeeded com as duas saídas no corpo.
