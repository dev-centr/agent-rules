---
name: version-source
description: >-
  Use when bumping a version, a version string, --version, -V, About
  dialog version, release stamp, hardcoded version, VERSION file,
  version mismatch, package.json version, Cargo.toml version,
  CARGO_PKG_VERSION, pyproject.toml version, tauri.conf.json version,
  csproj Version, Directory.Build.props, git describe, setuptools-scm,
  or when --version, an installer, or MCP/server info disagrees with
  the tag or the package manifest.
---

# Version source

A project's version is never hand-written inside source code. Detail: `general/version-source.md`.

## Do this

1. Identify the primary source: the version field of the primary package manifest, or a root `VERSION` file when that ecosystem has no usable field or the repo has no single natural manifest.
2. Make the code read it at build time (Cargo `env!("CARGO_PKG_VERSION")`, `package.json` import or a bundler define, `importlib.metadata`, MSBuild `$(Version)`, D `import("VERSION")`, Go `-ldflags`).
3. Point or stamp every other manifest from that source. Prefer a native reference (`"version": "../package.json"`, `version.workspace = true`) over a copy. When a stamp is required, one script is used by local builds and CI.
4. Bump by editing only the primary source and the changelog, then run the stamp script.
5. In release CI, fail if the `vX.Y.Z` tag does not equal the primary source. `--version`, About, MCP/server info, API metadata, and installers must show that same value.

## Audit

Search source for SemVer literals. Any match that is not a dependency pin or a documented test fixture is a violation.

## Do not

- Hard-code `enum string … = "0.1.3"` (or the equivalent) in source and hope a release workflow will update it
- Hand-copy the same version into `package.json`, `Cargo.toml`, and `tauri.conf.json`
- Treat a git tag as the only version if a local untagged build then prints `(devel)` or a stale string

## Related

- Skills `tag-release`, `ship-app`, `polyglot-ci`, `publish-to-dub`, `library-registry-choice`, `openshell-cli`
