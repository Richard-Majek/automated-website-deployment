# Pipeline implementation and staging security

[Back to project](../README.md)

The recorded website uses only three deployable assets: index.html, styles.css and app.js. The Git source manifest, Jenkinsfile, archive, hash sidecar and release metadata are not public website assets.

## Six pipeline stages

| Stage | Purpose |
|---|---|
| Checkout | Retrieve selected source revision on the dedicated agent |
| Validate | Required files nonempty; compare the source SHA-256 manifest |
| Test | Node.js syntax check for JavaScript; record tool versions |
| Package | Compress exactly three public assets; generate archive SHA-256 |
| Archive | Preserve the artifact and sidecar in Jenkins with fingerprints |
| Deploy to Staging | Verify host identity and archive hash; use restricted validate then deploy requests |

A Git commit identifies source, a Jenkins build number identifies an artifact, and the website version identifies a user-facing release. Identical source may be rebuilt into a different artifact. Always promote the actual approved archived artifact.

## Staging identity and command contract

The dedicated SSH deployment account has a locked password and no sudo, and can write only within managed staging. A root-owned command dispatcher, not editable by the deployment account, permits a limited interface:

- check: validate active staging health.
- validate BUILD SHA256: accept the archive through stdin, verify package without publishing.
- deploy BUILD SHA256: validate again, install versioned candidate, activate and health-check staging.

Unauthorized arbitrary command was rejected (exit 126) over actual SSH. A deliberately invalid checksum was rejected without altering the active staging release.

Exact server-side dispatcher source and final authorized_keys line were not retained in the runbook. This repository does not invent or claim to reproduce those files.

## Recovery pattern

Before staging activation, hold the deployment lock, validate artifact contents and hash, verify the previous healthy release, and prepare the candidate in a unique directory. Activate it via a relative current symlink; perform local HTTP checks. On failure, restore the previous link, validate health and return a nonzero result to Jenkins.

A controlled test temporarily selected a new candidate, injected a health failure, restored build #3, confirmed actual health and removed the test release. The test did not deliberately fail production.
