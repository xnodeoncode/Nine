# Nine Maintainer Tools

This directory contains repository-maintenance tooling that is not part of the
Nine application runtime.

## Directory Responsibilities

### `Build/`

Build-time helpers invoked directly by MSBuild or a project file. A file belongs
here only when normal build or publish execution depends on it.

### `Packaging/`

Independent release and versioning tools, including package staging, version
bumps, version resets, checksums, and PR review processing.

### `Licensing/`

Independent dependency-inventory and third-party license generation tools.
The license generator requires Python 3.10 or newer; no third-party Python
packages are required.

### `Validation/`

Independent clean, restore, build, test, and optional publish validation.

### `Development/`

Interactive development workflows such as logged application runs and
`dotnet watch` hot reload.

### `AppImage/`

AppImageHub and AppImage submission helpers.

## Repository-Root Discovery

Independent tools locate their own path and discover the Nine repository root.
They can be launched from any working directory. Explicit project paths are
repository-relative unless documented otherwise.

## Root Wrapper

The `nt` wrapper dispatches maintainer tools from the repository root:

```bash
./nt.sh <command> [options]
```

Windows equivalent:

```powershell
.\nt.ps1 <command> [options]
```

Run help to list supported commands:

```bash
./nt.sh --help
```

```powershell
.\nt.ps1 -Help
```

### Bash Command Map

| `nt.sh` command | Underlying tool |
| --- | --- |
| `package` | `Tools/Packaging/package-release.sh` |
| `package-windows` | `Tools/Packaging/package-release.ps1` through `pwsh` |
| `version` | `Tools/Packaging/set-version.sh` |
| `bump` | Compatibility alias for `version bump` |
| `set` | Compatibility alias for `version set` |
| `licenses` | `Tools/Licensing/generate-license-inventory.py` |
| `validate` | `Tools/Validation/validate-build.sh` |
| `build` | `dotnet build Nine.sln` |
| `test` | `dotnet test Nine.sln` |
| `verify-release` | `Tools/Validation/verify-release.sh` |
| `release-draft` | `Tools/Packaging/release-draft.sh` |
| `install-nt` | Installs `~/.local/bin/nt` wrapper for `nt.sh` |
| `run` | `Tools/Development/run.sh` |
| `watch` | `Tools/Development/watch.sh` |
| `appimage` | `Tools/AppImage/prepare-appimage-hub-submission.sh` |
| `copilot-pr` | `Tools/Packaging/copilot-review-to-backlog.sh` |

Common examples:

```bash
./nt.sh package --help
./nt.sh version minor
./nt.sh version minor --include-db
./nt.sh version bump --db-only
./nt.sh version set 1.3.0
./nt.sh version set 1.3.0 --include-db
./nt.sh licenses --help
./nt.sh licenses --update-notices
./nt.sh validate --help
./nt.sh validate
./nt.sh validate --publish
./nt.sh validate --publish-debug
./nt.sh build
./nt.sh build --clean
./nt.sh test
./nt.sh verify-release
./nt.sh verify-release --network
./nt.sh release-draft
./nt.sh install-nt
./nt.sh run
./nt.sh run --no-build
./nt.sh run --release
./nt.sh run --clean
./nt.sh run --clean --release
./nt.sh watch
```

Development runs and validation use timestamped logs:

```text
~/Downloads/Nine/Logs/app-development-<timestamp>.log
~/Downloads/Nine/Logs/validation-<timestamp>.log
```

Set `NINE_LOG_DIR` to override the log directory. Each command prints the full
log path to the terminal so the path can be opened in VS Code. Validation
prints its path at the end of the run, including failed runs, where it remains
easy to reach after the console fills.

Primary day-to-day workflow:

```bash
./nt.sh validate
./nt.sh run --clean
```

`run` and `run --release` perform incremental runs in Debug or Release. Use
`--no-build` when the selected configuration already has current output.

`run --clean` performs the full deep validation pipeline (`clean`, restore,
build, and test) before starting the Debug build. `run --clean --release`
performs the same validation and starts the Release build:

```bash
./nt.sh run --clean --release
./nt.sh run --release --clean
./nt.sh run --no-build
./nt.sh run --release --no-build
```

The application starts only when clean validation succeeds. Option order is not
significant. Other run-specific options are forwarded to `dotnet run`.

The wrapper can also be invoked by absolute path from another directory:

```bash
/home/cisguru/Source/Nine/nt.sh bump --help
```

### Version Command Design

`version bump` and `version set` are operations of the same version
synchronization tool. The unified commands are:

- `version patch`, `version minor`, and `version major` increment the current
  version. `version bump ...` remains a compatibility form.
- `version set` replaces the version exactly, including rollbacks or correction
  after version drift.
- `version dotnet --sync` synchronizes `global.json` with the installed SDK for
  the project target framework.

Deprecated compatibility wrappers:

- `bump-version.sh` remains temporarily for existing scripts and maintainer
  habits and will be removed after v1.3.0.
- `nt.sh bump` and `nt.sh set` remain short aliases during the transition.

These compatibility interfaces print a deprecation notice and forward to the
unified implementation. They will be removed after documentation, automation,
and existing maintainers have migrated.

Preferred commands:

```bash
./nt.sh version minor
./nt.sh version set 1.3.0
./nt.sh version dotnet --sync
./nt.sh validate
./nt.sh validate --publish
./nt.sh validate --publish-debug
```

Default validation and publishing behavior:

- `./nt.sh validate` validates a deep-clean Debug build and tests.
- `./nt.sh validate --release` validates a deep-clean Release build and tests.
- `./nt.sh validate --publish` implies Release, validates it, then publishes.
- `./nt.sh validate --release --publish` is accepted but redundant.
- `./nt.sh validate --publish-debug` intentionally publishes Debug.
- Validation output is streamed to the terminal and saved to a timestamped
  `validation-<timestamp>.log` file in the shared log directory.

Temporary compatibility commands:

```bash
./nt.sh bump minor
./nt.sh set 1.3.0
./Tools/Packaging/bump-version.sh minor
```

The Bash wrapper implements the full command dispatcher. The PowerShell wrapper
currently implements the `package-windows` workflow and provides placeholders
for the remaining commands until their PowerShell equivalents are available.

## Build Tool Rule

Do not place general packaging, licensing, installation, or release scripts in
`Build/`. If `Nine.csproj` does not invoke a file during build or publish, it
belongs in one of the other domain folders.

Do not remove or rename files in `Build/` without updating the referencing build
targets first. A fresh clone must contain every file required by normal builds.

## Shipped User Utilities

`4-Nine/Utilities/` is separate from this directory. Those scripts are copied
into Nine release packages and support installed application lifecycle
operations.
