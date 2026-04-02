#!/bin/bash
# Build ddrescue for amd64, arm64, armv7 (musl static)
set -euo pipefail

source /build/common.sh

DDRESCUE_VERSION=1.30
DDRESCUE_URL="https://ftp.gnu.org/gnu/ddrescue/ddrescue-${DDRESCUE_VERSION}.tar.lz"

echo "=== build ddrescue ${DDRESCUE_VERSION} ==="

cd /build
for i in {1..5}; do
  echo "Downloading ddrescue archive attempt ${i}/5"
  wget --no-check-certificate --tries=1 --timeout=30 "${DDRESCUE_URL}" -O "ddrescue-${DDRESCUE_VERSION}.tar.lz" && break
  sleep 5
done
if ! lzip -t "ddrescue-${DDRESCUE_VERSION}.tar.lz" >/dev/null 2>&1; then
  echo "ERROR: ddrescue archive is corrupted or failed verification" >&2
  ls -lh "ddrescue-${DDRESCUE_VERSION}.tar.lz"
  exit 5
fi
tar --lzip -xf "ddrescue-${DDRESCUE_VERSION}.tar.lz"
cd "ddrescue-${DDRESCUE_VERSION}"

for_each_target() {
	local CXX_COMPILER="$1"
	local TARGET_TRIPLE="$2"
	local OUTPUT_SUFFIX="$3"
	echo "  -> ddrescue.${OUTPUT_SUFFIX} with ${CXX_COMPILER}"
	make distclean >/dev/null 2>&1 || true
	./configure \
		--host="${TARGET_TRIPLE}" \
		CC="${TARGET_TRIPLE}-gcc" \
		CXX="${CXX_COMPILER}" \
		CFLAGS="-Os" \
		CXXFLAGS="-Os" \
		LDFLAGS="-static -s"
	make -j"$(nproc)"
	cp ddrescue "/output/ddrescue.${OUTPUT_SUFFIX}"
	file "/output/ddrescue.${OUTPUT_SUFFIX}"
}

for_each_target "${X86_64_CXX}"  "${X86_64_TRIPLE}"  "amd64"
for_each_target "${AARCH64_CXX}" "${AARCH64_TRIPLE}" "arm64"
for_each_target "${ARMV7_CXX}"   "${ARMV7_TRIPLE}"   "arm"

echo "=== ddrescue done ==="
