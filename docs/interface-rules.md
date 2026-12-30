# Interface rules for Forever Comfort

These describe the window as it is built today. Follow them for every new helper, so the add-on keeps one look. If a helper needs something that is not here, add it to the shared window and to this file first, then use it.

## Does it belong here?

- Yes: a small helper that makes play more comfortable, that one switch can turn off.
- No: anything OneForAll or Enhance QoL already does well. Search the installed add-ons first.
- No: anything that needs its own window or its own command. Make a separate add-on.

## Where it goes

- One file per helper in `addons/ForeverComfort`, listed in the `.toc` before `Window.lua`.
- The file declares its settings with `Settings.RegisterCategory`. The window draws itself from that.
- `Window.lua` never names a helper. It only knows kinds of control.
- Use an existing category when the player would look there for it. To join one, register the same `key` with only `settings`.
- Add a category when nothing fits. Name it after the part of the game, in one or two words: Maps, Messages, Connections. The world map and the minimap share Maps.
- Give a new category a one-line description and an icon that Blizzard's own code uses, in the form `Interface\Icons\name`.

## Which control

| The choice | Use | Fields |
| --- | --- | --- |
| On or off | `toggle` | `key`, `label`, `description`, `default` |
| An amount in percent | `slider` under its toggle | the same, plus `parent`, `min`, `max`, `step` |
| A color | `color` under its toggle | the same, plus `parent`. `default` is `ffrrggbb` |
| Something the game keeps itself | `toggle` with `read` and `write` instead of `default` | plus `available` when it can be missing |

- Every helper has one toggle. Its sliders and colors come right after it and are greyed out when it is off.
- Sliders show whole percentages. Another unit needs a change to the shared window first.
- `available` returning false greys out the switch. Always say why in `status`.
- `status` is a line that is read again each time the window refreshes.
- `button` is one optional button under the status line, shown only while it is useful. It does nothing in combat.

## Words

- Label: what the player gets, starting with a verb when it is a switch. "Dim the map while moving".
- Description: one short sentence or two, under 80 characters so it fits on one line. Say what the player sees, not how it works.
- Simple words, no abbreviations, no exclamation marks.
- Status text says only what the add-on can know. An add-on cannot see the internet or other programs, so never write "connected".

## Look

Use only the game's own parts. The one custom picture is the add-on's icon.

| Part | Use |
| --- | --- |
| Window | `DefaultPanelTemplate`, 760 x 480, with a 190 wide list on the left |
| Close button, search box | `UIPanelCloseButtonDefaultAnchors`, `SearchBoxTemplate` |
| Switch | `SettingsCheckboxTemplate` |
| Slider | `MinimalSliderWithSteppersTemplate`, 210 wide, value on the right |
| Color | `SettingsColorSwatchTemplate`, in line with the left end of the sliders. It opens the game's own color picker |
| Button | `UIPanelButtonTemplate`, 120 x 22 |
| Category in the list | 26 high, 28 apart, 18 x 18 icon, `Options_List_Active` and `Options_List_Hover` |
| Heading | `GameFontNormalLarge` with a 32 x 32 icon, description in `GameFontHighlightSmall` |
| Setting name | `GameFontHighlight`, `GameFontDisable` when unavailable |
| Setting description | `GameFontDisableSmall` |
| Warning | `GameFontNormalSmall`, the game's yellow |
| Status line | `GameFontHighlightSmall`, white |

A row is 48 high. A warning or a status line adds 18, and a visible button adds 28. Names start 40 from the left edge of the row, so they line up under each other.

## Behaviour

- A new helper starts on, unless another running add-on does the same job. Then it starts off, and `warning` names that add-on. Never save this automatic choice.
- The player's own choice always wins and is never changed back later.
- Changes apply at once. If the game needs a reload, say so in `status` and show a "Reload now" button. Never reload without a click.
- Don't save a copy of something the game already remembers.
- Something that should happen once per character is remembered in `ForeverComfortCharDB`.

## Finished when

1. Every function, template and icon was found in Blizzard's code for both builds and added to `sources.md`.
2. `tests/run.lua` has a test for each rule the player would notice, and all checks in the README pass.
3. The README table has a row for the helper, and `game-test.md` has its steps.
4. The version number is raised.
5. Someone has run the game test, looked at the window, and the result is in `sources.md`.
