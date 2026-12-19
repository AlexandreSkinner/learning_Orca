/* Componente "decida a ação": cenários com o MESMO conjunto fixo de ações.
   Serve para treinar regras de decisão (árvores, playbooks, prompts com ramos).
   Uso: <div class="decide" data-decide="id"></div> + <script type="application/json" id="id">{...}</script>
   Formato: { "choices": ["ação A", "ação B", ...],
              "items": [ { "q": "cenário", "answer": 0, "why": "explicação" }, ... ] }
   As ações aparecem sempre na mesma ordem (não dão pista); os cenários são embaralhados. */
(function () {
  const css = `
  .decide { margin: 1.5rem 0; }
  .decide .item { border: 1px solid var(--rule); border-radius: 8px; padding: 1rem; margin: 1rem 0; background: var(--card); }
  .decide .q { margin: 0 0 .75rem; }
  .decide .q .n { color: var(--accent); font-family: ui-sans-serif, system-ui, sans-serif; font-weight: 600; margin-right: .4rem; }
  .decide .opts { display: grid; gap: .4rem; }
  .decide button {
    font: inherit; font-size: .88rem; text-align: left; cursor: pointer;
    background: var(--bg); color: var(--fg); border: 1px solid var(--rule);
    border-radius: 6px; padding: .45rem .7rem;
  }
  .decide button .k { font-family: ui-monospace, Menlo, monospace; color: var(--muted); margin-right: .5rem; }
  .decide button:hover:not(:disabled) { border-color: var(--accent); }
  .decide button:disabled { cursor: default; }
  .decide button.ok { background: var(--ok-soft); border-color: var(--ok); }
  .decide button.bad { background: var(--bad-soft); border-color: var(--bad); }
  .decide .why { margin: .75rem 0 0; font-size: .9rem; display: none; }
  .decide .why.show { display: block; }
  .decide .why .verdict { font-weight: 600; }
  .decide .score { font-family: ui-sans-serif, system-ui, sans-serif; font-size: .9rem; color: var(--muted); }
  .decide .reset { width: auto; margin-top: .5rem; }
  `;
  const style = document.createElement("style");
  style.textContent = css;
  document.head.appendChild(style);

  const shuffle = (arr) => {
    const a = arr.slice();
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  };
  const letter = (i) => String.fromCharCode(65 + i);

  function render(root, data) {
    root.innerHTML = "";
    let answered = 0, correct = 0;
    const score = document.createElement("p");
    score.className = "score";
    const update = () => (score.textContent = `${correct} de ${answered} certas (${data.items.length} cenários)`);

    shuffle(data.items).forEach((it, idx) => {
      const box = document.createElement("div");
      box.className = "item";
      box.innerHTML = `<p class="q"><span class="n">${idx + 1}.</span>${it.q}</p>`;
      const opts = document.createElement("div");
      opts.className = "opts";
      const why = document.createElement("p");
      why.className = "why";
      data.choices.forEach((text, i) => {
        const b = document.createElement("button");
        b.type = "button";
        b.dataset.i = String(i);
        b.innerHTML = `<span class="k">${letter(i)}</span>${text}`;
        b.addEventListener("click", () => {
          const right = i === it.answer;
          answered++;
          if (right) correct++;
          opts.querySelectorAll("button").forEach((x) => {
            x.disabled = true;
            if (x.dataset.i === String(it.answer)) x.classList.add("ok");
          });
          if (!right) b.classList.add("bad");
          why.innerHTML = `<span class="verdict">${right ? "Certo." : `Não. Era ${letter(it.answer)}.`}</span> ${it.why}`;
          why.classList.add("show");
          update();
        });
        opts.appendChild(b);
      });
      box.appendChild(opts);
      box.appendChild(why);
      root.appendChild(box);
    });

    update();
    root.appendChild(score);
    const reset = document.createElement("button");
    reset.type = "button";
    reset.className = "reset";
    reset.textContent = "Refazer (ordem nova)";
    reset.addEventListener("click", () => render(root, data));
    root.appendChild(reset);
  }

  document.querySelectorAll(".decide[data-decide]").forEach((root) => {
    const src = document.getElementById(root.dataset.decide);
    if (src) render(root, JSON.parse(src.textContent));
  });
})();
