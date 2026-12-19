/* Navegação do curso: fonte única da ordem das lições e das referências.
   Uso numa lição:      <nav class="lesson-nav" data-course="0005" data-root="../"></nav>
   Uso numa referência: <nav class="lesson-nav" data-course="ref:cli-orca" data-root="../"></nav>
   Uso no índice:       <div data-course-index data-root=""></div> (cartões das lições)
                        <div data-course-refs data-root=""></div>  (cartões das referências)
   A numeração das lições segue esta ordem de estudo. Ao criar uma lição, acrescente-a aqui. */
(function () {
  const LESSONS = [
    { id: "0001", file: "lessons/0001-mapa-pocock-no-orca.html", title: "Mapa Pocock no Orca", tag: "Conceito",
      blurb: "Os papéis do /implement-spec traduzidos para Run, Task e Dispatch.",
      cmd: "Run · Task · --deps · task-list --ready" },
    { id: "0002", file: "lessons/0002-primeira-run-a-mao.html", title: "Primeira Run à mão", tag: "Prática",
      blurb: "Você como coordenador: run-create, worker-start, check, release.",
      cmd: "run-create · worker-start · check · release" },
    { id: "0003", file: "lessons/0003-cli-do-orca.html", title: "A CLI do Orca", tag: "CLI",
      blurb: "A IDE vista pelo terminal: repo, worktree, terminal, Run, worker.",
      cmd: "orca-ide status · repo list · worktree list" },
    { id: "0004", file: "lessons/0004-skill-orchestration.html", title: "A skill orchestration", tag: "Skill",
      blurb: "Stub, guia do binário e CLI: quem decide e quem age.",
      cmd: "/orchestration · skills get orchestration" },
    { id: "0005", file: "lessons/0005-ensaio-time-completo.html", title: "Ensaio do time completo", tag: "Ensaio",
      blurb: "O Opus coordena desenvolvedor, testador e validador numa Run real.",
      cmd: "Opus · Sonnet · Haiku · branch de integração" },
    { id: "0006", file: "lessons/0006-bot-do-orca.html", title: "O bot do Orca", tag: "Bot",
      blurb: "Um coordenador com casa: pasta, memória, conectores e workers. Primeiro bot, só leitura.",
      cmd: "bots · memória · conectores · new-child" },
    { id: "0007", file: "lessons/0007-worktree-pronta-python.html", title: "Worktree pronta para Python", tag: "Setup",
      blurb: "Setup com venv, .env fictício e permissões mínimas; um worker roda a suíte sem pedir nada.",
      cmd: "setup script · venv · pytest" },
    { id: "0008", file: "lessons/0008-vigiar-o-pr.html", title: "Vigiar o PR", tag: "Bot · GitHub",
      blurb: "watch-pr: uma espera por PR, o prompt de duas tentativas e por que o bot precisa coordenar a Run.",
      cmd: "automations watch-pr · github.* · send --to dispatch" },
    { id: "0009", file: "lessons/0009-build-apos-merge.html", title: "Build Windows depois do merge", tag: "Bot · Deploy",
      blurb: "Uma regra pr_merged faz o bot atualizar o master, rodar o build.ps1 e publicar o exe, sem aprovar cada passo.",
      cmd: "--on github.pr_merged · fetch master:master · build.ps1" },
  ];

  const REFS = [
    { id: "mapa-pocock-orca", file: "reference/mapa-pocock-orca.html", title: "Mapa Pocock ↔ Orca", lesson: "0001" },
    { id: "cli-orca", file: "reference/cli-orca.html", title: "CLI do Orca", lesson: "0003" },
    { id: "skill-orchestration", file: "reference/skill-orchestration.html", title: "Skill orchestration", lesson: "0004" },
    { id: "bots-orca", file: "reference/bots-orca.html", title: "Bots do Orca", lesson: "0006" },
    { id: "worktree-pronta", file: "reference/worktree-pronta.html", title: "Worktree pronta", lesson: "0007" },
    { id: "vigiar-pr", file: "reference/vigiar-pr.html", title: "Vigiar o PR", lesson: "0008" },
    { id: "build-apos-merge", file: "reference/build-apos-merge.html", title: "Build depois do merge", lesson: "0009" },
  ];

  const css = `
  nav.lesson-nav.course { display: grid; grid-template-columns: 1fr auto 1fr; align-items: start; gap: 1rem; }
  nav.lesson-nav.course .prev { justify-self: start; }
  nav.lesson-nav.course .home { justify-self: center; text-align: center; }
  nav.lesson-nav.course .next { justify-self: end; text-align: right; }
  nav.lesson-nav.course .lbl { display: block; font-size: .7rem; letter-spacing: .1em; text-transform: uppercase; color: var(--muted); }
  nav.lesson-nav.course .muted { color: var(--muted); }
  @media (max-width: 34rem) {
    nav.lesson-nav.course { grid-template-columns: 1fr 1fr; }
    nav.lesson-nav.course .home { grid-column: 1 / -1; grid-row: 2; }
  }
  .course-cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(18rem, 1fr)); gap: 1rem; margin: 1.2rem 0 2rem; }
  a.course-card { position: relative; display: flex; flex-direction: column; gap: .5rem; padding: 1.3rem 2.4rem 1.2rem 1.3rem;
    background: var(--card); border: 1px solid var(--rule); border-radius: 10px; color: var(--fg); text-decoration: none;
    transition: border-color .15s, box-shadow .15s, transform .15s; }
  a.course-card:hover, a.course-card:focus-visible { border-color: var(--accent); box-shadow: 0 4px 14px rgba(0,0,0,.07); transform: translateY(-2px); outline: none; }
  .course-card .top { display: flex; align-items: center; gap: .6rem; font-family: ui-monospace, Menlo, Consolas, monospace; font-size: .75rem; color: var(--muted); }
  .course-card .tag { font-family: ui-sans-serif, system-ui, sans-serif; font-weight: 600; font-size: .66rem; letter-spacing: .1em; text-transform: uppercase;
    padding: .22rem .55rem; border-radius: 5px; background: var(--accent-soft); color: var(--accent); }
  .course-card h3 { margin: 0; font-family: ui-sans-serif, system-ui, sans-serif; font-size: 1.02rem; font-weight: 650; line-height: 1.3; }
  .course-card .d { margin: 0; color: var(--muted); font-size: .9rem; line-height: 1.5; flex: 1; }
  .course-card .cmd { font-family: ui-monospace, Menlo, Consolas, monospace; font-size: .72rem; color: var(--muted); opacity: .8; }
  .course-card .arrow { position: absolute; right: 1rem; top: 50%; color: var(--rule); font-family: ui-sans-serif, system-ui, sans-serif; font-size: 1.1rem; transition: transform .15s, color .15s; }
  a.course-card:hover .arrow { color: var(--accent); transform: translateX(3px); }
  .course-cards.refs { grid-template-columns: repeat(auto-fill, minmax(14rem, 1fr)); }
  .course-cards.refs a.course-card { padding: 1rem 2.2rem 1rem 1.1rem; }
  @media print { .course-cards { display: block; } a.course-card { break-inside: avoid; margin-bottom: .6rem; box-shadow: none; } .course-card .arrow { display: none; } }
  `;
  const style = document.createElement("style");
  style.textContent = css;
  document.head.appendChild(style);

  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
  const lessonById = (id) => LESSONS.find((l) => l.id === id);

  function cell(cls, label, l, root, arrowLeft) {
    if (!l) return `<span class="${cls} muted"><span class="lbl">${label}</span>${arrowLeft ? "Início do curso" : "Fim do curso, por enquanto"}</span>`;
    const text = arrowLeft ? `← ${l.id} · ${esc(l.title)}` : `${l.id} · ${esc(l.title)} →`;
    return `<span class="${cls}"><span class="lbl">${label}</span><a href="${root}${l.file}">${text}</a></span>`;
  }

  function renderNav(nav) {
    const root = nav.dataset.root || "";
    const key = nav.dataset.course;
    const home = `<span class="home"><span class="lbl">Curso</span><a href="${root}index.html">Índice</a></span>`;
    nav.classList.add("course");

    if (key.startsWith("ref:")) {
      const ref = REFS.find((r) => r.id === key.slice(4));
      const l = ref && lessonById(ref.lesson);
      nav.innerHTML = cell("prev", "Lição da referência", l, root, true) + home + `<span class="next"></span>`;
      return;
    }

    const i = LESSONS.findIndex((l) => l.id === key);
    nav.innerHTML = cell("prev", "Anterior", LESSONS[i - 1], root, true) + home + cell("next", "Próxima", LESSONS[i + 1], root, false);
  }

  function renderIndex(box) {
    const root = box.dataset.root || "";
    const cards = LESSONS.map((l) => `<a class="course-card" href="${root}${l.file}">
        <span class="top">${l.id}${l.tag ? ` <span class="tag">${esc(l.tag)}</span>` : ""}</span>
        <h3>${esc(l.title)}</h3>
        <p class="d">${esc(l.blurb)}</p>
        ${l.cmd ? `<span class="cmd">${esc(l.cmd)}</span>` : ""}
        <span class="arrow" aria-hidden="true">→</span>
      </a>`).join("");
    box.innerHTML = `<div class="course-cards">${cards}</div>`;
  }

  function renderRefs(box) {
    const root = box.dataset.root || "";
    const cards = REFS.map((r) => `<a class="course-card" href="${root}${r.file}">
        <span class="top">Referência <span class="tag">Lição ${r.lesson}</span></span>
        <h3>${esc(r.title)}</h3>
        <span class="arrow" aria-hidden="true">→</span>
      </a>`).join("");
    box.innerHTML = `<div class="course-cards refs">${cards}</div>`;
  }

  document.querySelectorAll("nav[data-course]").forEach(renderNav);
  document.querySelectorAll("[data-course-index]").forEach(renderIndex);
  document.querySelectorAll("[data-course-refs]").forEach(renderRefs);
})();
