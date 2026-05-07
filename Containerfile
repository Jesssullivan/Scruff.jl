# Scruff.jl is a Julia library, not a daemon. This image is therefore a
# reproducible development, test, and documentation environment rather than a
# long-running service image.
#
# Common targets:
#   podman build --target dev  -t scruff-jl:dev  -f Containerfile .
#   podman build --target test -t scruff-jl:test -f Containerfile .
#   podman build --target docs -t scruff-jl:docs -f Containerfile .

ARG JULIA_VERSION=1.10

FROM docker.io/library/julia:${JULIA_VERSION}-bookworm AS base

LABEL org.opencontainers.image.title="Scruff.jl"
LABEL org.opencontainers.image.description="Podman-compatible Julia environment for Scruff.jl development, tests, and documentation."
LABEL org.opencontainers.image.source="https://github.com/charles-river-analytics/Scruff.jl"
LABEL org.opencontainers.image.licenses="BSD-3-Clause"

ENV DEBIAN_FRONTEND=noninteractive
ENV GKSwstype=100
ENV JULIA_DEPOT_PATH=/opt/julia-depot
ENV JULIA_PKG_PRECOMPILE_AUTO=0
ENV JULIA_NUM_PRECOMPILE_TASKS=1

WORKDIR /workspace/Scruff.jl

# Keep the base image minimal while still allowing Julia's package manager to
# fetch git-backed dependencies and certificates in rootless Podman setups.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        git \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /opt/julia-depot /workspace/Scruff.jl \
    && chmod -R 0777 /opt/julia-depot /workspace/Scruff.jl

# Instantiate dependencies before copying the full source tree so normal layer
# caching reuses package resolution when only source files change.
COPY Project.toml ./
RUN julia --project=. -e 'using Pkg; Pkg.instantiate()'

COPY . .
RUN julia --project=. -e 'using Pkg; Pkg.build()'

FROM base AS dev
CMD ["julia", "--project=."]

FROM base AS test
RUN julia --project=. -e 'using Pkg; Pkg.test()'
CMD ["julia", "--project=.", "-e", "using Scruff; println(\"Scruff.jl test image ready\")"]

FROM base AS docs
RUN julia --project=docs -e 'using Pkg; Pkg.develop(PackageSpec(path=pwd())); Pkg.instantiate()' \
    && julia --project=docs docs/make.jl
CMD ["julia", "--project=docs", "docs/make.jl"]
