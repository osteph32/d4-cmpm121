# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

Cargo Train is a snake like game set in a nighttime freight yard.
The player guides a locomotive while collecting cargo crates. Every crate
adds one carriage and one point for each pickup. Our board size is
28 × 28. The presentation uses simple train models, a deep blue background,
as well as a warm amber lighting. Playing should feel calm at first
and increasingly tense as the train grows longer.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item               | Group   | Done when (in your words)                                                                                                                   |
| ------------------ | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| Systems            | Replays | A run records the level and steering inputs. Playing it back creates the same cargo placement, final train length, and the game over state. |
| Procedural terrain | Content | Any seed yields a yard where every open tile is reachable from the spawn.                                                                   |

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

### Step 5: Procedural Terrain

`Board.seeded()` builds the yard from a seed: tunnels ring the edges, the
interior is track with random stations and scattered tunnels, and a flood fill
from the spawn turns unreachable open tiles into tunnel. The same seed always
makes the same yard; `tests/board_test.gd` checks determinism, a clear spawn,
and full reachability.

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word       | Meaning                                                                               | In code                                        |
| ---------- | ------------------------------------------------------------------------------------- | ---------------------------------------------- |
| cell       | one square of the grid                                                                | `Vector2i`                                     |
| session    | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd`                 |
| tick       | one step of the rules; the dragon moves one cell                                      | `Session.tick()`, `Dragon.tick()`              |
| tile kind  | what a cell is made of, such as `track` or `tunnel`                                   | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece      | one model in the kit: head, straight, turn, tail                                      | `Kit.Piece`, `PIECES` in `tools/build_art.py`  |
| cargo      | the thing to collect; one pickup = one point and one carriage                         | `Session`, `ITEMS` in `tools/build_art.py`     |
| TripReplay | one run's record: seed, level id, turns per tick                                      | `TripReplay` in `core/trip_replay.gd`          |
| level_id   | names which terrain recipe made the yard                                              | `TripReplay.level_id`                          |
| playing    | a replay is driving the session; live input ignored                                   | `TripReplay.playing`                           |

## Where things live

Rules in `core/`, drawing in `app/` (nothing in `core/` extends a Node,
enforced by `deno task boundary`).

- `core/session.gd`: one run — owns the board and dragon, ticks them, places
  cargo with a seeded RNG, keeps the score.
- `core/dragon.gd` and `core/board.gd`: movement (heading, turn queue) and the
  tile vocabulary plus terrain generators (`Board.TILES`, `Board.seeded()`).
- `core/trip_replay.gd`: `TripReplay` wraps a session, records/plays back turns.
- `app/main.gd`: the engine adapter — clock, keys, redraws. `app/stage.gd`:
  sky, light, fog, one instanced mesh per tile kind.

Event flow: `Session` emits `cargo_collected` and `crashed`; `app/main.gd`
connects to them in `_ready()`. Rules never call the screen; the screen listens.

## Adding a tile kind

1. Add a row to `Board.TILES` in `core/board.gd` with its `solid` meaning.
2. Add a builder (start from `build_track`) and one `TILES` line in
   `tools/build_art.py`.
3. Run `deno task art`.

Done: `app/stage.gd` renders any tile kind with a mesh of the same name.

## Patterns

- **Type Object** (`Board.TILES`): a tile kind is a data row, not an `if`
  branch — a new kind is added, not edited in (open/closed).
- **Command** (turn queue in `core/dragon.gd`, recorded per tick in
  `core/trip_replay.gd`): a turn is a value we can replay and save as JSON, so
  replays and save/load are one representation, not separate features.
- **Flyweight** (shared meshes in `app/main.gd`; MultiMesh per tile kind in
  `app/stage.gd`): a 28 × 28 yard and a long train cost a few draw setups, not
  one mesh per cell.
- **Registry** (`PIECES`/`TILES`/`ITEMS` in `tools/build_art.py`): adding a
  piece or tile is one function plus one line.

## One idea we carried over

The `core/` kept apart from the framework, from D3.

- **The problem:** rules that touch the framework can't be tested without the
  engine, and replays can't reconstruct a run.
- **The practice:** rules in a folder that never names the framework, pulled in
  through one entry point (`../core/mod.ts` in D3, `Session` here), gated by CI
  (`deno task boundary` both places — D3 checks imports; here
  `scripts/check-boundary.ts` flags `Node`, `Input`, `$`-paths, and requires
  `extends RefCounted`).
- **The mechanism:** in Godot the check is one `extends` read per file. What got harder: Godot signals are engine features,
  so events cross the boundary as plain signals on a `RefCounted` rather than
  D3's `GameEvent` values from `apply(state, command)`. D3's replay test (same
  seed and commands played twice) is the same guarantee our golden replay
  fixture checks.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim                                                                                                                                                                     | Source (link)                                                                                                                              | How we checked it                                                                                                                                                                             |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Blender exports Principled BSDF emission to glTF; "If any component of emissiveFactor is greater than 1.0, the `KHR_materials_emissive_strength` extension will be used." | [Blender 5.2 glTF 2.0 manual, Materials → Emissive](https://docs.blender.org/manual/en/5.2/addons/import_export/scene_gltf2.html#emissive) | Set Headlamp 4, MarkerLamp 3.5, LitWindow 1.2 in `tools/build_art.py`; `deno task art` wrote those strengths into `art/dragon_kit.glb`, and `deno task kit` showed the lamps glowing in game. |
