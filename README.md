# Divine Fall

A maze-building tower defense with Norse gods. Monsters march toward Yggdrasil, the World Tree. As the hero, you walk the battlefield, build towers to shape the monsters' path, and summon Thor, Loki and Skadi to stop them before the tree falls.

![Gameplay](screenshots/gameplay.png)

## Play
**[Play in browser on itch.io](https://akikidsu.itch.io/divine-fall)** (early build)

## How to play
Each round has three phases:
1. **Build.** Your hero places **5 towers**. Each tower is a random god. Towers are also walls, so use them to build a maze and make the monsters' path longer.
2. **Choose.** Click the tower you want to keep. The other four turn into rocks that stay on the map as walls.
3. **Defend.** A wave of monsters walks from the entrance through **5 checkpoints** to Yggdrasil, always taking the shortest way around your towers.

Survive **10 waves** to win. If Yggdrasil loses all its health, the game is over.

### Controls
| Action | Input |
|---|---|
| Move the hero | Hold **right mouse button** |
| Build a tower under the mouse | **Q** (then **left click** to place the rest) |
| Break a rock under the mouse | **D** |
| Keep a tower | **Left click** on it in the choose phase |
| Move the camera | **Arrow keys** or mouse at the screen edge |
| Zoom | **Mouse wheel** |
| Pause | **Esc** |

## Features
- **Maze building.** Enemies find their way with A* pathfinding and walk around every tower and rock. You can't seal the path completely: the game checks it before a tower is placed.
- **A hero instead of a cursor.** The knight walks to the cell, swings his pickaxe and only then the tower appears. He can also break rocks to reshape the maze.
- **Three gods with their own abilities:**
  - **Thor**: chain lightning that jumps between enemies, each hit weaker than the last
  - **Loki**: sets every enemy in range on fire
  - **Skadi**: freezes and slows enemies down
- **Pick one of five.** Every round ends with a choice of which god to keep.
- **RTS-style command panel** with a portrait, hotkeys and tooltips.
- Three enemy types; harder ones join in later waves and every wave gets tougher.
- Yggdrasil visibly withers as it takes damage.
- Main menu, pause menu, victory and defeat screens.

## Under the hood
Some things I implemented myself in GDScript:
- **Pathfinding** with `AStarGrid2D`: the route is built through all checkpoints, and towers and rocks are marked as solid cells.
- **Path check before building:** the cell is tried as a wall first, and the tower is refused if the enemies would have no way through.
- **Hero orders** driven by signals: `arrived` when the hero reaches the cell and `work_finished` when the build animation ends. One order variable keeps track of what he was told to do (build or destroy). New orders are ignored while he works.
- **Camera** with smooth zoom, edge scrolling and limits that keep it inside the map.
- **UI** built from `NinePatchRect`, `GridContainer` and `TextureButton`, with actions set up in the Input Map.

## Built with
- Godot 4.8 / GDScript
- Aseprite for pixel art

## Credits
- Enemies, knight, map tiles, trees, rocks and fire effect: Pixel Crawler by [Anokolisa](https://www.patreon.com/Anokolisa)
- Font: [m5x7](https://managore.itch.io/m5x7) by Daniel Linssen
- Gods, towers, lightning and frost effects, Yggdrasil, the knight's build animation and UI: made by me in Aseprite
