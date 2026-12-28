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

1. Type `/qol`. The window opens, looks right, and closes with Escape. Try the search box.
2. With OneForAll on, "Dim the map while moving" must be off, with a note about OneForAll. Turn off the see-through map in OneForAll, then switch ours on.
3. Make the map small enough to see the ground around it. Walk with it open, stop, and move the mouse over it.
4. Change both sliders and repeat.
5. Fight something with the map open, then open and close the map during the fight.
6. Type `/reload`. Your settings must still be there.
7. Play for ten minutes, then paste this in chat:

   ```
   /run local m,p=Enum.AddOnProfilerMetric,C_AddOnProfiler for _,k in ipairs{"SessionAverageTime","PeakTime"} do print(k,p.GetAddOnMetric("QualityOfLife",m[k])) end
   ```

8. Log out. Open `Logs\taint.log` in the game's `_forever_` folder and search for `QualityOfLife`.

## Pass

- No error window names QualityOfLife.
- `taint.log` has no blocked action caused by QualityOfLife.
- `SessionAverageTime` is under 0.1 and `PeakTime` is not above 5. Both are milliseconds.
- After `Uninstall.cmd`, the map behaves as it did before.

Afterwards type `/console taintLog 0` and `/console scriptErrors 0`.
