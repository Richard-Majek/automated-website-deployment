#!/usr/bin/env bash
# Authorized isolated staging only. Requires a separately audited dispatcher.
set +x
set -euo pipefail
umask 077
: "${DEMO_STAGING_HOST:?Explicit isolated staging hostname required}"
: "${DEMO_KNOWN_HOSTS:?Independently verified host-key file required}"
: "${DEPLOY_KEY:?Scoped SSH identity required}"
: "${DEPLOY_USER:?Scoped SSH user required}"
: "${BUILD_NUMBER:?Build number required}"
[[ "$DEMO_STAGING_HOST" =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ ]]
[[ "$DEPLOY_USER" =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]*$ ]]
[[ "$BUILD_NUMBER" =~ ^[0-9]+$ ]]
[[ -f "$DEPLOY_KEY" && -r "$DEPLOY_KEY" && -f "$DEMO_KNOWN_HOSTS" && -r "$DEMO_KNOWN_HOSTS" ]]
cd "$(dirname "$0")/.."
archive="website-demo-${BUILD_NUMBER}.tar.gz"
expected="$(cut -d' ' -f1 "dist/$archive.sha256")"
[[ "$expected" =~ ^[0-9a-f]{64}$ ]]
python3 scripts/validate-package.py "dist/$archive" "$expected"
run_ssh() {
    ssh -F /dev/null -T -i "$DEPLOY_KEY" \
        -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=5 \
        -o StrictHostKeyChecking=yes -o GlobalKnownHostsFile=/dev/null \
        -o UserKnownHostsFile="$DEMO_KNOWN_HOSTS" \
        "$DEPLOY_USER@$DEMO_STAGING_HOST" "$1"
}
run_ssh "validate $BUILD_NUMBER $expected" < "dist/$archive"
run_ssh "deploy $BUILD_NUMBER $expected" < "dist/$archive"
