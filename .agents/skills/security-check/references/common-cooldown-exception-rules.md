# Common cooldown exception rules

Use these rules after the existing adoption requirements allow a
security-related exception. Identify the affected artifact and show that the
selected artifact contains the fix. Keep the comment next to the affected
configuration entry; the comment does not authorize or enforce the exception.

- Use `Reason: Security advisory` as written. This template does not prescribe
  a format for non-security exceptions.
- Set `Expires` to the exact artifact's verified publication time plus the
  applicable cooldown. Use UTC with a `Z` suffix. If the publication time
  cannot be verified, report the gap rather than inventing an expiry.
- Write one `Advisory` line per issue. Cite the publisher's advisory and
  include each assigned CVE or GHSA ID; omit any unassigned ID and its separator.
- If there is no standalone advisory, put the title and URL of a primary
  security notice or release note on the advisory line. Use it with publisher
  or distributor evidence to verify applicability and the fixed artifact. A
  generic mention of security fixes does not establish either.
- If a public advisory URL cannot be opened but an accessible primary source
  confirms the ID and URL, keep both on the advisory line. Use accessible
  primary evidence to verify applicability and the fixed artifact. Record the
  access failure and substitute evidence in the pull request, not in the
  configuration. Do not claim the advisory was reviewed or publish a private URL.
- Remove the comment at expiry or when the pin changes, including a rebuild
  under the same version or tag. For a new exception, recheck the pin, evidence,
  and expiry. If cleanup changes a tool-enforced exception, revalidate the
  dependency resolution.
