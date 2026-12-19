# Agent Instructions

- Use the matching Agent Skills in `.agents/skills/`.
- Make repository changes in a task worktree under `.agents/worktrees/`.
- Run the project checks relevant to the change before opening or updating a PR.
- Keep `VERSION` unchanged for ordinary updates. Change it only to publish a release.

## Project procedures

- [Update sd-scripts](docs/operations/update-sd-scripts.md) for upstream, dependency, or image build changes.
- [Publish Docker images](docs/operations/publish-images.md) for release changes.

## APM-managed Skills

- Use `apm-workflow` to review, update, or verify the selected Skills. Do not
  edit the generated files in `.agents/skills/` directly.
- Use the APM CLI version pinned in the [Docker source check](.github/actions/check-docker-source/action.yml)
  for lock operations. Keep the project version at `0.0.0`.
- Restore with `apm install --frozen` and verify with `apm audit --ci`.
- Propose common Skill changes in [aoirint/skills](https://github.com/aoirint/skills).
- Record a direct Skill pin cooldown exception immediately above its `ref:` in [apm.yml](apm.yml).
