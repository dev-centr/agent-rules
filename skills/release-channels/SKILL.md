---
name: release-channels
description: >-
  Use when choosing or promoting a release channel, nightly, alpha, beta,
  rc, release candidate, prerelease, canary, GitHub Latest, GitHub prerelease
  checkbox, beta_updates, whether a build should stay on a channel or move
  toward stable, release gradient, or GitHub Releases clutter from pre-releases.
---

# Release channels

How a build moves from nightly to stable, and how GitHub Releases stay readable. Cutting the tag itself is skill `tag-release`. Target matrices are skill `release-targets`.

Detail: `general/release-channels.md`.

## Chain

`nightly` → `alpha` → `beta` → `rc` → `stable`

| Channel | What it is |
| --- | --- |
| nightly | Automated build from the default branch. Disposable. |
| alpha | First packaged builds of unfinished work. Breaks expected. |
| beta | Feature-complete enough for wider testers. Known gaps allowed. |
| rc | Release candidate: the bits intended for stable if no blocker appears. Same as the last beta plus blocker fixes only. |
| stable | What `releases/latest` and default installers point at. |

RC belongs on this chain. It is not a fifth product line. Skip RC when the project has no testers between beta and stable.

## Default

A project that has never published a pre-release stays **stable-only**. Do not invent nightlies or betas because another project has them. Turn a channel on when the owner asks, or when this repo already ships that channel.

## Infer promotion from feedback

Do not promote on a timer.

- Stay on the current channel when feedback is "broken", "not ready", a failed try, or silence after a known bug.
- Move one step toward stable when the owner (or testers they trust) say it works for the intended use, or ask to ship / release / cut it, and no open blocker remains.
- Jump more than one step only when the owner says so ("put this on stable").
- Drop back a channel when a promoted build fails the same try that passed before.

When unsure, keep the current channel and say which evidence is missing.

## GitHub clutter

GitHub's project page **Release** field is `releases/latest`. Keep that on the newest **stable** immutable tag.

- Mark alpha, beta, rc, and nightly GitHub Releases as **prerelease**, and **not** Latest (`--prerelease --latest=false`).
- Prefer one rolling prerelease per channel (`nightly`, `beta`) that is updated in place, instead of a new GitHub Release for every nightly.
- Nightlies that would push stable out of "ten newest releases" belong in a separate repository (the rustyfiles pattern: `rustyfiles-nightly`).
- Tags can exist without a GitHub Release. Use a Release when people download assets or subscribe to Releases.

In-app update channels (`beta_updates` and the like) are independent of GitHub Latest. An installed stable copy does not see a prerelease unless the user opted into that channel.

## Do not

- Put a prerelease on `releases/latest`
- Publish a GitHub Release for every nightly on the main product repo
- Treat RC as optional extra branding with no meaning
- Promote because CI is green and nobody has tried the build
