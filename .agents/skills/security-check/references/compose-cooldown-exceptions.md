# Docker Compose Cooldown Exceptions

Use this comment for an image adopted before the applicable cooldown because of a
security fix. Confirm that the current artifact is affected and the selected
digest contains the fix. The comment records the exception; it does not authorize
early adoption or replace the other supply-chain checks.

## Comment template

Place a block directly above each affected `image:` entry, at the same
indentation. Leave unrelated entries unmarked; do not use a shared note to
describe which entries it covers. The `Image` field must match the full
`image:` value, including the image name, tag, and digest.

Keep the field names and order below. Repeat only the advisory line for
multiple issues. Do not add custom fields or notes to the block. Put rationale,
review evidence, and gaps in the pull request.

```yaml
# Cooldown exception
# Reason: Security advisory
# Expires: <UTC ISO 8601 timestamp ending in Z>
# Image: <registry/image>:<tag>@sha256:<digest>
# Advisory: <CVE-ID> / <GHSA-ID> <official advisory URL>
image: <registry/image>:<tag>@sha256:<digest>
```

Removing an expired Compose comment does not change the image or require a restart.
