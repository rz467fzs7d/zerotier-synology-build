#!/bin/sh
set -eu
tag=${1:-homelab/zerotier-synology-src:1.16.2}
rev=fc5c3ec22090b5b2a0f274e863651fe9ca489bf4
sha=a233a02c56c7c6e54849cc8b148ab122e3bc74f7601dc1a8f59d4c9ff01a443d
test "$(docker image inspect "$tag" --format '{{.Os}}/{{.Architecture}} {{index .Config.Labels "org.opencontainers.image.revision"}} {{json .Config.Entrypoint}}')" = "linux/amd64 $rev [\"/entrypoint.sh\"]"
docker run --rm --network none --read-only --tmpfs /var/lib/zerotier-one --entrypoint /bin/bash "$tag" -ec '
  test "$(zerotier-one -v)" = 1.16.2
  bash -n /entrypoint.sh
  sum=$(sha256sum /entrypoint.sh); test "${sum%% *}" = "$1"
  command -v ip >/dev/null; command -v jq >/dev/null
  echo "PASS: binary version, official entrypoint SHA and syntax"
  zerotier-one -d
  for i in $(seq 1 20); do
    if zerotier-cli info 2>/dev/null | grep -Eq "^200 info [0-9a-f]{10} 1\.16\.2 "; then
      echo "PASS: isolated local control interface"; exit 0
    fi
    sleep 1
  done
  exit 11' bash "$sha"
