# Release channels

How a product build moves along nightly → alpha → beta → rc → stable, and how GitHub Releases stay uncluttered. Skill: `release-channels`. Tag mechanics: skill `tag-release`.

## Why a chain

Stable is what strangers install. Earlier channels exist so a change can be tried without moving `releases/latest`. RC is the last packaged candidate: same intended bits as stable, blocker fixes only. A project with no testers between beta and stable can skip RC.

## Default

Stay stable-only until the owner asks for another channel, or the repo already publishes one. Adding channels is a product decision, not an agent habit.

## Promotion

Infer from feedback, not from elapsed time or a green CI run.

| Feedback | Channel move |
| --- | --- |
| Works for the intended use; "ship it" / "cut a release" | One step toward stable, if no open blocker |
| Broken, not ready, failed try | Stay, or drop back |
| Owner names the channel | Use that channel |

## GitHub

The Release shown on the repository page is `releases/latest`. Keep it on stable.

Pre-releases use GitHub's prerelease flag and are not Latest. A rolling `nightly` or `beta` Release updated in place is quieter than a new Release per build. High-frequency nightlies can live in a separate repository so the main Releases list stays the versions people install.

In-app "get beta updates" switches do not change GitHub Latest.
