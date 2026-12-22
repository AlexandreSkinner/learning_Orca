# Notas do professor

> **Renumeração (2026-10-25, pedido do aluno):** a numeração passou a seguir a ordem de estudo. Antiga → nova: 0003 (ensaio) → **0005**, 0004 (CLI) → **0003**, 0005 (skill orchestration) → **0004**. `lab/0003/` virou `lab/0005/` (branch do ensaio: `docs/lab-0005-integracao`, worktrees `lab-0005-*`, pasta `docs/lab-0005/`). O que está abaixo desta nota e nos learning-records anteriores usa a **numeração antiga**. A próxima lição nova (código Python) é a **0006**.

## Preferências do aluno
- Idioma: português.
- Equilíbrio entre teoria e prática em cada lição: um bloco conceitual curto, um passo real no Orca e um quiz.
- Não gostou de perguntas de múltipla escolha empilhadas logo de saída. Preferiu explicar com as próprias palavras.
- **Iniciante na CLI do Orca; usa só a IDE** (2026-10-24). Todo comando novo deve ser explicado e ancorado no que ele vê na janela. Ver LR-0004 e lição 0004.

## Ambiente
- Orca instalado no **Windows**; projetos no WSL (ex.: Nota_Fiscal, Indices_Financeiros).
- **Executável no WSL: `orca-ide`** (`~/.local/bin/orca-ide`), o lançador que o Orca instala e que chama `C:\Users\alexa\AppData\Local\Programs\orca\resources\bin\orca.exe` via PowerShell. `orca` puro dá `command not found` nos terminais do Orca. `ORCA_CLI_COMMAND` não vem definido. Com o app aberto, `orca-ide status` responde `runtime.state: ready` (confirmado em 2026-10-23); o `not_running` do primeiro teste era o app fechado.
- No dia a dia, o aluno usa **terminais dentro do Orca** (shell WSL/zsh) com Claude Code (Opus 5.5). Projetos no Orca: Indices_Financeiros (worktree `feature/ambiente-multishopping`) e Nota_Fiscal (`master`).
- **Laboratório natural:** `/home/skinner/projeto/Indices_Financeiros` já está configurado para as skills do Matt: `docs/agents/` (issue-tracker GitHub, triage-labels, domain), `CONTEXT.md`, `docs/adr/0001-…`, remote no GitHub. Há requisitos reais em `docs/Multishopping/` que podem virar PRD.
- Nunca rodar `orca` puro no WSL fora de um terminal do Orca (é o leitor de tela do GNOME).
- Modelos desejados nos papéis: Opus, Sonnet, Haiku (mapeamento a decidir).

## Decisões em aberto
- **Curso reorientado para o v1.3.1 das skills (2026-10-23, pedido do aluno).** Papéis ancorados no `/implement-spec`: coordenador = orquestrador, desenvolvedor = implementer + fixer, testador = merger + suíte na integração, validador = `/code-review` na branch de integração.
- **DECIDIDO (2026-10-23): v1.3 como referência conceitual; a instalação atual (pré-v1.1, customizada) fica como está.** Não rodar `npx skills update`. Na prática, os workers usam as skills instaladas: o dev usa `/tdd` (com modo AFK, que ajuda), o validador usa `/review` (equivalente ao `/code-review`) e os tickets vêm do `/to-issues` (mesmo grafo com "Blocked by"). O coordenador segue a *lógica* do `/implement-spec` descrita no spec dele, sem depender da skill instalada.
- Mapeamento modelo ↔ papel (proposta: Opus coordena e valida, Sonnet desenvolve, Haiku integra/testa com escalação de conflitos).
- ~~Migrar CONTEXT.md → GLOSSARY.md~~: **não migrar**. As skills instaladas leem `CONTEXT.md`.
- Hipótese do user_takeover: interagir com a aba do worker. Testar lendo só por `worker-read`.
- Resolvidas pelo v1.3: revisão duplicada (dev roda só `/tdd`), worktree por ticket (sim, baseada na integração), GitHub (objetivo é a branch de integração; o coordenador cuida do draft PR e do `/pr`).

## Configuração do projeto no Orca (Indices_Financeiros)
- Settings (print de 2026-10-23): Default Worktree Base = origin/master (= master local, 679d336); External worktrees = Hide; GitHub = ambient gh login (o Orca injeta token nas chamadas gh); Setup Script: o aluno disse que estava vazio, mas **`orca-ide repo list --json` (2026-10-24) mostra `scripts.setup: "npm install"` com `setupRunPolicy: run-by-default`**. Pedi a ele que confira (lição 0004, passo 3). O projeto é Python (requirements.txt / requirements-dev.txt, sem orca.yaml). O ensaio 0003 usa `--setup skip` mesmo assim. Para a 0005 (código Python), o testador precisa de um setup de verdade (venv + `pip install -r requirements-dev.txt`).

