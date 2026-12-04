FROM alpine@sha256:644c1ad8fc45cc581ab1b5ea7ec1bebc9b037fd4801ad697ca124deb3f9c9332 AS builder
ARG ZT_REV=fc5c3ec22090b5b2a0f274e863651fe9ca489bf4
ARG JOBS=2
RUN apk add --no-cache rust cargo openssl-dev alpine-sdk linux-headers ca-certificates
WORKDIR /src
RUN git init -q && git remote add origin https://github.com/zerotier/ZeroTierOne.git \
 && git fetch --depth 1 origin "$ZT_REV" && git checkout --detach FETCH_HEAD \
 && test "$(git rev-parse HEAD)" = "$ZT_REV"
RUN cd rustybits && cargo fetch --locked --target x86_64-unknown-linux-musl
RUN CARGO_NET_OFFLINE=true CARGO_BUILD_JOBS="$JOBS" make -j"$JOBS" -f make-linux.mk \
 && git diff --exit-code -- rustybits/Cargo.lock \
 && test "$(./zerotier-one -v)" = 1.16.2
FROM alpine@sha256:644c1ad8fc45cc581ab1b5ea7ec1bebc9b037fd4801ad697ca124deb3f9c9332
ARG ZT_REV=fc5c3ec22090b5b2a0f274e863651fe9ca489bf4
LABEL org.opencontainers.image.version="1.16.2" org.opencontainers.image.revision="$ZT_REV" org.opencontainers.image.source="https://github.com/zerotier/ZeroTierOne"
RUN apk add --no-cache bash jq libc6-compat libstdc++ \
 && mkdir -p /var/lib/zerotier-one \
 && ln -s /usr/sbin/zerotier-one /usr/sbin/zerotier-idtool \
 && ln -s /usr/sbin/zerotier-one /usr/sbin/zerotier-cli
EXPOSE 9993/udp
ENV MAX_WAIT_SECS=90 SLEEP_TIME=15
COPY --from=builder /src/zerotier-one /usr/sbin/zerotier-one
COPY --from=builder --chmod=755 /src/pkg/synology/dsm7-docker/entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
