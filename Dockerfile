FROM alpine:3 AS base

FROM base AS install
RUN apk update && apk upgrade --no-cache && apk add --no-cache keepalived


FROM install AS rootfs
RUN <<EOF
set -eu
mkdir -p \
    /rootfs/usr/sbin \
    /rootfs/etc/keepalived \
    /rootfs/run \
    /rootfs/tmp

libs=$(ldd /usr/sbin/keepalived | awk '{for(i=1;i<=NF;i++) if ($i ~ /^\//) print $i}')
for lib in ${libs}; do \
    mkdir -p "/rootfs$(dirname "${lib}")" && cp -L "${lib}" "/rootfs${lib}"; \
done

cp /usr/sbin/keepalived /rootfs/usr/sbin/
EOF


FROM scratch
COPY --from=rootfs /rootfs/ /
ENTRYPOINT ["keepalived", "-n", "-l", "-D"]
CMD ["-f", "/etc/keepalived/keepalived.conf"]
