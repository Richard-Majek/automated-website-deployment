# Production approval, promotion and migration

[Back to project](../README.md)

## Separation of duties

A successful staging deployment does not authorize a production release. Jenkins has no production write permissions. The owner reviews staging privately and chooses an exact archived artifact for independent administrative promotion into root-owned production storage.

## Recorded release process

1. Download the approved archived package and original checksum sidecar from Jenkins.
2. Verify checksum and exact approved three-file archive contents before extraction.
3. Revalidate with the restricted staging validator. Extract approved files as a non-root user in private storage and compare them to source and staging.
4. Install a previously nonexistent root-owned production candidate, record archive hash outside the served area, and restore SELinux contexts.
5. Verify staging identity cannot write production files or release directories.
6. Under an administrator-only lock and preflight checks, atomically replace the current symlink with the candidate. Preserve the prior release and a guarded recovery path.
7. Compare served bytes against intended files; check protected routes, legacy website, staging and external HTTPS responses.

Build #5 (website v1.1) had passed all six stages and staging review. It was promoted from the same archived artifact, with build #3 retained. The legacy homepage remained unchanged. Apache/NGINX restart was not needed for the release symlink change. Guarded production rollback was implemented but not deliberately failure-tested.

## Public migration and mobile update

The previous GitHub Pages deployment was replaced by the self-hosted Apache backend via the existing NGINX gateway. DNS apex and www were configured and validated at cutover. HTTP redirected to HTTPS; mobile users confirmed the responsive website. The old site was left intact on its separate legacy internal document root. The GitHub Pages site was subsequently unpublished, with public HTTP 200 checks still succeeding.

Administrative routes remained restricted; mobile-data tests (Wi-Fi off) reported 403 for four administrative sites. Do not treat this point-in-time validation as a complete network penetration test.

The NGINX project documents certificate conversion to HTTP-01 webroot renewal and earlier troubleshooting. Real scheduled renewal execution was not yet observed at closure.
