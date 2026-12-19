/* Componente de exercício "digite o comando".
   Uso: <div class="drill" data-drill="id"></div> + <script type="application/json" id="id">[...]</script>
   Cada item: { "q": "pergunta", "accept": ["orca-ide repo list --json", ...], "why": "explicação" }
   A conferência ignora espaços extras, a ordem das flags e (por padrão) a flag --json.
   Use "strictJson": true no item para exigir --json. */
(function () {
  const css = `
  .drill { margin: 1.5rem 0; }
  .drill .item { border: 1px solid var(--rule); border-radius: 8px; padding: 1rem; margin: 1rem 0; background: var(--card); }
  .drill .q { margin: 0 0 .6rem; font-weight: 600; }
  .drill .q .n { color: var(--accent); font-family: ui-sans-serif, system-ui, sans-serif; margin-right: .4rem; }
  .drill .row { display: flex; gap: .5rem; flex-wrap: wrap; }
  .drill input {
    flex: 1 1 16rem; min-width: 0; font-family: ui-monospace, "Cascadia Code", Menlo, monospace; font-size: .85rem;
    background: var(--code-bg); color: var(--fg); border: 1px solid var(--rule); border-radius: 6px; padding: .5rem .6rem;
  }
  .drill input.ok { border-color: var(--ok); background: var(--ok-soft); }
  .drill input.bad { border-color: var(--bad); background: var(--bad-soft); }
  .drill button {
    font: inherit; font-size: .85rem; cursor: pointer; background: var(--bg); color: var(--fg);
    border: 1px solid var(--rule); border-radius: 6px; padding: .45rem .7rem;
  }
  .drill button:hover { border-color: var(--accent); }
  .drill .fb { margin: .6rem 0 0; font-size: .9rem; display: none; }
  .drill .fb.show { display: block; }
  .drill .fb .verdict { font-weight: 600; }
  .drill .score { font-family: ui-sans-serif, system-ui, sans-serif; font-size: .9rem; color: var(--muted); }
  `;
  const style = document.createElement("style");
  style.textContent = css;
  document.head.appendChild(style);

  // Separa "substantivo verbo" (posicionais) das flags e normaliza a ordem das flags.
  function normalize(cmd, keepJson) {
    const toks = cmd.trim().split(/\s+/).filter(Boolean);
    const pos = [], flags = [];
    for (let i = 0; i < toks.length; i++) {
      const t = toks[i];
      if (t.startsWith("--")) {
        const next = toks[i + 1];
        if (next !== undefined && !next.startsWith("--")) { flags.push(t + " " + next); i++; }
        else flags.push(t);
      } else if (flags.length === 0) pos.push(t);
      else flags.push(t);
    }
    const f = flags.filter((x) => keepJson || x !== "--json").sort();
    return pos.join(" ") + " | " + f.join(" ");
  }

  function diagnose(input) {
    const first = input.trim().split(/\s+/)[0];
    if (first === "orca") return "No WSL, use <code>orca-ide</code>: <code>orca</code> puro pode abrir o leitor de tela do GNOME.";
    if (first && first !== "orca-ide") return "Todo comando começa pelo executável <code>orca-ide</code>.";
    return "";
  }

  function esc(s) { return s.replace(/[&<>]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;" }[c])); }

  function render(root, items) {
    root.innerHTML = "";
    let done = 0, right = 0;
    const score = document.createElement("p");
    score.className = "score";
    const upd = () => { score.textContent = `${right} de ${done} certos na primeira tentativa (${items.length} comandos)`; };

    items.forEach((it, idx) => {
      const box = document.createElement("div");
      box.className = "item";
      box.innerHTML = `<p class="q"><span class="n">${idx + 1}.</span>${it.q}</p>`;
      const row = document.createElement("div");
      row.className = "row";
      const input = document.createElement("input");
      input.type = "text";
      input.spellcheck = false;
      input.autocomplete = "off";
      input.setAttribute("autocapitalize", "off");
      input.placeholder = "orca-ide …";
      const check = document.createElement("button");
      check.type = "button";
      check.textContent = "Conferir";
      const show = document.createElement("button");
      show.type = "button";
      show.textContent = "Mostrar resposta";
      const fb = document.createElement("p");
      fb.className = "fb";
      let attempted = false;

      const answer = `<code>${esc(it.accept[0])}</code>`;
      const grade = () => {
        const val = input.value;
        if (!val.trim()) return;
        const keep = !!it.strictJson;
        const ok = it.accept.some((a) => normalize(a, keep) === normalize(val, keep));
        if (!attempted) { attempted = true; done++; if (ok) right++; upd(); }
        input.classList.toggle("ok", ok);
        input.classList.toggle("bad", !ok);
        const hint = ok ? "" : diagnose(val);
        fb.innerHTML = ok
          ? `<span class="verdict">Certo.</span> ${it.why}`
          : `<span class="verdict">Ainda não.</span> ${hint || "Confira o substantivo, o verbo e as flags. Tente de novo ou veja a resposta."}`;
        fb.classList.add("show");
      };
      check.addEventListener("click", grade);
      input.addEventListener("keydown", (e) => { if (e.key === "Enter") grade(); });
      show.addEventListener("click", () => {
        if (!attempted) { attempted = true; done++; upd(); }
        fb.innerHTML = `<span class="verdict">Resposta:</span> ${answer}. ${it.why}`;
        fb.classList.add("show");
      });

      row.append(input, check, show);
      box.append(row, fb);
      root.appendChild(box);
    });

    upd();
    root.appendChild(score);
    const reset = document.createElement("button");
    reset.type = "button";
    reset.textContent = "Recomeçar";
    reset.addEventListener("click", () => render(root, items));
    root.appendChild(reset);
  }

  document.querySelectorAll(".drill[data-drill]").forEach((root) => {
    const src = document.getElementById(root.dataset.drill);
    if (src) render(root, JSON.parse(src.textContent));
  });
})();
