FROM ghcr.io/rz467fzs7d/zerotier-synology-build@sha256:907cfcbc3f625b1691d0f732c7c18ef6670d74ecfe474f8446729f3fc24a63e8
COPY --chmod=0755 entrypoint.sh /usr/local/bin/zt-probe-entrypoint
ENTRYPOINT ["/bin/sh", "/usr/local/bin/zt-probe-entrypoint"]
