# bd_uno - FiveM Uno Minigame

A fully functional, interactive UNO card game script for FiveM. Play UNO with your friends directly in-game with realistic 3D table spawning and a beautiful UI!

## Features

- **Item Integration:** Spawn a physical UNO table in the world by using an item from your inventory.
- **Interactive UI:** A modern, clean, and interactive NUI (HTML/CSS/JS) for managing your hand, viewing the discard pile, and choosing colors.
- **Multiplayer:** Supports 2 to 4 players per table. Multiple tables can be active at once.
- **Full UNO Ruleset:** Includes all action cards: Skip, Reverse, Draw 2 (+2), Wild, and Wild Draw 4 (+4).
- **Immersive Camera:** Automatically positions the camera to an angled, top-down view when seated at the table.
- **Targeting Support:** Uses `ox_target` to allow players to easily interact with the table to join the lobby.

## Dependencies

- [es_extended](https://github.com/esx-framework/esx-legacy) - Core framework.
- [ox_inventory](https://github.com/overextended/ox_inventory) - For the usable item system.
- [ox_target](https://github.com/overextended/ox_target) - For interacting with the spawned table.
- [ox_lib](https://github.com/overextended/ox_lib) - For notifications and utilities.

## Installation

1. Download the resource and place it in your `resources` folder (ensure the folder name is exactly `bd_uno`).
2. Add `ensure bd_uno` to your `server.cfg`.
3. Open your `ox_inventory/data/items.lua` and register the new UNO item. Here is an example configuration:

```lua
['jeu_uno'] = {
    label = 'Jeu de carte - Uno',
    weight = 200,
    stack = true,
    close = true,
    description = 'Un jeu de cartes classique pour jouer entre amis.',
    export = 'bd_uno.useUnoItem'
}
```

4. Make sure you have the required SVG and fonts in the `html/` directory as specified in the `fxmanifest.lua`.
5. Restart your server.

## How to Play

1. Open your inventory and use the `jeu_uno` item. This will spawn a table in front of your character.
2. You and your friends can approach the table and use your `ox_target` key (usually `ALT`) to interact with it and click **"Jouer au Uno"** (Play Uno).
3. Once in the lobby, the host can click **"Lancer la partie"** (Start Game).
4. Play cards by clicking on them. If you cannot play, click the draw pile on the table to pick up a card.
5. The first player to get rid of all their cards wins the game!
6. You can press `ESC` or click the leave button at any time to leave the table.

## Customization

- To change the physical table model, look for `prop_table_03_chr` in `client/main.lua` and replace it with your preferred prop hash.
- UI colors and layout can be fully customized via `html/style.css`.