## Próximo passo planejado
- Lição 0003 publicada (2026-10-23): ensaio geral com o time completo (Opus coordena via `lab/0003/BRIEF-coordenador.md`, templates em `lab/templates/`, spec só de docs com 3 tickets, integração `docs/lab-0003-integracao`, avanço da integração por `git push . HEAD:refs/heads/...`, testado num repositório descartável). Aguardando o relatório do coordenador + auditoria. Modelos aprovados: Opus coord/validador, Sonnet dev, Haiku testador. `worktree rm` apaga a branch local quando consegue provar que foi integrada.
- Lição 0002 **concluída na prática** (LR-0002). Pendências: confirmar `launch.effective` e a causa do `user_takeover`; aluno ainda não fez o quiz da 0002. Próxima: lição 0003, coordenador Opus conduzindo a Run (skill orchestration) + specs dos papéis.
- Aprovado (2026-10-23): Indices_Financeiros é o laboratório oficial do curso. Lição 0002 usa tarefa só de leitura em `--worktree current`, sem branch nova. Lições que alterarem código devem criar branch `feature/`/`fix/` a partir da master (regra git do aluno).

## Onde paramos (2026-10-23, pausa do aluno)
- Lição 0003 pronta, mas o **ensaio ainda não foi rodado**. Nada foi criado no laboratório: nem Run, nem branch `docs/lab-0003-integracao`, nem worktrees.
- Ao retomar: (1) pedir ao aluno a previsão de quantos `worker-start` e em que ordem; (2) aluno roda `claude --model opus` num terminal do Orca no Indices_Financeiros e cola a frase do passo 2; (3) auditar o relatório (passo 5).
- Pendências: o aluno ainda não fez os quizzes da 0001 revisada, da 0002 e da 0003. Ainda falta confirmar `launch.effective` e testar a hipótese do user_takeover; o ensaio cobre as duas coisas.
- Resíduo da 0002: a Run `run_d37dc0aa6fd8` está concluída; o terminal do worker ficou `retained` (o aluno ia fechar a aba manualmente).

## Atualização (2026-10-24)
- O aluno pediu uma introdução à CLI antes do ensaio. Criei a **lição 0004 (A CLI do Orca)**, pré-requisito da 0003 (a 0003 agora linka a 0004), mais `reference/cli-orca.html` e o componente `assets/drill.js` (exercício de digitar o comando).
- A lição planejada antes como "0004" (código Python, setup real, permissões AFK) passa a ser a **0005**.
- ~~Com o app fechado, run-list responde~~: **retirado**. O `run-list` voltou com o mesmo `runtimeId` (632dc936…) do runtime vivo, então o app provavelmente estava subindo entre as chamadas. Não ensinar isso sem novo teste.
- 2026-10-24: o aluno fez a prática 1 (status ready, appVersion 1.4.239; a cópia do guia de orquestração em .sources é da 1.4.237). A capability `settings.agent-launch.auto-permissions.v1` está presente: útil na 0005.
- Próximo: aluno faz a 0004 (prática + drill + quiz) → depois a previsão de `worker-start` e o ensaio 0003.
- 2026-10-24: `launch.effective.model = haiku` da 0002 **confirmado** (worker-show). O `worker-read` de `ctx_3b67b5ceec97` dá `worker_identity_changed` (sem processo e sem arquivo, por causa do takeover). A lição 0004 agora tem blocos "Resposta" em todos os 7 itens da prática (pedido do aluno: tabela campo/valor/significado + "vale nota"). **Seguir esse padrão nas próximas práticas.**
- O worktree principal do Indices_Financeiros está na branch `feature/ambiente-multishopping` (isMainWorktree: true, head = master 679d336). Não é uma worktree separada.

## Atualização (2026-10-25)
- Pedido do aluno: lição sobre a skill `orchestration` que o Orca instala, comparada com a orquestração pela CLI. Criei a **lição 0005 (skill orchestration)** e `reference/skill-orchestration.html`. A 0005 fica antes do ensaio 0003 (nav: 0004 → 0005 → 0003).
- A lição de código Python (setup real, permissões AFK), antes planejada como 0005, passa a ser a **0006**.
- Fatos verificados hoje: Orca 1.4.240; o guia ganhou 2 linhas em relação à cópia 1.4.237 (worker abre ajudantes com `worker-start --spec` sem `run-create`). Cópia nova em `.sources/orchestration-kernel-1.4.240.md`. O stub tem 66 linhas, link `~/.claude/skills/orchestration -> ~/.agents/skills/orchestration`, origem `stablyai/orca` (lock de 17/10). `orca-ide skills install`/`installed` dão `invalid_environment` no WSL (encaminham para o host Windows).
- `coordinator-start/stop`, `run`, `run-stop`: aposentados, sem efeito (doc oficial + `--help`). A ideia de que era um laço de polling vem dos nomes das flags (`--max-concurrent`, `--poll-interval-ms`). Apresentei isso como inferência.
- Na auditoria do ensaio 0003: procurar na transcrição do Opus o `--reference placement-and-remote` (worktree por ticket).
- 2026-10-25, pergunta do aluno: "o worker também lê a skill?". Respondi que pode ler, mas não depende dela: o preamble é autoritativo e o guia só entra se surgir dúvida (gate `worker-contract`). Teste combinado para o ensaio 0003: procurar `skills get orchestration` no `worker-read` de cada worker, antes do release.
- 2026-10-25: passo 2 da 0003 agora começa com `/orchestration` (pedido do aluno), com nota explicando: a barra garante a skill, o pedido "supervisione e coordene" define o papel.
- 2026-10-25: navegação unificada em `assets/course.js` (anterior/índice/próxima; numeração = ordem de estudo) e `index.html` na raiz. **Toda lição nova: acrescentar em LESSONS/REFS do course.js** e usar `<nav class="lesson-nav" data-course="NNNN" data-root="../"></nav>`.
- 2026-10-25: aluno rodou `lab/json-formato/teste.sh` (Run descartável `run_5e32025fb8c9`, T1 concluída, T2 cancelada). Formatos confirmados e registrados em `reference/cli-orca.html` (seção "Formato JSON"). Pendente: campo do id da Delivery no `check` com mensagens (observar no ensaio 0005). Contexto: o aluno pediu uma explicação do loop determinístico (script sobre a CLI). Construir esse loop segue fora do escopo até o ensaio, mas é candidato a lição futura.
- 2026-10-25: rascunho do loop determinístico em `lab/loop-deterministico/loop.sh` (NÃO rodar ainda). Marcadores [confirmado] nos campos JSON verificados; pendências no fim do arquivo (id da Delivery, integrar(), base-branch/setup, tratamento de ask).

