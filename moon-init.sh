#!/bin/sh
# Run before starting the Moon instance. Never share the state directory.
set -eu
umask 077
cd /var/lib/zerotier-one
if [ -e identity.secret ] || [ -e identity.public ] || [ -e moon.private.json ] || [ -e moons.d ]; then
  echo 'Refusing to overwrite existing Moon state.' >&2
  exit 1
fi
test -n "${MOON_ENDPOINT:?Set MOON_ENDPOINT to the reachable physical IPv4 or IPv6 address}"
port=${MOON_PORT:-39993}
case "$port" in ''|*[!0-9]*) echo 'Invalid port' >&2; exit 2;; esac
[ "$port" -ge 1024 ] && [ "$port" -le 65535 ] || exit 2
case "$MOON_ENDPOINT" in */*|*' '*|*'['*|*']'*) echo 'Use an IP address with no brackets, slash, or port.' >&2; exit 2;; esac
zerotier-idtool generate identity.secret identity.public >/dev/null
zerotier-idtool initmoon identity.public |
  jq --arg ep "$MOON_ENDPOINT/$port" '.roots[0].stableEndpoints=[$ep]' >moon.private.json
zerotier-idtool genmoon moon.private.json >/dev/null
mkdir -m 700 moons.d
set -- ./*.moon
[ "$#" = 1 ] && [ -s "$1" ]
mv "$1" moons.d/
printf '%s\n' '{"settings":{"portMappingEnabled":false,"allowSecondaryPort":false,"allowTcpFallbackRelay":false}}' >local.conf
cut -d: -f1 identity.public
