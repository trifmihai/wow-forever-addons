# Start a new add-on

First check whether the idea belongs in Forever Comfort. A new helper there is one file plus a line in `ForeverComfort.toc`, and follows the [interface rules](../docs/interface-rules.md). Make a separate add-on only when it should be installed on its own.

1. Copy `boilerplate/MyAddon` to `addons/YourName`.
2. Replace `MyAddon`, `MYADDON` and `myaddon` everywhere, including the file name. The folder and the `.toc` file must have the same name.
3. Add its global names to `.luacheckrc`.
4. Run the checks listed in the main [README](../README.md).
5. Double-click `Install.cmd`, start the game and type your command.

[SKILLS.md](SKILLS.md) says which skill to use at each step.
