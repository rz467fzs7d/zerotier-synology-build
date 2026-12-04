# Synology ZeroTier 1.16.2 image

Run **Build Synology ZeroTier 1.16.2** manually from the **Actions** tab. It builds ZeroTier One from the official fixed release commit on Alpine 3.23 (linux/amd64) and uses the unmodified upstream DSM 7 entrypoint. The automatically tested image is exported as a Docker archive with SHA-256. The private repository's artifact expires after seven days.

To import without deploying, extract the outer download ZIP, verify `SHA256SUMS`, then run `docker load -i zerotier-synology-1.16.2-amd64.tar.gz`. Importing the image does not start or replace a container. The workflow does not touch a NAS, publish to a registry, or join a real ZeroTier network. It tests the binary, script syntax and digest, and brings up a throwaway daemon with networking disabled.
