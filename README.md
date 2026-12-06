# Load Last Checkpoint Preview

See your last save on the Flatlined screen.

![The Flatlined screen with the save preview next to Load Last Checkpoint](screenshots/after.png)

Hover **Load Last Checkpoint** after V dies and the game shows the save it is about to load: its screenshot, tracked quest, save name, date and play time.

The main menu already does this for **Continue**. The Flatlined screen loads the same save, but shows nothing. This mod puts the game's own preview there.

## Comparison

Left without the mod, right with it.

![The Flatlined menu without and with the save preview](screenshots/compare.png)

## Features

- **Save preview on the Flatlined screen:** hover **Load Last Checkpoint** to see the screenshot, tracked quest, save name, date and play time of the save it loads.
- **The game's own preview:** the same panel the main menu shows for **Continue**, in the same place next to the menu, in your game language.

  ![The main menu preview for Continue](screenshots/main-menu-continue.png)

- No game files are changed and nothing is written to your save.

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
