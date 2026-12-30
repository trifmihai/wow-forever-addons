# Sources and test results

Checked on 2026-12-28 against [Blizzard's interface code](https://github.com/Gethe/wow-ui-source), live build 1.60.1.71619 (`forever`) and test build 1.60.2.71567 (`forever_ptr`).

| Used for | Where in Blizzard's code | Live and test builds |
| --- | --- | --- |
| The game's own map fade, fixed at 50% | `Blizzard_WorldMap/Blizzard_WorldMap.lua`, `Blizzard_FrameXMLBase/PlayerMovementFrameFader.lua` | Same |
| `IsPlayerMoving` (no secret flag) | `Blizzard_APIDocumentationGenerated/PlayerScriptDocumentation.lua` | Same |
| Window frame `DefaultPanelTemplate` | `Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml` | Same |
| Slider `MinimalSliderWithSteppersTemplate` | `Blizzard_SharedXML/Shared/Slider/MinimalSlider.xml` | Same |
| `SearchBoxTemplate` | `Blizzard_SharedXML/Shared/InputBox/InputBoxTemplates.xml` | Test build adds controller support |
| Checkbox `SettingsCheckboxTemplate` | `Blizzard_Settings_Shared/Blizzard_SettingControls.xml` | Same |
| Turning an add-on on or off for one character: `GetAddOnEnableState`, `EnableAddOn`, `DisableAddOn`, `SaveAddOns` with `UnitGUID("player")` | `Blizzard_AddOnList/AddonList.lua`, `Blizzard_APIDocumentationGenerated/AddOnsDocumentation.lua` | Same |
| `UnitGUID` can be secret (`SecretWhenUnitIdentityRestricted`), so it is checked with `issecretvalue` | `Blizzard_APIDocumentationGenerated/UnitDocumentation.lua`, `FrameScriptDocumentation.lua` | Same |
| `ReloadUI`, `InCombatLockdown` | `Blizzard_SharedXML/InterfaceUtil.lua`, `Blizzard_APIDocumentationGenerated/RestrictedActionsDocumentation.lua` | Same |
| Button `UIPanelButtonTemplate` | `Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml` | Same |
| Icon `inv_misc_enggizmos_19` | `Blizzard_Collections/Classic/Blizzard_Wardrobe.lua` | Same |
| The minimap's zoom steps are fixed: an add-on can only pick one (`GetZoomLevels`, `SetZoom`) and read its reach (`C_Minimap.GetViewRadius`) | `Blizzard_Minimap/Mainline/Minimap.lua`, `Blizzard_APIDocumentationGenerated/MinimapFrameAPIDocumentation.lua`, `MinimapDocumentation.lua` | These functions are the same |
| Laying a zone map over the minimap at the right scale, with its round mask | `Blizzard_HybridMinimap/Blizzard_HybridMinimap.lua` and `.xml` | Same |
| Zone map tiles and explored areas, `GetPlayerMapPosition`, `GetMapWorldSize`, `GetMapRectOnMap` | `Blizzard_SharedMapDataProviders/MapExplorationDataProvider.lua`, `Blizzard_APIDocumentationGenerated/MapDocumentation.lua` | Same |
| `GetPlayerFacing` (can be nil), `Interface\Minimap\MinimapArrow` | `Blizzard_APIDocumentationGenerated/PlayerScriptDocumentation.lua` | Same |
| Whisper colors: `ChangeChatColor`, `ChatTypeInfo`, `UPDATE_CHAT_COLOR`. The chat settings change `WHISPER` and `WHISPER_INFORM` together, and the same for `BN_WHISPER` | `Blizzard_ChatFrame/Mainline/ChatConfigFrame.lua`, `Blizzard_ChatFrameBase/Mainline/ChatFrameOverrides.lua`, `Shared/ChatTypeInfoConstants.lua` | These parts are the same |
| Color square `SettingsColorSwatchTemplate`, which opens `ColorPickerFrame` | `Blizzard_Settings_Shared/Blizzard_SettingControls.lua` and `.xml`, `Blizzard_ColorPickerFrame/Mainline/ColorPickerFrame.lua` | Same |
| Icon `UI_Chat` | `Blizzard_Communities/CommunitiesFrame.xml` | Same |

Rules: [Blizzard's add-on policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534).

## Game test results

| Date | Add-on | Game build | Result |
| --- | --- | --- | --- |
| 2026-12-28 | 0.1.0 | 1.60.1.71619 | Partial. The player reports that it works well. Screenshots show the window opening with the game's own look, and the map dimmed at the 50% setting, which is also the game's own level. |
| 2026-12-29 | 0.4.0 | Not noted | Window look only. A screenshot shows the window open with the categories World Map, Minimap and Connections, a warning line and both map sliders, at 40% and 100%. The wider minimap itself is not confirmed. |

Still to check: a setting other than 50%, combat, `taint.log`, the profiler numbers and uninstalling in the real game.
