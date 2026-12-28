# Sanitized configuration and deployment contract

[Back to project](../README.md)

| Component | Recorded design |
|---|---|
| Jenkins job | Pipeline from SCM, dedicated Linux agent, separate read-only SCM credential |
| Staging | Loopback-only Apache vhost; managed release directories |
| Staging identity | Dedicated, password-locked, no sudo; restricted SSH command dispatcher |
| Production | Root-owned release directories; separate Apache vhost; manually approved artifact |
| NGINX | HTTPS reverse proxy; public portfolio only; management routes restricted |
| SELinux | Enforcing; appropriate web-content labels |
| Integrity | Source manifest and archived independent SHA-256 sidecar |

The sample [Jenkinsfile](../Jenkinsfile) builds the demonstration assets, not the actual portfolio. Its deployment stage is disabled by default. Enabling it requires a separately prepared isolated staging server, audited restricted dispatcher, configured example SSH credential and independently verified, protected known_hosts file. The [transport example](../scripts/staging-transport.sh) accepts the build artifact and performs the two recorded restricted calls; it does not implement the missing server-side dispatcher.

No live configuration values, actual host fingerprints, key material, real credential IDs or privileged production promotion script are provided. This is intentionally not a turnkey deployment package.
