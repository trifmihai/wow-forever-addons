# Sources and test results

Checked on 2026-12-28 against [Blizzard's interface code](https://github.com/Gethe/wow-ui-source), live build 1.60.1.71619 (`forever`) and test build 1.60.2.71567 (`forever_ptr`).

| Used for | Where in Blizzard's code | Live and test builds |
| --- | --- | --- |
| The game's own map fade, fixed at 50% | `Blizzard_WorldMap/Blizzard_WorldMap.lua`, `Blizzard_FrameXMLBase/PlayerMovementFrameFader.lua` | Same |
| `IsPlayerMoving` (no secret flag) | `Blizzard_APIDocumentationGenerated/PlayerScriptDocumentation.lua` | Live checked |
| Window frame `DefaultPanelTemplate` | `Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml` | Same |
| Slider `MinimalSliderWithSteppersTemplate` | `Blizzard_SharedXML/Shared/Slider/MinimalSlider.xml` | Same |
| `SearchBoxTemplate` | `Blizzard_SharedXML/Shared/InputBox/InputBoxTemplates.xml` | Test build adds controller support |
| Checkbox `SettingsCheckboxTemplate` | `Blizzard_Settings_Shared/Blizzard_SettingControls.xml` | Live checked |

Rules: [Blizzard's add-on policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534).

## Game test results

None yet.
