# Load Last Checkpoint Preview

Display a preview of your last save on the Flatlined screen like the game does on the main menu.

[Nexus Mods page](https://www.nexusmods.com/cyberpunk2077/mods/40781)

![The Flatlined screen with the save preview next to Load Last Checkpoint](screenshots/after.png)

The main menu already does this for **Continue**. The Flatlined screen loads the same save, but shows nothing. This mod puts the game's own preview there.

![The main menu preview for Continue](screenshots/main-menu-continue.png)

## Comparison

Left without the mod, right with it.

![The Flatlined menu without and with the save preview](screenshots/compare.png)

## Requirements

- Cyberpunk 2077 **2.5**
- [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511)

## Installation

Install with Mod Organizer 2 or Vortex, or extract into the game folder. The file goes to:

```
r6/scripts/LoadLastCheckpointPreview/LoadLastCheckpointPreview.reds
```

## Uninstallation

Remove the file above.

## Technical notes

<details>
<summary>How it works</summary>

- The main menu spawns the `ContinueTooltip` item of `singleplayer_menu.inkwidget`, asks the game for the screenshot and metadata of save 0 (the newest save) and shows the panel while **Continue** is hovered.
- `LoadLastCheckpointPreview.reds` does the same in `DeathMenuGameController`: it spawns that item next to the menu list, requests the save list, then the screenshot and metadata of save 0, and shows the panel while the first menu item is hovered. **Load Last Checkpoint** loads that same save.
- The panel is added only when the game lists **Load Last Checkpoint**. It is appended to the list's parent widget, so the child order the menu animations rely on stays as it is.
- The script only wraps `OnInitialize`, `OnUninitialize` and `OnIntroFinished` of the death menu and calls the wrapped method in each, so other mods that change this menu keep working.

</details>

## Credits

- jac3km4 for [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511).

## License

MIT, see [LICENSE](LICENSE).
