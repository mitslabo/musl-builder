#!/bin/bash
set -euo pipefail

/build/build-ddrescue.sh
/build/build-util-linux.sh

echo "=== all builds finished ==="
