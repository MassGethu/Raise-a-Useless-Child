# Person B handoff — World, Multiplayer, UI

Prepared by Manus acting as Person B, 2026-11-29 (IST). This file is the authoritative report for Integration (Account A). It lives on branch `handoff/person-b`, which carries only handoff material under `handoff-B/`; nothing here is mapped by `default.project.json`.

## 1. Baseline, branches and tips

The owner-authorised baseline is **`b77f78929fb26b06e77a4e9868bbddcc97e7dd89`**. All three work branches started from it, and all are pushed fast-forward to `origin`. No force-push was used.

| Branch | Tip | Base | B-owned paths changed |
|---|---|---|---|
| `work/world` | `d78de924d21a39c612f4e4184b74af4fad21e439` | b77f789 | `src/server/World/Builder.lua`, `src/server/World/Props.lua` (new), `src/server/World/PropData.lua` (new), `src/server/WorldService.lua` |
| `work/multiplayer` | `79a02d378723d0356a7d5913fac954c50dfc9e2d` | b77f789 | `src/server/Multiplayer/{Config,OutcomeResolver,Runtime}.lua`, `src/server/MultiplayerService.lua` |
| `work/ui` | `f2ad4bad5680c4fa92417ca395b01a95edced988` | b77f789, then merged with `origin/main` `a080a44` (see note) | `src/client/Main.client.lua`, `src/client/UI/**` (incl. new `CompetitionPanel.lua`) |
| `handoff/person-b` | see `git log origin/handoff/person-b` | b77f789 | `handoff-B/**` only |

**Note on `work/ui` stacking.** Another session had already rebased the remote `work/ui` onto `origin/main` (`a080a44`, which is current `origin/main`). To avoid a force-push I merged rather than rewrote. As a result, `work/ui` contains A's main content as a merge parent. Against `origin/main`, the latest UI tip changes only `src/client/**`. The B-only linear history is `b77f789..c77ba7d`, and `patches/work-ui.patch` is generated from it.

## 2. Merge order and conflict recipe

Merge into `integration/final` in this order: **`work/world` → `work/multiplayer` → `work/ui`**.

A's `integration/final` (`febc507`) already contains cherry-picks of B's earlier milestones. Because of that ancestry, git reports conflicts in `Builder.lua`, `Runtime.lua` and the client files. The contents are simply the newer B versions. Resolve each conflict by taking the B branch for B-owned paths only:

```bash
git checkout integration/final
git merge --no-ff origin/work/world        || { git checkout origin/work/world -- src/server/World src/server/WorldService.lua; git commit --no-edit; }
git merge --no-ff origin/work/multiplayer  || { git checkout origin/work/multiplayer -- src/server/Multiplayer src/server/MultiplayerService.lua; git commit --no-edit; }
git merge --no-ff origin/work/ui           || { git checkout origin/work/ui -- src/client; git commit --no-edit; }
```

Result verified locally: the merged tree is `d301fa2c0ab901c8344a3f4fc3cf19a0be5b747b`. Compared with `febc507`, only these 15 B-owned files differ: `src/client/Main.client.lua`, `src/client/UI/{CompetitionPanel,Config,Controls,Fixtures,Format,Hud,Notices,Shop,Targeting,Util}.lua`, `src/server/Multiplayer/Runtime.lua` and `src/server/World/{Builder,PropData,Props}.lua`.

Alternatively, apply `handoff-B/patches/b-onto-integration-final.patch` directly onto `febc507` with `git apply --index`.

## 3. Patches (GitHub fallback)

The patches are in `handoff-B/patches/`:

- **`work-world.patch` and `work-multiplayer.patch`:** made with `git format-patch --binary --stdout b77f789..<tip>`.
- **`work-ui.patch`:** made the same way over `b77f789..c77ba7d`, the linear B-only history.
- **`b-onto-integration-final.patch`:** a tree diff from `febc507` to the scratch merge.
- **`scratch-merge-head.txt`:** the local commit the B-onto-integration patch was cut from.

## 4. Build commands

Rojo 7.6.1 is required.

```bash
rojo build default.project.json -o RAUC.rbxlx          # each work branch, and the merged tree
ROJO=/path/to/rojo handoff-B/scratch/make_scratch.sh  # scratch place with harness
```

`make_scratch.sh` creates a detached worktree from `origin/integration/final`, then merges the three `origin/work/*` tips using the recipe above. It copies `handoff-B/scratch/harness/*.lua` into the untracked `.scratch/` folder and builds `RAUC_Scratch_B.rbxlx`, with the harness at `ServerStorage.ScratchHarness`. Production source and `default.project.json` are untouched. To run the suites, open the place and use the Edit command bar:

```lua
print(require(game.ServerStorage.ScratchHarness.WorldSuite).run())
print(require(game.ServerStorage.ScratchHarness.MultiplayerSuite).run())
```

**WorldSuite** builds into a temporary root and checks:

