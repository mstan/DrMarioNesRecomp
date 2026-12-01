cmake_minimum_required(VERSION 3.20)
project(DrMarioRecomp C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)

set(NESRECOMP_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/nesrecomp" CACHE PATH "NESRecomp engine checkout")

# nesrecomp/ and recomp-ui/ are git submodules (see .gitmodules); the pinned
# commit is the gitlink recorded in this repo. After cloning run setup.sh/.bat
# (git submodule update --init) to fetch them at the recorded commits.
# Code generation runs at configure time, into the build directory.

# One game carries both regional dumps it is given (nesrecomp_add_cycle_image):
# the player picks either ROM, and the program compiled from it runs with its
# own timing. NTSC is the primary image; PAL is also accepted.
#   Dr. Mario (Japan, USA) (Rev 1)  payload CRC32 DE581355  NTSC  game-usa.toml
#   Dr. Mario (Europe)              payload CRC32 9735D267  PAL   game.toml
set(DRMARIO_USA_ROM "" CACHE FILEPATH "Dr. Mario (Japan, USA) (Rev 1) ROM, NTSC (not distributed)")
set(DRMARIO_EU_ROM "" CACHE FILEPATH "Dr. Mario (Europe) ROM, PAL (not distributed)")
set(NESRECOMP_ROM "" CACHE FILEPATH "Either Dr. Mario ROM; sorted into DRMARIO_USA_ROM or DRMARIO_EU_ROM by its CRC32")
set(NESRECOMP_HOST_COMPILER "" CACHE FILEPATH "Optional prebuilt host NESRecomp compiler")
find_package(Python3 3.11 REQUIRED COMPONENTS Interpreter)
function(drmario_payload_crc rom out)
    execute_process(COMMAND "${Python3_EXECUTABLE}" -c
        "import sys,zlib;d=open(sys.argv[1],'rb').read();print('%08X'%(zlib.crc32(d[16:] if d[:4]==b'NES\\x1a' else d)&0xffffffff))"
        "${rom}" OUTPUT_VARIABLE crc OUTPUT_STRIP_TRAILING_WHITESPACE RESULT_VARIABLE result)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "Cannot read ${rom}")
    endif()
    set(${out} "${crc}" PARENT_SCOPE)
endfunction()
set(_drmario_usa "${DRMARIO_USA_ROM}")
set(_drmario_eu "${DRMARIO_EU_ROM}")
foreach(_rom IN ITEMS "${NESRECOMP_ROM}" "${DRMARIO_USA_ROM}" "${DRMARIO_EU_ROM}")
    if(NOT _rom)
        continue()
    endif()
    if(NOT EXISTS "${_rom}")
        message(FATAL_ERROR "ROM not found: ${_rom}")
    endif()
    drmario_payload_crc("${_rom}" _crc)
    if(_crc STREQUAL "DE581355")
        set(_drmario_usa "${_rom}")
    elseif(_crc STREQUAL "9735D267")
        set(_drmario_eu "${_rom}")
    else()
        message(FATAL_ERROR "${_rom} (payload CRC32 ${_crc}) is neither Dr. Mario (Japan, USA) (Rev 1), DE581355, nor Dr. Mario (Europe), 9735D267")
    endif()
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${_rom}")
endforeach()

include("${NESRECOMP_ROOT}/runner/cyc/project.cmake")
if(_drmario_usa)
    nesrecomp_add_cycle_image(NAME eu ROM "${_drmario_eu}" GAME_CONFIG "${CMAKE_CURRENT_SOURCE_DIR}/game.toml"
        SEED_FILE "${CMAKE_CURRENT_SOURCE_DIR}/cyc_seeds_eu.txt" REGION PAL)
    set(_drmario_primary "${_drmario_usa}")
    set(_drmario_config game-usa.toml)
    set(_drmario_seeds cyc_seeds.txt)
    set(_drmario_region NTSC)
elseif(_drmario_eu)
    message(STATUS "Dr. Mario: only the Europe (PAL) dump was supplied; this build carries it alone")
    set(_drmario_primary "${_drmario_eu}")
    set(_drmario_config game.toml)
    set(_drmario_seeds cyc_seeds_eu.txt)
    set(_drmario_region PAL)
else()
    message(FATAL_ERROR "Supply a Dr. Mario ROM: NESRECOMP_ROM, DRMARIO_USA_ROM or DRMARIO_EU_ROM")
endif()
nesrecomp_add_cycle_game(DrMarioRecomp
    ROM "${_drmario_primary}"
    GAME_CONFIG "${CMAKE_CURRENT_SOURCE_DIR}/${_drmario_config}"
    RECOMPILER "${NESRECOMP_HOST_COMPILER}"
    SEED_FILE "${CMAKE_CURRENT_SOURCE_DIR}/${_drmario_seeds}"
    GAME_ID "dr-mario" REGION ${_drmario_region}
    PLAYERS 2
    BOXART "${CMAKE_CURRENT_SOURCE_DIR}/boxart.tga")
