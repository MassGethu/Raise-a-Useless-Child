# Person B Completion Report — Round B Polish & Verification

## 1. Branch, Commit, and Build Summary

- **Branch:** `codex/next-round-b-polish` (`main` untouched at `96c49e2`)
- **Code Commit Tip (prior to this report):** `079199c46b81efd9370df5c078b79fc4028a6c32` (`079199c`, built on top of `c6c1b19`)
- **Clean Rojo Build:** `build/RaiseAUselessChild-round-b.rbxlx` (Rojo 7.6.1, 492 KB, ignored by Git)
- **Contract Audit:** `python3 tools/contract_audit.py` — **PASS** (`28 service calls, 5 actions, 15 codes, 20 catalog ids, 66 Luau files compiled`)
- **Parallel World Boundary:** Zero edits to `src/server/World/Park.lua` or `src/server/World/ParkAssets/`. All park-edge roads, sidewalks, and crosswalk connections are preserved, and no unverified third-party GLBs were committed or bundled.

---

## 2. Changes Delivered on `codex/next-round-b-polish`

1. **Toys Storefront Polish (`src/server/World/Toys.lua`)**
   - Added a crisp white border frame (`StoreSignFrame`) behind `StoreSign`, set `LightInfluence = 0`, and added a dark-blue text stroke on `TOYS` for high-contrast daylight legibility on the `+Z` street approach.
   - Moved the rooftop teddy bear (adding front `TeddyPaw` spheres) and stacked green/coral blocks forward (`Z = +1.35`) and higher (`Y = 16.1–18.45`) so the full rooftop landmark reads cleanly above the `TOYS` sign from street level without inflating the compact single-storey retail bay silhouette.
   - Preserved `TownPrompt` (`ObjectText = "TOYS"`, `ActionText = "Open"`, `MaxActivationDistance = 12`, `RequiresLineOfSight = false`) and `TownDestination = "items"` binding intact.

2. **Six Houses Exterior Polish (`src/server/World/HouseDetail.lua`)**
   - Repositioned `DoorHeader` from `Y = 9.9` (previously floating above `PorchCanopy` at `Y = 8.0`) to `Y = 6.75` in white trim directly capping `DoorTrimLeft` and `DoorTrimRight` under the porch canopy.
   - Raised `DormerRoof` clearance (`Y = 18.18`) and increased `DormerFace` / `DormerSide` height (`3.65`) so dormer windows stay cleanly framed without clipping through the dormer roof.
   - Verified all six pastel houses (Plots 01–06) retain charcoal shingled roofs, sealed eaves/ridges, white corner trim, recessed divided windows, front porches/steps, fences, flowerbeds, and parked cars.

