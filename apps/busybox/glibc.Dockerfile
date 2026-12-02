# docker build --force-rm -t softlang/busybox:glibc-envsubst-zstd -f Dockerfile .
# docker run -it --rm softlang/busybox:glibc-envsubst-zstd sh
FROM debian:trixie-slim AS build

# envsubst lives in gettext-base, zstd in zstd; copy the binaries with the libs
# they actually need, but not glibc itself (busybox:glibc already ships the
# matching glibc from this same Debian release).
RUN apt-get update \
 && apt-get install -y --no-install-recommends gettext-base zstd \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /rootfs/usr/bin /rootfs/lib \
 && cp /usr/bin/envsubst /usr/bin/zstd /rootfs/usr/bin/ \
 && ln -s zstd /rootfs/usr/bin/unzstd \
 && ln -s zstd /rootfs/usr/bin/zstdcat \
 && ldd /usr/bin/envsubst /usr/bin/zstd | awk '/=> \// {print $3}' | sort -u | xargs -I{} cp -L {} /rootfs/lib/

FROM busybox:stable-glibc
LABEL softlang_tag="busybox-glibc, envsubst, zstd"
COPY --from=build /rootfs/ /
