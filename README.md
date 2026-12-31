# Septerra Core on Windows 11

A free, unofficial patch that helps the Steam version of **Septerra Core** (1999) run on Windows 11.

No cheats, and no game files included. You must own the game on Steam.

*Une version française des instructions se trouve dans `LISEZ-MOI.txt`.*

## Download

Go to **Releases** (right side of this page) and download `Septerra_Core_Windows11_Patch_v1.zip`.

## Install

1. Close the game and extract the whole zip (right-click, Extract All).
2. Double-click `Installer.cmd`. It finds the game by itself.
3. Start the game from Steam, as usual.

If Windows shows a warning: More info, then Run anyway. The installer is plain text, so you can read it in Notepad first.

### Install by hand

1. In Steam: right-click Septerra Core, Manage, Browse local files.
2. Copy what is inside `files` into that folder, next to `septerra.exe`.
3. Open the game's `qt` folder and copy `QuickTime.qts` and `QuickTime.qtp` next to `septerra.exe`.

## What it fixes

- **Display:** the game uses DirectDraw, a 1999 technology. `ddraw.dll` (cnc-ddraw) replaces it for this game only.
- **Videos:** the game's script copies QuickTime into Windows with the `wmic` command, which is no longer there on current Windows 11. The installer copies the two files your game already has, next to `septerra.exe`.
- **A crash in battles:** the program sometimes uses a memory block it has just freed. The patch waits a little before really freeing it.

Nothing is installed in Windows, and Steam and its protection are not touched.

## Useful keys

| Key | Action |
|---|---|
| Esc | skip a video or a dialogue |
| Alt+Enter | full screen or window |
| F5 / F8 | quick save / quick load |
| X | options (save, load, quit) |

## If it does not start

- Right-click `septerra.exe`, Properties, Compatibility: uncheck everything.
- "Game has not been properly installed": uninstall and reinstall the game in Steam, then run `Installer.cmd` again.
- Black screen: open `ddraw.ini` in the game folder and change `renderer=auto` to `renderer=gdi`.

## Support

I actively support this patch. If you find a bug, open an [issue](https://github.com/patrickrobertgagne-ux/septerra-core-windows-11/issues) with your Windows version and what you see, and I will fix it quickly.

## Remove

Double-click `Desinstaller.cmd`. The game and your saves stay intact.

## Credits

- [cnc-ddraw](https://github.com/FunkyFr3sh/cnc-ddraw) 7.1 by FunkyFr3sh, MIT license (see `LICENSE.txt`). The `ddraw.dll` here is a modified build with the crash protection added.
- Patch made by Patrick the techno fox 🦊💻 with the help of Claude (AI). The added code is in `source`, under the same MIT license.

Not affiliated with Valve or the owners of the game.
