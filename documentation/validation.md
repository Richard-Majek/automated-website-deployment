# Troubleshooting and validation

[Back to project](../README.md)

Evidence basis: private website implementation and operations runbook v1.0, December 24–26, 2026, and subsequent user-supplied public HTTP header checks when GitHub Pages was unpublished. No live network or server access was used for preparation of this public package.

| Issue or milestone | Diagnostic approach and result |
|---|---|
| Dark theme / navigation | Corrected default theme handling and top anchor; regenerated source manifest |
| Build #2 | Validated three files; syntax passed; 13 KB archive and matching sidecar |
| Git-selection warning | Confirmed actual Git executable and successful checkout; nonblocking |
| Staging permissions | Dedicated locked account without sudo; authorized command passed, arbitrary command rejected |
| Bad artifact checksum | Validation correctly returned failure and left staging healthy |
| Build #3 | Full automated staging deployment succeeded; legacy homepage unchanged |
| Controlled rollback | Introduced staging health failure; restored build #3 and verified health |
| SELinux | Restored enforcing and verified build #4 deployment; essential services healthy |
| LAN versus WAN | Distinguished private resolution from external access; verified actual external mobile data |
| Responsive website v1.1 | Build #5 checked out approved mobile update, six stages passed; staging selected build #5 |
| Protected production promotion | Same build #5 archive; byte comparisons passed; prior build #3 retained; staging user denied writes |
| Public site | Apex/www HTTPS 200; user/friends confirmed mobile usability; external administrative 403 reported |
| TLS automation | Five individual staging simulations passed; certificates unchanged; timer reused |
| GitHub Pages retirement | User showed HTTPS 200 for apex and www through NGINX after Pages removal |

## Limits

Full browser automation, load testing, penetration testing, unexpected interruption during promotion, deliberate production failure/rollback, full infrastructure disaster recovery and actual scheduled live certificate renewal were not demonstrated. Some final mobile results are user-reported; final marker log search did not find matching rows. No claim of ongoing production SLA is made.

The published local example tests cover fixture validation, JavaScript syntax, deterministic expected asset selection, archive integrity and rejection of malformed archive members. They do not reproduce server-side commissioning or prove live deployment behavior.
