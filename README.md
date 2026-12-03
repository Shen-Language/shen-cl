[![Build Status](https://github.com/Shen-Language/shen-cl/actions/workflows/release.yml/badge.svg)](https://github.com/Shen-Language/shen-cl/actions/workflows/release.yml)

# Shen for Common Lisp

<img src="https://raw.githubusercontent.com/Shen-Language/shen-cl/master/assets/logo.png" align="right">

[Shen](http://www.shenlanguage.org) for Common Lisp by [Mark Tarver](http://marktarver.com/), with contributions by the [Shen Language Open Source Community](https://github.com/Shen-Language).

This codebase currently supports the following implementations:

  * [GNU CLisp](http://www.clisp.org/)
  * [Clozure Common Lisp](http://ccl.clozure.com/)
  * [Embeddable Common Lisp](https://common-lisp.net/project/ecl/)
  * [Steel Bank Common Lisp](http://www.sbcl.org/)

SBCL is the primary build and test target. Compiler and runtime optimizations,
their correctness constraints, and further opportunities are described in
[docs/SBCL-PERFORMANCE.md](docs/SBCL-PERFORMANCE.md).

Bug reports, fixes and enhancements are welcome. If you intend to port Shen to another variety of Common Lisp, consider doing so as a pull request to this repo.

## Features

Documentation of native interop functions is in [INTEROP.md](INTEROP.md). These functions allow calling into Lisp from Shen and Shen from Lisp.

Also included is the function `cl.exit`, which takes an exit code, terminates the process, returning the given exit code.

The namespace, programmable pattern, and type annotation extensions are
bundled.

`char-stream?` recognizes native Common Lisp character streams.
`read-unit-string` reads one character and returns an empty string at EOF;
`write-string` writes and flushes a string, then returns it. Byte I/O is
available through `read-byte` and `write-byte`.

Optional host extensions live under `extensions/`. The
[SHA-256 extension](extensions/sha256/README.md) is loaded explicitly through
the existing Lisp interop API.

## Prerequisites

See [PREREQUISITES.md](PREREQUISITES.md) for information on what tools you will need installed to build and work on `shen-cl`.

## Downloading

Pre-built binaries of the SBCL port are available on the [releases](https://github.com/Shen-Language/shen-cl/releases) page. Just make sure the executable is in your `PATH`.

There is also a [Homebrew formula](https://github.com/Shen-Language/homebrew-shen/blob/master/Formula/shen-sbcl.rb) for the SBCL build. It can be run like so:

```shell
brew install Shen-Language/homebrew-shen/shen-sbcl
```

## Building

The `Makefile` automates all build and test operations.

| Target       | Operation                                    |
|:-------------|:---------------------------------------------|
| `fetch`      | Download and verify the configured ShenOSKernel release. |
| `precompile` | Precompile kernel and compiler to Lisp code. |
| `build-X`    | Build executable.                            |
| `test-X`     | Run test suite.                              |
| `test-all`   | Kernel, compiler, port, CLI, extension, accessor, and SHA-256 tests. |
| `X`          | Build and run test suite.                    |
| `run-X`      | Start Shen REPL.                             |
| `release`    | Creates archive of compiled binaries.        |
| `source-release` | Creates an archive with precompiled Lisp sources. |

`X` can be `clisp`, `ccl`, `ecl`, `sbcl` or it can be `all`, which will run the command for all of the preceding.

`fetch` downloads the kernel from
[Shen-Language/shen-sources](https://github.com/Shen-Language/shen-sources)
and extracts it unmodified as `kernel/`. The release and checksum are pinned
in [scripts/fetch-kernel.sh](scripts/fetch-kernel.sh). To build offline, pass
a matching release tarball: `make fetch KERNEL_ARCHIVE=path/to/kernel.tar.gz`.

`precompile` is only required when bootstrapping Shen/CL from this repository;
the source release includes the precompiled files. The `SHEN` variable must
point to a working Shen executable used to precompile the kernel and compiler
code (an earlier shen-cl, or shen-scheme). The output reaches a fixpoint after
one self-hosted pass: if you bootstrap from another port, rebuild, run
`make precompile SHEN=bin/sbcl/shen` once more and rebuild so that the
compiled kernel was produced by shen-cl itself.

Kernel compilation retains global function bindings and interactive
redefinition. SBCL block compilation is disabled for the kernel; see the
optimization guide for the binding tradeoff.

### SBCL control stack size

Deep non-tail recursion, deep `shen.typecheck` proofs and very large list
literals can end the process with `Control stack exhausted`, which
`trap-error` does not catch. `bin/sbcl/shen` normally has SBCL's 2MB control
stack. To build it with a larger one:

```shell
make build-sbcl SbclControlStack=64MB
```

Very deep typechecks also need more heap: with a 64MB stack, one that then ran
out of heap passed after adding `SBCL="sbcl --dynamic-space-size 8GB"`.

Both sizes are fixed in the executable when it is built, so prebuilt releases
keep the defaults. A larger stack has a cost: on macOS, going from 2MB to 64MB
was measured at about 60MB more memory at startup and about four times the
garbage collection time. On Windows an earlier attempt at a larger stack had no
effect; this setting has not been verified there.

## Building from a precompiled sources release

The precompiled source releases (`shen-cl-vX.Y.Z-sources.tar.gz`) contain all the `.lsp` files required to build a working Shen executable (precompiled from `.shen` sources). To do so, run the `build-X` make target:

```shell
# Produces an executable in bin/sbcl/shen
make build-sbcl
# Runs the created executable
make run-sbcl
```

## Running

An executable is generated for each platform in its platform-specific output directory under `bin/` (e.g. `bin/sbcl/shen.exe`). Per typical naming conventions, it is named `shen.exe` on Windows systems and just `shen` on Unix-based systems.

Running `shen --help` shows a full listing of command-line options:

When starting Shen via `make`, command line arguments can be passed through like this: `make run-sbcl Args="eval -l init.shen -e (run)"`.

## Releasing

Before tagging a release, update `*port*` in `src/primitives.lsp` and add a
matching version section to `CHANGELOG.md`. The port version is separate from
the kernel version reported by `(version)` and `--version`. Build and run
`make test-all`, then merge the release preparation before tagging the merged
commit.

CI uses recent prebuilt SBCL packages. Its bootstrap source is configured by
`BOOTSTRAP_REPO` and `BOOTSTRAP_TAG` in the [workflows](.github/workflows/).
The release workflow generates portable Lisp once on Linux x64, then builds
and tests it natively on each target platform.

Pushing a `vX.Y.Z` tag runs the [`Release` GitHub Actions workflow](.github/workflows/release.yml).
It checks that the tag matches `*port*`, builds and tests the SBCL port for
Linux (`x86_64`, `aarch64`), macOS (`arm64`), and Windows (`x64`), and publishes prebuilt archives
and a precompiled source archive on the GitHub
[releases](https://github.com/Shen-Language/shen-cl/releases) page. Release
notes come from the matching changelog section. A manual workflow run builds
the selected branch or optional tag for verification without publishing.

Archives can also be produced locally with the `make release` command. They appear under `release/`, named with the operating system and current git tag or short commit hash. Archives include the SBCL executable (named `shen[.exe]`), the license, and the optional host extensions.

To reproduce a release archive locally, build the exact tagged commit
(replace `vX.Y.Z` with the desired release tag and the bootstrap path with
a working Shen executable):

```shell
make pure
git checkout vX.Y.Z
make fetch
make precompile SHEN=/path/to/bootstrap/shen
make build-sbcl
make precompile SHEN=bin/sbcl/shen
make build-sbcl test-all
make release
make source-release
```
## Optional Nix environment

Nix is optional; the normal shen-cl build and launcher commands continue to work
with tools installed by any method. For a pinned development toolchain:

```sh
nix develop
```

The flake also exports `packages.toolchain` for composition by
[Bifrost](https://github.com/pyrex41/bifrost):

```sh
nix shell .#toolchain
```

If direnv is installed, `direnv allow` opts this checkout into the same dev
shell automatically. Nothing activates until that explicit authorization, and
Nix is never required at runtime.