- Plot markers and six distinct `HouseStyle`s.
- `ShopPrompt` and `CompetitionPrompt` attributes.
- Props, including the Book mesh and its primitive fallback.
- The facade `Source` attribute and collision flags.
- Six claims, with a seventh refused.
- Identity-checked release, reclaim and `placePlayer`.
- R15 `PathfindingService` routes from every spawn to the Shop, the CompetitionArea and the neighbour's yard.

**MultiplayerSuite** drives the real `Multiplayer/Runtime` with A's real `Integration/Config`. It uses contract-shaped Economy and NPC doubles, a controlled clock and a forced roll. These doubles exist only in the harness.

## 5. Verification evidence

Each check is listed with its status, the environment it ran in, and the outcome.

| Check | Status | Environment / evidence |
|---|---|---|
| Rojo build `work/world`, `work/multiplayer`, `work/ui` | PASSED | Rojo 7.6.1 CLI, macOS. All three built to `.rbxlx` without errors. |
| Branches combine with A's integration | PASSED | Local merge onto `febc507`. Only B paths differ; tree `d301fa2`. |
| Scratch recipe reproducible | PASSED | `make_scratch.sh` was re-run into a fresh worktree, reproducing the same tree `d301fa2`. Rojo build OK (393,367 bytes). |
| Studio Edit: WorldSuite | PASSED | Rebuilt scratch place; Edit command bar harness returned 67 passed / 0 failed. Donors were absent, so primitive fallbacks were exercised. |
| Studio Edit: MultiplayerSuite | PASSED | Rebuilt scratch place; Edit command bar harness returned 90 passed / 0 failed. |
| Studio Play Solo with real A services | PASSED (targeted) | Rebuilt scratch place: HUD rendered without overlap; six unique `HouseStyle` values and `CompetitionPrompt` were inspected; Shop prompt opened the catalog; Textbook purchase succeeded and showed the purchased feedback; CompetitionPrompt opened the School Showdown panel and displayed `No competition right now`. |
| Two-client Studio test | UNAVAILABLE | The Studio MCP exposes only Play Solo. A multi-client Local Server needs the owner's test environment. A's `a73f125` now accepts the negative Studio user IDs that this test would use. |
| Mobile emulation (device emulator) | UNAVAILABLE | The Studio Device Emulator cannot be driven through the MCP. By design, the client scales a 1280×720 canvas with `UIScale` (clamped 0.28–1.6, re-fit on `ViewportSize` change), switches every panel to a portrait layout, and clears the top bar by 44 px. This is unverified on an emulator. |
| DataStore / live save | UNAVAILABLE | Persistence is A's Economy, which is volatile in Studio. B code does not touch DataStores. |

### 5a. Studio runtime results

The rebuilt `RAUC_Scratch_B2.rbxlx` place was run in Play Solo. The HUD was visible and the cash/menace pills no longer overlapped the centered child card. The Shop prompt opened the catalog, the Textbook item was purchased successfully, and the UI displayed “Purchased. Your child is trying it now.” The Competition board prompt opened a centered “School Showdown” panel with “No competition right now,” confirming prompt routing and the idle-state rendering. The final Play Solo run was stopped after this capture.

Two issues found during this runtime pass were fixed before handoff: `Notices.lua` renamed its `feed` Frame field to `feedFrame` so it no longer shadowed the `Notices:feed()` method, and `Hud.lua` narrowed/repositioned the cash and menace pills with width-relative labels to remove the 1280×720 overlap.

## 6. What changed in this run

**World (`d78de92`)** builds six distinct compact homes, using `HOUSE_STYLES`:

- Gable roof.
- Flat roof with garage.
- Two-storey hip roof.
- Wide gable.
- Steep roof.
- Gable with garage.

The style varies chimney, garage, driveway, fence, tree and window placement. Each home is a `House` model with a `HouseStyle` attribute.

Plots `Plot01`–`Plot06` keep `PlotId`, `PlayerSpawn`, `ChildSpawn`, invisible `Bounds`, a `PlotSign` on a post and a donor-derived `BrickMailbox`.

ProximityPrompts carry a `UiPanel` attribute and use keyboard E, gamepad ButtonX, a touch tap, `HoldDuration` 0 and `MaxActivationDistance` 12:

- `Neighbourhood.Shop.Counter.ShopPrompt` (UiPanel = Shop).
- `Neighbourhood.CompetitionArea.EntryBoard.CompetitionPrompt` (UiPanel = Competition).

The Shop has a `Props` folder holding Book, Blender and two Benches.

A three-bay school facade stands at x = 34, facing the street. It uses SchoolFrontage donor pieces when `Workspace.TemplateDonors.SchoolFrontage_Donor` exists; otherwise it uses primitive wall, trim, glass and cornice. The facade's `Source` attribute records which was used.

**Multiplayer (`79a02d3`)**: an attempt is rejected as `INVALID_TARGET` unless the target child's `npc.getState` exists. The disruption is applied before the charge is consumed:

- If the NPC refuses the disruption, the attempt returns `UNAVAILABLE` and the charge is kept.
- If the charge fails, the disruption is cleared again.

