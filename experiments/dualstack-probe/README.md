# Isolated dual-stack path probe

This is a **second-node diagnostic**, not a relay or a production deployment. It starts the verified 1.16.2 NAS image with a fresh identity, its own port and data volume, no UPnP/NAT-PMP, and no automatic restart. Run from this directory on Linux/amd64 with Docker Compose. Choose an unused TCP/UDP control and transport port; the default is 29993. Never use an existing ZeroTier data directory for this probe.

1. Start without a network: `docker compose -p zt-dualstack-probe up -d`.
2. Read its identity and underlay peer paths: `docker compose -p zt-dualstack-probe exec probe zerotier-cli -p29993 info`, then `zerotier-cli -p29993 peers` in that container. Match an actual remote peer's node ID; root paths only show root connectivity.
3. For a private test network, set `ZT_PROBE_NETWORK` to that network ID and recreate the probe, then authorize its fresh identity as a distinct test member. It will not apply managed addresses, routes, DNS, or the default gateway. Compare both peers' path type and IP family. Do not reuse a production address.
4. After the test: `docker compose -p zt-dualstack-probe down`. Its named probe volume is kept for repeat runs with the same test identity.

In [1.16.2's actual upstream selector](https://github.com/zerotier/ZeroTierOne/blob/1.16.2/node/Topology.cpp#L143-L159), the per-network selection branch is commented out. Adding the embedded controller at build time does not turn it on. This profile does not assert that forwarding is working merely because both IPv4 and IPv6 appear next to root peers. A native relay experiment must demonstrate the actual packet path between an IPv4-only client and IPv6-only endpoint through a separately reachable dual-stack relay.