## Atualização (2026-12-13)
- Pedido do aluno: lição sobre o **bot do Orca**. Criei a **lição 0006 (O bot do Orca)** e `reference/bots-orca.html`. A lição de código Python (setup real, permissões AFK), antes planejada como 0006, passa a ser a **0007**.
- Orca agora na **1.4.309** (antes 1.4.240). Bots chegaram na 1.4.265 (beta, 19/11). Guias novos salvos em `.sources/orca-1.4.309/` (orca-cli + referências bots, automations, slack-cards, composio, google-setup, bot-import). O kernel de orchestration da 1.4.309 **não** foi recopiado: fazer diff antes da próxima lição de orquestração.
- Domínio da doc mudou: onorca.dev → orca.dev (redirect 307). Links antigos das lições ainda funcionam.
- ~~"Unknown command" nos verbos de `bot`/`automations`~~: **erro meu** (zsh não divide `$c`; o comando chegou como uma palavra só). Os verbos existem. Os comandos `bot`/`slack`/`gmail` são ferramentas do próprio bot durante um run, não do aluno.
- Fatos que importam no ambiente do aluno: permissão padrão de chat = Full access (lição manda trocar para Ask for approval); **no Windows os chats de bot terminam quando o app fecha**; o bot só trabalha com o PC ligado.
- Pendências da 0006 (respostas da prática não verificadas por mim): caminho da pasta do bot (Windows ou WSL?), nomes reais dos arquivos (doc cita "soul" e `MEMORY.md`; SOUL.md aparece só no guia), local do seletor de permissão. Pedir ao aluno que cole o passo 4.
- Missão **não** foi alterada. Ganchos com a missão: bot como coordenador persistente; `automations watch-pr` para vigiar o PR depois do `/pr`. Perguntar ao aluno se bots entram na missão antes de planejar lições de conectores.

## Atualização (2026-12-13, lição 0007)
- Aluno pediu a lição de código Python. Criei a **lição 0007 (Worktree pronta para Python)**, `reference/worktree-pronta.html`, `lab/0007/setup.sh` e `lab/0007/SPEC-worker.md`.
- **Ensaio 0005 parece não ter sido rodado**: não há branch `docs/lab-0005-integracao` nem `lab/0005/review.md`. O Indices_Financeiros está na `master` (916e91b, release 1.2.0). Perguntar ao aluno.
- Fatos verificados num clone descartável (scratchpad): `python3` do sistema = 3.12; projeto pede 3.14 (`~/.local/bin/python3.14`, uv). Testes exigem `ORACLE_USER/PASSWORD/DSN`; valores fictícios bastam (192 passed, 1,1 s). Setup completo com PATH mínimo: ≈9 s. Tudo que o setup cria é ignorado pelo git.
- O `.claude/settings.local.json` do checkout principal libera `git push *`, `gh pr *` e `sudo apt …`. Não vai para worktrees novas, mas um worker em `--worktree current` herda.
- Claude Code 2.1.346 (auto mode é o padrão interativo desde 2.1.283). Docs: "Deny rules block in every mode, including bypassPermissions"; allow de settings.local.json fora do git não espera confiança.
- Não verificado: se o setup do Orca roda no WSL (bash) ou no Windows (.cmd) para este repo; onde exatamente fica o campo de setup em Settings → Repository; se a worktree nova mostra o diálogo de confiança do Claude. A prática da 0007 responde.
- **Decisão pendente do aluno:** modo de Agent Permissions do time (recomendei Auto + regras do setup). Depois: transformar o hook em `orca.yaml` por PR.
- **Guia de orquestração 1.4.309 reescrito** (cópias em `.sources/orca-1.4.309/orchestration-*.md`): workers liberam sozinhos ≈2 min após `worker_done` (`autoReleaseAt`); "Never poll or run watch scripts" — scripts devem usar `check --peek`, nunca consumir/`--ack`. Isso **afeta `lab/loop-deterministico/loop.sh`** e o BRIEF da 0005: revisar antes de rodar. `worktree rm` agora mantém a branch sem `--delete-branch`.

