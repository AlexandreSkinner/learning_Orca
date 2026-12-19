# Missão reorientada para o fluxo Matt Pocock v1.3

A pedido do aluno, o curso passou a seguir o v1.3.1 das skills (`/to-spec`, `/to-tickets`, `/implement-spec`, `/code-review`, `/pr`, `/retro`, `GLOSSARY.md`). Isso mudou o eixo do curso: o `/implement-spec` já é um coordenador (grafo de tarefas, frontier, implementer/merger/code-review/fixer). O mapa passou a ser "papéis do `/implement-spec` executados como workers do Orca", e não mais "papéis inventados sobre o fluxo antigo". MISSION.md foi atualizado.

**Implications:**
- Três decisões em aberto foram resolvidas pelo próprio v1.3: revisão uma vez, na branch de integração; uma worktree por ticket; o objetivo é a branch, não o PR.
- O "testador" não existe no fluxo do Matt. No curso, ele ocupa o papel do merger (merge + suíte completa na integração), onde ficam as colisões que o Matt cita como limite conhecido.
- A instalação do aluno é anterior ao v1.1 e tem customizações. Atualizar exige portá-las, e essa é a primeira decisão da lição 0003.
- O próprio Matt considera o loop de agente pior que o determinístico. Ser honesto sobre isso quando o aluno avaliar o Orca.
