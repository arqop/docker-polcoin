# syntax=docker/dockerfile:1
FROM --platform=linux/amd64 debian:bullseye-slim@sha256:70509c95d1857a3704c0a5d92ee2e0adac95f612a9386889d70760bfd7c1ebba AS build
ARG SOURCE_COMMIT=53d5c755d1f533ef435a8ca780be68b523daaac1
ARG SOURCE_ARCHIVE_SHA256=6f10c7b2c5b5878ef47e7165cf034e5fe28b10ad8c9980ec1651d92045041e84
ARG POLCOIN_VERSION=1.18.0.15
ARG MAKE_JOBS=2
ENV DEBIAN_FRONTEND=noninteractive
RUN sed -i 's|http://deb.debian.org/debian-security|http://archive.debian.org/debian-security|g; s|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list \
 && rm -f /etc/apt/sources.list.d/* \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get -o Acquire::Check-Valid-Until=false install -y --no-install-recommends autoconf automake bsdmainutils build-essential ca-certificates curl binutils libboost-all-dev libdb5.3++-dev libevent-dev libssl-dev libtool pkg-config python3 \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp
RUN curl --fail --show-error --location --retry 3 https://codeload.github.com/arqop/polcoin-core/tar.gz/$SOURCE_COMMIT -o source.tar.gz \
 && echo "$SOURCE_ARCHIVE_SHA256  source.tar.gz" | sha256sum --check --strict \
 && mkdir source && tar -xzf source.tar.gz -C source --strip-components=1
WORKDIR /tmp/source
RUN sed -i 's/gmtime_s(&ts, &time_val);/gmtime_r(\&time_val, \&ts);/g' src/util/time.cpp
RUN sed -i '/#include <support\/events.h>/a #include <deque>' src/httpserver.cpp \
 && ./autogen.sh && ./configure --with-gui=no --without-miniupnpc --disable-zmq --disable-tests --disable-bench --with-incompatible-bdb --disable-maintainer-mode \
 && make -j$MAKE_JOBS && strip --strip-unneeded src/polcoind src/polcoin-cli src/polcoin-tx src/polcoin-wallet \
 && install -d /out/bin && install -m 0755 src/polcoind src/polcoin-cli src/polcoin-tx src/polcoin-wallet /out/bin/
FROM --platform=linux/amd64 debian:bullseye-slim@sha256:70509c95d1857a3704c0a5d92ee2e0adac95f612a9386889d70760bfd7c1ebba
ARG SOURCE_COMMIT=53d5c755d1f533ef435a8ca780be68b523daaac1
ARG POLCOIN_VERSION=1.18.0.15
LABEL org.opencontainers.image.title="Polcoin Core" org.opencontainers.image.source="https://github.com/arqop/docker-polcoin" org.opencontainers.image.revision="$SOURCE_COMMIT" org.opencontainers.image.version="$POLCOIN_VERSION"
ENV DEBIAN_FRONTEND=noninteractive HOME=/home/polcoin
RUN sed -i 's|http://deb.debian.org/debian-security|http://archive.debian.org/debian-security|g; s|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list \
 && rm -f /etc/apt/sources.list.d/* \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get -o Acquire::Check-Valid-Until=false install -y --no-install-recommends ca-certificates gosu libboost-chrono1.74.0 libboost-filesystem1.74.0 libboost-program-options1.74.0 libboost-system1.74.0 libboost-thread1.74.0 libdb5.3++ libevent-2.1-7 libevent-pthreads-2.1-7 libssl1.1 \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --system --gid 10001 polcoin \
 && useradd --system --uid 10001 --gid 10001 --create-home --home-dir /home/polcoin --shell /usr/sbin/nologin polcoin \
 && install -d -o 10001 -g 10001 /home/polcoin/.polcoin /usr/share/doc/polcoin
COPY --from=build /out/bin/ /usr/local/bin/
COPY --from=build /tmp/source/COPYING /usr/share/doc/polcoin/COPYING
RUN ldd /usr/local/bin/polcoind /usr/local/bin/polcoin-cli > /tmp/ldd && ! grep -F 'not found' /tmp/ldd \
 && /usr/local/bin/polcoind --version 2>&1 | grep -F "v$POLCOIN_VERSION" && rm /tmp/ldd
WORKDIR /home/polcoin
USER 10001:10001
VOLUME ["/home/polcoin/.polcoin"]
EXPOSE 9338/tcp
ENTRYPOINT ["polcoind"]
