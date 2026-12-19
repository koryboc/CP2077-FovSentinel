# FOV Sentinel (REDscript)

See your real in-game FOV (field of view) and lock it when the game tries to change it. This is the REDscript edition of FOV Sentinel. It runs without Cyber Engine Tweaks and is configured in the game's Mod Settings menu.

---

## Features

- Frontend only: displays and controls FOV for the player.
- Powered by [FOV Control](https://github.com/Si13n7/CP2077-FovControl): uses its engine-level conversion and lock/unlock functions.
- Automations react to situations such as vehicles, scenes and mirrors; each one can be turned off, and a hotkey decision always holds until the situation changes.
- Works game-wide; not limited to third-person or a specific camera.

## HUD

The HUD always shows the FOV of the camera you are looking through, on foot or in a vehicle.

**Padlock widget**
- **Padlock closed** = the FOV is locked. **Padlock open** = the game decides the FOV.
- Separate colors for locked by this mod, locked by another mod only, and unlocked.
- Number in the padlock = the FOV you see.
- Second number below (if shown) = the FOV the game or another mod wants, held back by the lock: the lower of the last requested and the currently suppressed FOV. The padlock flashes whenever a new request is blocked.
- Thirteen padlock styles, shown at Full HD, WQHD and UHD size:

![Padlock styles](docs/padlock_styles.png)

**Info panel**
- Lock state, lock owners, the current FOV, the requested FOV and the suppressed FOV (what the game would show without the lock), optionally each with its internal value, plus all active situations in order of priority, scene tier, workspot state, the weight of the FPP camera override that some scenes leave behind, drawn weapon (melee or ranged), body carrying phase, vehicle type and speed and hacking (scanner or quickhack menu), all FOV values with three decimals. A requested FOV equal to the suppressed one is shown only once. Meant mainly for troubleshooting and development.

## Usage

- Lock the FOV to stop unwanted changes. Locking sets the FOV from your Graphics settings and holds it on foot and in vehicles alike.
- Unlock anytime to let the game decide the FOV again.

### Hotkeys

| Action | Default |
| --- | --- |
| Toggle Lock State | F1 |
| Force Lock | Page Up |
| Force Unlock | Page Down |
| Toggle Info Panel | End |

Keys can be changed under **Settings > Mods > FOV Sentinel > Hotkeys**.

### Settings

Settings > Mods > FOV Sentinel:

- **Widget**: show, padlock style (thirteen designs, Chamfer Solid Closed by default, see HUD), visibility (always, only locked, only unlocked, only while blocking), position (corners and center left/right), horizontal and vertical distance, size offset (-50 to 100 %), opacity, flash when blocking.
- **Colors**: locked, unlocked, locked by another mod, requested FOV.
- **Info Panel**: show, show internal FOV (off by default), position, horizontal and vertical distance, size offset, opacity.
- **Hide HUD**: in photo mode, in scenes (both on by default), in vehicles, in vehicle third-person.
- **Automation (Experimental)**: lock after loading (off, always, restore last state), lock on foot, set your settings FOV on foot without locking, lock in vehicle, lock in scenes with your settings FOV, reset the camera override a scene leaves behind (fixes scenes whose FOV the game keeps until the next load), unlock at mirrors, unlock while watching TV, smooth FOV transitions for mirror and TV, unlock in vehicle third-person and lock again in first-person, exclusive lock control (highest priority over the FOV lock). Enabled by default: set FOV on foot, lock in vehicle, lock in scenes, clear scene FOV on exit, unlock at mirrors, smooth mirror and TV transitions, unlock in vehicle third-person.
- **Notifications**: on-screen alerts, error messages.

## Requirements

- [FOV Control](https://github.com/Si13n7/CP2077-FovControl) with all dependencies.
- [Codeware](https://github.com/psiberx/cp2077-codeware)
- [Mod Settings](https://github.com/jackhumbert/mod_settings)
- [Input Loader](https://github.com/jackhumbert/cyberpunk2077-input-loader)
- [ArchiveXL](https://github.com/psiberx/cp2077-archive-xl)

## Installation

1. Install all requirements listed above.
2. Extract the `archive` and `r6` folders into your game directory.
3. Launch the game.

## Translations

The texts follow the game language. Each language has its own file in [`localization/`](localization/). Missing texts fall back to English, and languages without a file show English.

| Language | File | Translated by |
| --- | --- | --- | --- |
| English | `en-us` | Author |
| German | `de-de` | Author |

**Contributing**

Every translation can be improved, and new languages are welcome. Copy [`localization/en-us.json`](localization/en-us.json), name the copy after a game language, translate the texts and keep the keys. Keep `{fov}` as it is, it is replaced by the FOV value. You can test it in game after building the archive as described in [Building](#building). Feel free to send me the file or open a pull request.

Game languages: `ar-ar`, `cz-cz`, `de-de`, `en-us`, `es-es`, `es-mx`, `fr-fr`, `hu-hu`, `it-it`, `jp-jp`, `kr-kr`, `pl-pl`, `pt-br`, `ru-ru`, `th-th`, `tr-tr`, `ua-ua`, `zh-cn`, `zh-tw`.

## Building

The repository holds everything needed to rebuild the mod. Only the archive is generated; the scripts are used as they are.

### Repository layout

| Path | Content |
| --- | --- |
| `src/r6/scripts/FovSentinel/` | REDscript sources, installed as they are. |
| `src/r6/input/FovSentinel.xml` | Input Loader hotkey definitions, installed as it is. |
| `src/archive/pc/mod/FovSentinel.archive` | **Generated.** Padlock textures and texts. |
| `src/archive/pc/mod/FovSentinel.archive.xl` | **Generated.** Registers the texts with ArchiveXL. |
| `localization/*.json` | All texts, one file per language. |
| `tools/build_archive.py` | Generates the archive, the `.xl` file and the overview image. |
| `docs/padlock_styles.png` | **Generated.** Overview of the padlock styles used in this README. |

### Prerequisites

1. **Python 3.10 or newer.** Check with `python3 --version` (Windows: `py --version`).
2. **Pillow 10.1 or newer**, the Python imaging library:
   ```
   python3 -m pip install --upgrade pillow
   ```
   On Linux the distribution package works as well (for example `python-pillow` on Arch, `python3-pil` on Debian and Ubuntu). Check with `python3 -c "import PIL; print(PIL.__version__)"`.
3. **WolvenKit console**, the command line edition of [WolvenKit](https://github.com/WolvenKit/WolvenKit). Tested with 9.1.1.
   - Download it from the [WolvenKit releases](https://github.com/WolvenKit/WolvenKit/releases): pick the console download (its name starts with `WolvenKit.Console`), not the WolvenKit app. Unpack it into any folder, for example `C:\Tools\WolvenKit.Console` or `~/Tools/WolvenKit.Console`.
   - The folder contains `WolvenKit.CLI.exe` (Windows), `WolvenKit.CLI.dll` (any system, started through `dotnet`) and, depending on the release, `WolvenKit.CLI` (Linux).
   - It needs the **.NET runtime** the release was built for (9.1.1: .NET 10). Check with `dotnet --list-runtimes`; a line `Microsoft.NETCore.App 10.x` must be listed. Otherwise install it from [dot.net](https://dotnet.microsoft.com/download).
   - The game itself is not needed for building.

### Telling the script where WolvenKit is

`tools/build_archive.py` accepts any of the following, either as its argument or in the environment variable `WOLVENKIT_CLI`:

- the WolvenKit console **folder**: the script picks `WolvenKit.CLI.exe` on Windows, `WolvenKit.CLI` elsewhere, and falls back to `WolvenKit.CLI.dll`,
- `WolvenKit.CLI.exe` or `WolvenKit.CLI` directly,
- `WolvenKit.CLI.dll`, which runs through the `dotnet` command (useful on Linux and macOS when no native executable is included or it does not start).

On Linux, the native executable may lose its executable flag when unpacked; the script then tells you to run `chmod +x <path>/WolvenKit.CLI`.

### Building the archive

Run the script from anywhere; all paths are resolved relative to the repository.

Linux and macOS:
```
python3 tools/build_archive.py ~/Tools/WolvenKit.Console
```

Windows (PowerShell or Command Prompt):
```
py tools\build_archive.py C:\Tools\WolvenKit.Console
```

With the environment variable set once, the argument can be left out:
```
export WOLVENKIT_CLI=~/Tools/WolvenKit.Console      # Linux and macOS
setx WOLVENKIT_CLI C:\Tools\WolvenKit.Console       # Windows, takes effect in new terminals
python3 tools/build_archive.py
```

The script then:

1. draws every padlock style in all prerendered sizes and writes `docs/padlock_styles.png`,
2. reads `localization/*.json`, checks that every text key used in `src/r6/scripts` exists in `en-us.json` (it stops otherwise) and warns about unused keys,
3. converts textures, atlases and texts into game resources with WolvenKit and packs them into `src/archive/pc/mod/FovSentinel.archive`,
4. writes `src/archive/pc/mod/FovSentinel.archive.xl` with one line per language file.

A successful run ends with `written .../FovSentinel.archive and .../FovSentinel.archive.xl`. WolvenKit prints a warning `Oodle couldn't be loaded` for each conversion; it can be ignored, archives built with it work in game. `python3 tools/build_archive.py --help` lists the options.

### Testing in game

Copy the contents of `src` into the game directory, so that `src/archive` and `src/r6` merge with the game's `archive` and `r6` folders. After deleting or renaming a script, remove the old file from `<GameDir>\r6\scripts\FovSentinel` as well. Compile errors are listed in `<GameDir>\r6\logs\redscript_rCURRENT.log`.

### Making changes

- **Texts:** edit `localization/en-us.json` and rebuild. Scripts reference texts only by key, through `GetLocalizedTextByKey(n"FovSentinel-...")` and the `@runtimeProperty` attributes in `Config.reds`. A new key needs an entry in `en-us.json`, or the build stops.
- **Padlock styles:** a style is one entry in `STYLES` in `tools/build_archive.py`. Its order and name must match the enum `FovSentinelPadlockStyle` in `Config.reds` and the functions `FovSentinelPadlockAtlas` and `FovSentinelPadlockSolid` in `Hud.reds`, and it needs a display value (`ModSettings.displayValues.<Name>`) with a key in `en-us.json`.
- **Padlock sizes:** `SIZES` in `tools/build_archive.py` must equal the list in `FovSentinelPadlockSize` in `Hud.reds`.
- **Hotkeys:** a key binding property in `Config.reds` must have the same name as the `overridableUI` attribute of its button in `src/r6/input/FovSentinel.xml`.

### Texture format

The game is picky about UI textures written outside of WolvenKit's import, which needs DirectXTex and is not available on Linux. The script therefore writes them in a format that is known to work:

- uncompressed 32-bit RGBA (`TCM_None`, `TRF_TrueColor`) without mipmaps, one 1024 x 256 texture per style; a 1024 x 1024 uncompressed texture did not load,
- **premultiplied alpha**: the color channels hold coverage times alpha; plain white color in transparent pixels shows as a glowing square,
- rows stored **bottom-up**, while atlas coordinates count from the top,
- every part prerendered in each size of `SIZES` and drawn 1:1 by the HUD, because scaled UI textures look blurry at Full HD.

## Troubleshooting

When reporting issues, please provide:

- Game version and mod version.
- The following log files:
  ```
  <GameDir>\red4ext\logs\fovcontrol-*.log
  <GameDir>\r6\logs\redscript_rCURRENT.log
  ```

## Notes

- While any menu or photo mode is open, the lock of this mod is released so the graphics settings and the photo mode FOV slider work. Leaving locks again with the settings FOV.
- If another tool also forces FOV, the one that locks first will take precedence. Disable or unlock the other tool if you need to switch, or turn on **Exclusive Lock Control**.
- Do not run the CET and the REDscript edition at the same time. Both use the owner ID `FovSentinel`.
