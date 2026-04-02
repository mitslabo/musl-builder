# musl-builder

[![Release](https://img.shields.io/github/v/release/mitsucodes/musl-builder)](https://github.com/mitsucodes/musl-builder/releases) 
[![Downloads](https://img.shields.io/github/downloads/mitsucodes/musl-builder/total)](https://github.com/mitsucodes/musl-builder/releases)

This project sets up a cross-compilation environment for musl in a container
and builds the following components for three architectures.

- ddrescue 1.30
- wipefs from util-linux 2.41.3

Target architectures:

- amd64 (x86_64)
- arm64 (aarch64)
- arm (armv7)

## Output

After running the container, the following files will be produced in the host
side `output` directory:

- `output/ddrescue.amd64`
- `output/ddrescue.arm64`
- `output/ddrescue.arm`
- `output/wipefs.amd64`
- `output/wipefs.arm64`
- `output/wipefs.arm`

## Usage

Requirements:

- Podman
- podman compose

Troubleshooting:

- If build fails with SSL/TLS errors when downloading cross toolchains (e.g. `wget: certificate of 'github.com' is not trusted`), your environment may be intercepting TLS with a private CA.
- Option 1: install the CA into the container via `ca-certificates` and `update-ca-certificates`.
- Option 2: use the workaround in `Dockerfile` (the current project adds `wget --no-check-certificate` for this case).

Build and run:

```bash
podman compose up --build
```

Example of running individual builds:

```bash
podman compose run --rm builder bash -c "/build/build-ddrescue.sh"
podman compose run --rm builder bash -c "/build/build-util-linux.sh"
```

## Structure

- **Dockerfile**
  - `base`: install build dependencies
  - `toolchain`: acquire musl cross toolchain
  - `final`: place build scripts
- **build.sh**
  - runs ddrescue and util-linux in sequence
- **build-ddrescue.sh**
  - builds ddrescue for the three targets
- **build-util-linux.sh**
  - builds wipefs for the three targets
- **common.sh**
  - detects toolchains and sets shared configuration

## References

- musl toolchain releases:
  - https://github.com/cross-tools/musl-cross/releases/tag/20250929
- ddrescue:
  - https://ftp.gnu.org/gnu/ddrescue/
- util-linux:
  - https://github.com/util-linux/util-linux/releases/tag/v2.41.3
