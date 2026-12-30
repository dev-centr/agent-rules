---
name: github-ci-monitoring
description: >-
  Use when monitoring GitHub Actions CI, watching a workflow run or PR checks,
  waiting for CI to pass or fail, gh event listen, gh event subscription,
  GitHub Event Streams, com.github.pull_request.check_suite.status.changed.v1,
  gh run watch, gh pr checks --watch, waiting for a PR review, PR comment,
  or merge conflict, polling GitHub Actions, or inspecting failed CI logs
  after pushing.
---

# GitHub CI and PR monitoring

Prefer **GitHub Event Streams** (`gh event listen`, `gh` ≥ 2.105.0) over polling when waiting on `github.com` pull requests. Detail: `general/github-ci-monitoring.md`.

## 1. Pick the right mode

Quick capability probe:

```powershell
gh event subscription list
```

| Scenario | Approach |
| --- | --- |
| PR on `github.com`, Event Streams enabled | `gh event listen` (push stream, no polling) |
| Direct branch/tag push or `workflow_dispatch` (no PR) | `gh run watch <run-id> --compact --exit-status --interval 15` |
| PR on GHES / GHE.com, or preview not enabled | `gh pr checks <pr> --watch --fail-fast --interval 15` |

## 2. Event Streams (`gh event listen`)

`stdout` emits one CloudEvent JSON line per event; status lines go to `stderr`.

```powershell
# Wait for the next check suite to finish (bounded timeout; exit code 8 on timeout)
gh event listen `
  --resource https://github.com/OWNER/REPO/pull/NUMBER `
  --event com.github.pull_request.check_suite.status.changed.v1 `
  --timeout 15m `
  --jq '{type, conclusion: .data.conclusion, api_url: .data.api_url}'

# Wait for a review, PR comment (gh >= 2.108.0), or state change
gh event listen `
  --resource https://github.com/OWNER/REPO/pull/NUMBER `
  --event com.github.pull_request.review.submitted.v1,com.github.pull_request.comment.created.v1,com.github.pull_request.state.changed.v1 `
  --timeout 30m

# Stream multiple events across several check suites
gh event listen `
  --resource https://github.com/OWNER/REPO/pull/NUMBER `
  --event com.github.pull_request.check_suite.status.changed.v1 `
  --count 5 --timeout 20m
```

### Race-condition & nudge pattern

1. **No replay:** events emitted before the stream attaches are dropped. Once `stderr` reports the stream is attached, immediately read current checks once so you do not wait forever on an already-finished PR:
   ```powershell
   gh pr checks NUMBER --repo OWNER/REPO --json name,bucket,state,link
   ```
2. **Nudge, don't assume:** a PR often has multiple check suites and events may duplicate or arrive out of order. Re-run `gh pr checks` (or fetch `data.api_url` via `gh api`) after each event to decide whether all checks finished.
3. **Reconnect gaps:** if the stream reconnects, re-read current state because events during the gap are not delivered.

## 3. Fallback (non-PR runs or no preview access)

Run in a background shell when waiting on long builds:

```powershell
# Direct push / tag / workflow_dispatch run
gh run watch <run-id> -R OWNER/REPO --compact --exit-status --interval 15

# PR without Event Streams preview
gh pr checks <pr> -R OWNER/REPO --watch --fail-fast --interval 15

# Fetch only failed step logs after a failure
gh run view <run-id> -R OWNER/REPO --log-failed
```

Note: `gh run watch` does not support fine-grained PATs (no `checks:read` permission).

## 4. Subscription hygiene

Subscriptions expire after 24 hours and count against your account limit:

```powershell
gh event subscription list
gh event subscription delete <subscription-id>
```

Reuse an existing subscription with `--subscription <id>` when monitoring the same PR repeatedly.

## Do not

- Write manual `while` / `sleep` polling loops against `gh api` or `gh run view`
- Run `gh event listen` without `--timeout`
- Assume a single `check_suite.status.changed` event means every check on the PR passed
- Assume `gh event listen` works for non-PR branch/tag pushes (it currently supports PR resources on `github.com` only)

## Related

- Push changes before watching CI → `push-code`
- Open/update PRs (ready for review) → `draft-pr`
- Author/maintain workflow matrices and artifacts → `polyglot-ci`
