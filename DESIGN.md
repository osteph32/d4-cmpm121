# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

Cargo Train is a snake like game set in a nighttime freight yard. 
The player guides a locomotive while collecting cargo crates. Every crate 
adds one carriage and one point for each pickup. Our board size is 
24 × 24. The presentation uses simple train models, a deep blue background, 
as well as a warm amber lighting. Playing should feel calm  at first 
and increasingly tense as the train grows longer.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
| Systems | Replays | A run records the level and steering inputs. Playing it back creates the same cargo placement, final train length, and the game over state.  |
| _item_ | _group_ | _what you will be able to show_ |

### Step 4: Replay and Recording System
The replay system records the level, grid size, random seed,
and steering inputs in order by simulation tick. The replay creates a fresh
session and supplies the recorded inputs at the same ticks. Live steering
is disabled during the replays.

Controls:
- R after a crash: replay the current run.
- Enter after a crash or replay: start a new run.
- S after a crash: save the completed run. This replaces the previous save.
- L before starting or after a crash: load and play the saved run.

### Step 5 Plan:
-

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `track` or `tunnel` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| _word_ | _meaning_ | _where_ |

## Where things live

_Where do the rules live, where does drawing happen, and how does an event get from
one to the other in your project?_

## Adding a tile kind

_The steps a teammate would follow, naming your actual files._

## Patterns, and what they bought us

_Each pattern you used on purpose, where it is, and what it made easier (or harder).
Where a SOLID principle explains why it helped (for example, open/closed: a new tile
kind or powerup is added, not edited in), say which one._

## One idea we carried over

_Pick one idea you used earlier this quarter in TypeScript (for example a Command queue,
a core kept apart from the framework, data-driven content, or a boundary gate) and
describe its transfer at three levels:_

- _**The problem:** what goes wrong without it, in any engine or language._
- _**The practice:** what we do about it, the same here as in our TypeScript Demos._
- _**The mechanism:** how Godot, GDScript, or Blender does it, and what changed from
  TypeScript (what got easier, what got harder, what we had to give up)._

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| Blender exports Principled BSDF emission to glTF; "If any component of emissiveFactor is greater than 1.0, the `KHR_materials_emissive_strength` extension will be used." | [Blender 5.2 glTF 2.0 manual, Materials → Emissive](https://docs.blender.org/manual/en/5.2/addons/import_export/scene_gltf2.html#emissive) | Set Headlamp 4, MarkerLamp 3.5, LitWindow 1.2 in `tools/build_art.py`; `deno task art` wrote those strengths into `art/dragon_kit.glb`, and `deno task kit` showed the lamps glowing in game. |
