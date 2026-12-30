# GitHub CI and PR monitoring (`gh event listen`)

Prefer **GitHub Event Streams** (`gh event listen`) over polling when waiting for GitHub Actions CI or pull request activity on `github.com`.

GitHub CLI `v2.105.0+` adds `gh event listen` and `gh event subscription` (preview; `com.github.pull_request.comment.created.v1` added in `v2.108.0`). It opens a server-sent events stream and prints thin CloudEvent JSON lines to `stdout` (status messages go to `stderr`), exiting on arrival instead of burning API quota in a polling loop.

Official references:

- Event Streams docs: https://docs.github.com/en/integrations/how-tos/using-github-event-streams
- Preview waitlist: https://gh.io/event-streams-signup
- CLI announcement: https://github.blog/changelog/2026-11-17-github-event-streams-is-now-in-preview

## Routing

| Scenario | Command to use |
| --- | --- |
| Pull request on `github.com` with Event Streams enabled | `gh event listen --resource <pr-url> --event com.github.pull_request.check_suite.status.changed.v1 --timeout 15m` |
| PR reviews, comments, state, head, or merge conflicts | `gh event listen --resource <pr-url> --event <type[,type...]> --timeout 30m` |
| Direct branch/tag push or `workflow_dispatch` (no PR) | `gh run watch <run-id> --compact --exit-status --interval 15` |
| PR on GHES / GHE.com, or preview access unavailable | `gh pr checks <pr> --watch --fail-fast --interval 15` (or `gh run watch`) |

Probe access with `gh event subscription list` when unsure whether an account has Event Streams enabled. Never hand-write `while` / `sleep` polling loops against `gh api` or `gh run view`.

## Supported PR event types

- `com.github.pull_request.check_suite.status.changed.v1` — a check suite (such as a workflow run) completed on the head commit
- `com.github.pull_request.review.submitted.v1` — a review was submitted
- `com.github.pull_request.comment.created.v1` — a PR conversation comment was posted (`gh` ≥ 2.108.0; excludes review comments)
- `com.github.pull_request.state.changed.v1` — merged, closed, reopened, marked ready for review, or converted to draft
- `com.github.pull_request.head.changed.v1` — head branch changed (for example after a push)
- `com.github.pull_request.merge_conflict.v1` — merge conflict detected on the PR

## Five mandatory agent rules for `gh event listen`

1. **No replay (race-condition guard):** events that happened before the stream attached are not replayed. Once `gh event listen` prints its attachment status message on `stderr`, read current state (`gh pr checks` or `gh pr view`) once so you never wait indefinitely for checks that already finished.
2. **Treat events as nudges:** each line on `stdout` is a thin CloudEvent JSON object with `data.api_url` pointing at the object that changed. A PR often has multiple check suites and events may arrive more than once or out of order. After each event, re-read the authoritative state (`gh pr checks`, `gh api <data.api_url>`, or `gh run view <run-id> --log-failed`) before concluding all checks passed.
3. **Always set `--timeout`:** pass a bounded duration (for example `--timeout 15m` or `--timeout 30m`). On timeout, `gh event listen` exits with status `8` so agent tasks never hang indefinitely.
4. **Control exit behavior:** the default exits after one event (`--count 1`). Use `--count <N>` or `--follow` when waiting across multiple suites or event types, and pass `--jq` or `--template` to keep output concise.
5. **Subscription hygiene:** `gh event listen` creates or reuses a 24-hour subscription (accounts have a subscription quota). Inspect and clean up unneeded entries with `gh event subscription list|view|delete`, or reuse an existing one with `--subscription <id>`.

## Failure inspection and auth caveats

- Inspect failed workflow logs directly with `gh run view <run-id> --log-failed`.
- `gh run watch` does **not** support fine-grained PATs because PATs currently cannot grant `checks:read`; use classic/OAuth `gh auth` credentials when falling back to `gh run watch`.
- Disconnected streams miss events during the reconnect gap; re-read current state after reattachment.

Skill: `github-ci-monitoring`. Related: `push-code`, `draft-pr`, `polyglot-ci`.
