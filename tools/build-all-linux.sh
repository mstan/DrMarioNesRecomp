#!/usr/bin/env bash
# Build the two ROM-free Linux AppImages; each region's code is generated from its ROM at configure.
set -euo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
bash "$repo/tools/build-linux.sh" --region usa "$@"
bash "$repo/tools/build-linux.sh" --region eu "$@"