A failed `applyBenefit` is logged as a warning. A competition winner who leaves before the grant commits is re-captured. Grant attempts are capped at `MAX_COMPETITION_GRANT_ATTEMPTS = 5`; after that the event resolves with no winner.

**UI (`f2ad4ba`, with B-only linear history through `c77ba7d`)**: `ProximityPromptService.PromptTriggered` routes on the prompt's `UiPanel` attribute to open the Shop or the new Competition panel. The panel shows the phase, the competition type and a `GetServerTimeNow` countdown. Its results card is modelled on SchoolUI `RoundResultsGui`: a black panel at 0.5 transparency showing "Victory!" or the type label, plus a winner line, for 6 s. It closes on ButtonB or Escape.

This work also fixes a bug: the HUD and notices were labelling competitions with the opaque `eventId`. They now use `typeId`, and the fixtures were updated to match. The final runtime pass additionally includes the `feedFrame` shadowing fix and HUD overlap fix described in section 5a.

## 7. Asset inventory and provenance

All assets come from the owner's place, `Workspace.TemplateDonors`. No assets were uploaded, and no place was published.

**SuburbanStudy_Donor** (package `108421953981709`) was read via the Studio MCP. Its geometry was exported to `handoff-B/donor-export/suburban_study_props.json` and reproduced in `src/server/World/PropData.lua`. That makes the props source-reproducible without the donor folder.

| Prop | Donor size | Reproduction |
|---|---|---|
| Book | 1.2×0.6×1.6 | Part plus SpecialMesh FileMesh `rbxassetid://1136139`, texture `rbxassetid://4639675`. The fallback is a plain brick (`Props.create("Book", {primitive=true})`). |
| Blender | 1.25×2.3×1.4 | Donor Unions reproduced as same-size Parts. ClickDetector, Sound and values were dropped. |
| Bench | 3.2×1.4×1.6 | Parts. The Seat and Weld were dropped, so the bench is decorative. |
| BrickMailbox | 2.8×5.3×2.3 | Parts plus BlockMesh. Unions became Parts; ClickDetectors and SurfaceGuis were dropped. |
| Bookshelf | 17.2×8.8×3 | Available through `Props.create`. It is not placed, because at that size it blocks the Plot05 path. |

**SchoolFrontage_Donor** (package `70444907477046`) supplies three pieces, cloned at runtime only when present:

- `Bldg_A_Bot_7.5_Wall_a` (1.4×15×7.5): wall mesh 11109719045, top trim 11088983523.
- `Bldg_A_Top_7.5_Window_a` (1.8×45×7.5): scaled 15/45, with wall 12492627577, trim 12492627575, glass 11088990403 and panes 12492627574.
- `Bldg_A_Cap_7.5_Straight_a` (2.13×2.5×7.58): mesh 11204096925.

PackageLinks and scripts are stripped from the clones. Without the donor, the facade uses primitives.

**SchoolUI_Donor** (package `111935698913817`): `RoundResultsGui` set the style of the competition results card, which is rebuilt in code. `HUDGui` and `PickABlasterGui` informed the HUD and shop layout. No GUI instances are cloned at runtime.

Optional donors (City Props, Modern City Materials, Community Academy Kit, Kenney kits) were **not used**.

### Paths for A (Book and Blender)

- **Factory:** `ServerScriptService.GameServer.World.Props`. Call `Props.create("Book" | "Blender", {primitive?: boolean, anchored?: boolean})`; it returns a Model with PrimaryPart `PropRoot` and the attributes `PropSource` and `PropFallback`. Call `Props.place(name, parent, cframeAtBottom)` to place one by its base.
- **Display copies:** `Workspace.Neighbourhood.Shop.Props.Book` and `Workspace.Neighbourhood.Shop.Props.Blender`.
- **Fallback:** `{primitive = true}` returns the same-size brick geometry with no mesh asset.

## 8. Config proposals

No Integration Config change is required. A's current `Config.multiplayer` (attackRange 12, cooldowns 15/20, starter 30, maxDisruption 8, pair 2 per 120 s, menace 5) passes `Multiplayer/Config.validate`. `Config.test.shortCompetitions = true` gives the 60 s / 10 s scratch timings.

**Owner place note.** `Builder` reuses and validates an existing `Workspace.Neighbourhood`. The owner place still contains an older build, so the new homes, prompts, props and facade will only appear after that old `Workspace.Neighbourhood` is deleted, or in a fresh place. An optional future flag `world.rebuildNeighbourhood` (default `false`, v1-compatible) could automate this. It is not needed for v1.

## 9. Resolved and open items

- **Resolved by A.** I had reported that Transport rejected the negative Studio user IDs. A's `a73f125` ("fix(transport): accept signed user IDs") fixes it.
- **Open.** Two-client, mobile-emulator and DataStore checks need the owner's environment (see section 5).

## 10. Credits and cuts

The run stayed within the 8,000-credit planning allocation. Cuts:

- The Bookshelf is not placed in the world.
- The donor ClickDetectors and Sounds were not ported.
- No optional donors were used.
