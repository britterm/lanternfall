# Lanternfall

![Lanternfall](art/logo.png)

An original 2D isometric dungeon adventure made with Godot 4.6.1. Start in Hearth Hall, four floors below the surface. Trace a path through the dark with wall torches and get out of the woods before the fire catches you.

[Play Lanternfall in your browser](https://britterm.github.io/lanternfall/) · [Open the playtest selector](https://britterm.github.io/lanternfall/?debug=1)

## Play locally

On macOS, double-click **Play Lanternfall.command** to start the local web build. It uses Python 3 and opens [the game](http://127.0.0.1:8094/) in your browser. Keep the serving terminal open while you play. Use Control-C there to stop it. If the exported files are missing, the launcher can regenerate them with the installed Godot and Web export templates.

You can also import `project.godot` into Godot and press F5. To serve the checked-in build on another machine, run the following from the project directory, then open [the game](http://127.0.0.1:8094/).

```sh
python3 -m http.server 8094 --bind 127.0.0.1 --directory docs
```

The new layouts have their own save slot. Older saves are left untouched. Use the same browser, address and port to resume a web save. The desktop game keeps a separate save. Game progress autosaves on key events, on pause and periodically during play. Esc opens the pause menu, where **New run** creates fresh layouts after confirmation.

## Controls

| Key | Action |
| --- | --- |
| WASD or arrows | Move. Use two keys together to follow a diagonal corridor. |
| E or Enter | Interact, talk, confirm a menu choice or open a door. |
| J or left click | Quick slash. A nearby foe in reach is targeted automatically. |
| K or right click | Heavy sweep. Use it against a stunned foe. |
| Space | Tap to parry as the attack cue or incoming projectile turns teal. The final 180 ms before impact count. Early or late blocks give no damage reduction. |
| H | Drink a tonic to restore six health. |
| T | Attach a torch to nearby masonry or a tree trunk. Face a wall to favor it. Torches are unlimited. |
| M | Open or close the torch map. Click a quest or use Left and Right to select it. Only its goal pulses pink. Up and Down browse discovered floors. Enter travels to the selected floor’s last light. R returns to Hearth Hall. |
| Q | View objectives, side quests, equipment, run seed and current floor time. Left and Right page through active quests. |
| Esc | Close a menu or pause. The pause menu also includes controls and separate controls for music and effects. Press E on the music row to cycle volume. |

## The ascent

Speak to Orin for advice on the Warden, then take the south door to meet Corin. Activate three crystal wards on each underground floor to open its far gate. Only fixed torchlight records paths. The lantern travels with you and a few wall sconces reveal distant chests. A torch left on a wall also gives you a return point on the adjacent walkable tile.

| Floor | Landmark | Route onward |
| --- | --- | --- |
| B4 | Deep Caverns | Defeat the Iron Warden, open its chest and unlock the northern door in Hearth Hall. |
| B3 | Ancient Ruins | Follow the flooded galleries to the far gate. |
| B2 | The Rootbound | Look for Linn, then face the Briar King. |
| B1 | Ancient Castle | Navigate the crumbling galleries, dining hall, royal library and throne room. |
| Sky | Dark Woods | Defeat Cinderheart in the central clearing. Reach the north gate and use E within 90 seconds. Fire spreads from where the boss fell. Watch for teal sparks at turns. |

Each floor has four regular enemy types, including a ranged attacker. Watch how each enemy winds up before you commit to a swing. Guardians have four moves and secret keepers have three. They pick attacks at random and cannot use the same one twice in a row.

Talk to scouts at junctions for a trail of blue sparks. Some strangers share a treasure location and others may attack. Free a captive by defeating both guards, then speak to the captive to collect the reward. The 20 side quests include five treasure hunts and five hidden rooms. Follow a storyteller's clue to a gold wall marking and press **E** beside it. Each hidden keeper drops a different permanent relic that binds to your lantern automatically.

The shop buys and sells supplies and improves your lantern and health. Quest rewards unlock new armory equipment. Select a weapon or armor there to equip it, then spend ore to upgrade the equipped piece.

Death restarts the current floor with the same layout and resets monsters, chests, player lights and wards. Gold, ore, amber and tonics drop in a pack. Your gear, upgrades and quests survive. A death in a separate boss room leaves the pack outside its gate so you can retrieve it before reopening the room. Each bag has its own countdown of 90 seconds plus 1.35 seconds per step on the shortest recovery route. Follow the teal guide, find the pack icon on the map and press E to collect it. Menus pause play and timers.

## Original soundtrack

Press a key or click the game to enable browser audio. Music crossfades on floor changes. The pause menu shows the current piece and lets you adjust its volume while keeping combat cues audible.

| Floor | Track | Sound |
| --- | --- | --- |
| Deep Caverns | [Below the Wick](music/Below-the-Wick.ogg) | Low strings and droplets of glassy percussion |
| Ancient Ruins | [Procession of Dust](music/Procession-of-Dust.ogg) | Wooden clacks, plucked bass and a lonely brass melody |
| The Rootbound | [Under the Roots](music/Under-the-Roots.ogg) | Interlocking mallets, flute and sweeping strings |
| Ancient Castle | [The Hollow Crown](music/The-Hollow-Crown.ogg) | Harpsichord, violin and a monumental organ swell |
| Dark Woods | [Run Before the Dawn](music/Run-Before-the-Dawn.ogg) | Racing strings, war drums and a brass fanfare |

The five instrumental themes were generated with Sound, matched in loudness and edited into repeating stereo loops.

## Playtesting

[Open the selector](https://britterm.github.io/lanternfall/?debug=1) and press F1 to reopen it at any time. The selector accepts mouse clicks or arrows and Enter. Debug runs have starter supplies and scaled gear. They do not read or overwrite the normal save. Append `&seed=702195` to repeat a layout. The same seed is listed in the journal.

| Jump | URL |
| --- | --- |
| Hearth Hall | [Hall](https://britterm.github.io/lanternfall/?debug=1&level=hall) |
| Underground mazes, deepest first | [B4](https://britterm.github.io/lanternfall/?debug=1&level=1) · [B3](https://britterm.github.io/lanternfall/?debug=1&level=2) · [B2](https://britterm.github.io/lanternfall/?debug=1&level=3) · [B1](https://britterm.github.io/lanternfall/?debug=1&level=4) |
| Dark Woods | [Forest entrance](https://britterm.github.io/lanternfall/?debug=1&level=forest) |
| Guardians | [Iron Warden](https://britterm.github.io/lanternfall/?debug=1&level=1&at=boss) · [Briar King](https://britterm.github.io/lanternfall/?debug=1&level=3&at=boss) · [Cinderheart](https://britterm.github.io/lanternfall/?debug=1&level=forest&at=boss) |
| Timed escape | [Forest fire](https://britterm.github.io/lanternfall/?debug=1&level=forest&at=fire) |

Press **1–5** in the F1 selector to enter that floor’s secret fight. For direct jumps, append one of the following options to a numbered debug level URL.

| Visit | Option |
| --- | --- |
| People | `&at=guide`, `&at=rumor`, `&at=impostor`, `&at=rescue`, `&at=cache` |
| Hidden wall or keeper | `&at=rune`, `&at=secret` |
| Terrain | `&at=bridge` |
| Castle rooms on level 4 | `&at=dining`, `&at=library`, `&at=throne` |

For desktop testing use Godot's user arguments. This example opens the fire chase.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . -- --debug --level=forest --at=fire --seed=702195
```

## Project and tests

The runnable project uses the checked-in artwork. No external asset packages are required. To regenerate the original sprites, rooms and pixel lettering from their drawing code, run `python3 tools/paint.py` and `python3 tools/letters.py` with Pillow installed.

From the project root, replace the engine path as needed. The adventure test simulates state transitions, combat, trading, saves, lighting, death, field quests, all eight boss fights and escape. It moves directly to some objectives. The route tests check generated layouts and wall boundaries. These tests do not measure human completion times. The journal timer is intended for tuning the 10–15 minute target.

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
