# Container Development

Scruff.jl is a Julia package, not a service process. The container image is a
reproducible environment for development, tests, and documentation builds.

## Targets

Build the development image:

```bash
podman build --target dev -t scruff-jl:dev -f Containerfile .
```

On constrained Podman-machine based setups, the first Julia dependency
resolution can exceed the default machine memory. If the build exits with status
137, use a larger remote Podman host or increase the machine memory before
retrying:

```bash
podman machine stop
podman machine set --memory 8192
podman machine start
```

Run a Julia session with the package environment active:

```bash
podman run --rm -it scruff-jl:dev
```

Run the package test suite during the image build:

```bash
podman build --target test -t scruff-jl:test -f Containerfile .
```

Build the documentation during the image build:

```bash
podman build --target docs -t scruff-jl:docs -f Containerfile .
```

## Local Checkout Mount

To use the container as a local development shell while editing files on the
host:

```bash
podman run --rm -it \
  -v "$PWD:/workspace/Scruff.jl" \
  -w /workspace/Scruff.jl \
  scruff-jl:dev
```

On SELinux-enabled hosts, add `:Z` to the volume mount.

## Remote Podman Host

Podman can build on a remote host when that host exposes a rootless Podman
socket. Register the host once:

```bash
podman system connection add scruff-remote \
  ssh://USER@HOST/run/user/UID/podman/podman.sock
```

Then build or run through that connection:

```bash
podman --connection scruff-remote build --target test -t scruff-jl:test -f Containerfile .
podman --connection scruff-remote run --rm -it scruff-jl:dev
```

If the remote host does not expose a Podman socket, use a normal checkout on the
remote host and run the same `podman build` commands there.
