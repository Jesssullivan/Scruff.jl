# Scruff.jl Agent Guidance

This file is Tinyland/Jess-local wayfinding. Do not include this file, `skills/`,
or other agent/dotfile/AI tooling in a CRA upstream pull request.

## Repository Identity

- Scruff.jl is Charles River Analytics work, not MITRE work.
- MITRE/Caldera belongs to the separate security-lab lineage and must not be
  conflated with this probabilistic-reasoning codebase.
- Upstreamable Scruff work should stay limited to Julia package hygiene, tests,
  documentation, CI, examples, and general developer tooling.
- Tinyland-specific CEA, Fuzzy, Linear, agent, or MCP material belongs only on a
  fork-local branch.

## Execution Model

- Scruff is a Julia library. It is not a daemon, service container, CLI binary,
  or resident model-serving runtime.
- Normal use is `using Scruff`, constructing `SFunc`s, `Model`s, `Network`s, a
  `Runtime`, then calling `infer` with an algorithm.
- Preferred local shell after the flake lands:
  - `nix develop`
  - `julia --project=. -e 'using Pkg; Pkg.test()'`
  - `julia --project=docs -e 'using Pkg; Pkg.develop(PackageSpec(path=pwd())); Pkg.instantiate()'`
  - `julia --project=docs docs/make.jl`
- `profile/Project.toml` is the separate profiling environment. Do not pull
  profile-only GUI dependencies back into the root package.

## Code Map

- `src/core.jl`: `SFunc`, `Dist`, `Score`, variables, networks, graph types.
- `src/operators/op_defs.jl`: operator interface surface such as `sample`,
  `logcpdf`, `bounded_probs`, message passing, and factor construction.
- `src/sfuncs/`: stochastic functions and scores.
- `src/models/`: time and variable models.
- `src/algorithms/`: exact, approximate, iterative, and filtering algorithms.
- `docs/examples/`: runnable examples that double as integration smoke tests.

## CEA/Fuzzy Boundary

- Fuzzy owns pgvector, Solr, mxbai embedding, unified search, and CEA bundle
  production.
- Scruff should initially consume Fuzzy outputs as data or fixtures, not connect
  directly to Solr or pgvector.
- CEA remains authoritative for deterministic evidence/assertion decisions.
  Scruff can add probabilistic sidecar measurements around uncertainty; it must
  not replace CEA enforcement.

## Branch Hygiene

- Keep one upstreamable branch/worktree without this file or `skills/`.
- Keep one Tinyland branch/worktree for AGENTS, skills, and CEA sidecar work.
- Do not open or draft upstream PRs from a branch containing Tinyland-local
  guidance, Linear references, agent tooling, or AI harness notes.