## Atualização (2026-12-13, revisão 1.4.309)
- Pedido do aluno: revisar `lab/loop-deterministico/loop.sh` e o brief da 0005. Feito. Resumo com fontes em `lab/REVISAO-1.4.309.md`; versões antigas em `lab/_arquivo-1.4.240/`.
- Brief: merges viraram Tasks do grafo (dev-01, dev-02, merge-01, merge-02→merge-01, dev-03→merges, merge-03, review); specs por `--spec-file` em `lab/0005/specs/`; `new-child`; parallel-start; termina o turno em vez de esperar; sem `--ack`; auto-release; `worktree rm --delete-branch`.
- Templates: dev `succeeded` mesmo com critério falho (listar no corpo); testador `failed` quando não avança a integração; validador `succeeded` com achados.
- loop.sh v2: `integrar()` implementado e testado em repo descartável (FF, merge da ponta, conflito → abort + parada). Pendências só de formato JSON (precisam do app aberto).
- Referências atualizadas: `skill-orchestration.html` (seção "Mudanças na 1.4.309"), `cli-orca.html` (id da Delivery resolvido). Lição 0005 ganhou nota de revisão e checklist novo.
- Ainda vale do resto: ensaio 0005 nunca rodou; lição 0007 aguarda a prática.

## Atualização (2026-12-13, verificação com o app aberto)
- **Arquitetura nova:** WSL = servidor pareado "Ubuntu-24.04 (WSL)" (id `wsl:ubuntu-24.04`, runtime 1.4.308). Windows `local` sem repositórios. Num terminal do Orca no WSL: `ORCA_CLI_COMMAND=/home/skinner/.orca/cli/bin/orca` (CLI Linux nativa; `orca-ide` ali também é nativo), `--environment local` = WSL. Fora do Orca: `orca-ide` → Windows; usar `--environment 'Ubuntu-24.04 (WSL)'`. **Corrige** a nota antiga "ORCA_CLI_COMMAND não vem definido".
- Repo id Indices_Financeiros (WSL): `e6475a24-36c8-4b44-82a9-199ad413b3f0`; Nota_Fiscal: `37d69f51-0dd0-41bd-a4e9-74c8c9fad773`. Setup hoje vazio (`hookSettings.scripts.setup: ""`, run-by-default, start-immediately). Nota_Fiscal tem `agentWorkspaceTrust: pre-trust` (significado não documentado; provável ligação com "Folder trust" — inferência).
- Doc: "Folder trust — on by default" → worktree nova não para no diálogo de confiança. Resolve a dúvida da 0007.
- Formatos JSON 1.4.309 confirmados (tabela em `reference/cli-orca.html`); loop.sh v3 corrigido e trechos de parsing testados contra saídas reais.
- Teste deixou rastro: Run `run_e63a80dffc3d` (descartável, 3 Tasks encerradas, worker Haiku liberado/arquivado). Aba de teste fechada.
- **Armadilha do professor:** o Bash daqui é zsh — `orca-ide $c` com `c="a b"` passa uma palavra só. Usar `${=c}`.

## Atualização (2026-12-17)
- Pedido do aluno: índice em cartões clicáveis (estilo CompozyOS / grill_with-docs). `renderIndex` em `assets/course.js` agora gera cartões; cada lição em LESSONS tem `tag` e `cmd` (linha de comandos-chave), além de `title`/`blurb`. Referências também viram cartões (`data-course-refs`). **Lição nova: preencher tag, blurb e cmd.**
- 2026-12-17: **Orca instalado = 1.4.313** (o aluno confirmou; o CLI do WSL respondia 1.4.312). Revisei o trecho "Com franqueza" da 0006 contra a doc atual e as notas 1.4.310–313. A doc ainda diz *"chats on Windows or remote hosts still end with the app"*. Não diz mais "beta". O histórico do chat fica guardado (página security). Nenhuma página diz que o bot substitui o coordenador; a página `orca.dev/docs/cli/orchestration` não foi lida. Que o WSL pareado conta como "remote host" é inferência. Trecho reescrito; versão da 0006 → 1.4.313. Kickers da 0006 e de `reference/bots-orca.html` atualizados (1.4.313; "lançado como beta na 1.4.265"). O corpo da referência não foi reconferido frase a frase.
- 2026-12-17: `reference/bots-orca.html` revisada inteira contra a doc (bots, security, connectors, use-cases) e as notas 1.4.310–313. As refs CLI bots/automations quase não mudaram da 1.4.309 para a 1.4.313 (só um parágrafo novo: regra `from=@bot` no Slack). Cópias em `.sources/orca-1.4.313/`. Correções: troca de agente pelo seletor no Home Chat (não "Settings → Agent"; mantém histórico desde a 1.4.311); `/clear` em vez do botão New Home Chat (1.4.310); conectores novos Telegram/Discord/MCP; Orca Cloud agora inclui Discord, Telegram fica fora; os 4 modos de permissão; Look around e arrumação noturna da memória; grupos podem ter bots de computadores pareados, mas os de WSL pareado ficam fora por ora (nota da 1.4.313, resumo não conferido palavra por palavra); "só o dono cria bots" → "nada nasce sem Create bot". Lição 0006 corrigida (seletor de agente no Home Chat). **A verificar:** a mesma frase diz que "Este computador" é o Windows; com o WSL pareado (nota de 2026-12-13), o seletor de computador pode oferecer o WSL.

