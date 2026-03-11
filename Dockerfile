FROM debian:12 AS base

RUN apt-get update && apt-get install -y \
build-essential \
autoconf \
automake \
libtool \
gettext \
autopoint \
bison \
flex \
pkg-config \
lzip \
xz-utils \
ca-certificates \
wget \
file \
&& rm -rf /var/lib/apt/lists/*

FROM base AS toolchain

ARG MUSL_OUTPUT=/opt/musl
ARG MUSL_RELEASE_TAG=20250929

WORKDIR /build

RUN set -eux; \
	mkdir -p "${MUSL_OUTPUT}" "${MUSL_OUTPUT}/bin"; \
	for archive in \
		x86_64-unknown-linux-musl.tar.xz \
		aarch64-unknown-linux-musl.tar.xz \
		armv7-unknown-linux-musleabihf.tar.xz; do \
		wget -q "https://github.com/cross-tools/musl-cross/releases/download/${MUSL_RELEASE_TAG}/${archive}" -O "/tmp/${archive}"; \
		tar -xJf "/tmp/${archive}" -C "${MUSL_OUTPUT}"; \
		rm -f "/tmp/${archive}"; \
	done; \
	find "${MUSL_OUTPUT}" -type f -path '*/bin/*' -exec ln -sf {} "${MUSL_OUTPUT}/bin/" \;

FROM toolchain AS final

ARG MUSL_OUTPUT=/opt/musl

WORKDIR /build
ENV PATH=${MUSL_OUTPUT}/bin:${PATH}

COPY common.sh build.sh build-ddrescue.sh build-util-linux.sh /build/
RUN chmod +x /build/build.sh /build/build-ddrescue.sh /build/build-util-linux.sh

CMD ["/build/build.sh"]