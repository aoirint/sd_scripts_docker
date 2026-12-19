# uv Cooldown Exceptions

Use a package-specific cutoff only when the selected artifact cannot be
admitted under the normal cooldown. uv applies the cutoff to a package name
and compares it with each distribution file's upload time. The cutoff does
not restrict the exception to a version.

Keep the global `exclude-newer` setting. Select the reviewed version with an
exact requirement or constraint that is appropriate for the project; confirm
that the lock resolves that version. Put the block immediately above the
package's cutoff entry in `pyproject.toml`:

```toml
[tool.uv.exclude-newer-package]
# Cooldown exception
# Reason: Security advisory
# Expires: <UTC ISO 8601 timestamp ending in Z>
# Package: example-library==1.2.3
# Advisory: <CVE-ID> / <GHSA-ID> <official advisory URL>
example-library = "<UTC upload cutoff ending in Z>"
```

- Match the package name in the comment to the cutoff key and the version to
  the exact selection.
- Use the earliest absolute cutoff that admits the reviewed distribution
  files required by the target platforms. Do not use `false` to remove the
  cutoff for the whole package. Calculate `Expires` separately, from the
  latest verified upload time among the selected files and the normal wait.
  See uv's [resolution and upload-time settings](https://docs.astral.sh/uv/concepts/resolution/).
- Regenerate `uv.lock` with the pinned uv. Verify the exact version, index,
  distributions and hashes in the lock, and check for unrelated changes.
  Run `uv lock --check` to verify that the lock matches the manifest;
  [`--frozen` alone skips this check](https://docs.astral.sh/uv/concepts/projects/sync/).
- At expiry or when replacing the selection, remove the cutoff entry and its
  comment. Re-lock and check the resulting graph; keep the reviewed package
  version if it now qualifies normally.
