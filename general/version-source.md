# Version source

A project's version is never hand-written inside source code. One declared source of truth is edited when the version bumps; everything else reads or derives from it.

## Source of truth (manifest-first)

The source of truth is the **version field of the project's primary package manifest**, when that field is what the ecosystem actually publishes and the code can read it at build time.

| Ecosystem | Primary field | Code reads it |
| --- | --- | --- |
| Rust | `Cargo.toml` `[package].version`, or `[workspace.package].version` with `version.workspace = true` on members | `env!("CARGO_PKG_VERSION")` |
| JavaScript / TypeScript | `package.json` `"version"` | import of `package.json`, or a bundler define at build time |
| Python | `pyproject.toml` `[project].version` | `importlib.metadata.version("name")` (not a handwritten `__version__`) |
| .NET | `Version` / `PackageVersion` in the `.csproj` or `Directory.Build.props` | MSBuild `$(Version)` |

Hand-copied duplicates do not count. `tauri.conf.json` `"version": "0.1.6"` sitting next to `package.json` `"version": "0.1.6"` is two sources, not one. A path reference or workspace inheritance is a derivation, not a copy.

### How to pick the primary manifest

1. A single-ecosystem repo uses that ecosystem's package manifest.
2. A repo that publishes one main package (an npm library, a crates.io crate, a PyPI project) uses that package's manifest, even if a helper crate or typings package sits beside it.
3. A Tauri app with a JavaScript frontend uses `package.json`. Point `tauri.conf.json` at it (`"version": "../package.json"`). Stamp `Cargo.toml` from it — Cargo has no path reference to `package.json`.
4. A Rust-only Tauri app uses `Cargo.toml`. Omit `tauri.conf.json` `version` so Tauri falls back to Cargo, or stamp it from Cargo.
5. If none of those apply, use a root `VERSION` file (see below).

Prefer a native derivation (path reference, workspace inheritance, toolchain environment variable) over a stamp. Stamp only when the format cannot point at the source. One script, used by both local builds and CI, does all stamping. Do not hand-edit derived files.

### When to use a root `VERSION` file

Use a root `VERSION` file (one line, the bare SemVer, no `v` prefix) only when:

1. The primary ecosystem has no usable manifest version field — DUB's `version` in `dub.json` / `dub.sdl` is ignored for registry versions (those come from git tags); `go.mod` has no version field — or
2. A polyglot repo has no single natural primary manifest (for example a D engine plus a Tauri desktop shell).

D code then reads it at compile time: `stringImportPaths` plus `import("VERSION").strip`. Other manifests in that repo are stamped from `VERSION` by the one stamp script.

### Tag-derived versions

Tag-derived schemes (`setuptools-scm`, `git describe`, Go module tags, DUB registry versions) are acceptable **only** when a local build without those tags still gets a sane product version — not `(devel)`, not `0.0.0`, not empty.

- Python: `[project].version` is the default. `dynamic = ["version"]` plus setuptools-scm is fine if an untagged checkout still produces a usable local version (the tool's dirty/distance scheme, or a fallback). Runtime still uses `importlib.metadata`, not a handwritten string.
- Go: `runtime/debug.ReadBuildInfo().Main.Version` is `(devel)` for a local `go build`. Inject the version with `-ldflags "-X …=…"` from the `VERSION` file or from `git describe`, with a fallback when neither is present. Do not ship `--version` as `(devel)`.
- DUB: registry versions come from SemVer tags. Keep a `VERSION` file as the product source, make the tag match it, and do not hard-code the string in D source.

## What must derive from it

`--version` / `-V`, About dialogs, MCP and server info, API metadata, installer and pack versions, and release artifact names all come from this source. Bumping a version means editing only the primary source (plus the changelog) and running the stamp script if the repo has one.

## Release CI

On a `v*` tag, the job fails when the tag (without the leading `v`) does not equal the primary source. After that check, the tag may be used as a shorthand to name artifacts. Do not treat the tag as a second source that overwrites a stale hardcoded string while leaving source files wrong.

## Audit

Search source for SemVer literals (`0.1.6`, `1.2.3`, and the like). A match that is not a dependency pin or a documented test fixture is a violation: move it to the primary source and read or stamp it.

## Citations (current practice)

- Cargo exposes the manifest version to the crate as `CARGO_PKG_VERSION` ([Cargo book: Environment variables](https://doc.rust-lang.org/cargo/reference/environment-variables.html)). Workspace members inherit one version with `[workspace.package] version` and `version.workspace = true` ([Cargo book: Workspaces](https://doc.rust-lang.org/cargo/reference/workspaces.html#the-package-table)).
- npm's package version is the `version` field of `package.json` ([npm package.json](https://docs.npmjs.com/cli/v11/configuring-npm/package-json#version)).
- Tauri's `version` may be a SemVer string or a path to a `package.json` whose `version` is used; if omitted, Tauri uses `Cargo.toml` ([Tauri configuration](https://v2.tauri.app/reference/config/)).
- Python declares version in `[project].version`, or lists it as `dynamic` for a tool such as setuptools-scm ([pyproject.toml spec](https://packaging.python.org/en/latest/specifications/pyproject-toml/)). Installed packages should read it with `importlib.metadata.version` ([setuptools-scm usage](https://setuptools-scm.readthedocs.io/en/latest/usage/)).
- A local `go build` reports module version `(devel)` from `debug.ReadBuildInfo`; `-ldflags -X` remains the way to embed a product version for untagged checkouts.

## Related

- Skill `version-source`
- Skills `tag-release`, `ship-app`, `polyglot-ci`, `publish-to-dub`, `library-registry-choice`, `openshell-cli`
