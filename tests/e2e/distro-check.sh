#!/usr/bin/env bash
# distro-check.sh — Run ubuntu-maintain for real in a throwaway container of one distro.
# Purpose:  catch release differences (apt, dpkg, bash, init system) that the bats mocks
#           cannot: in IMAGE, a dry run, a monthly --apply, then a monthly dry run that
#           must find nothing left to autoremove. --apply changes only the container.
# Provides: exit 0 and "distro (IMAGE): ok", or the failed check, the last output lines
#           and exit 1. Used by CI (.github/workflows/ci.yml, job "container").
# Example:  tests/e2e/distro-check.sh debian:13     # needs Docker and network
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
IMAGE="${1:?usage: $0 IMAGE   (e.g. debian:13)}"

# Runs inside the container as root. The copy is owned by root and not group/other
# writable: --apply refuses code that other users can change.
INNER='set -u
fail() { echo "FAIL: $1"; tail -n 20 "$2" 2>/dev/null | sed "s/^/  | /"; exit 1; }
cp -r /src /x && chown -R root:root /x && chmod -R go-w /x && cd /x
apt-get update -qq > /dev/null || fail "apt-get update" /dev/null

./bin/ubuntu-maintain --log-file /tmp/dry.log > /tmp/dry.out 2>&1 || fail "dry run exited $?" /tmp/dry.out
# apt 1.9.11 and newer wait for the dpkg lock themselves; older apt is polled with fuser.
expect=dpkg_timeout
apt_ver="$(dpkg-query -W -f "\${Version}" apt)"
dpkg --compare-versions "$apt_ver" lt 1.9.11 && expect=fuser_poll
grep -q "lock_wait: ${expect}" /tmp/dry.out || fail "lock_wait is not ${expect} (apt ${apt_ver})" /tmp/dry.out
# No docker here: the Docker block says unavailable and the phase stays silent.
sed -n "/^docker:/,/^\$/p" /tmp/dry.out | grep -qx "  available: 0" || fail "docker block" /tmp/dry.out

./bin/ubuntu-maintain --apply --mode monthly --ignore-stability --log-file /tmp/apply.log \
  > /tmp/apply.out 2>&1 || fail "monthly --apply exited $?" /tmp/apply.out
grep -q "^=== Result ===" /tmp/apply.out || fail "no Result block" /tmp/apply.out

./bin/ubuntu-maintain --mode monthly --log-file /tmp/after.log > /tmp/after.out 2>&1 \
  || fail "second dry run exited $?" /tmp/after.out
grep -q "autoremove (before upgrades): 0 package(s)" /tmp/after.out \
  || fail "something is left to autoremove after the monthly apply" /tmp/after.out
. /etc/os-release && echo "checked: ${PRETTY_NAME}, apt ${apt_ver}, bash ${BASH_VERSION}"'

if docker run --rm -v "${ROOT}:/src:ro" "$IMAGE" bash -c "$INNER"; then
  echo "distro (${IMAGE}): ok"
else
  echo "distro (${IMAGE}): FAIL" >&2
  exit 1
fi
