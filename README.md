# Learning Orca

Curso pessoal, em português, para aprender a **orquestrar times de agentes de IA no [Orca](https://github.com/stablyai/orca)** seguindo o fluxo de skills do [Matt Pocock](https://github.com/mattpocock/skills) (v1.3).

## Objetivo

Rodar a metade final do fluxo do Matt Pocock (`/implement-spec` → `/pr` → `/retro`) como um **time de agentes supervisionado no Orca**. A ideia é deixar de abrir e acompanhar cada sessão à mão. A partir dos tickets de uma spec, um coordenador despacha os papéis:

| Papel | Equivalente no v1.3 | Modelo |
|---|---|---|
| Coordenador | orquestrador do `/implement-spec` | Opus |
| Desenvolvedor | implementer + fixer (`/tdd`) | Sonnet |
| Testador / integrador | merger + suíte na branch de integração | Haiku |
| Validador | `/code-review` (`/review` instalado) | Opus |

O curso termina quando eu conseguir:

- montar uma Run, as Tasks com `--deps` e as ondas da *frontier* sem consultar a referência;
- conduzir uma Run real de ponta a ponta no laboratório **Indices_Financeiros**, até um PR no formato do `/pr` e uma retrospectiva no espírito do `/retro`;
- deixar um **bot do Orca** vigiando o PR (`watch-pr`) e, depois do merge na `master`, publicando sozinho o build Windows.

A missão completa, com restrições e o que fica fora do escopo, está em [`MISSION.md`](MISSION.md).

## Como usar

O curso é um conjunto de páginas HTML estáticas, sem etapa de build. Duas formas de abrir:

- abrir o [`index.html`](index.html) direto no navegador; ou
- servir a pasta com o **Live Server** do VS Code (a porta 5501 está configurada em `.vscode/settings.json`).

O `index.html` lista as lições na ordem de estudo e as páginas de referência. A navegação (anterior / índice / próxima) é gerada por `assets/course.js`.

Cada lição tem três partes: um bloco conceitual curto, uma prática real no Orca e um quiz.

## Lições

| # | Lição | Tema |
|---|---|---|
| 0001 | [Mapa Pocock no Orca](lessons/0001-mapa-pocock-no-orca.html) | Conceito |
| 0002 | [Primeira Run à mão](lessons/0002-primeira-run-a-mao.html) | Prática |
| 0003 | [A CLI do Orca](lessons/0003-cli-do-orca.html) | CLI |
| 0004 | [A skill orchestration](lessons/0004-skill-orchestration.html) | Skill |
| 0005 | [Ensaio do time completo](lessons/0005-ensaio-time-completo.html) | Ensaio |
| 0006 | [O bot do Orca](lessons/0006-bot-do-orca.html) | Bot |
| 0007 | [Worktree pronta para Python](lessons/0007-worktree-pronta-python.html) | Setup |
| 0008 | [Vigiar o PR](lessons/0008-vigiar-o-pr.html) | Bot · GitHub |
| 0009 | [Build Windows depois do merge](lessons/0009-build-apos-merge.html) | Bot · Deploy |

## Estrutura de pastas

```
.
├── index.html          # Índice do curso (lições + referências)
├── MISSION.md          # Objetivo, critérios de sucesso, restrições e escopo
├── NOTES.md            # Diário do professor: decisões, ambiente, onde paramos
├── RESOURCES.md        # Fontes primárias (docs do Orca, guias do binário, skills do Matt)
├── lessons/            # As lições, numeradas na ordem de estudo (NNNN-tema.html)
├── reference/          # Páginas de consulta rápida (CLI, bots, worktree, mapa Pocock ↔ Orca)
├── learning-records/   # Registros do aprendizado (LR-NNNN): o que mudou no plano e por quê
├── assets/             # CSS e componentes JS compartilhados
│   ├── style.css       #   estilo de todas as páginas
│   ├── course.js       #   lista de lições/referências e a navegação
│   ├── quiz.js         #   quiz no fim de cada lição
│   ├── drill.js        #   exercício de digitar um comando
│   └── decide.js       #   exercício de decisão
├── lab/                # Material prático usado nas lições
│   ├── templates/      #   specs reutilizáveis dos papéis (desenvolvedor, testador, validador)
│   ├── 0005/           #   ensaio do time completo (brief do coordenador, spec, check)
│   ├── 0007/           #   setup da worktree Python e spec do worker
│   ├── json-formato/   #   scripts e saídas reais da CLI para conferir o formato JSON
│   ├── loop-deterministico/  # rascunho e testes de um loop em script sobre a CLI
│   └── _arquivo-1.4.240/     # material antigo, guardado para comparação
├── .sources/           # Cópias versionadas das fontes primárias
│   ├── orca-1.4.3xx/   #   guias embutidos no binário do Orca, por versão
│   ├── pocock-v13/     #   SKILL.md do Matt Pocock v1.3.1
│   └── pocock-v132/    #   SKILL.md do Matt Pocock v1.3.2
└── .vscode/            # Configuração do Live Server
```

### Convenções

- **Numeração:** lições e referências seguem a ordem de estudo. Uma lição nova precisa entrar em `LESSONS`/`REFS` do `assets/course.js` e usar `<nav class="lesson-nav" data-course="NNNN" data-root="../"></nav>`.
- **`.sources/` guarda versões:** o Orca muda rápido, e o guia embutido no binário é a fonte primária. Cada versão consultada fica numa pasta própria, para dar para comparar as mudanças.
- **Fatos verificados vs. inferências:** `NOTES.md` e as lições marcam o que foi confirmado na prática e o que ainda é hipótese.

## Ambiente

- **Orca** roda no **Windows**. Os repositórios ficam no **WSL**.
- No WSL, o executável é **`orca-ide`** (lançador instalado pelo Orca). `orca` puro, fora de um terminal do Orca, abre o leitor de tela do GNOME.
- **Agentes:** Claude Code, com Opus, Sonnet e Haiku.
- **Laboratório:** o projeto [Indices_Financeiros](https://github.com/AlexandreSkinner/Indices_Financeiros) (coleta de IGP-M, IGP-DI e IPCA). Mudanças de código sempre numa branch nova a partir da `master`.

## Fluxo de contribuição

- Commits em **Conventional Commits**, com a mensagem em português (`docs: …`, `feat: …`, `chore: …`).
- Nunca commitar direto na `master`. Crie uma branch com prefixo pelo tipo (`docs/`, `feature/`, `fix/`, `chore/`…) e integre via **Pull Request**.

## Fontes principais

- [Orca (stablyai/orca)](https://github.com/stablyai/orca) · [docs do Orca](https://orca.dev/docs)
- Guias embutidos: `orca-ide skills get orchestration` e `orca-ide skills get orca-cli`
- [mattpocock/skills](https://github.com/mattpocock/skills) · [Changelog v1.3 (AI Hero)](https://www.aihero.dev/skills-changelog-v13-implement-spec-pr-retro-and-glossary-md)
- [Claude Code: permissões](https://code.claude.com/docs/en/permissions)

A lista completa, com o uso de cada fonte, está em [`RESOURCES.md`](RESOURCES.md).
