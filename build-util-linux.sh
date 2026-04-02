#!/bin/bash
# Build util-linux for amd64, arm64, armv7 (musl static)
# Target binary: wipefs
set -euo pipefail

source /build/common.sh

UTIL_LINUX_VERSION=2.41.3
UTIL_LINUX_URL="https://github.com/util-linux/util-linux/archive/refs/tags/v${UTIL_LINUX_VERSION}.tar.gz"

echo "=== build util-linux ${UTIL_LINUX_VERSION} ==="

cd /build
for i in {1..5}; do
  echo "Downloading util-linux archive attempt ${i}/5"
  wget --no-check-certificate --tries=1 --timeout=30 "${UTIL_LINUX_URL}" -O "util-linux-${UTIL_LINUX_VERSION}.tar.gz" && break
  sleep 5
done
if ! tar -tzf "util-linux-${UTIL_LINUX_VERSION}.tar.gz" >/dev/null 2>&1; then
  echo "ERROR: util-linux archive is corrupted or failed verification" >&2
  ls -lh "util-linux-${UTIL_LINUX_VERSION}.tar.gz"
  exit 5
fi
UTIL_SRC_DIR="util-linux-${UTIL_LINUX_VERSION}"
tar -xzf "util-linux-${UTIL_LINUX_VERSION}.tar.gz"
cd "${UTIL_SRC_DIR}"

./autogen.sh

for_each_target() {
	local CC_COMPILER="$1"
	local CXX_COMPILER="$2"
	local TARGET_TRIPLE="$3"
	local OUTPUT_SUFFIX="$4"
	echo "  -> wipefs.${OUTPUT_SUFFIX} with ${CC_COMPILER}"
	make distclean >/dev/null 2>&1 || true
	./configure \
		--host="${TARGET_TRIPLE}" \
		CC="${CC_COMPILER}" \
		CXX="${CXX_COMPILER}" \
		CFLAGS="-Os" \
		CXXFLAGS="-Os" \
		LDFLAGS="-static -s" \
		--disable-all-programs \
		--enable-wipefs \
		--enable-libblkid \
		--enable-libsmartcols \
		--enable-libuuid \
		--without-python \
		--without-systemd \
		--without-udev \
		--disable-nls
	make -j"$(nproc)" wipefs
	cp wipefs "/output/wipefs.${OUTPUT_SUFFIX}"
	file "/output/wipefs.${OUTPUT_SUFFIX}"
}

for_each_target "${X86_64_TRIPLE}-gcc"  "${X86_64_CXX}"  "${X86_64_TRIPLE}"  "amd64"
for_each_target "${AARCH64_TRIPLE}-gcc" "${AARCH64_CXX}" "${AARCH64_TRIPLE}" "arm64"
for_each_target "${ARMV7_TRIPLE}-gcc"   "${ARMV7_CXX}"   "${ARMV7_TRIPLE}"   "arm"

echo "=== util-linux done ==="
