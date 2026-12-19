# Ticket 21: criar um arquivo (teste de verificação vermelha)

Target: este repositório. Change: crie docs/lab-loop/b.md com a única linha "- cenário B".
Constraints: não altere nenhum outro arquivo; não rode testes; não faça push nem PR; não poste em lugar nenhum.
Commit: na branch atual, mensagem "docs(lab-loop): cenário B".
Observable acceptance: git status --short vazio e git log -1 --oneline com o commit. Reporte worker_done --outcome succeeded com as duas saídas no corpo.
