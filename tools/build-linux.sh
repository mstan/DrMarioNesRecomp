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
PROD_CMAKE_FLAGS=( )
DEBUG_CMAKE_FLAGS=( -DNESRECOMP_DEV_UI=ON )
# Both dumps when supplied (NESRECOMP_USA_ROM, NESRECOMP_EU_ROM); one game plays either.
nes_platform_configure() {
    [ -n "${NESRECOMP_USA_ROM:-}" ] && FLAGS+=( "-DDRMARIO_USA_ROM=$NESRECOMP_USA_ROM" )
    [ -n "${NESRECOMP_EU_ROM:-}" ] && FLAGS+=( "-DDRMARIO_EU_ROM=$NESRECOMP_EU_ROM" )
    [ -n "${NESRECOMP_ROM:-}" ] || NESRECOMP_ROM="${NESRECOMP_USA_ROM:-${NESRECOMP_EU_ROM:-}}"
    [ -f "$NESRECOMP_ROM" ] || { echo 'Supply a Dr. Mario ROM with --rom, NESRECOMP_USA_ROM or NESRECOMP_EU_ROM.' >&2; exit 2; }
}
source "$NES_ENGINE/tools/build_cycle_linux.sh" "$@"
