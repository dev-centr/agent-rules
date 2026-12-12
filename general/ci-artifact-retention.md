# GitHub Actions artifact retention and split CI

<!---
Portable policy: every upload-artifact step has short retention; heavy packaging stays off routine push/PR CI.
Skills: `polyglot-ci`, `ship-app`. Docs page: ci-artifact-retention.adoc.
--->

## Why (when asked)

`actions/upload-artifact` does **not** speed up later builds and does **not** stay on the CI VM. Each job’s VM is wiped when the job ends. Artifacts are downloadable files in GitHub cloud storage. GitHub bills Actions storage by the gigabyte-hour and, unless `retention-days` is set, keeps artifacts for **90 days**.

Build speedups use the separate **Actions cache** (`actions/cache`, `cache: pnpm`, and similar). Cache has its own free per-repo pool, evicts unused entries after 7 days, and does **not** count toward Actions artifact storage.

## Split fast CI from heavy packaging

Keep **fast, artifact-free** checks on `push` and `pull_request`: correctness lint (not style or formatter checks; see `general/no-style-enforcement.md`), typecheck, unit tests, encoding guard, and similar. These workflows should not upload installers, multi-OS packs, or large site bundles.

Run **heavy packaging** (desktop installers, multi-OS release matrices, large artifact uploads) only on:

- `v*` / SemVer **release tags**, and
- manual `workflow_dispatch`

Do not upload ~GiB installer sets on every PR or Dependabot push. A compile or typecheck on PRs is enough; packing and uploading belongs on the release workflow.

## Artifact retention (required)

Every `actions/upload-artifact` step **must** set `retention-days`:

| Kind | `retention-days` | Notes |
| --- | --- | --- |
| Release handoff (files that will be attached to a GitHub Release in a later job) | `1` | The Release assets themselves do not count toward Actions storage; the temporary workflow artifacts should expire immediately after publish. |
| CI / debug artifacts (test reports, logs, screenshots, smoke captures) | `3` | Prefer `if: failure()` for debug screenshots and dumps when nobody needs passing-run captures. If a person may still want to inspect a recent passing deploy, `if: always()` plus `retention-days: 3` is acceptable. |

Do not omit `retention-days` (90-day default) and do not set long retention “just in case.”

## Concurrency

On workflows that run on `push` or `pull_request`, set:

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

so rapid pushes cancel superseded runs. Tag-only release workflows may omit this, or use `cancel-in-progress: false` (or `github.ref_type != 'tag'`) so a release is not cancelled mid-publish.

## Org / repo default (backstop)

In GitHub org and repo **Settings → Actions → General**, set **Artifact and log retention** to **7 days or less** (not the 90-day default). This is a backstop for any workflow that still forgets `retention-days`. It does not replace setting `retention-days` on each upload.

Do not change those org or repo settings from an agent run unless the user explicitly asked to apply the backstop on a named org or repo.

## Related

- Skill `polyglot-ci` — release-matrix template (tag / `workflow_dispatch` only; `retention-days: 1` on pack slices)
- Skill `ship-app` — CI release pipeline
- `general/github-actions-versions.md` — current action majors
- `general/end-of-run.md` — local-first commits reduce accidental CI storms
