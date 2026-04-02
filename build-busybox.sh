#!/bin/bash
# Build busybox for amd64, arm64, armv7 (musl static)
set -euo pipefail

source /build/common.sh

BUSYBOX_VERSION=1.36.1
BUSYBOX_URL="https://busybox.net/downloads/busybox-${BUSYBOX_VERSION}.tar.bz2"

echo "=== build busybox ${BUSYBOX_VERSION} ==="

# Debug: confirm musl toolchains available
echo "X86_64_TRIPLE=${X86_64_TRIPLE}"
echo "AARCH64_TRIPLE=${AARCH64_TRIPLE}"
echo "ARMV7_TRIPLE=${ARMV7_TRIPLE}"
command -v "${X86_64_TRIPLE}-gcc" || true
command -v "${AARCH64_TRIPLE}-gcc" || true
command -v "${ARMV7_TRIPLE}-gcc" || true
ls -l /opt/musl/bin || true

cd /build
for i in {1..5}; do
  echo "Downloading busybox archive attempt ${i}/5"
  wget --no-check-certificate --tries=1 --timeout=30 "${BUSYBOX_URL}" -O "busybox-${BUSYBOX_VERSION}.tar.bz2" && break
  sleep 5
done
if ! bzip2 -tv "busybox-${BUSYBOX_VERSION}.tar.bz2" >/dev/null 2>&1; then
  echo "ERROR: busybox archive is corrupted or failed verification" >&2
  ls -lh "busybox-${BUSYBOX_VERSION}.tar.bz2"
  exit 5
fi
tar -xjf "busybox-${BUSYBOX_VERSION}.tar.bz2"
cd "busybox-${BUSYBOX_VERSION}"

for_each_target() {
	local TARGET_TRIPLE="$1"
	local ARCH="$2"
	local OUTPUT_SUFFIX="$3"
	echo "  -> busybox.${OUTPUT_SUFFIX} with ${TARGET_TRIPLE}-gcc"
	make distclean >/dev/null 2>&1 || true
	make defconfig ARCH="${ARCH}" CROSS_COMPILE="${TARGET_TRIPLE}-"
	# Enable static linking
	sed -i '/CONFIG_STATIC/d' .config
	echo "CONFIG_STATIC=y" >> .config
	# apply required feature disables for this environment
	# https://wiki.musl-libc.org/building-busybox
	cat >> .config <<'EOF'
# CONFIG_EXTRA_COMPAT is not set
# CONFIG_SELINUX is not set
# CONFIG_FEATURE_HAVE_RPC is not set
# CONFIG_WERROR is not set
# CONFIG_FEATURE_SYSTEMD is not set
# CONFIG_FEATURE_VI_REGEX_SEARCH is not set
# CONFIG_PAM is not set
# CONFIG_FEATURE_INETD_RPC is not set
# CONFIG_SELINUXENABLED is not set
# CONFIG_FEATURE_MOUNT_NFS is not set
# CONFIG_SHA1_HWACCEL is not set
# CONFIG_SHA256_HWACCEL is not set
EOF
	# Ensure noninteractive oldconfig choices (new options default)
	# `yes` gets SIGPIPE when make exits; under pipefail that appears as failure.
	set +o pipefail
	yes '' | make oldconfig ARCH="${ARCH}" CROSS_COMPILE="${TARGET_TRIPLE}-"
	oldconfig_rc=$?
	set -o pipefail
	if [ ${oldconfig_rc} -ne 0 ] && [ ${oldconfig_rc} -ne 141 ]; then
		echo "ERROR: oldconfig failed (code ${oldconfig_rc})" >&2
		exit 5
	fi
	# Re-enforce critical disable flags after oldconfig
	for opt in EXTRA_COMPAT SELINUX FEATURE_HAVE_RPC WERROR FEATURE_SYSTEMD FEATURE_VI_REGEX_SEARCH PAM FEATURE_INETD_RPC SELINUXENABLED FEATURE_MOUNT_NFS SHA1_HWACCEL SHA256_HWACCEL; do
		sed -i "/^CONFIG_${opt}=/d" .config
		sed -i "/^# CONFIG_${opt} is not set/d" .config
		echo "# CONFIG_${opt} is not set" >> .config
	done
	if ! make -j"$(nproc)" \
		ARCH="${ARCH}" \
		CROSS_COMPILE="${TARGET_TRIPLE}-" \
		CFLAGS="-Os" \
		LDFLAGS="-static -s"; then
		echo "ERROR: busybox build failed for ${TARGET_TRIPLE} (${OUTPUT_SUFFIX})" >&2
		exit 5
	fi
	cp busybox "/output/busybox.${OUTPUT_SUFFIX}"
	file "/output/busybox.${OUTPUT_SUFFIX}"
}

for_each_target "${X86_64_TRIPLE}"  "x86_64" "amd64"
for_each_target "${AARCH64_TRIPLE}" "arm64"  "arm64"
for_each_target "${ARMV7_TRIPLE}"   "arm"    "arm"

echo "=== busybox done ==="