## Atualização (2026-12-18, lição 0008)
- Pedido do aluno: explorar o `watch-pr` citado na 0006. Criei a **lição 0008 (Vigiar o PR)**, `reference/vigiar-pr.html` e o componente **`assets/decide.js`** (cenários com um conjunto fixo de ações, para treinar regras de decisão). A 0006 agora linka a 0008.
- **Orca 1.4.314** (CLI do WSL). Cópias em `.sources/orca-1.4.314/` (ref-automations, ref-bots, orchestration-kernel). Novidade da 1.4.314: o guia manda o bot usar um **prompt aprovado de 2 tentativas** com filtro do Who can ask no `watch-pr`; `ref-bots` virou um índice curto de 24 linhas, com guias por tópico (`slack`, `google`, `items`, `takeover`…).
- Fato-chave: um worker terminado recebe follow-up por `send --to dispatch:<id>` (reabre a conversa), mas **só a conversa que coordena a Run** pode mandar (`consumer_fenced`). → O ciclo PR→correção só fecha se o bot coordenar a Run. Resposta parcial à dúvida da 0006 ("o bot substitui o coordenador?").
- Indices_Financeiros **não tem CI** (`.github/workflows` ausente): `ci_*` nunca disparam. Candidato a lição: workflow do GitHub Actions com pytest (precisa dos `ORACLE_*` fictícios, ver nota da 0007).
- 2026-12-18: `orca bot list` vazio no WSL **e** no Windows (mesmo runtimeId); `automations list` vazio. O `lab-indices` da 0006 não existe, ou nunca foi criado. Perguntar ao aluno. As pendências da 0006 (pasta do bot etc.) continuam abertas.
- A página `orca.dev/docs/bots/automations` dá 404. O `watch-pr` só aparece no guia embutido.
- Leitura minha, não verificada: a contagem de tentativas (a espera da tentativa 3 só chama o dono) e o "checks green" sem nenhum check. Também não sei o que acontece com uma espera que vence com o app fechado.
- Prática da 0008 usa o PR #58 (aberto em 2026-12-18), com espera só de leitura de 30 min.

## Atualização (2026-12-18, lição 0009)
- **Preferência do aluno:** "não quero dar permissão a cada passo". Não pedir confirmação a cada etapa: escrever direto lição, referência, notas e missão quando o pedido estiver claro. Evitar ferramentas que geram prompt de permissão desnecessário (ele negou um web-fetch extra). Vale também para o desenho dos bots dele: o controle humano fica num ponto só (o merge), não em cada comando.
- Lição **0009 (Build Windows depois do merge)** + `reference/build-apos-merge.html`. MISSION.md ganhou o item "Depois do PR" (LR-0005).
- Fatos conferidos: espelho `C:\dev\Indices_Financeiros` na `master`, origin = `\\wsl.localhost\Ubuntu-24.04\home\skinner\projeto\Indices_Financeiros`; carimbo `BUILD_COMMIT.txt` = 916e91b; desde então só `docs/python_para_devs_node.md` mudou; PR #58 só mexe em 3 arquivos de `docs/` → merge do #58 = "build pulado" (teste seguro). Exe publicado em 14/12. A skill mora em `C:\Users\alexa\.claude\skills\` (symlink no WSL).
- `--precheck` vale só para runs agendados, não para eventos. Em regras só de eventos do GitHub, `--results-to` vem com `thread` por padrão (comentaria no PR), por isso a lição usa `chat`.
- Não verificado: o que Accept edits e Approve for me fazem com comandos de shell; se o Claude Code do bot carrega `~/.claude/skills`; de que lado o bot mora (passo 3 da 0009 responde).

## Atualização (2026-12-19, skills Pocock v1.3.2)
- O aluno avisou da v1.3.2 (release de 29/10, patch). Revisei a lição 0001 e `reference/mapa-pocock-orca.html`: sem renomeações no fluxo; marquei com `.tag-new` (componente novo em style.css) três pontos: to-tickets com dependência nativa + sub-issue e sem "Blocked by" no corpo; "fresh context window" por subagente (o Orca já faz isso); tdd com nota por seam; code-review procura todos os arquivos de padrões; setup oferece `git mv` CONTEXT→GLOSSARY (recusar). Acrescentei uma pergunta ao quiz da 0001 (agora são 9).
- Cópias em `.sources/pocock-v132/`. Curiosidade: as cópias de `.sources/pocock-v13/` já tinham parte dessas mudanças (tdd, to-tickets, implement sem diff), porque vieram da main depois da v1.3.1.
- Impacto prático hoje: nenhum, porque a instalação continua pré-v1.1 e o /to-issues escreve "Blocked by" no corpo. Passa a importar se o aluno atualizar: o coordenador precisa ler os bloqueios nativos. gh 2.104 instalado (≥ 2.94, então tem `--blocked-by`/`--add-sub-issue`).
- O release também mexe no `teach` (posição da resposta certa varia; o quiz.js já embaralha) e acrescenta o `chief-of-staff` em in-progress (fora da missão).

## Revisão geral para o Orca 1.4.314 (2026-12-19)
- Pedido do aluno: revisar todas as lições contra a versão atual. Cópias dos guias em `.sources/orca-1.4.314/` (kernel, orca-cli, automations, bots e 7 refs de orquestração).
- **Correções de fato:**
  - 0002: o `check` consome e marca o lote, e o `--ack` é opcional (antes: "a Delivery se repete até o --ack"). O release não guarda mais um arquivo da saída (o `worker-read` lê a transcrição enquanto ela existir). Release automático. `--environment local`. Quiz ajustado.
  - 0003: `orca`/`orca-ide` nos terminais do Orca = CLI nativa do WSL (`$ORCA_CLI_COMMAND`); fora deles, `orca-ide` → Windows. Tabela de verbos: sai `worker-retain`, entram `worker-keep-open`, `brief`, `approve`/`deny`; `coordinator-start`/`run`/`run-stop` = Unknown command.
  - 0004: **reescrita** (a antiga está em `lab/_arquivo-1.4.240/`). O guia tem seções novas (Recipe, When Orca wakes you, Task spec, Safety, References). Saíram as refs `worker-contract` e `legacy-contract-migration`; entraram `worker-teardown` e `parallel-start`. Stub com 75 linhas (atualizado em 21/11). Roteamento novo: pesquisa e leitura ficam com os subagentes do Claude. Coordenador termina o turno.