3. **Plot 05 Sidewalk Obstruction Fix (`src/server/World/Polish.lua`)**
   - Moved the `ParkBench` on `SouthwestWalk` from `{-110, 27}` (blocking Plot 05's front exit path) to `{-128, 22}` on the grass beside the walk, clearing Plot 05's direct route onto `SouthwestWalk`.

---

## 3. Studio Visual Benchmarks (55° FOV)

All required visual frames were captured and inspected in Roblox Studio Edit mode from the clean Rojo build:

| Benchmark Frame | Camera Position → Target | Result |
| --- | --- | --- |
| **Toys Matched Frame** | `(4, 8, 85)` → `(22, 8, 58)` | **PASS** — Readable `TOYS` sign with white border, full rooftop teddy & blocks, recessed display windows with interior shelves, open 5.4-stud walk-in doorway with swung glass door, gold/cream striped awning, adjacent `SAFEHOME` sign readable. |
| **Plot 01 Matched Frame** | `(-110, 8, -43)` → `(-130, 6, -78)` | **PASS** — Coral pastel siding, charcoal shingles, sealed eaves, white corner trim, recessed divided windows, clean porch canopy and door header trim, fence, garden beds, parked car. |
| **All Six Homes & Plot 05 Walk** | `(-158, 34, 76)` → `(-78, 4, -30)` | **PASS** — All six pastel variants cohesive; `SouthwestWalk` in front of Plot 05 is completely clear with bench relocated to the grass edge. |
| **Aerial Overview (`main-map-reference.png` match)** | `(0, 148, 138)` → `(0, 0, -4)` | **PASS** — Four north houses, two southwest houses, School & Arcade northeast, Toys/Safehome/Cafe south high street, park boundary roads/sidewalks intact. |

---

## 4. R15 Traversal, Doorway Clearance, and Route Timing (Play Solo)

Tested in live Roblox Studio Play Solo (`WalkSpeed = 16.0`, `PathfindingService` with `AgentRadius = 2.0, AgentHeight = 5.0, AgentCanJump = false`, plus physical `Humanoid:MoveTo` walks):

- **House R15 Doorway Clearance (Plots 01–06):** **6/6 PASS**
- **Plot-to-Destination R15 Routes (6 plots × 6 destinations: Park, Toys, Safehome, Cafe, School, Arcade):** **36/36 PASS**
  - `Plot01`: Park `10.1s` | **Toys `12.6s` (202.2 studs — longest house-to-Toys route, under the ~15s target)** | Safehome `14.7s` | Cafe `16.8s` | School `12.8s` | Arcade `16.9s`
  - `Plot02`: Park `8.0s` | Toys `12.1s` | Safehome `14.5s` | Cafe `16.3s` | School `10.1s` | Arcade `14.2s`
  - `Plot03`: Park `5.9s` | Toys `10.1s` | Safehome `12.4s` | Cafe `14.2s` | School `7.7s` | Arcade `11.8s`
  - `Plot04`: Park `4.4s` | Toys `9.3s` | Safehome `11.4s` | Cafe `13.3s` | School `5.2s` | Arcade `9.3s`
  - `Plot05`: Park `8.4s` | Toys `8.7s` | Safehome `10.8s` | Cafe `12.9s` | School `13.3s` | Arcade `17.0s`
  - `Plot06`: Park `6.1s` | Toys `6.2s` | Safehome `8.2s` | Cafe `10.3s` | School `11.4s` | Arcade `14.6s`
- **Live Physical R15 Walk — Plot 05 onto `SouthwestWalk` (`-110, 27`):** **PASS** (zero obstruction)
- **Live Physical R15 Walk-In — Toys 5.4-stud Open Doorway (`(22, 65)` → `(22, 57.5)`):** **PASS**
- **`Toys.TownPrompt` Activation Check:** **PASS** (`Workspace.Neighbourhood.Shop.Toys.PromptHost.TownPromptAnchor.TownPrompt`, `Obj=TOYS`, `Act=Open`, `Dist=12`, `LOS=false`, `TownDestination=items`)

---

## 5. Mobile UI, Touch Targets, and Audio / Mute Verification (Play Solo Client)

- **Responsive Layout Reflow (`src/client/UI/Responsive.lua`):**
  - **Portrait (`390×844`):** 1-column Shop (`374×620`, `cellW=334`, `scrollH=410`, `tabW=107`), Targeting (`374×610`, `targetH=156`, `itemH=222`) — **0 overlaps / 0 clipping**
  - **Short Landscape (`667×375`):** 2-column Shop (`651×355`, `cellW=299`, `scrollH=181`, `tabW=160`), Targeting (`480×355`, `targetH=64`, `itemH=59`) — **0 overlaps / 0 clipping**
  - **Small Android Portrait (`360×640`):** 1-column Shop (`344×620`, `cellW=304`, `scrollH=410`, `tabW=97`), Targeting (`344×610`, `targetH=156`, `itemH=222`) — **0 overlaps / 0 clipping**
- **Live Touch Target Sizes (`RaiseAUselessChildUI`):**
  - Close (`X`): `44×44`
  - Shop Tabs (`Items`, `Sabotage`, `Defence`): `160×46`
  - Purchase buttons (`BUY FIRST ITEM`, `Buy`, `Need more`): `270×56`
  - HUD Controls (`SHOP` `158×48`, `SABOTAGE` `174×48`)
  - Targeting Confirm (`Pick a target`): `456×52`
  - Mute Toggle (`MuteToggle` — `Sound: on`): `140×46`
- **Audio & Mute Fallback (`src/client/UI/Audio.lua`, `Feedback/SoundPlayer.lua`):**
  - Tested all 11 SFX cues with empty `APPROVED_IDS`: **0 errors**, silent fallback confirmed.
  - `setMuted(true)` → `setMuted(false)` state transitions verified.
  - **Studio Console Output:** Zero runtime errors or warnings (`[Economy] persistence mode: volatile (Studio default)` only).

---

## 6. Pending / Owner-Controlled Items & Merge Note

1. **Approved Roblox Sound Asset IDs:** `src/client/UI/Audio.lua` (`APPROVED_IDS`) remains intentionally empty until owner-approved Roblox sound IDs are supplied; silent fallback is active and clean.
2. **Branch Merge Note (Round A + Round B):**
   - Person A's branch `codex/next-round-a-acceptance` (tip `47c2707`) holds the redesigned symmetrical central park (`Park.lua` + `ParkAssets/`), fixed Playground slide/ladder/swings/canopy, sealed `ParkStage` back tympanum, and zero-Z-fighting pavements.
   - Both branches touch `src/server/World/Polish.lua` around lines 92–104 (park trees/benches and Plot 05 bench). When merging both branches into a release candidate, keep `codex/next-round-a-acceptance`'s version of `Polish.lua` (which keeps the Plot 05 bench fix at `{-128, 22}` AND removes the 4 legacy in-park trees/benches that otherwise overlap the new symmetrical park).
3. **`main` and Published Places:** Untouched and under owner control.
