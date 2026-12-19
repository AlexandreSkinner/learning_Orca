# A missão passou a ir além do /pr: publicar o build Windows depois do merge

Em 2026-12-18, depois da lição 0008 (watch-pr), o aluno perguntou se o bot poderia rodar a skill de build quando ele fechasse um PR do Indices_Financeiros, e autorizou acrescentar essa etapa à missão. Ele também disse que não quer aprovar cada passo, nem do professor nem do bot. Isso levou a lição 0009 a usar um bot dedicado com Full access, em que o controle humano é o merge depois do `/review`.

**Implications:**
- Misconceptions a vigiar: “fechar” o PR não é “fazer merge” (`pr_closed` × `pr_merged`). O espelho de build puxa do WSL, não do GitHub, então sem `fetch origin master:master` o build é pulado em silêncio.
- A cadeia ainda não tem testes antes de publicar: o repositório não tem CI e a skill não roda testes. Um CI com pytest é o próximo candidato.
- Ao desenhar automações, preferir um script determinístico a uma skill interpretada.
