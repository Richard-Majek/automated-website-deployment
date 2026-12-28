# Architecture and traffic flows

[Back to project](../README.md)

## Software delivery

```mermaid
sequenceDiagram
  actor Owner
  participant GitLab
  participant Jenkins
  participant Staging
  participant Production
  Owner->>GitLab: Push source and checksum manifest
  Jenkins->>GitLab: Checkout revision
  Jenkins->>Jenkins: Validate, syntax-check, package and archive
  Jenkins->>Staging: Restricted validate command + archive
  Jenkins->>Staging: Restricted deploy command + same archive
  Staging->>Staging: Validate candidate and check health
  alt Approved healthy staging
    Staging-->>Owner: Review via private preview
    Owner->>Production: Promote approved identical artifact
    Production->>Production: Guarded atomic release activation
  else Failed staging
    Staging->>Staging: Restore previous release
    Staging-->>Jenkins: Return failure
  end
```

## Request path

Public DNS → NGINX TLS gateway → Apache production backend → active static release.

The private staging listener is loopback-only and previewed through an authorized administrator SSH tunnel. A separate production listener accepts authorized gateway traffic, without direct public forwarding to Apache. The original Apache document root remains independent of the new release tree.

| Boundary | Responsibility |
|---|---|
| GitLab | Source and revision history |
| Jenkins controller and agent | CI, artifact archive and staging delivery |
| Staging deployment account | Write only to managed staging; restricted remote command interface |
| Administrator | Review, validate and promote approved artifact into protected production |
| NGINX | TLS, public routing and restricted administrative routes |
| Apache | Static assets |
| Zabbix | Infrastructure and availability observation |

Staging and production are distinct document roots/listeners, not claimed to be separate VMs. The infrastructure is a single-lab design, not high availability.