- **Ajustes menores:** 0001 (citação da coordinator-loop), 0005 (keepOpenByDefault em worktree nova; follow-up ao mesmo worker), 0006 (citação do `bot reply --help`; ref-bots virou índice).
- **Melhoria por recurso novo:** 0007 ganhou `approve`/`deny` e a opção "Let coordinators approve worker permission prompts" como meio-termo na decisão de permissões. Não testado.
- Referências atualizadas: skill-orchestration (reescrita), mapa-pocock-orca (loop do coordenador), cli-orca (`archive`).
- Sem mudança: 0008, 0009 (escritas na 1.4.314), worktree-pronta, bots-orca, vigiar-pr, build-apos-merge.
- `launch.effective` não aparece mais em nenhum `--help`/guia da 1.4.314 (só visto nos recibos com `--full`).
- **lab/**: o BRIEF da 0005 e os templates estão alinhados com a 1.4.309 e continuam válidos; não usam `--ack`. `lab/loop-deterministico/loop.sh` revisado para a 1.4.314 (v4, ver nota abaixo).
- 2026-12-19, **loop.sh v4** (a v3 está em `lab/_arquivo-1.4.240/loop-v3-1.4.309.sh`). Formatos reconferidos só com leitura na Run `run_e63a80dffc3d`: iguais aos da 1.4.309. **Exceção:** a visão concisa "keep[s] only payload ids", e o `outcome` some do payload do `worker_done` (visto no `inbox`). Mudanças:
  - `check --full`, com fallback para `worker-show result.state`;
  - falha do `check` vira parada com `--retry-request`;
  - no máximo 4 starts por vez;
  - recibo do start com `next` vira parada;
  - `escalation` (incluindo pedido de permissão) vai para o humano, com o comando de `inbox --full`;
  - here-string removida;
  - bug antigo corrigido: o laço lia as mensagens pelo stdin, que o pytest e o git podiam consumir (agora usa o fd 3).
  - Não testado na 1.4.314: `check --full` real, `run-create`/`task-create` (criam estado) e um ciclo completo.
- 2026-12-19, **primeiro ciclo completo do loop.sh v4** (pedido do aluno). Rodou num terminal do Orca criado por `terminal create` no Indices_Financeiros (`teste-1.4.314/roda.sh`, `MODELO=haiku`, 2 tickets só de docs, integração em `test/lab-loop-integracao`). Resultado: Run `run_c72b1514e117`, 2 ondas, 2 fast-forwards, exit 0.
  - A 1ª tentativa parou por causa de uma regra minha: o `next` do recibo do start é só um lembrete. Corrigido: agora a parada só acontece se faltar o `dispatchId`. Essa tentativa deixou a Run `run_af0d57359135` (Task 02 pendente; não há comando para apagar Run).
  - Confirmado: `check --full` traz o payload como texto com o outcome; `keptOpen: true` nas worktrees novas; a branch do `new-child` sai como `AlexandreSkinner/<nome>`; o `worktree rm --delete-branch` apagou as duas branches.
  - Limpo depois do teste: worktrees, branches, integração e terminal. O checkout principal não foi tocado.
  - Caminhos de parada: testados no item seguinte.
- 2026-12-19, **caminhos de parada do loop.sh v4** (pedido do aluno; `teste-paradas/roda.sh`, 4 Runs, Haiku). Os 4 pararam com "PARADA PARA O HUMANO" e exit 2:
  - A `outcome=failed`;
  - B verificação vermelha (com o caminho do log);
  - C conflito add/add: o 1º ticket foi integrado, o 2º parou, e o `merge --abort` deixou a worktree limpa;
  - D `question`: o comando de `inbox` impresso funciona.
  - Observado: numa parada nada é liberado nem removido; workers new-child têm `keptOpen` e não se liberam sozinhos; no C a integração fica parcial; no D o worker, sem resposta, fechou a Task como `succeeded` sozinho (conferir antes de rodar de novo); o recibo do release traz `archive {source: transcript, status: captured}`, que aponta para a transcrição (nota acrescentada na lição 0002).
  - Limpeza: release dos 5 Dispatches, `worktree rm --force`, `git branch -D` (loop-t11..t41 e test/lab-loop-parada-a..d), terminal fechado. Checkout principal intacto (2cd0f1c). Runs de teste ficam no histórico (não há comando para apagar Run).
- 2026-12-19, **toast do Windows nas paradas do loop.sh** (pedido do aluno: "alguma mensagem é enviada para o humano?" Não era; o `falha()` só escrevia no terminal). Agora `falha()` chama `notificar()`: `powershell.exe` com a API WinRT de toast e o AppId do PowerShell. Título e texto vão em base64 UTF-8; a função nunca derruba a parada (`timeout 30 … || true`); `NOTIFICAR=0` desliga.
  - Testado: a parada antes da Run (fora do terminal do Orca) e o cenário A num terminal do Orca (`teste-notificacao/`, Run `run_cd8421a4fbb1`). Os dois toasts aparecem no histórico da Central de Notificações.
  - Acentos chegam certos (ç=231, ã=227). O que sai quebrado é só a saída do PowerShell lida no WSL, que usa outra página de código.
  - Limpeza: worker liberado; worktree loop-t11, branches e terminal removidos; checkout principal intacto.
  - 2026-12-19, reteste: na 1ª vez o aluno não viu os toasts porque as notificações do Windows estavam desativadas, embora o `Setting` do notifier dissesse `Enabled`. Depois de ativá-las, os dois toasts apareceram na tela (confirmado pelo aluno). Dica para o curso: se o toast não aparecer, conferir o Não incomodar e as notificações do Windows.
- 2026-12-19, **toast também no sucesso** (pedido do aluno). O fim do caminho feliz chama `notificar "loop.sh terminou (<Run>)" "<N> ticket(s) integrados em <branch> (<sha>). Pronta para /review e /pr."`. Testado com os 2 tickets de `teste-1.4.314/`: Run `run_98f147b651f7`, 2 ondas, FF 9ed9a24..5aca6cf..ab0d996, exit 0, toast no histórico. O log do 1º ciclo foi guardado como `saida-ciclo1.log`. Limpeza: `worktree rm --delete-branch` apagou loop-t01/t02; branch de integração e terminal removidos.
  - Toast de sucesso confirmado na tela pelo aluno (2026-12-19).
- 2026-12-19, **limpeza ao parar no loop.sh** (pedido do aluno, antes de voltar ao bot da 0009). Nova função `limpar()` chamada pelo `falha()`, e um `trap` que leva Ctrl+C e kill ao mesmo caminho. Ela:
  - faz `worker-stop` nos workers ativos e `worker-release` em todos;
  - remove as worktrees limpas; uma com alteração sem commit fica;
  - apaga a branch do ticket só se não houver commit fora da integração;
  - cancela as Tasks não integradas (`task-update --status failed --result 'cancelado…'`, a receita do `--help`).
  - Nunca mexe na branch de integração; `LIMPAR=0` desliga. No fim lista "Ficou para você".
  - Testado em `teste-limpeza/`: B (branch com commit mantida), C (a integrada sumiu, a que conflitou ficou), D (worker `stopped`, Task cancelada) e E (Ctrl+C real com `\x03`: as 2 Tasks canceladas, tudo removido). Tudo conferido por fora com worker-list, task-list, worktree list e branch.
  - Visto: `completed` não quer dizer integrada (por isso o script guarda `INTEGRADA[]`); cancelar só funciona do terminal coordenador (`consumer_fenced` fora dele); a ordem de chegada no C variou entre execuções.
  - Limpeza do teste: as 2 branches mantidas de propósito e as 4 de integração apagadas, terminal fechado, checkout principal intacto.
- 2026-12-19, **toast no roteiro do bot da 0009** (pedido do aluno). Novo script `~/.local/bin/toast-windows "título" "texto"`, com o mesmo código do `notificar()` do `loop.sh`. Sempre sai com 0, mesmo sem `powershell.exe`; testado com um toast "Build Indices: teste do aviso".
  - O roteiro ganhou o passo 5 ("Build Indices: publicado | pulado | parou", sempre, mesmo ao parar). No primeiro problema, o bot faz só os passos 4 e 5.
  - O caminho do `build.ps1` passou para aspas duplas: o roteiro ficou sem aspas simples e cabe em `--prompt '…'` (o `automations create` não tem `--prompt-file`).
  - Atualizados lição 0009 (seções 3, 4 e prática) e `reference/build-apos-merge.html`.
  - Visto: `bot create --offer` só funciona do chat de um bot ("Run this from a bot's chat"), então o bot `build-indices` tem que ser criado pela IDE.
  - Em 2026-12-19 ainda não havia bot nem automação; o PR #58 estava aberto (só docs) e o carimbo do build era 916e91b.
- 2026-12-19, **permissões do Orca e dos bots** (perguntas do aluno). Valores lidos de uma cópia de `profiles/local-default/profile-state.db` (domínio `settings`), nunca gravados direto: o Orca mantém o banco aberto e não há comando da CLI para isso.
  - Nomes na interface pt-BR × chave: Pedir aprovação, Aceitar edições, **Aprovar por mim = `auto`**, Acesso total = `full-access`, Configurações próprias = `own`. No chat não existe um item "Auto".
  - Antes: `agentPermissionDefault` e `nativeChatPermissionMode` = `full-access`; exceção `claude: own`. O aluno mudou para "Aprovar por mim" em Settings → Agents → Novos agentes → Permissões. As duas chaves foram para `auto`. O seletor do composer do chat **não** gravou o padrão global.
  - "Agentes sem Aprovar por mim: Misto": os agentes sem modo auto (Gemini, Aider, Cline, Grok… ~25) ganharam exceção `full-access`. Hoje só o Claude está instalado.
  - Claude continua `own` ("Usar as configurações próprias de Claude"): quem manda é o `~/.claude/settings.json`, que agora tem `permissions.defaultMode: "auto"` (vale dentro e fora do Orca).
  - Bot novo (modelo "Revisão de pull request", WSL, Opus 5.5, esforço Médio): Permissões = **Padrão · Configurações próprias**, ou seja, o `own` do Claude. A ideia de que ele herdava o `nativeChatPermissionMode` estava errada. A escolha vale para chats novos e Home Chats existentes. Falta confirmar no 1º run que ele roda em Auto.
  - Recomendação: num bot que roda sozinho, marcar **Aprovar por mim** explícito, para não depender do `settings.json` pessoal (se ele perder o `defaultMode`, o bot pararia esperando aprovação sem ninguém ver). Revisor de PR e coisas só de leitura: Auto. Bot de estudo (`lab-indices`): Pedir aprovação. Bot de deploy sem humano (`build-indices`): Acesso total, com Who can ask só o dono (o Auto pode barrar `powershell.exe -ExecutionPolicy Bypass` e travar o run).
  - Notificações do bot (Precisa de permissão, Tarefa concluída, Não conseguiu terminar, Silenciar): canal do Orca, independente do `notificar()` do `loop.sh`, que só vale quando o aluno roda o script. Equivalências: parada do loop ≈ Não conseguiu terminar / Precisa de permissão; fim do loop ≈ Tarefa concluída. Duplicação só quando o bot roda um script que também avisa (`build-indices` + `toast-windows`): ali dá para desligar "Tarefa concluída" e manter "Não conseguiu terminar". No revisor de PR: os três ligados.
  - `orca computer` no WSL não controla a janela do Orca no Windows (`unsupported_capability`: AT-SPI/python3-gi; e só enxerga apps Linux). Mudanças de configuração da IDE ficam com o aluno.

## Revisão para o Orca 1.4.317 (2026-12-21)
- Pedido do aluno: ver se alguma lição precisava mudar. Guias: 6 linhas diferentes no de orquestração, 24 no da CLI, **zero** nas 7 referências de orquestração e nas de bots e automações.
- **Achado principal, que não é da 1.4.317:** o Orca apaga Runs concluídas ~24 h depois da última atividade (PR #43322, na 1.4.262). A prática da 0003 usava IDs de outubro e estava quebrada. **Correção de notas de 2026-12-19:** "Runs de teste ficam no histórico" está errado; as concluídas sumiram, e sobraram `run_af0d57359135` (Task 02 `ready`) e `run_e63a80dffc3d`. **Regra para lições novas: exercício nunca depende de um ID de Run ou Dispatch antigo.**
- Mudou por versão: `worker-start` sem `failedStage` pode ser repetido se a CLI pedir (#73012); `worker-read` lê a transcrição de worker terminado sem terminal (#75701); `orca.yaml` não aprovado é pulado em worker sem supervisão (#74385, #75718); instrução de espera na Task vence o preâmbulo (#73743); regras do dono vão para o `SOUL.md` (#75355); `bot set --agent` (#71625); WSL desligado não é acordado pela consulta ao GitHub.
- Sem efeito no curso: avisos de resposta retida e de pergunta sem resposta (#74761, #74977; o PR diz que coordenador em shell segue como antes) e worktrees no Windows com a ponte offline (#75732; só projetos em drive do Windows).
- Pendências fechadas: os bots do aluno moram no **WSL**, em `~/.orca/bots/<nome>/`, e o arquivo de identidade é o `SOUL.md`.
- O `bot list` vem vazio porque o aluno apagou os bots (confirmado em 21/12). As pastas `pull-request-review`, `teste` e `teste-2` em `~/.orca/bots/` são sobras; apagar só se ele pedir.
- Pendências abertas: testar se `pr_merged` acorda um bot com o WSL desligado. `Delete finished bot workspaces` está ligada no WSL.
- `loop.sh`: só mensagem e comentários mudaram; formatos conferidos com leitura, nenhum ciclo rodado na 1.4.317.
- Lições mexidas: 0002, 0003 (passos 5 e 6 reescritos), 0004, 0005, 0006, 0007, 0009; 0008 só reconferida; 0001 sem mudança. Referências: todas as sete.

## Lição 0001 reconferida contra as skills v1.3.2 (2026-12-21)
- Pedido do aluno, antes de voltar ao bot da 0009. O v1.3.2 (29/10) ainda é a última versão, e a lição já tinha sido revisada para ele em 19/12. O mapa, os papéis e os nomes continuam valendo; as skills instaladas não mudaram.
- As cópias em `.sources/pocock-v132/` são idênticas à tag. As de `.sources/pocock-v13/` **não** são a v1.3.1: vieram da `main` em outubro e já trazem quase tudo do v1.3.2. Para comparar versões, usar as tags.
- Corrigido na lição: "`npx skills update` traz o v1.3.2" estava errado. Sem `ref` no `~/.agents/.skill-lock.json`, vem a ponta da `main`, e skills renomeadas não chegam pelo `update`. Também: contagem errada ("três mudanças"), `blockedBy` lista bloqueadores fechados, e o `/code-review` espera os dois subagentes.
- **De olho na próxima versão** (na `main`, fora do v1.3.2): `implement-spec` delega todo o trabalho prático, inclusive depuração, usa um implementer novo por ticket, reescreve o corpo do PR e comenta nele os relatórios da revisão; `implement` faz o commit antes do `/code-review`; `code-review` cobre também o que não tem commit; `tdd` ganha o antipadrão "mock drift". Quando sair, rever os papéis da 0001 e o `loop.sh`.
- Lição 0009 e `reference/build-apos-merge.html`: a permissão do `build-indices` passou de "deixe no padrão" para **Acesso total** explícito, porque o padrão do aluno mudou em 19/12.
