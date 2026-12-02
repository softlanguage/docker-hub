# docker build --force-rm -t softlang/busybox:musl-envsubst-zstd -f musl.Dockerfile .
# docker run -it --rm softlang/busybox:musl-envsubst-zstd sh
FROM alpine:3.23 AS build

# envsubst lives in gettext-envsubst, zstd in zstd; copy the binaries with the
# libs they actually need. busybox:musl is a static busybox with no libc of its
# own, so the musl loader has to come from this Alpine too. ldd is called once
# per binary: musl's loader treats anything after the first file as args.
RUN apk add --no-cache gettext-envsubst zstd \
 && mkdir -p /rootfs/usr/bin /rootfs/lib \
 && cp /usr/bin/envsubst /usr/bin/zstd /rootfs/usr/bin/ \
 && ln -s zstd /rootfs/usr/bin/unzstd \
 && ln -s zstd /rootfs/usr/bin/zstdcat \
 && cp -L /lib/ld-musl-*.so.1 /rootfs/lib/ \
 && for f in /usr/bin/envsubst /usr/bin/zstd; do ldd "$f"; done \
    | awk '/=> \// {print $3}' | sort -u | xargs -I{} cp -L {} /rootfs/lib/

FROM busybox:stable-musl
LABEL softlang_tag="busybox-musl, envsubst, zstd"
COPY --from=build /rootfs/ /