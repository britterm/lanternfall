# Lanternfall

![Lanternfall](art/logo.png)

An original 2D isometric dungeon adventure made with Godot 4.6.1. Start in Hearth Hall, four floors below the surface. Trace a path through the dark with wall torches and get out of the woods before the fire catches you.

[Play Lanternfall in your browser](https://britterm.github.io/lanternfall/) · [Open the playtest selector](https://britterm.github.io/lanternfall/?debug=1)

[Explore the Rootbound bridge](https://britterm.github.io/lanternfall/?debug=1&level=3&at=bridge&seed=702195) · [Fight the Briar King](https://britterm.github.io/lanternfall/?debug=1&level=3&at=boss) · [Find Widow Bloom](https://britterm.github.io/lanternfall/?debug=1&level=3&at=secret)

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
| Left click | Aim a quick attack at the pointer. J auto-aims at a nearby foe. |
| F + left click | Hold F while clicking for a heavy attack. K auto-aims. |
| Right click or I | Parry during the final 250 ms before impact. Watch the incoming shot indicator below the hero for the teal window. An early or late parry takes full damage. |
| H | Drink a tonic to restore six health. |
| Shift | Hold while moving to sprint. |
| Space | Roll in the movement direction or along your facing. You are invulnerable for 0.4 seconds. Watch the teal recharge bar. |
| P | Create a round-trip portal in the maze and step into Hearth Hall. Press E on the center circle to return to the same spot. Portals close during the fire. |
| Middle click or L | Attach a torch to nearby masonry or a tree trunk. Face a wall to favor it. Torches are unlimited. |
| M | Open or close the torch map. Click a quest or use Left and Right to select it. Only its goal pulses pink. Up and Down browse discovered floors. Zoom with the wheel or + and -, then drag to pan. Recenter returns to your hero on the current floor. |
| Q | View objectives, side quests, equipment, run seed and current floor time. Left and Right page through active quests. Click one to locate its goal on the map. |
| Esc | Close a menu or pause. Press E on Music to change its volume or on Soundtrack to switch between Retro and Full. |

## The ascent

Speak to Orin for advice on the Warden, then take the south door to meet Corin. Activate three crystal wards on each underground floor to open its far gate. Only fixed torchlight records paths. The lantern travels with you and a few wall sconces reveal distant chests. The south passage always leads to B4. The four higher floors add labeled doorways to Hearth Hall when you reach them. Step through a doorway to return to that floor’s entrance. Only one portal can be open at a time. Returning to its floor through another entrance closes the link.

| Floor | Landmark | Route onward |
| --- | --- | --- |
| B4 | Deep Caverns | Defeat the Iron Warden, open its chest and unlock the northern door in Hearth Hall. |
| B3 | Ancient Ruins | Follow the flooded galleries to the far gate. |
| B2 | The Rootbound | Look for Linn, then face the Briar King. |
| B1 | Ancient Castle | Navigate the crumbling galleries, dining hall, royal library and throne room. |
| Sky | Dark Woods | Defeat Cinderheart in the central clearing. Reach the north gate and use E within 90 seconds. Fire spreads from where the boss fell. Watch for teal sparks at turns. |

Each floor has four regular enemy types, including a ranged attacker. Watch how each enemy winds up before you commit to a swing. Guardians have four moves and secret keepers have three. They pick attacks at random and cannot use the same one twice in a row.

Talk to scouts at junctions for a trail of blue sparks. Some strangers share a treasure location and others may attack. Free a captive by defeating both guards, then speak to the captive to collect the reward. The 20 side quests include five treasure hunts and five hidden rooms. Follow a storyteller's clue to a gold wall marking and press **E** beside it. Each miniboss drops a permanent relic and a rare upgraded weapon or armor piece. The relic binds to your lantern and the gear goes to the armory.

In the castle, approach the dining tables carefully. The monsters there will abandon their feast if you get close or strike them. In the woods you can reach the wolf's den before entering the central clearing.

After defeating the Choir of Bones in the Ancient Ruins, collect the skeleton key in the center of the crypt. Its inscription hints at another hidden room on that floor.

## Gear

Find 14 weapons and 12 armor sets through quests, chests and monster drops. Each floor has a different pool of gear. Later floors can fill gaps after you collect the local items. Armed enemies drop gear more frequently. New finds go to the armory. Spears and forks thrust farther, knives strike quickly and heavy weapons swing in a wide arc. Frost slows pursuit, fire and poison deal damage over time, and lightning can jump to another visible target. Armor perks include faster movement, resistance to fire or incoming shots, improved healing and a shorter roll cooldown.

In the shop or armory, click a category and scroll with the wheel, or use Left and Right for categories and Up and Down for items. Select a row to preview it, then click the action below the preview or press E. The armory can upgrade any owned piece for ore. The shop sells supplies and lantern and health upgrades and pays gold for spare gear. Starting gear and equipped items stay out of the sale list.

Death restarts the current floor with the same layout and resets monsters, chests and wards. Your mounted torches and the paths they revealed stay on the map. Gold, ore, amber and tonics drop in a pack. Your gear, upgrades and quests survive. A death in a separate boss room leaves the pack outside its gate so you can retrieve it before reopening the room. Each bag has its own countdown of 90 seconds plus 1.35 seconds per step on the shortest recovery route. Follow the trail of blue sparks, find the pack icon on the map and press E to collect it. Menus pause play and timers.

## Original soundtrack

[Open Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=1) · [Compare Cinderheart](https://britterm.github.io/lanternfall/?debug=1&listen=8) · [Hear the wildfire chase](https://britterm.github.io/lanternfall/?debug=1&listen=14)

Click the game or press a key to enable browser audio. In the playtest selector, press **M** for Sound test. Click a title to play it or use Up, Down and Enter. Click the timeline to seek. Press Left or Right to compare versions at the same moment. Press Esc to return to the selector. Debug links accept `&listen=1` through `&listen=14` and `&mix=retro` or `&mix=full`.

In normal play, use **Esc → Soundtrack** to choose an edition. Your save remembers the setting. Music volume and sound effects are independent. **Light audio** defaults to on in the browser and limits overlapping effects, with one of four voices reserved for defensive cues. The browser decodes music outside the Godot game loop and streams the current track. Both editions support seeking.

* **Retro 16-bit** is available under Soundtrack. The 14 loops use 4.94 MB in total as compressed mono Ogg files. The arrangements combine layered FM synth and pulse voices with percussion and short sampled textures from the original recordings.
* **Full stereo** is the default for new players and playtest runs. Existing saves keep their selected mix. All 14 orchestral recordings are available. The browser fetches individual tracks on demand. Cinderheart's fight also loads the escape cue so the switch can happen at the explosion. If a request fails, the game continues with Retro. Switch back to Full to retry.

| Scene | Theme | Compare | Stereo |
| --- | --- | --- | --- |
| Deep Caverns | Below the Wick | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=1) | [Ogg](music/Below-the-Wick.ogg) |
| Ancient Ruins | Procession of Dust | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=2) | [Ogg](music/Procession-of-Dust.ogg) |
| The Rootbound | Under the Roots | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=3) | [Ogg](music/Under-the-Roots.ogg) |
| Ancient Castle | The Hollow Crown | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=4) | [Ogg](music/The-Hollow-Crown.ogg) |
| Dark Woods | Run Before the Dawn | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=5) | [Ogg](music/Run-Before-the-Dawn.ogg) |
| Iron Warden | Iron Liturgy | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=6) | [Ogg](music/Iron-Liturgy.ogg) |
| Briar King | Crown of Thorns | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=7) | [Ogg](music/Crown-of-Thorns.ogg) |
| Cinderheart | Pyre of Wings | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=8) | [Ogg](music/Pyre-of-Wings.ogg) |
| The Prism Maw | Splinter Jaw | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=9) | [Ogg](music/Splinter-Jaw.ogg) |
| Choir of Bones | Rattle the Crypt | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=10) | [Ogg](music/Rattle-the-Crypt.ogg) |
| Widow Bloom | Nectar and Venom | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=11) | [Ogg](music/Nectar-and-Venom.ogg) |
| The Bell Knight | Shattered Vespers | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=12) | [Ogg](music/Shattered-Vespers.ogg) |
| Pale Howler | Moonfang | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=13) | [Ogg](music/Moonfang.ogg) |
| Forest escape | Ninety Seconds to Ash | [Sound test](https://britterm.github.io/lanternfall/?debug=1&listen=14) | [Ogg](music/Ninety-Seconds-to-Ash.ogg) |

The score runs about 20½ minutes in each edition. The original instrumental music was generated with Sound, then mixed and edited for looping. The 95-second escape cue covers the entire 90-second countdown. Use `python3 tools/retro.py music/*.ogg` to render the console mixes from the checked-in tracks with NumPy, FFmpeg and libsndfile. The release was rendered from the corresponding lossless masters.

## Playtesting

[Open the selector](https://britterm.github.io/lanternfall/?debug=1) and press F1 to reopen it at any time. The selector accepts mouse clicks or arrows and Enter. Debug runs have starter supplies and scaled gear. They do not read or overwrite the normal save. Append `&seed=702195` to repeat a layout. The same seed is listed in the journal.

| Jump | URL |
| --- | --- |
| Hearth Hall | [Hall](https://britterm.github.io/lanternfall/?debug=1&level=hall) |
| Underground mazes, deepest first | [B4](https://britterm.github.io/lanternfall/?debug=1&level=1) · [B3](https://britterm.github.io/lanternfall/?debug=1&level=2) · [B2](https://britterm.github.io/lanternfall/?debug=1&level=3) · [B1](https://britterm.github.io/lanternfall/?debug=1&level=4) |
| Dark Woods | [Forest entrance](https://britterm.github.io/lanternfall/?debug=1&level=forest) |
| Guardians | [Iron Warden](https://britterm.github.io/lanternfall/?debug=1&level=1&at=boss) · [Briar King](https://britterm.github.io/lanternfall/?debug=1&level=3&at=boss) · [Cinderheart](https://britterm.github.io/lanternfall/?debug=1&level=forest&at=boss) |
| Secret tapestry | [Archive](https://britterm.github.io/lanternfall/?debug=1&level=2&at=tribute) · Press E to inspect |
| Combat practice | [Ranged parry](https://britterm.github.io/lanternfall/?debug=1&level=1&at=range) · [Thunder maul](https://britterm.github.io/lanternfall/?debug=1&level=1&at=hammer) · [Feasting monsters](https://britterm.github.io/lanternfall/?debug=1&level=4&at=dining) |
| Timed escape | [Forest fire](https://britterm.github.io/lanternfall/?debug=1&level=forest&at=fire) |

Press **1–5** in the F1 selector to enter that floor’s secret fight, **R** for ranged parry practice, **G** to try all gear or **T** to jump to the secret tapestry. For direct jumps, append one of the following options to a numbered debug level URL.

| Visit | Option |
| --- | --- |
| People | `&at=guide`, `&at=rumor`, `&at=impostor`, `&at=rescue`, `&at=cache` |
| Hidden wall or keeper | `&at=rune`, `&at=secret` |
| Equipment and combat | `&at=armory`, `&at=shop`, `&at=gates`, `&at=range`, `&at=hammer` |
| Reward and recovery screens | `&at=relic`, `&at=fallen` |
| Ruins on level 2 | `&at=key`, `&at=wall`, `&at=ante`, `&at=tribute` |
| Terrain | `&at=bridge` |
| Castle rooms on level 4 | `&at=dining`, `&at=library`, `&at=throne` |

For desktop testing use Godot's user arguments. This example opens the fire chase.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . -- --debug --level=forest --at=fire --seed=702195
```

## Project and tests

The runnable project uses the checked-in artwork. No external asset packages are required. The two bestiary sheets in `art/bestiary.png` and `art/keepers.png` are original ImageGen artwork. Godot downsamples them during import. The animator in `scripts/actors.gd` builds pixel masks at game resolution and moves the limbs, jaws, wings and weapon grips with each creature’s stance and attack. To regenerate the original sprites, rooms and pixel lettering from their drawing code, run `python3 tools/paint.py` and `python3 tools/letters.py` with Pillow installed.

The terrain, scenery behind the rooms, and living roots are painted at build time by `tools/terrain.py`, `tools/backdrop.py` and `tools/rootbound.py`. The swaying plants, drifting spores and moths in `scripts/habitat.gd` follow the game clock. The hero and enemy animations in `scripts/hero_attack.gd`, `scripts/actors.gd` and `scripts/strikes.gd` share the combat timers. The animation test steps through each weapon and creature attack from four directions.

From the project root, replace the engine path as needed. The adventure test simulates state transitions, combat, trading, saves, lighting, death, field quests, all eight boss fights and escape. It moves directly to some objectives. The route tests check generated layouts and wall boundaries. These tests do not measure human completion times. The journal timer is intended for tuning the 10–15 minute target.

```sh
engine=/Applications/Godot.app/Contents/MacOS/Godot
mkdir -p output web
touch output/.gdignore web/.gdignore
"$engine" --headless --import
"$engine" --headless --script tests/adventure.gd -- --debug
"$engine" --headless --script tests/routes.gd
"$engine" --headless --script tests/screens.gd -- --debug
"$engine" --headless --script tests/music.gd -- --debug
"$engine" --headless --fixed-fps 60 --script tests/animation.gd -- --debug
"$engine" --headless --export-release Web web/index.html
python3 tools/web_music.py web
```

Godot is distributed under the MIT license. See [Godot license and third-party notices](https://godotengine.org/license/).

## Publish an update

GitHub Pages serves the `docs/` directory on `main`. After testing a new Web export locally, copy the build with `cp web/index.* docs/` and stage both audio editions with `python3 tools/web_music.py docs`, commit the updated files and push to `main`. Keep `docs/.nojekyll` and `docs/.gdignore` in place.
