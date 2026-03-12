#!/bin/bash
# Common toolchain resolver - source this from build scripts
export PATH=/opt/musl/bin:$PATH

resolve_compiler() {
	for candidate in "$@"; do
		if command -v "$candidate" >/dev/null 2>&1; then
			echo "$candidate"
			return 0
		fi
	done
	return 1
}

X86_64_CXX="$(resolve_compiler x86_64-linux-musl-g++ x86_64-unknown-linux-musl-g++)" || {
	echo "x86_64 musl g++ not found." >&2; exit 1
}
X86_64_TRIPLE="${X86_64_CXX%-g++}"

AARCH64_CXX="$(resolve_compiler aarch64-linux-musl-g++ aarch64-unknown-linux-musl-g++)" || {
	echo "aarch64 musl g++ not found." >&2; exit 1
}
AARCH64_TRIPLE="${AARCH64_CXX%-g++}"

ARMV7_CXX="$(resolve_compiler \
	armv7l-linux-musleabihf-g++ \
	armv7-linux-musleabihf-g++ \
	armv7-unknown-linux-musleabihf-g++ \
	arm-unknown-linux-musleabihf-g++ \
	arm-linux-musleabihf-g++)" || {
	echo "armv7 musl g++ not found." >&2; exit 1
}
ARMV7_TRIPLE="${ARMV7_CXX%-g++}"

mkdir -p /output
