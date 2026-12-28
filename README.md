# Emberward

An original 2D isometric dungeon adventure made with Godot 4.6.1. Your first run starts in Hearth Hall, four floors below the surface.

[Play Emberward in your browser](https://britterm.github.io/emberward/) · [Open the playtest selector](https://britterm.github.io/emberward/?debug=1)

## Play locally

On this Mac, double-click **Play Emberward.command** to start the local web build. It uses Python 3 and opens [the game](http://127.0.0.1:8094/) in your browser. Keep the serving terminal open while you play. Use Control-C there to stop it. If the exported files are missing, the launcher can regenerate them with the installed Godot and Web export templates.

You can also import `project.godot` into Godot and press F5. To serve the included build on another machine, run the following from the project directory, then open [the game](http://127.0.0.1:8094/).

```sh
python3 -m http.server 8094 --bind 127.0.0.1 --directory web
```

Use the same browser, address and port to resume a web save. The desktop game keeps a separate save. Game progress autosaves on key events, on pause and periodically during play. Esc opens the pause menu, where **New run** creates fresh layouts after confirmation.

## Controls

| Key | Action |
| --- | --- |
| WASD or arrows | Move. Use two keys together to follow a diagonal corridor. |
| E or Enter | Interact, talk, confirm a menu choice or open a door. |
| J or left click | Quick slash. A nearby foe in reach is targeted automatically. |
| K or right click | Heavy sweep. Use it against a stunned foe. |
| Space | Tap to parry as the attack cue turns teal. The final 180 ms before impact count. Early or late blocks give no damage reduction. |
| H | Drink a tonic to restore six health. |
| T | Attach a torch to nearby masonry or a tree trunk. Face a wall to favor it. Torches are unlimited. |
| M | Open or close the torch map. Up and Down browse floors, Enter travels to the selected floor's last light, and R returns to Hearth Hall. |
| Q | View objectives, side quests, equipment, run seed and current floor time. |
| Esc | Close a menu or pause. The pause menu also includes controls and a sound toggle. |

## The ascent

Speak to Orin for the Warden's tell, then take the south door to meet Corin. Activate three crystal wards on each underground floor to open its far gate. Only fixed torchlight records paths. The lantern travels with you and a few wall sconces reveal distant chests. A torch left on a wall also gives you a return point on the adjacent walkable tile.

| Floor | Landmark | Route onward |
| --- | --- | --- |
| B4 | The Underkeep | Defeat the Iron Warden, open its chest and unlock the northern door in Hearth Hall. |
| B3 | Drowned Halls | Follow the flooded galleries to the far gate. |
| B2 | Rootbound Vault | Look for Linn, then face the Briar King. |
| B1 | Twilight Ruins | Find the last gate beneath the leaf cover. |
| Sky | Dark Woods | Defeat Cinderheart in the central clearing. Reach the north gate and use E within 90 seconds. Fire spreads from where the boss fell. Watch for teal sparks at turns. |

The shop buys and sells supplies and improves your lantern and health. Quest rewards unlock new armory equipment. Select a weapon or armor there to equip it, then spend ore to upgrade the equipped piece.

Death restarts the current floor with the same layout and resets monsters, chests, player lights and wards. Gold, ore, amber and tonics drop in a pack. Your gear, upgrades and quests survive. A death in a separate boss room leaves the pack outside its gate so you can retrieve it before reopening the room. Each bag has its own countdown of 90 seconds plus 1.35 seconds per step on the shortest recovery route. Follow the teal guide, find P on the map and press E to collect it. Menus pause play and timers.

## Playtesting

[Open the selector](https://britterm.github.io/emberward/?debug=1) and press F1 to reopen it at any time. The selector accepts mouse clicks or arrows and Enter. Debug runs have starter supplies and scaled gear. They do not read or overwrite the normal save. Append `&seed=702195` to repeat a layout. The same seed is listed in the journal.

| Jump | URL |
| --- | --- |
| Hearth Hall | [Hall](https://britterm.github.io/emberward/?debug=1&level=hall) |
| Underground mazes, deepest first | [B4](https://britterm.github.io/emberward/?debug=1&level=1) · [B3](https://britterm.github.io/emberward/?debug=1&level=2) · [B2](https://britterm.github.io/emberward/?debug=1&level=3) · [B1](https://britterm.github.io/emberward/?debug=1&level=4) |
| Dark Woods | [Forest entrance](https://britterm.github.io/emberward/?debug=1&level=forest) |
| Guardians | [Iron Warden](https://britterm.github.io/emberward/?debug=1&level=1&at=boss) · [Briar King](https://britterm.github.io/emberward/?debug=1&level=3&at=boss) · [Cinderheart](https://britterm.github.io/emberward/?debug=1&level=forest&at=boss) |
| Timed escape | [Forest fire](https://britterm.github.io/emberward/?debug=1&level=forest&at=fire) |

For desktop testing use Godot's user arguments. This example opens the fire chase.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . -- --debug --level=forest --at=fire --seed=702195
```

## Project and tests

The runnable project uses the checked-in artwork. No external asset packages are required. To regenerate the original sprites, rooms and pixel lettering from their drawing code, run `python3 tools/paint.py` and `python3 tools/letters.py` with Pillow installed.

From the project root, replace the engine path as needed. The adventure test simulates state transitions, combat, trading, saves, lighting, death and escape. It moves directly to some objectives. The route tests check generated layouts and wall boundaries. These tests do not measure human completion times. The journal timer is intended for tuning the 10–15 minute target.

```sh
engine=/Applications/Godot.app/Contents/MacOS/Godot
mkdir -p output web
touch output/.gdignore web/.gdignore
"$engine" --headless --import
"$engine" --headless --script tests/adventure.gd -- --debug
"$engine" --headless --script tests/routes.gd
"$engine" --headless --script tests/screens.gd -- --debug
"$engine" --headless --export-release Web web/index.html
```

Godot is distributed under the MIT license. See [Godot license and third-party notices](https://godotengine.org/license/).

## Publish an update

GitHub Pages serves the `docs/` directory on `main`. After testing a new Web export locally, copy the build with `cp web/index.* docs/`, commit the updated files and push to `main`. Keep `docs/.nojekyll` and `docs/.gdignore` in place.
