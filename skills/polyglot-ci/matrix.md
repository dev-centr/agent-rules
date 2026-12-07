# Runner notes

- GitHub-hosted macOS runners: use `macos-15` for Apple Silicon. Include `macos-x64` (`macos-15-intel`) only while that label still works. Never schedule retired labels (`macos-13`, `macos-14`, …) — skill `deprecation-db` / `catalogs/deprecations/github-actions-runners.sdl`.
- `windows-11-arm` and `ubuntu-24.04-arm` are GitHub-hosted ARM. If a job is skipped in the org (or dependencies lack ARM64 support), still **name** the triplet and reason in docs so self-hosted or future updates can fill it.
- 32-bit `linux-x86` can run on `ubuntu-latest` (multilib/cross/container) when the toolchain and dependencies still support 32-bit x86 cleanly. Do not add 32-bit `windows-x86` to `desktop` (Windows is `x64` + `arm64` only).
- FreeBSD (`freebsd-x64`, `freebsd-arm64`, `freebsd-x86`): Cirrus (`freebsd-14-2`), `vmactions/freebsd-vm` on `ubuntu-latest`, self-hosted VM, or cross-compile (document if untested on kernel).
- Cache compilers (`dlang-community/setup-dlang`, `dtolnay/rust-toolchain`, `actions/setup-node`) per job, not a mega-image.
- Action versions: latest major on the current runner Node runtime, verified against the release and `action.yml` (never from memory). Table and commands: `general/github-actions-versions.md`. Pin by SHA only when the repo already pins (Dependabot updates SHA pins too).
- `pnpm/action-setup`: omit `version` when `package.json` has `packageManager`; prefer reading that field only. A hard-coded `version` that disagrees fails the job.
