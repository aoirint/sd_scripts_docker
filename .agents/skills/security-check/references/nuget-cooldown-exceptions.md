# NuGet Cooldown Exceptions

For an explicitly selected fixed version, place one XML comment directly
above the `PackageReference` or the centrally managed `PackageVersion`
that supplies the version. Use the package ID and exact resolved version in
`Package`. Leave unrelated entries unmarked.

```xml
<!--
Cooldown exception
Reason: Security advisory
Expires: <UTC ISO 8601 timestamp ending in Z>
Package: Example.Library@1.2.3
Advisory: <CVE-ID> / <GHSA-ID> <official advisory URL>
-->
<PackageReference Include="Example.Library" Version="[1.2.3]" />
```

- Follow the project's versioning convention. In a central package management
  project, put the block on the version-bearing entry in
  `Directory.Packages.props`, not on a versionless reference. If there is
  no maintained declaration for a transitive package, record the exception
  in the pull request instead of annotating a different package or editing
  the generated lockfile.
- Leave `minPublishAgeHours` and package source mappings in place. NuGet's
  [minimum publish age](https://learn.microsoft.com/en-us/nuget/consume-packages/minimum-package-publish-age)
  filters automatic version selection; ordinary restore does not enforce the
  age of a non-floating selection. Do not add a `minPublishAgeExceptions`
  entry for a version-specific exception: the entry exempts all versions of
  the package across sources.
- Verify the selected source and the exact resolved version with the project's
  pinned SDK and restore workflow. Where `packages.lock.json` is tracked,
  regenerate it for the selected update, inspect the diff, and verify a locked
  restore. A successful restore is not evidence that the package meets the
  age policy.
- At expiry, remove the comment; keep the selected version and lockfile
  unchanged if no dependency update is needed.
