# Hidden Ones: The Lamplight Ledger

Godot 4.8 game **Hidden Ones G12 — The Lamplight Ledger**, a narrative merge mystery for iOS (iPhone/iPad): six chapters, 24 ledger orders, four characters and two endings.

Brackwater, 1926. Apprentice ledger-keeper Wren Alder receives a letter from her missing mentor, lamp-keeper Tobias Meeks. As she merges paper scraps, bent pins and candle stubs into the tools the ledger demands, the harbor's official record of the sunken *Aurora* begins to contradict itself — and every person who remembers that night has something to hide.

## Run locally

Requires Godot 4.8 (standard build). Open the folder in Godot or run headless:

```bash
godot --headless --path . --import
godot --headless --path . -s res://tests/test_rules.gd
godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
```

Screenshots (needs Xvfb on Linux):

```bash
xvfb-run -a -s "-screen 0 720x1280x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
LAMPLIGHT_SHOT_DIR=$PWD/shots-tall xvfb-run -a -s "-screen 0 1320x2868x24" godot --path . --resolution 1320x2868 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
LAMPLIGHT_SHOT_DIR=$PWD/shots-ipad xvfb-run -a -s "-screen 0 2100x2800x24" godot --path . --resolution 2064x2752 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
python3 tools/make_store_shots.py shots-tall shots-ipad store
```

## How to play

- Tap one of the three sources — **MAIL BAG** (letters), **KEY TIN** (keys) or **LAMP CRATE** (lights) — to place a tier-one piece on the 5×6 board. Every third tap from the same source produces a tier-two piece.
- Tap two matching pieces, or drag one onto another, to merge them up the chain. Each chain has six tiers: Paper Scrap → Folded Note → Sealed Letter → Wax Packet → Registered Dispatch → Signed Confession; Bent Pin → Rusted Key → Brass Key → Skeleton Key → Harbormaster's Key → Lighthouse Key; Candle Stub → Oil Lamp → Glass Prism → Fog Lantern → Harbor Beacon → Dawn Lens.
- The order card above the board shows what the ledger asks for. When every requirement is met, press **DELIVER** to advance the story. Orders are never timed.
- **HINT** highlights a legal pair for free. Every state change is saved immediately; **CONTINUE** returns to your exact board and chapter.
- Six chapters of four orders lead to the final ledger and a choice between two endings. **READ AGAIN** starts a fresh run, and **CHARACTERS** lets you revisit the four-person cast.

## Project layout

- `scripts/data.gd` — content and tuning: six chapters, 24 orders, four characters, three six-tier merge chains, two endings.
- `scripts/ledger_state.gd` — deterministic pure state: source taps, spawn, merge, order progress, delivery, chapter advance, ending, serialization and sanitising.
- `scripts/meta_state.gd` — JSON v1 save: comfort settings, insight, chapter/ending progress, how-to flag and seen-character list.
- `scripts/board_view.gd` — procedural 5×6 board, 18 illustrated pieces, selection/hint feedback and touch drag-to-merge.
- `scripts/scene_view.gd` — procedural chapter backdrops and paper-craft portraits for Wren, Sable, Toby and Silas.
- `scripts/backdrop_view.gd` / `scripts/crest_view.gd` — animated night harbor backdrop and title crest.
- `scripts/main.gd` — title, game, dialogue, orders, characters, settings, chapter-complete and ending overlays, audio and input.
- `tests/test_rules.gd` — 1,216 rule checks.
- `tests/test_playthrough.gd` — 405 checks driving the real Main scene through both endings.
- `tools/gen_assets.py` / `tools/make_store_shots.py` — icon/audio generation and App Store screenshot composition.

## Business shape

English only, iPhone/iPad, iOS 16+. One-time purchase at $3.99 planned; no ads, in-app purchases, subscriptions, accounts or network. App Store availability excludes mainland China while keeping Hong Kong, Macao, Taiwan and the rest of the world. Progress stays on-device.
