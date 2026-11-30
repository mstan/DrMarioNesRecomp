#!/usr/bin/env bash
# Title policy only; platform orchestration belongs to the pinned engine.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
NES_ENGINE="${NESRECOMP_ROOT:-$REPO/nesrecomp}"
APP_NAME="DrMario"
CMAKE_TARGET="DrMarioRecomp"
ROM_EXTS="nes"                             # AppRun auto-finds *.nes next to the AppImage
EXTRA_ARGS=""
REGEN_CMD=""                               # code generation runs at CMake configure, into the build tree
PREBUILD_CMD=""
POSTBUILD_CMD=""
# prod/debug -> framework cmake flags. NESRECOMP_ENABLE_TRACE OFF strips the TCP
# server from production builds.
PROD_CMAKE_FLAGS=( -DNESRECOMP_ENABLE_TRACE=OFF )
DEBUG_CMAKE_FLAGS=( -DNESRECOMP_ENABLE_TRACE=ON )
REGION="${DRMARIO_REGION:-usa}"
nes_platform_configure() {
    case "$REGION" in usa|eu) ;; *) echo '--region must be usa or eu' >&2; exit 2;; esac
    FLAGS+=( "-DDRMARIO_REGION=$REGION" )
    APP_NAME="DrMario-$REGION"; BUILD_SUFFIX="-$REGION"
    local image="${NESRECOMP_ROM:-}"
    if [ "$REGION" = usa ]; then image="${NESRECOMP_USA_ROM:-$image}"; else image="${NESRECOMP_EU_ROM:-$image}"; fi
    [ -f "$image" ] || { echo 'Supply the original selected region image with --rom or NESRECOMP_ROM.' >&2; exit 2; }
    NESRECOMP_ROM="$image"
}
source "$NES_ENGINE/tools/build_cycle_linux.sh" "$@"
