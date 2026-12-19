# Spec: Ensaio 0005, mapa de leitura do domínio

> Spec de laboratório do curso Orca + Matt Pocock. Só mexe em documentação, em `docs/lab-0005/`, numa branch local que nunca vai para a `master`.

## Problem Statement

Quem chega ao Indices_Financeiros precisa ler o `CONTEXT.md` inteiro e os ADRs para entender o vocabulário do domínio. Não existe um ponto de entrada curto.

## Solution

Uma pasta `docs/lab-0005/` com um resumo de termos, um resumo do ADR 0001 e um README que liga os dois.

## Implementation Decisions

- Toda saída fica em `docs/lab-0005/`. Nenhum outro arquivo do repositório é alterado.
- A fonte de verdade é o `CONTEXT.md` (glossário) e `docs/adr/0001-*.md`. Nenhuma definição pode contradizer essas fontes.
- Os links entre os arquivos são relativos.

## Testing Decisions

- A verificação automática é `bash /home/skinner/projeto/Learning/Orca/lab/0005/check.sh master`. Ela falha se houver arquivo alterado fora de `docs/lab-0005/` ou link relativo quebrado.
- A fidelidade às fontes é verificada pelo validador, no eixo Spec do `/review`.

## Out of Scope

- Alterar o `CONTEXT.md`, os ADRs ou qualquer código.
- Push, PR, issues no GitHub.

---

## Tickets

### 01: Resumo de termos do glossário

**What to build:** `docs/lab-0005/termos.md` com exatamente 3 termos do glossário do `CONTEXT.md`, cada um no formato `**Termo**: definição em uma linha`, fiel ao glossário.

**Blocked by:** None (can start immediately)

- [ ] O arquivo existe e tem exatamente 3 termos
- [ ] Cada termo existe como entrada do glossário no `CONTEXT.md`
- [ ] Nenhuma definição contradiz o `CONTEXT.md`

### 02: Resumo do ADR 0001

**What to build:** `docs/lab-0005/adr-0001.md` com o título exato do ADR 0001 como cabeçalho e um resumo de 2 frases.

**Blocked by:** None (can start immediately)

- [ ] O cabeçalho é o título exato do ADR 0001
- [ ] O resumo tem exatamente 2 frases e é fiel ao ADR

### 03: README do ensaio

**What to build:** `docs/lab-0005/README.md` com links relativos para `termos.md` e `adr-0001.md`, e uma linha explicando cada um.

**Blocked by:** 01, 02

- [ ] Links relativos para os dois arquivos, ambos resolvendo
- [ ] Uma linha de explicação por arquivo
- [ ] `check.sh master` verde na branch de integração
