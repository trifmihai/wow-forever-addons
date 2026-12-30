# Test in the game

About 15 minutes. Use the test realm first if it is open. Otherwise use a low-level character.

## Prepare

1. Double-click `Install.cmd`.
2. Log in and type these in chat, one at a time:

   ```
   /console scriptErrors 1
   /console taintLog 1
   /reload
   ```

## Run

Do this once with OneForAll on, then once with it off.

1. Type `/comfort`. The window opens, looks right, and closes with Escape. Try the search box.
2. With OneForAll on, "Dim the map while moving" must be off, with a note about OneForAll. Turn off the see-through map in OneForAll, then switch ours on.
3. Make the map small enough to see the ground around it. Walk with it open, stop, and move the mouse over it.
4. Change both sliders and repeat.
5. Fight something with the map open, then open and close the map during the fight.
6. Type `/reload`. Your settings must still be there.
7. Play for ten minutes, then paste this in chat:

   ```
   /run local m,p=Enum.AddOnProfilerMetric,C_AddOnProfiler for _,k in ipairs{"SessionAverageTime","PeakTime"} do print(k,p.GetAddOnMetric("ForeverComfort",m[k])) end
   ```

8. Check ForeverLink, with that add-on installed:
   - On a character that has not used Forever Comfort 0.3.0 before, open **Connections**. The switch is on. If ForeverLink was off, there is a line about a reload and a **Reload now** button.
   - Turn it off, reload, then tick it again. Before the next reload, the line must say that it starts after a reload, not that the game can't load it, and the button must be there.
   - Click **Reload now**. The line now says that ForeverLink is on, and `/flk` works.
   - Turn it off and reload. It stays off after another reload, and after logging out and in.
   - Turn it on again, but start a fight before reloading. The button is grey until the fight ends.
   - In the game's AddOns list, another character still has its own setting.
   - Without ForeverLink installed, the switch is grey and says so.
9. Open **Maps**. The world map and minimap helpers are both there, all their lines fit, and the settings from before an update are kept.
   Then check the wider minimap outdoors, with other minimap add-ons off:
   - Scroll out to the game's limit, then keep scrolling. The view grows in steps up to the slider's limit, and the round border stays on top.
   - Compare it with the world map: you are in the same place, the arrow points the right way, and it follows you smoothly while you run.
   - Tracking dots and pins from other add-ons are hidden, not shown in the wrong place. Buttons around the edge still work.
   - Scroll in again. The game's own minimap and its dots return.
   - Cross a zone border, enter a building, then a dungeon. Nothing is black for more than a moment, and the dungeon shows the game's own minimap.
   - Fight while it is zoomed out, then `/reload`. It comes back at the same zoom.
   - Turn on Rotate Minimap in Edit Mode. The game's own minimap returns, and the window says why.
10. Check **Messages**, with normal and Battle.net whispers:
    - Send and receive a whisper. The other person's is blue, yours keeps its color. Lines already in the chat window change too.
    - Click the color square. The game's color picker opens in front of the window. The chat changes while you drag, Okay keeps the color and Cancel brings the old one back.
    - Pick another Whisper color in the game's chat settings. Only your side keeps it.
    - Log out and in. The other person's side still has your color.
    - Turn the switch off. Both sides have the same color again, also after another login.
11. Log out. Open `Logs\taint.log` in the game's `_forever_` folder and search for `ForeverComfort`.

## Pass

- No error window names ForeverComfort.
- `taint.log` has no blocked action caused by ForeverComfort.
- `SessionAverageTime` is under 0.1 and `PeakTime` is not above 5. Both are milliseconds.
- Every ForeverLink check in step 8 is as described.
- After `Uninstall.cmd`, the map behaves as it did before.

Afterwards type `/console taintLog 0` and `/console scriptErrors 0`.
