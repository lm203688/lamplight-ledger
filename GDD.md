# Hidden Ones: The Lamplight Ledger (G12) — GDD

**One-liner:** A narrative merge mystery in six chapters. An apprentice ledger-keeper rebuilds a drowned harbor's official record piece by piece while four people with something to hide decide what the truth is worth.

**Platform & business:** Godot 4.8 (GL Compatibility) → iOS 16+, iPhone/iPad, English only, $3.99 planned one-time purchase, no ads/IAP/accounts, offline, mainland China excluded from supply.

## Pillars

1. **A proven comfort loop with a page-turner spine.** Merge-2 on a compact 30-slot board, three seeded sources and no energy or timers — the structure that made Merge Mansion and Gossip Harbor sticky — rebuilt as a complete premium story rather than a free-to-play funnel.
2. **Story is the reward.** Every delivered order is a scene beat: a line of dialogue, a new clue, a chapter backdrop or a shift in who is telling the truth. No interstitial ads, no currency shop, no waiting.
3. **Small cast, real secrets.** Wren Alder (apprentice ledger-keeper), Sable Quinn (the harbormaster's daughter who helps and withholds), Tobias "Toby" Meeks (the missing lamp-keeper) and Silas Quinn (harbormaster of Brackwater) carry the whole mystery through chapter-start and order-end dialogue.
4. **Touch-first clarity.** Tap-to-select then tap-to-merge, plus drag-to-merge. Legal pairs glow on demand for free. All art is drawn procedurally in-engine: paper-craft portraits, night-harbor backdrops, brass and wax piece icons.

## Core loop

- Tap a source to spawn the chain's tier-1 piece on a random empty cell. Every third tap from that source spawns tier-2 instead (`BONUS_EVERY = 3`).
- Tap two pieces of the same chain and tier (or drag one onto the other) to merge them into `tier + 1`, up to tier 6, scoring insight.
- The current order lists 1–2 required chain/tier pairs. When all are present, DELIVER consumes them, advances the story and saves.
- Four orders per chapter; six chapters; the final order opens the ending choice between PUBLISH THE LEDGER and SEAL THE LEDGER.
- Free HINT finds a legal matching pair. There is no timer, move limit or fail state; a full board can always be relieved by merging or delivering.

## Content

### Merge chains (6 tiers each)

| Chain | Source | T1 | T2 | T3 | T4 | T5 | T6 |
|---|---|---|---|---|---|---|---|
| Letters | MAIL BAG | Paper Scrap | Folded Note | Sealed Letter | Wax Packet | Registered Dispatch | Signed Confession |
| Keys | KEY TIN | Bent Pin | Rusted Key | Brass Key | Skeleton Key | Harbormaster's Key | Lighthouse Key |
| Lights | LAMP CRATE | Candle Stub | Oil Lamp | Glass Prism | Fog Lantern | Harbor Beacon | Dawn Lens |

### Chapters and orders

| Chapter | Title | Orders |
|---|---|---|
| I | The Unmailed Letter | A Note Under the Door · The Drawer Sticks · Light for the Ledger · The Sealed Confession |
| II | Salt in the Ink | Trace the Groove · The Brass Lock · Stain the Page · Two Copies, One Lie |
| III | The Night Ferry | A Keeper's Pin · Cross the Water · Glass Against Fog · The Skeleton Key |
| IV | What the Tide Kept | Read the Waterline · Cave Door · The Wax Packet · A Lantern for the Mouth |
| V | The Harbormaster's Seal | The Dated Copy · Officer's Key · Lamp on the Record · Signed Under Witness |
| VI | The Last Lamp | Gather the Witnesses · Unlock the Lamp Room · The Last Signature · Dawn on Brackwater |

### Characters

- **Wren Alder** — apprentice ledger-keeper; searches for Toby and keeps the record honest.
- **Sable Quinn** — the harbormaster's daughter; knows more about the *Aurora* than she says.
- **Tobias "Toby" Meeks** — missing lamp-keeper; hid the survivors and wrote the real ledger.
- **Silas Quinn** — harbormaster; forged the wreck record to keep the harbor calm and his seat safe.

### Endings

- **PUBLISH THE LEDGER** — Wren reads the truth on the harbor steps; the town must reckon with what was done in its name.
- **SEAL THE LEDGER** — Wren returns the pages to the families and keeps the public record closed, choosing mercy over spectacle.

## State and persistence

- Pure rules in `ledger_state.gd`: `tap_source`, `try_merge`, `is_order_ready`, `deliver_order`, `start_chapter`, `set_ending`, `to_dict`/`load_dict`. Corrupt or impossible saves are sanitised on load.
- `meta_state.gd` stores settings (sound, reduce motion, high contrast, large text), ending flags, seen characters, insight and progress in `user://lamplight_save.json`; capture/test runs use separate files so real saves are never touched.
- Two endings are recorded in meta so the title can offer READ AGAIN; starting a new run resets the board while keeping unlocked meta.

## Presentation

- 360×640 logical portrait canvas with `canvas_items` stretch and expand aspect; 5×6 board; chapter header, scene panel, order card, board, info line, three source buttons and footer.
- Procedural scenes per chapter (`office`, `shore`, `cave`, `storm`, `dawn`) with animated harbor backdrop, plus mood-aware portraits for all four characters.
- Dialogue overlay at chapter start and after key deliveries; auto-advance via tap; labels hide cleanly when dialogue ends.
- Eight generated WAV cues: harbor drone, paper, merge, stamp, turn, click, chime, seal. Comfort settings apply immediately and persist.

## Monetisation & scope

Premium buy-to-play at $3.99 (planned) with no ads, IAP, subscriptions, accounts, cloud or network. No external art or audio licences beyond bundled DejaVu fonts. Full 24-order campaign and both endings are playable offline at launch.
