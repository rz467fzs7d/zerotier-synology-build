#!/bin/sh
set -eu
umask 077
state=/var/lib/zerotier-one
port=${ZT_PROBE_PORT:-29993}
network=${ZT_PROBE_NETWORK:-}
case "$port" in ''|0*|*[!0-9]*) echo 'Use a decimal high port without a leading zero' >&2; exit 2;; esac
if [ "${#port}" -gt 5 ] || [ "$port" -lt 1024 ] || [ "$port" -gt 65535 ] || [ "$port" -eq 9993 ]; then
    echo 'Choose a unique probe port between 1024 and 65535, other than 9993' >&2; exit 2
fi
if [ -n "$network" ]; then
    case "$network" in *[!0123456789abcdefABCDEF]*) echo 'Invalid network ID' >&2; exit 2;; esac
    test "${#network}" -eq 16 || { echo 'Expected a 16-digit network ID' >&2; exit 2; }
    network=$(printf '%s' "$network" | tr 'A-F' 'a-f')
fi
mkdir -p "$state/networks.d"
for member in "$state"/networks.d/*.conf; do
    [ -e "$member" ] || continue
    case "$member" in *.local.conf) continue;; esac
    if [ -z "$network" ] || [ "$member" != "$state/networks.d/$network.conf" ]; then
        echo 'Probe volume contains an unexpected joined network; use a fresh probe volume' >&2; exit 3
    fi
done
printf '{"settings":{"primaryPort":%s,"allowSecondaryPort":false,"portMappingEnabled":false}}\n' "$port" > "$state/local.conf"
if [ -n "$network" ]; then
    printf 'allowManaged=0\nallowGlobal=0\nallowDefault=0\nallowDNS=0\n' > "$state/networks.d/$network.local.conf"
    [ -e "$state/networks.d/$network.conf" ] || : > "$state/networks.d/$network.conf"
fi
exec zerotier-one "-p$port"
