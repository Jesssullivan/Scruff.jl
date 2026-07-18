# CEA Uncertainty Sidecar

This is Tinyland-local research guidance. Do not include it in CRA upstream
pull requests.

## Objective

Use Scruff to add an advisory uncertainty measurement around a Fuzzy retrieval
and CEA evidence path. CEA remains the deterministic enforcement boundary;
Scruff estimates whether the observed retrieval/evidence signals jointly support
the claim that the evidence is sufficient.

## Boundary

- Fuzzy owns pgvector, Solr, mxbai embedding validation, unified search, and
  `CEAEvidenceBundle` production.
- Scruff consumes saved Fuzzy output or a fixture. It does not query Solr or
  pgvector directly in this first proof.
- mxbai is the canonical embedding path for the first experiment.
- Gemma/vLLM routing is a later model-plane experiment, after the retrieval
  evidence sidecar is stable.

## Example

Run from the repository root:

```bash
julia --project=. docs/tinyland/cea_uncertainty_sidecar.jl
```

The example reads `docs/tinyland/fixtures/cea_unified_search_sample.json`,
builds a small Scruff network over evidence signals, and writes a JSON
measurement report to stdout.

## Signals

- `retrieval_agreement`: pgvector and Solr both returned hits.
- `citation_quality`: citations exist and have no unresolved locators or missing
  claim references.
- `embedding_contract`: the evidence used real 1024-dimensional mxbai embeddings.
- `evidence_density`: fused result, citation, and claim counts are nonzero.

The sidecar reports `support_sufficient_probability`. Downstream CEA code may
attach this as a measurement later, but it must not treat the probability as a
replacement for citation or claim validation.
