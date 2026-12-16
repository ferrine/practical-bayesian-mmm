# Bayesian statistics and Marketing Mix Modelling — two courses

Two 3-credit English courses, taken in order. Each has 6 lectures, 6 seminars and up to 6
optional online meetings, all 90 minutes, graded A/B/C/D mainly on a team project.

| Part | Course |
|---|---|
| 1 | Applied Bayesian Statistics |
| 2 | Advanced Bayesian MMM |

**Audience:** second-year economics master's students (data-science track) and
computer-science students from a partner university. Both cohorts know classical ML.

## Principles

1. **Motivation first.** Every lecture opens on a question students cannot answer with what
   they already know: in Part 1, a question classical ML cannot answer; in Part 2, a
   marketing question the previous method cannot answer.
2. **Implement in the seminar.** Seminars are Jupytext notebooks; so is homework.
3. **Lectures carry no code**, except where a few lines make a point prose cannot. Maths is
   welcome.
4. **Nash Lab belongs to Part 2 only**: its JupyterHub runs Part 2's seminars, and the
   product is used end to end in its last lecture. Part 1 runs on plain Jupyter.

## Layout

| path | contents |
|---|---|
| `bayes/lectures/aNN/` | Part 1 slide decks (Typst) |
| `mmm/lectures/bNN/` | Part 2 slide decks; `b01/figures.typ` draws B1's charts |
| `lib/style.typ` | the shared slide theme: touying Metropolis on white, Fira Sans / Math / Mono |
| `shell.nix` | the self-contained toolchain (its own nixpkgs pin): Typst and fonts |
| `Makefile` | `nix-shell --run make` compiles every deck to PDF beside its source; `make data` regenerates figure data |
| `.github/workflows/build.yml` | CI: builds every deck with the same pinned shell and uploads the PDFs as the `slides` artifact |
