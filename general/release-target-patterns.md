# Release target patterns

Named **build/release target sets** — which OS×CPU triplets an owned project ships by default.
Machine-readable catalog: `skills/release-targets/patterns.sdl`. Skill: `release-targets`.
Published: https://docs.devcentr.org/general-knowledge/latest/explanation/architecture/release-target-patterns.html

## Rule

1. Owned CLIs/services **default to pattern `common`** (alias `default`) for the **current** pattern year in `patterns.sdl`.
2. **Desktop / GUI apps use `desktop`** and ship **platform-native installers/packages** across all major architectures that still work for each platform — **unless restricted or invalid for the app**:
   - **Windows:** installers/packages (Inno Setup / MSI / MSIX + portable archive) for `x64`, `arm64`, and `x86` (32-bit x86 is legacy/optional — include when the toolchain and dependencies still support it cleanly).
   - **macOS:** installers/packages (`.dmg` / `.pkg`) built via GitHub Actions runners for all major architectures whose hosted runners still work (e.g. `macos-arm64` on `macos-15`/`macos-14`, and `macos-x64` only while an active Intel runner such as `macos-15-intel` works — never schedule retired/broken old macOS runners like `macos-13`).
   - **Linux:** packages/installers (`.deb`, `.rpm`, AppImage / archive) for `x64`, `arm64`, and `x86` (when toolchain/deps support 32-bit x86).
   - **FreeBSD:** packages/installers (`.pkg` / archive) for `x64`, `arm64`, and `x86` (via Cirrus, FreeBSD VM runner such as `vmactions/freebsd-vm`, self-hosted runner, or cross-compile where valid).
   - **Restrictions / invalid platforms:** When an app only applies to specific operating systems or architectures (for example, a companion tool for software or a game that only runs on Windows and macOS, or OS-specific system utilities), narrow the matrix to the valid targets and record why the others are excluded in the README or changelog.
3. Do not invent ad-hoc matrices when a named pattern fits — load skill `release-targets` / `polyglot-ci` / `package-formats`.
4. When the user names a pattern with a year (`common 2025`, `common/2025`), freeze to that year’s definition — do **not** silently upgrade to the living bare name.
5. Pattern **`omnibus`** / **`all`** is unusual: every triplet in the living catalog. Ask before enabling.

## Drift (Gentoo-like dating)

Bare names (`common`, `desktop`, `lab`) always mean **latest** as defined under `current_year` in `patterns.sdl`.

Frozen citations:

| Form | Example | Meaning |
| --- | --- | --- |
| Slash | `common/2026` | Prefer in SDL, CI comments, AGENTS.md |
| Prose | “common 2026” | Chat / docs |

If `common` gains POWER in 2027, a 2025-era project that said only “default” still meant **`common/2025`** when reconstructed. Agents reconstructing old pubs must ask or use the dated form.

## Pattern names (etymology)

Names borrow from Gentoo Portage profiles (`default/linux/amd64/23.0/desktop`), Debian stability vocabulary, and plain English:

| Pattern | Also | Etymology / intent | Who for |
| --- | --- | --- | --- |
| `common` | `default` | Gentoo “default” + “what most consumers need” | Floor for every owned CLI/service ship |
| `desktop` | — | Gentoo `…/desktop` overlay | GUI / desktop apps: installers/packages for Win (`x64`/`arm64`/[`x86`]), macOS (working runners), Linux (`x64`/`arm64`/`x86`), FreeBSD (`x64`/`arm64`/`x86`), unless restricted or invalid |
| `cloud` | — | Cloud VMs / containers | Linux-only services |
| `lab` | `hpc` | Research / HPC lab benches | POWER, RISC-V, s390x + dual-ISA Linux |
| `edge` | — | Edge / SBC | arm64 + riscv Linux |
| `omnibus` | `all` | Victorian “omnibus” = carries everyone | Exhaustive catalog (rare) |
| `heritage` | — | Museum / long-tail ISA | Documented; opt-in only for non-desktop |

## Agent obligations

- New release workflows: expand the chosen pattern via `patterns.sdl` → GitHub `runs-on` map in skill `polyglot-ci`, and build real installers/packages per `package-formats` for `desktop` apps.
- Prefer Binary Tailor one-download packaging when the skill’s pack job applies (in addition to, not replacing, native desktop installers).
- macOS runners: check which hosted macOS runners are currently active and working; never schedule retired/broken old macOS runners (`macos-13`, etc.). Drop a macOS arch cleanly once its hosted runner is retired or broken.
- Platform exclusions: when omitting targets from `desktop` because the target domain, upstream dependency, or toolchain makes them invalid or restricted, document the reason in the repo's README or changelog.

## Related

- Skill `polyglot-ci` — CI matrix mechanics
- Skill `package-formats` — installer and package formats per OS and software type
- Skill `tag-release` — version tags
- Skill `ship-app` — Band A installers still required on top of zip slices
- `general/end-of-run.md` — commit locally after editing patterns; push only when asked
