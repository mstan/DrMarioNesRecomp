# One Windows ZIP through the engine's packager. It carries the program of each
# dump supplied (USA NTSC primary, Europe PAL); the player picks either ROM.
param(
    [string]$UsaRom, [string]$EuRom,
    [string]$BuildDir='build-release',
    [string]$EngineRoot, [string]$RecompUi, [switch]$SkipBuild
)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
if (-not $EngineRoot) { $EngineRoot=Join-Path $root 'nesrecomp' }
if (-not $SkipBuild -and -not $UsaRom -and -not $EuRom) { throw 'Supply -UsaRom and/or -EuRom.' }
$rom=if ($UsaRom) { $UsaRom } else { $EuRom }
$cmakeArgs=@()
if ($UsaRom) { $cmakeArgs+="-DDRMARIO_USA_ROM=$UsaRom" }
if ($EuRom) { $cmakeArgs+="-DDRMARIO_EU_ROM=$EuRom" }
& (Join-Path $EngineRoot 'tools/package_cycle_windows.ps1') -ProjectRoot $root -Target DrMarioRecomp -Title 'Dr. Mario' -ArchiveName 'DrMarioRecomp-windows-x64.zip' -BuildDir $BuildDir -Rom $rom -EngineRoot $EngineRoot -RecompUi $RecompUi -CMakeArgs $cmakeArgs -SkipBuild:$SkipBuild -GameNotes 'Accepted ROMs (headerless CRC32): Dr. Mario (Japan, USA) (Rev 1) DE581355, NTSC; Dr. Mario (Europe) 9735D267, PAL.'
