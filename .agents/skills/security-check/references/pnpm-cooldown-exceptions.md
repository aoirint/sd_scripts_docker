# pnpm Cooldown Exceptions

When a project needs a persisted exception and its pinned pnpm supports
version-qualified `minimumReleaseAgeExclude` entries, put the comment
directly above the exact selector in `pnpm-workspace.yaml`. Match `Package`
to the selector, including its scope, name, and exact version. Leave unrelated
entries unmarked.

```yaml
minimumReleaseAgeExclude:
  # Cooldown exception
  # Reason: Security advisory
  # Expires: <UTC ISO 8601 timestamp ending in Z>
  # Package: <name>@<exact-version>
  # Advisory: <CVE-ID> / <GHSA-ID> <official advisory URL>
  - '<name>@<exact-version>'
```

- Check the pinned CLI's [dependency resolution settings](https://pnpm.io/settings/dependency-resolution)
  and the project's existing policy. Do not replace the exact selector with a
  bare name, pattern, range, or alternative version. Do not disable waiting,
  missing-time checks, or trust gates for other dependencies.
- Verify the registry and exact resolved version in `pnpm-lock.yaml`. Keep
  the lockfile change and exception in the same review. If the pinned CLI
  cannot scope the exception to the exact version, do not widen it.
- When the wait ends or the selector changes, remove the matching exception
  entry and its comment, not just the comment. Check the resulting diff and
  verify the project's frozen install with its pinned CLI. Changing an
  allowlist entry and documenting the decision are separate operations.
