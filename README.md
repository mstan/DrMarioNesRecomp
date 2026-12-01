# DrMarioNesRecomp

> _This recompilation is a **byproduct of developing
> [nesrecomp](https://github.com/mstan/nesrecomp)** — the games are the proving ground, the framework is the goal.
> **These are in-development previews, not finished ports — expect rough
> edges**, and depth will keep landing over months, not days. My time for any
> one title is limited, so I ask for your patience. Contributions are welcome —
> testing, issues, and PRs to the game or framework all help and will
> accelerate this game's polish. More on the why at:
> [Recomp + AI: 5 Months Later »](https://1379.tech/recomp-ai-5-months-later/)_

Static recompilation of Dr. Mario (NES) for native PC.
Built with the [NESRecomp](https://github.com/mstan/nesrecomp) framework.

> **Status: Playable.** Title screen, options menu, and gameplay are functional. 1-player mode tested through virus clearing. If you find a bug, please open an issue.

## Cycle backend migration branch

Default cycle controls: arrows move, Z is A, X is B, Enter is Start and
Backslash is Select. Escape opens the menu, Tab fast-forwards, and F8/F9
save/load the cycle state. Use Controls to remap inputs in `config.ini`.
Older `keybinds.ini` and F5/F6/F7 instructions below apply to the legacy host.

The normal build now uses the cycle CPU backend. Code is generated from the
original ROM during configure and stays in the build directory. Run `setup.bat`
or `setup.sh` to initialize the pinned engine/UI submodules, then configure:

```sh
cmake -S . -B build-cycle -DNESRECOMP_ROM="/path/to/Game.nes"
cmake --build build-cycle --config Release --parallel 4
```

Run the executable with that same ROM path. The launcher verifies the image;
the runtime also verifies cartridge metadata and PRG identity. `NESRECOMP_ROOT`
and `NESRECOMP_RECOMP_UI` can name other checkouts, and cross builds accept
`NESRECOMP_HOST_COMPILER` pointing to a runnable host compiler.

The earlier function-level (legacy) backend is no longer built: it compiled
committed generated sources, and generated code is never committed. Legacy save
states cannot be loaded by the cycle backend; its cartridge shortcut slot uses
`saves/<ROM stem>.cycstate`. Preserve existing saves and settings during rollout.
Cycle-native comparisons use `nesrecomp/tools/cyc/cyc_verify.py`; `--interp-only`
runs the cycle interpreter for diagnosis. The earlier `--verify` / `--emulated`
Nestopia entry points belonged to the removed legacy build.

The owner accepted the short Windows playtest on 2026-10-04. These remain
branch previews; no merge or release has been performed. Desktop Windows checks cover a short gameplay route and runtime
menu/input/save-state behavior; other platforms and full-game completion have
not been validated by this migration.

One game plays both regional ROMs. The Japan/USA Rev 1 (Rev A) ROM, headerless
CRC32 `DE581355`, is the primary image and runs at NTSC timing; the European ROM
(`9735D267`) runs with proper PAL CPU/PPU/APU clocks at about 50.007 fps. A
build compiles each dump it is given; the player picks either ROM and the
program compiled from it runs. The owner accepted the EU PAL playtest on
2026-10-04.

## Acknowledgments

Function coverage and game logic analysis made possible by the [dr-mario-disassembly](https://github.com/Nostaljipi/dr-mario-disassembly) by Nostaljipi.

## What Works

- Title screen
- Options menu (level, speed, music type selection)
- 1-player gameplay with virus placement and pill dropping
- Palette and CHR bank switching (all 4 CHR ROM banks)
- Music playback (Fever, Chill, Off)

## Quick Start

1. Download the Windows ZIP from [Releases](../../releases)
2. Extract and run `DrMarioRecomp.exe`
3. Select your Dr. Mario ROM (USA or Europe) when prompted — the path is saved for future launches

Linux users run `DrMario-x86_64.AppImage`. No ROM is included in any release asset.

## Controls

Controls are fully configurable via `keybinds.ini`, auto-generated next to the executable on first run.

### Player 1 (Default)

| NES Button | Keyboard |
|------------|----------|
| D-Pad      | Arrow keys |
| A          | Z |
| B          | X |
| Start      | Enter |
| Select     | Tab |

### Player 2 (Default)

| NES Button | Keyboard |
|------------|----------|
| D-Pad      | W / A / S / D |
| A          | K |
| B          | L |
| Start      | \ |
| Select     | Right Shift |

### Hotkeys

| Key | Action |
|-----|--------|
| F5  | Toggle turbo (fast-forward) |
| F6  | Save state → `quicksave.sav` |
| F7  | Load state |
| Escape | Quit |

## Building from Source

Requires Visual Studio 2022 and CMake 3.20+.

```bash
git clone https://github.com/mstan/DrMarioNesRecomp
cd DrMarioNesRecomp

# Windows
setup.bat

# Linux / macOS
chmod +x setup.sh && ./setup.sh
```

This initializes the pinned [nesrecomp](https://github.com/mstan/nesrecomp)
submodule and links the Nestopia oracle core.

Supply both original ROM images (or either one; the build carries the dumps it
is given, sorted by their CRC32):

```bash
cmake -S . -B build -DDRMARIO_USA_ROM="/path/to/Dr. Mario (Japan, USA) (Rev 1).nes" -DDRMARIO_EU_ROM="/path/to/Dr. Mario (Europe).nes"
cmake --build build
```

Release packages and source control contain no ROM. `tools/make_release.ps1
-UsaRom <ROM> -EuRom <ROM>` builds the Windows ZIP; `tools/build-linux.sh`
and `tools/build-macos.sh` take `NESRECOMP_USA_ROM` and `NESRECOMP_EU_ROM`.

Code generation runs at configure time from the supplied ROM, into the build
directory; generated code is never committed.

## Architecture

This is a **static recompiler**, not an emulator. The original 6502 machine code is translated to C at build time, then compiled to native x64. The NES PPU, APU, and mapper are simulated by the runner library.

- `game-usa.toml` (USA, NTSC) and `game.toml` (Europe, PAL) — each dump's recompiler configuration
- `nesrecomp/` — framework submodule ([NESRecomp](https://github.com/mstan/nesrecomp))
- `keybinds.ini` — auto-generated controller bindings (edit to customize)

## ROM Compatibility

| ROM | CRC32 | Status |
|-----|-------|--------|
| Dr. Mario (Japan, USA) (Rev 1) | `0xDE581355` | primary, NTSC |
| Dr. Mario (Europe) | `0x9735D267` | accepted, PAL |

These CRCs exclude the 16-byte iNES header.

## Known Limitations

- 2-player mode is untested (keyboard controls for P2 are mapped but gameplay is unverified)
- Audio may sound slightly faster than original hardware in some configurations
- Level completion cutscenes and ending sequences are untested

## License

For this project's code covered by the [PolyForm Noncommercial License](LICENSE),
[PERMISSIONS.md](PERMISSIONS.md) grants standing permission for voluntary
donations, sponsorships, and advertising revenue, including support for broader
development initiatives. Payment must not buy access to the software, games
built with it, or their updates, features, or game content, including early access.

Matthew Stanley has authority from the relevant copyright holders to grant
these permissions for the project's PolyForm-covered code. Third-party
components and code explicitly licensed under other terms retain those terms.

PolyForm Noncommercial 1.0.0 — see [`LICENSE`](LICENSE). Third-party
components retain their own licenses.

---

<p align="center">
  <sub><b>R.A.I.D. — Retro AI Development</b> · a Discord for AI-assisted retro reverse-engineering, decomp &amp; recomp</sub>
</p>

<p align="center">
  <a href="https://discord.gg/Ad9BwSzctP"><img src=".github/raid-discord.png" alt="Join the Retro AI Development (R.A.I.D.) Discord" width="200"></a>
</p>

Windows releases: `tools/make_release.ps1 -UsaRom <NA-ROM> -EuRom <EU-ROM>`
creates one ZIP that plays both. Linux and macOS builds take
`NESRECOMP_USA_ROM` and `NESRECOMP_EU_ROM`.
