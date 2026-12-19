/* Componente de quiz reutilizável.
   Uso: <div class="quiz" data-quiz="id"></div> + <script type="application/json" id="id">[...]</script>
   Cada pergunta: { "q": "...", "options": ["certa", "errada", ...], "answer": 0, "why": "..." }
   As opções são embaralhadas na renderização; "answer" é o índice no array original. */
(function () {
  const css = `
  .quiz { margin: 1.5rem 0; }
  .quiz .item { border: 1px solid var(--rule); border-radius: 8px; padding: 1rem; margin: 1rem 0; background: var(--card); }
  .quiz .q { margin: 0 0 .75rem; font-weight: 600; }
  .quiz .q .n { color: var(--accent); font-family: ui-sans-serif, system-ui, sans-serif; margin-right: .4rem; }
  .quiz .opts { display: grid; gap: .45rem; }
  .quiz button {
    font: inherit; font-size: .92rem; text-align: left; cursor: pointer;
    background: var(--bg); color: var(--fg); border: 1px solid var(--rule);
    border-radius: 6px; padding: .55rem .75rem;
  }
  .quiz button:hover:not(:disabled) { border-color: var(--accent); }
  .quiz button:disabled { cursor: default; }
  .quiz button.ok { background: var(--ok-soft); border-color: var(--ok); }
  .quiz button.bad { background: var(--bad-soft); border-color: var(--bad); }
  .quiz .why { margin: .75rem 0 0; font-size: .9rem; display: none; }
  .quiz .why.show { display: block; }
  .quiz .why .verdict { font-weight: 600; }
  .quiz .score { font-family: ui-sans-serif, system-ui, sans-serif; font-size: .9rem; color: var(--muted); }
  .quiz .reset { margin-top: .5rem; width: auto; }
  `;
  const style = document.createElement("style");
  style.textContent = css;
  document.head.appendChild(style);

  function shuffle(arr) {
    const a = arr.slice();
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  }

  function render(root, items) {
    root.innerHTML = "";
    let answered = 0, correct = 0;
    const score = document.createElement("p");
    score.className = "score";
    const updateScore = () => {
      score.textContent = `${correct} de ${answered} certas (${items.length} perguntas)`;
    };

    items.forEach((it, idx) => {
      const box = document.createElement("div");
      box.className = "item";
      const q = document.createElement("p");
      q.className = "q";
      q.innerHTML = `<span class="n">${idx + 1}.</span>${it.q}`;
      box.appendChild(q);

      const opts = document.createElement("div");
      opts.className = "opts";
      const why = document.createElement("p");
      why.className = "why";

      shuffle(it.options.map((text, i) => ({ text, i }))).forEach(({ text, i }) => {
        const b = document.createElement("button");
        b.type = "button";
        b.innerHTML = text;
        b.addEventListener("click", () => {
          const right = i === it.answer;
          answered++;
          if (right) correct++;
          opts.querySelectorAll("button").forEach((x) => (x.disabled = true));
          b.classList.add(right ? "ok" : "bad");
          if (!right) {
            opts.querySelectorAll("button").forEach((x) => {
              if (x.dataset.i === String(it.answer)) x.classList.add("ok");
            });
          }
          why.innerHTML = `<span class="verdict">${right ? "Certo." : "Não."}</span> ${it.why}`;
          why.classList.add("show");
          updateScore();
        });
        b.dataset.i = String(i);
        opts.appendChild(b);
      });

      box.appendChild(opts);
      box.appendChild(why);
      root.appendChild(box);
    });

    updateScore();
    root.appendChild(score);
    const reset = document.createElement("button");
    reset.type = "button";
    reset.className = "reset";
    reset.textContent = "Refazer (ordem nova)";
    reset.addEventListener("click", () => render(root, items));
    root.appendChild(reset);
  }

  document.querySelectorAll(".quiz[data-quiz]").forEach((root) => {
    const src = document.getElementById(root.dataset.quiz);
    if (!src) return;
    render(root, JSON.parse(src.textContent));
  });
})();
