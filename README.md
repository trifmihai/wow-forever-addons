# WoW Forever add-ons

Add-ons for World of Warcraft: Forever.

## Forever Comfort

Small helpers, each with its own on/off switch, in a window that uses the game's own look. Type `/comfort` to open it; `/qol` still works.

| Helper | What it does |
| --- | --- |
| Dim the map while moving | Choose how visible the world map is while you move and while you stand still. It is always fully visible under your mouse. |
| Zoom the minimap out further | Keep scrolling out past the game's limit, up to a distance you choose. The wider view is drawn from the game's zone map, so it shows the land and you, but no tracking dots or other add-ons' pins. It is always round, so it does not fill a square minimap. |
| Color the other person's whispers | Pick a color for the whispers you receive, normal and Battle.net, so they stand apart from yours. The game's chat settings can only change both together. |
| Turn on ForeverLink | Turns the separate [ForeverLink](https://wowforeverlink.com) add-on on or off for this character. It is turned on once for each character; after that your choice stays. A change needs a reload, and the window offers one. |

If OneForAll, OpenMap or MapWise is running, the map helper starts switched off, because they can fade the map too. Use only one of them for that. The minimap helper does the same next to OpenMap - MiniMap, Forever Minimap or Overlook.

**Status:** 0.5.1, in early use. The [game test](docs/sources.md) is only partly done.

## Install on Windows

1. On GitHub, choose **Code**, then **Download ZIP**, and extract it.
2. Close the game.
3. Double-click `Install.cmd`. It saves a copy of your game settings in `Documents\WoW Forever Backups`, then copies the add-ons into the game.
4. Start the game and type `/comfort`.

To update later, you can often leave the game open: run `Install.cmd`, then type `/reload` in the game. If an update needs the game closed, the installer says so and changes nothing.

If you had the add-on under its old name, Quality of Life, the installer moves your settings over and removes the old copy.

`Uninstall.cmd` removes only the add-ons that this installer added. The game itself remembers chat colors, so switch off the whisper color on each character first.

## For developers

```
lua5.1 tests/run.lua
lua5.1 tools/check-toc.lua
luacheck .
pwsh tests/installer.ps1
```

GitHub runs the same checks on every change. They don't replace the [test in the game](docs/game-test.md).

- [Start a new add-on](boilerplate/README.md)
- [Interface rules](docs/interface-rules.md)
- [Sources and test results](docs/sources.md)

Not affiliated with Blizzard Entertainment. [MIT licence](LICENSE).
