# WoW Forever add-ons

Add-ons for World of Warcraft: Forever.

## Quality of Life

Small helpers, each with its own on/off switch, in a window that uses the game's own look. Type `/qol` to open it.

| Helper | What it does |
| --- | --- |
| Dim the map while moving | Choose how visible the world map is while you move and while you stand still. It is always fully visible under your mouse. |

If OneForAll, OpenMap or MapWise is running, the map helper starts switched off, because they can fade the map too. Use only one of them for that.

**Status:** 0.1.1, in early use. The [game test](docs/sources.md) is only partly done.

## Install on Windows

1. On GitHub, choose **Code**, then **Download ZIP**, and extract it.
2. Close the game.
3. Double-click `Install.cmd`. It saves a copy of your game settings in `Documents\WoW Forever Backups`, then copies the add-ons into the game.
4. Start the game and type `/qol`.

`Uninstall.cmd` removes only the add-ons that this installer added.

## For developers

```
lua5.1 tests/run.lua
lua5.1 tools/check-toc.lua
luacheck .
pwsh tests/installer.ps1
```

GitHub runs the same checks on every change. They don't replace the [test in the game](docs/game-test.md).

- [Start a new add-on](boilerplate/README.md)
- [Sources and test results](docs/sources.md)

Not affiliated with Blizzard Entertainment. [MIT licence](LICENSE).
