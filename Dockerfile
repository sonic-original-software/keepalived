ARG SRC_DIR=/src
ARG VERSION=2.4.3
ARG OUT_DIR=/tmp

FROM alpine:3 AS base

FROM base AS build-deps
ARG SRC_DIR
WORKDIR ${SRC_DIR}
RUN apk update && \
    apk upgrade --no-cache && \
    apk add --no-cache \
    linux-headers musl-dev alpine-sdk \
    libnl3-dev libnl3-static libnftnl-dev libmnl-static \
    libressl-dev libressl-static \
    automake autoconf


FROM build-deps AS source
ARG SRC_DIR
ARG VERSION
ARG URL=https://www.keepalived.org/software
WORKDIR ${SRC_DIR}
RUN wget -O keepalived.tar.gz ${URL}/keepalived-${VERSION}.tar.gz


FROM source AS prep
ARG SRC_DIR
ARG VERSION
RUN tar -xf keepalived.tar.gz
WORKDIR ${SRC_DIR}/keepalived-${VERSION}


FROM prep AS configure
RUN ./configure \
    --disable-systemd \
    --with-init=openrc \
    --enable-json \
    --enable-ldflags=-static \
    --disable-iptables


FROM configure AS make
RUN make


FROM make AS post
ARG OUT_DIR
RUN mkdir ${OUT_DIR}/run && \
    cp keepalived/keepalived ${OUT_DIR}/keepalived


FROM scratch
ARG OUT_DIR
COPY --from=post /${OUT_DIR}/run /run
COPY --from=post ${OUT_DIR}/keepalived /keepalived
ENTRYPOINT ["/keepalived", "-n", "-l", "-D"]
CMD ["-f", "/etc/keepalived/keepalived.conf"]
