# Synology ZeroTier 1.16.2 image

Run **Build Synology ZeroTier 1.16.2** manually from the **Actions** tab. It builds ZeroTier One from the official fixed release commit on Alpine 3.23 (linux/amd64) and uses the unmodified upstream DSM 7 entrypoint. The automatically tested image is exported as a Docker archive with SHA-256. The GitHub Actions artifact expires after seven days.

To import without deploying, extract the outer download ZIP, verify `SHA256SUMS`, then run `docker load -i zerotier-synology-1.16.2-amd64.tar.gz`. Importing the image does not start or replace a container. The workflow does not touch a NAS, publish to a registry, or join a real ZeroTier network. It tests the binary, script syntax and digest, and brings up a throwaway daemon with networking disabled.

## Optional isolated Moon

This legacy feature uses the same 1.16.2 image with a separate identity,
state directory and UDP port. It does not join your production virtual network.
Use a Linux host. The address is a **physical** IP reachable by each client, not a
ZeroTier-managed address. An IPv6-only endpoint cannot be reached directly by
an IPv4-only client.

```sh
export MOON_ENDPOINT=2001:db8::1234 # replace with your reachable address
export MOON_PORT=39993
docker compose -f compose.moon.yml run --rm --entrypoint /bin/sh \
  -e MOON_ENDPOINT -e MOON_PORT -T moon -s < moon-init.sh
docker compose -f compose.moon.yml up -d
docker compose -f compose.moon.yml exec -T moon zerotier-cli -p"$MOON_PORT" listmoons
```

Distribute only the signed `moon-state/moons.d/*.moon` file to intended
clients. Copy it into each client's `moons.d` and restart the client to load it.
Keep `identity.secret` and `moon.private.json` private. Do not commit
`moon-state/`. DNS names are not a substitute for the stable IP endpoint.
A Moon does not force peers away from working direct paths or other roots.
The CI smoke test verifies loading only, not remote UDP reachability or data relay.
