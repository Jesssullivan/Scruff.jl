---
name: scruff-jl
description: Use when working in the Jess/Tinyland Scruff.jl fork on probabilistic-model code, CI triage, docs/examples, Nix devshells, or CEA/Fuzzy uncertainty sidecar experiments. Do not use for CRA upstream PR text that would expose Tinyland-local agent guidance.
---

# Scruff.jl Fork Workflow

## First Checks

- Read repo-root `AGENTS.md` if present.
- Confirm whether the active branch is upstreamable or Tinyland-local.
- Never mix `AGENTS.md`, `skills/`, Linear notes, MCP/harness notes, or CEA/Fuzzy
  fork-only docs into a CRA upstream branch.

## Package Shape

- Scruff is a Julia library, not a resident service.
- Use `using Scruff`, `Scruff.Models`, `Scruff.SFuncs`, and
  `Scruff.Algorithms`.
- Main flow: define `SFunc`s and variables, build an `InstantNetwork` or
  `DynamicNetwork`, create a `Runtime`, call `infer`, then answer queries with
  `probability`, `mean`, `marginal`, or related query helpers.

## Validation

- Preferred shell: `nix develop`.
- Package test: `julia --project=. -e 'using Pkg; Pkg.test()'`.
- Docs setup: `julia --project=docs -e 'using Pkg; Pkg.develop(PackageSpec(path=pwd())); Pkg.instantiate()'`.
- Docs build: `julia --project=docs docs/make.jl`.
- If Julia is unavailable, inspect CI and package constraints first; do not
  claim tests passed.

## CEA/Fuzzy Experiments

- Fuzzy owns pgvector, Solr, mxbai embeddings, `/api/search/unified`, and
  `CEAEvidenceBundle` production.
- Scruff sidecars should consume a saved Fuzzy response or fixture and emit a
  probabilistic measurement report.
- CEA assertions remain the enforcement boundary; Scruff measurements are
  advisory evidence about uncertainty, not policy.
