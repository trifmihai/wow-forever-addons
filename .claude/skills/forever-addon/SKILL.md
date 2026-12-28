---
name: forever-addon
description: Build, change or debug an add-on for World of Warcraft Forever. Use for any work in addons/ or boilerplate/, or when a game patch may have broken an add-on.
---

# Build a WoW Forever add-on

Forever runs the modern retail interface with Midnight's combat limits. Classic Era guides and code are usually wrong here.

## Check the idea first

1. Get Blizzard's own code for the live and test builds. It is the source of truth; wikis are only pointers.

   ```
   git clone --depth 1 -b forever https://github.com/Gethe/wow-ui-source
   git clone --depth 1 -b forever_ptr https://github.com/Gethe/wow-ui-source ptr
   ```

2. Find each function and event in `Interface/AddOns/Blizzard_APIDocumentationGenerated`. If it is not there or in Blizzard's Lua, do not use it.
3. Read its flags. `SecretReturns` and `SecretWhen...` mean an add-on may get a value it cannot compare, calculate with or store. `HasRestrictions` and `IsProtectedFunction` mean calls can be blocked.
4. Compare both builds for everything the idea touches.
5. If the idea is blocked, say so and offer the closest allowed version. Never look for a way around a limit.

## Write it

- Put a new Forever Comfort helper in its own file. Declare its settings with `Settings.RegisterCategory`; the window draws itself. Follow `docs/interface-rules.md`.
- Use Blizzard's templates, fonts and atlases, not custom art.
- Never write to Blizzard's tables, replace its functions or call its internal helpers from add-on code. That taints them and can block actions in combat. Use `hooksecurefunc`, `HookScript` and your own frames.
- Run `OnUpdate` only while it is needed, and hide its frame otherwise.
- Do not fight other add-ons. If a popular add-on already does the job, start switched off when it is running.
- Do not copy code from other add-ons. This repository is MIT and many of them are GPL.
- Follow Blizzard's add-on policy: https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534

## Prove it

1. Run the checks in the README. Add a test for each rule the player would notice.
2. Then follow `docs/game-test.md`. Passing checks do not prove that it works in the game, so never say that it does until someone has run that test.
3. Record the build number and the result in `docs/sources.md`.

## After a game patch

Compare the new build with the last one recorded, for the names in `.luacheckrc` and the templates in use. Add the new interface number to each `.toc` only after that.
