# Automated Website Deployment and Self-Hosted Infrastructure

**Richard Majek | Self-hosted enterprise-style infrastructure lab | December 2026**

A hands-on CI/CD and Linux infrastructure case study demonstrating the migration of a professional portfolio from GitHub Pages to self-hosted RHEL infrastructure, with automated staging deployments and separately approved production releases.

[Live professional portfolio](https://richardmajek.com) · [LinkedIn](https://www.linkedin.com/in/richardmajek) · [Jenkins and GitLab infrastructure](https://github.com/Richard-Majek/jenkins-gitlab-infrastructure) · [NGINX reverse proxy](https://github.com/Richard-Majek/nginx-reverse-proxy) · [Java CI/CD project](https://github.com/Richard-Majek/java-application-cicd)

## Latest Release — Website v1.2

Released: December 28, 2026

- Integrated six public infrastructure case studies.
- Diagnosed and resolved a missing GitLab webhook.
- Successfully triggered Jenkins build #6.
- Validated source checksums and JavaScript syntax.
- Automatically deployed the verified artifact to staging.
- Promoted the approved artifact to production.
- Retained build #5 for potential rollback.
- Verified public HTTPS access and all six GitHub links.
- Maintained SELinux enforcing mode.

Production rollback failure testing and repeatable
webhook delivery on subsequent pushes remain pending.

## Project at a glance

| Area | Implementation |
|---|---|
| Website | Dependency-free HTML, CSS and JavaScript; responsive layout and theme/navigation improvements |
| Source control | Git and private self-hosted GitLab repository |
| Build | Jenkins pipeline from SCM; dedicated Linux agent; source checksum and Node.js syntax validation |
| Artifact | Three-file tar.gz with independent SHA-256 sidecar and Jenkins fingerprint |
| Automated staging | Restricted SSH command dispatcher; pinned host identity; validated versioned releases |
| Isolation | Loopback-only staging preview; deployment account has no sudo or production writes |
| Production | Manually approved, identical artifact; root-owned releases and atomic symlink activation |
| Web hosting | Apache on RHEL behind NGINX HTTPS reverse proxy |
| Security and monitoring | SELinux enforcing, restricted administrative routes, Zabbix integration and TLS renewal configuration |

## Architecture

```mermaid
flowchart TD
  G["Private GitLab source"] -->|Checkout| J["Jenkins / Linux agent"]
  J --> C["Validate source and JavaScript"]
  C --> P["Package, hash and archive"]
  P -->|Restricted SSH| S["Apache staging releases"]
  S --> H{"Staging health checks"}
  H -->|Failure| R["Restore previous staging release"]
  H -->|Pass| A["Human review and approval"]
  P --> A
  A -->|Same verified artifact| PROD["Protected Apache production"]
  V["Public visitors"] --> DNS["Public DNS"]
  DNS --> N["NGINX HTTPS gateway"]
  N --> PROD
  Z["Zabbix monitoring"] --> N
```

Jenkins is permitted to deploy only to staging. The production site uses a separate root-owned release tree and an explicit approval/promotion step; a successful Jenkins build alone cannot publish to production.

## Implementation highlights

- Replaced the previous portfolio with a modern static website and improved mobile layout, theme defaults and navigation.
- Tracked source in GitLab and automated validation, JavaScript syntax checks, packaging and artifact archiving in Jenkins.
- Configured a dedicated, password-locked, no-sudo staging identity with a restricted SSH dispatcher.
- Validated incoming archive checksums and expected asset contents before installing a versioned release.
- Verified automatic staging rollback by injecting a controlled health-check failure; the previous healthy release was restored.
- Preserved the legacy Apache website while introducing separate staging and protected production document roots.
- Restored SELinux enforcing, checked deployment under enforcement, and restricted public administrative access.
- Migrated public DNS and HTTPS traffic to the self-hosted NGINX/Apache stack.
- Promoted the approved mobile-friendly v1.1 artifact without rebuilding it; retained the previous production release.

## Recorded validation

| Test | Observed result |
|---|---|
| Build #2 | Source validation and JavaScript syntax passed; three-file archive ~13 KB, checksum OK |
| Restricted deployment identity | Authorized check succeeded; arbitrary remote command rejected with exit 126 |
| Incorrect archive hash | Validation failed; active staging release unchanged |
| Build #3 | First recorded automated staging delivery; legacy homepage byte-identical |
| Controlled staging failure | Previous build #3 restored; test release removed; rollback test passed |
| Build #4 | Staging delivery succeeded while validating SELinux enforcing |
| Build #5 / website v1.1 | All six stages passed; ~14 KB archive; staging healthy; manual approval |
| Production promotion | Build #5 activated; build #3 retained; served asset bytes verified |
| Protected paths | Deployment account write tests denied; tested protected HTTP paths returned 403 |
| Public website | Apex and www HTTPS returned 200; mobile access confirmed; external admin 403 reported |
| TLS renewal preparation | Five individual CA staging simulations passed; existing certificates preserved |

These are historical lab observations. Production rollback logic was implemented but was not deliberately failure-tested. The first real scheduled certificate renewal and reload were pending at closure. No uptime, zero-downtime, penetration-testing or production disaster-recovery guarantee is claimed.

## Explore the project

- [Architecture and traffic flows](architecture/README.md)
- [Pipeline implementation and staging security](documentation/implementation.md)
- [Production approval, promotion and migration](documentation/production-promotion.md)
- [Troubleshooting and validation](documentation/validation.md)
- [Sanitized configuration and deployment contract](configurations/README.md)
- [CI pipeline reference](Jenkinsfile)
- [Local packaging and validation examples](scripts/README.md)
- [Screenshot publication checklist](screenshots/README.md)

## Security and scope

This repository is a public case study, not the live portfolio source or an operational server configuration export. Example files contain a tiny unrelated demonstration fixture and a locally testable CI pipeline. The restricted SSH transport example is opt-in and requires an explicitly configured authorized isolated environment; the original server-side dispatcher is not included. No private addresses, administrative hostnames, keys, real credential identifiers, raw logs or private backups are published.

The private operations runbook and live GitLab repository are authoritative. The related NGINX and Jenkins/GitLab case studies document their respective infrastructure layers in more depth.
