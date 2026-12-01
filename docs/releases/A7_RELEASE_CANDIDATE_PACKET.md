# A7 Release Candidate Evidence Packet — Raise a Useless Child

## 1. Executive Summary & Metadata

- **Workstream**: A7 — Verification Engineering & Release Candidate Packet (`A7-release-tests`)
- **Owner-released baseline commit**: `b77f78929fb26b06e77a4e9868bbddcc97e7dd89` (`main`: *Establish Roblox setup baseline and workstream contracts*)
- **Independent A7 branch**: `codex/manus-a7` (checked-in Integration-owned validation tooling under `tools/a7/` and this release packet under `docs/releases/`; zero mocks, fake balances, or test fixtures inside `src/`)
- **Tool versions observed (macOS)**:
  - `rojo`: `Rojo 7.6.1`
  - `luau`: standalone CLI (`_VERSION == "Luau"`, binary SHA-256 `ffa8a983eca03a7d6bb44259ad20c60fee7cb071eec88663e06274f8cc8f88df`)
  - `python3`: `Python 3.14.7`
  - `git`: `git version 2.55.0`
- **Overall release readiness**: **NOT READY FOR PUBLISH** (headless server/integration contract suites pass cleanly, but **3 concrete release blockers** and **4 unavailable live-engine gates** remain before owner merge/publish).

---

## 2. Branch Tips & File Ownership Audit

All branches descend from baseline `b77f78929fb26b06e77a4e9868bbddcc97e7dd89` (or `7cbbbaf` containing `b77f789` on Person B's side).

| Role | Branch | Full Commit Hash | Scope & Notes |
|---|---|---|---|
| Baseline | `main` | `b77f78929fb26b06e77a4e9868bbddcc97e7dd89` | Docs + empty Rojo skeleton |
| A1 Integration | `codex/manus-a1` | `2e24ac522e6398f496a700764f13dc2933e1bac4` | `Main.server.lua`, `Integration/Lifecycle.lua`, `Integration/Transport.lua`, `Integration/Config.lua`, `shared/Catalog.lua` |
| A2 NPC Core | `codex/manus-a2` | `fc54fa9e5d12dc9b126f7b7b6ace053932550578` | `NPCService.lua`, `NPC/{Activities,Config,Controller,Reactions,Rig,StateMachine}.lua` |
| A3 NPC Visuals | `codex/manus-a3` | `2d04191f93aa8962d9d8d9fc60f8cbb3f040e423` *(initial audit at `ca7909b937c67723cf01341fd314c0142cd5c938`; re-verified at `2d04191`)* | `NPC/ItemEffects/*` (10 interruptible child activity effects, file-disjoint with A2) |
| A4 Economy | `codex/manus-a4` | `1e640172d9f750bb539b9073de07b2cc8c3d46ba` | `EconomyService.lua`, `Economy/{Catalog,Config,Schema,Store}.lua` |
| A5 Persistence | `codex/manus-a5` | `8d2ff3022fb6407ac33e235e4b33689dacde2181` | `EconomyService.lua`, `Economy/{Catalog,Config,Schema,Store}.lua` *(overlaps A4; see Section 4)* |
| A6 Tuning/Catalog | `codex/manus-a6` | `5215db3a85cd8fbad6d317a15fd5651e1ef9fa62` | Descends from A1; updates `Integration/Config.lua` and `shared/Catalog.lua` cleanly |
| B World | `origin/work/world` | `d78de924d21a39c612f4e4184b74af4fad21e439` | `WorldService.lua`, `World/{Builder,PropData,Props}.lua` |
| B Multiplayer | `origin/work/multiplayer` | `79a02d378723d0356a7d5913fac954c50dfc9e2d` | `MultiplayerService.lua`, `Multiplayer/{Config,OutcomeResolver,Runtime}.lua` |
| B UI | `origin/work/ui` | `f2ad4bad5680c4fa92417ca395b01a95edced988` | `client/Main.client.lua`, `client/UI/*.lua` *(fixes `Util.button` & `Notices.feedFrame`, but still maps `Fixtures.lua`)* |
| Historical Main | `origin/main` | `a080a44e94058b280cabfde378dbd38ab68f8e9b` | Earlier merged snapshot (do not confuse with baseline `b77f789`) |

---

## 3. Verification Matrix (10 Parallel Subagents + Lead Re-verification)

| # | Assignment | Status | Pass | Fail | Unavail | Key Observed Outcome & Stub Dependencies |
|---|---|---|---:|---:|---:|---|
| 01 | Build Smoke | **FAIL** *(gate)* | 16 | 4 | 4 | All 3 Rojo builds exit 0 (baseline 0, A-only 34, full 58 scripts; 0 XML mismatches; 0 park GLBs). Gate failures: baseline/A-only expected missing services, full `UI/Fixtures` exclusion FAIL, A4/A5 overlap. |
| 02 | NPC Assertions | **PARTIAL** | 92 | 0 | 2 | **92/92 PASS** on A2 (`fc54fa9`) + A3 (`ca7909b`) + A6 (`5215db3`), **re-verified 92/92 PASS** on latest A3 (`2d04191`). All 10 items, 10 ItemEffects, 5 disruptions (8s cap), 5 benefits, 4 rotated yaw bounds, remove/late-call safety. Stubs: Luau Instance/Motor6D/CFrame/Vector3 shim. |
| 03 | Economy Assertions | **FAIL** *(A5 gap)* | 313 | 1 | 2 | A4: **157/157 PASS**. A5: **156/157 PASS, 1 FAIL** (A5 withholds +5 passive Cash when `deps.npc.getState` has no `activityId`; A4 pays unconditionally per v1 contract). All starter/purchase/charge/defence/grant-replay/fractional-stat checks pass. Stubs: virtual clock & mock DataStore. |
| 04 | Lifecycle Assertions | **PARTIAL** | 23 | 0 | 2 | **23/23 PASS** on A1 `Lifecycle.lua` + real `origin/work/world` `WorldService.lua`. 6 claims (`Plot01`..`Plot06`), 7th rejection+rollback, join order & reverse rollback, delayed-parenting respawn, leave order, plot reuse, stale session fencing. Stubs: Players/Economy/NPC/Multiplayer doubles. |
| 05 | Multiplayer Assertions | **PASS** *(headless)* | 40 | 0 | 0* | **40/40 PASS** on real `origin/work/multiplayer` (`79a02d3`) + A6 Config/Catalog. All 5 sabotages, 15s/20s/30s cooldowns, 12-stud range, all 3 defences (`shield` clears disruption), 10 forced minor/major benefit cases (+2/+6, 0 Menace), rolling 2-per-120s pair cap (`TARGET_LIMIT`). (*Studio/2-client/mobile/live save noted outside headless count.) |
| 06 | Competition Assertions | **PARTIAL** | 160 | 0 | 4 | **160/160 PASS** on real `origin/work/multiplayer` + real A5 `EconomyService` + A6 Config. `maths_exam` & `gaming_tournament`, `idle -> announced (10s) -> resolved -> idle`, lowest-userId tie-break, prep disconnect, `competition:<eventId>:<userId>` dedup, bounded 5-retry transient failure handling. |
| 07 | Transport Regression | **PARTIAL** | 122 | 0 | 1 | **122/122 PASS** on real A1 `Transport.lua` + A6 Config/Catalog. All 15 stable error codes, malformed payloads, >64 char `requestId`, extra-field rejection on all 5 actions, signed/negative test userIds, pre-ready `Sync`, dedup, rate limit (20 burst / 10/s), 198/198 exactly-once `ActionResult`, monotonic `StateUpdate` revisions. |
| 08 | Two-Client Evidence | **PARTIAL** | 30 | 0 | 4 | **30/30 PASS** deterministic headless vertical slice using real A1/A6/A2/A3/A5 + real B World & Multiplayer: 2 clients join plots 1 & 2, Sync, passive Cash 100→105, Client 1 buys `textbook` (105→55, `book_eating` + A3 prop/Motor6D advance), `suspicious_candy` sabotage (+5 Menace once, dual Notice, replay `DUPLICATE`, recovery after 8s). Confirmed `origin/work/ui` fixes `Util.button` & `Notices.feedFrame`. Live Studio 2-client UNAVAILABLE. |
| 09 | Mobile & Save Evidence | **FAIL** *(mobile)* | 82 | 28 | 2 | **66/66 PASS** headless durable saves on A5 (`RaiseAUselessChild_v1`, `user:<userId>`, `schemaVersion=1`, failed-load no-write, incompatible-schema refusal, foreign lease fencing, `BindToClose`, Studio volatile default). **Mobile static audit: 16 PASS / 28 FAIL** (26 rendered touch-target checks `<44px`, 320px canvas overflow by 19.2px/edge, portrait HUD guide/banner 88×64 overlap). |
| 10 | Release Packet & Merges | **PARTIAL** | 51 | 4 | 6 | 91 isolated `git merge-tree` trials (63 clean, 15 conflicted), exact merge order, `EconomyService.resolved.lua` reconciliation proposal, zero park GLBs, and drift detection for `codex/manus-a3` (subsequently re-verified at `2d04191`). |

---

## 4. Recommended Merge Order & Conflict Resolution

Validated via 91 isolated `git merge-tree` trials from baseline `b77f78929fb26b06e77a4e9868bbddcc97e7dd89`:

1. **`codex/manus-a1`** (`2e24ac5`) — Integration core (`Main.server.lua`, `Lifecycle.lua`, `Transport.lua`)
2. **`codex/manus-a6`** (`5215db3`) — Fast-forwards cleanly over A1 (`Config.lua`, `Catalog.lua`)
3. **`codex/manus-a2`** (`fc54fa9`) — NPC core (0 conflicts)
4. **`codex/manus-a3`** (`2d04191`) — NPC `ItemEffects/` (file-disjoint with A2, 0 conflicts)
5. **`codex/manus-a4`** (`1e64017`) + **`codex/manus-a5`** (`8d2ff30`) — **Requires owner-approved reconciliation**:
   - `Schema.lua` is identical.
   - `EconomyService.lua` conflicts in 2 hunks; `Catalog.lua`, `Config.lua`, `Store.lua` overlap.
   - **Recommended reconciliation**: take A5's lease fencing, revision-aware autosave, atomic leave finalization, and strict session-object identity; preserve A4's unconditional passive-income eligibility for ready sessions (so v1 contract +5 Cash/5s holds even if NPC state is temporarily unavailable) and A4's strict invalid-price rejection in `Economy/Catalog.lua`.
6. **`origin/work/world`** (`d78de92`) — World service & neighbourhood
7. **`origin/work/multiplayer`** (`79a02d3`) — Multiplayer & competitions
8. **`origin/work/ui`** (`f2ad4ba`) — Client UI (**keep A6's `src/server/Integration/Config.lua` and `src/shared/Catalog.lua`**, and **remove/exclude `src/client/UI/Fixtures.lua` + its static require in `Net.lua`** before release)
9. **`codex/manus-a7`** — Checked-in Integration validation tooling (`tools/a7/`) and release packet (`docs/releases/`)

---

## 5. Release Blockers, Known Gaps & Compatibility Proposals

### Hard Release Blockers (Must Fix Before Publish)
1. **UI Fixture Exclusion (`origin/work/ui`)**: `src/client/UI/Fixtures.lua` is compiled into the place and statically required by `src/client/UI/Net.lua` as a missing-remotes fake-wallet fallback. Person B must remove/gate `Fixtures.lua` out of production `src/client/UI/` so `tools/a7/verify_place.py` passes `fixture_exclusion: PASS`.
2. **Economy A4/A5 Reconciliation**: Owner must resolve the 2 `EconomyService.lua` conflict hunks and decide whether passive income requires an active NPC `activityId` (A5) or pays any ready session (A4 / v1 contract).
3. **Mobile Touch Targets & Portrait Layout (`origin/work/ui`)**: 26 rendered touch-target checks fall below 44×44px at 393×852 / 320×568 / 844×390 (e.g., shop close 19.65px, purchase 17.19px, sabotage confirm 22.11px), 320px width overflows by 19.2px/edge due to `ScaleMin = 0.28`, and portrait HUD guide + competition banner overlap by 88×64 design units.

### Compatibility Proposals (No Contract Break)
- **`suspicious_candy` BuyCharge**: Currently returns `UNAVAILABLE` (free/infinite) and UI disables the Buy button, which aligns cleanly. Keep as-is unless owner wants a no-op `OK`.
- **Park GLB Assets**: Verified **0 `.glb`/`.gltf` files** and **0 park GLB imports** in all source trees and built `.rbxlx` files. All NPC rigs/props and world structures use Roblox-native primitives.

### Unavailable Live-Engine Gates (Owner Studio Checklist)
1. **Studio Two-Client Replication (`Test -> 2 Clients`)**: Verify plot claiming, textbook purchase + replicated child animation, starter sabotage + dual notices + recovery, and competition announcement/resolution on live server + 2 clients.
2. **Studio Six-Client Run**: Verify 6 concurrent claims (`Plot01`..`Plot06`), leave/rejoin plot reuse, and zero orphaned NPCs or effects.
3. **Studio Mobile Device Emulator**: Re-verify touch targets, safe area (`DeviceSafeInsets`), and portrait/landscape layouts after Person B fixes the 28 static mobile findings.
4. **Live Durable DataStore (`RaiseAUselessChild_v1`)**: In an owner-authorized published test place with `persistence.mode = "durable"`, matching `persistence.testPlaceId == game.PlaceId`, and `test.allowDurableSaves = true`, verify retained progress across rejoin, failed-load write protection, and stale-save rejection.

---

## 6. Reproducible Build & Gate Commands

```bash
# Build place from any Rojo project root
rojo build default.project.json -o build/RaiseAUselessChild.rbxlx

# Run Integration-owned release gate (Rojo build + XML mapping + fixture/GLB exclusion + mobile static audit)
python3 tools/a7/check_release_gate.py . --place-out build/RaiseAUselessChild.rbxlx

# Standalone place mapping verification
python3 tools/a7/verify_place.py . build/RaiseAUselessChild.rbxlx
```

---

## 7. Live Roblox Studio Play Solo Evidence (Executed via `roblox-mcp`)

- **Test place**: `A7-run/RaiseAUselessChild-A7-Studio-Test.rbxlx` (scratch/test-only composed build using latest tips including `codex/manus-a3` at `2d04191f93aa8962d9d8d9fc60f8cbb3f040e423`; SHA-256 `7c0a7eb4410ea3644b754c078be1c4bcd9774fabe34568c19e3eba822e897250`)
- **Studio environment**: Roblox Studio on macOS, Play Solo (`Edit` + live `Server` + live `Client` DataModels), volatile Studio default (`[Economy] persistence mode: volatile (Studio default)`).
- **Console errors / warnings**: **0 errors, 0 warnings** across the entire boot, UI render, purchase, defence, animation, and respawn sequence.

| Live Studio Check | Result | Observed Evidence |
|---|---|---|
| Edit-mode Rojo hierarchy | **PASS** | `ReplicatedStorage.Shared` (1 script), `ServerScriptService.GameServer` (41 scripts), `StarterPlayerScripts.GameClient` (16 scripts); total 58 scripts. |
| Server boot & Neighbourhood | **PASS** | `GameRemotes` (`ActionRequest`, `ActionResult`, `StateUpdate`, `Notice`), `Workspace.Neighbourhood` (`Shop`, `CompetitionArea`, `Plots.Plot01`..`Plot06`, `NPCChildren`). |
| Plot claim & R15 NPC spawn | **PASS** | Live player (`UserId 3716629855`) claimed `Plot01` (`OwnerUserId`, `PlotId=1`, `PlayerSpawn`, `ChildSpawn`, `Bounds`); `UselessChild` spawned with `PrimaryPart=HumanoidRootPart`, 15 `Motor6D`s, `Animator`. |
| Client replication & UI render | **PASS** | `UselessChild` replicated to Client (15 `Motor6D`s, `Animator`); `RaiseAUselessChildUI` rendered cleanly with 39 interactive buttons and zero `[UI] ... listener failed` errors; visually verified via Studio `screen_capture`. |
| Live `ActionRequest` validation | **PASS** | `Sync` -> `OK`; extra field on `Sync` -> `INVALID_REQUEST`; unknown item -> `UNKNOWN_ITEM`; unaffordable `computer` -> `INSUFFICIENT_FUNDS`; `BuyCharge suspicious_candy` -> `UNAVAILABLE`. |
| Live `BuyItem textbook` & A3 animation | **PASS** | `BuyItem textbook` -> `OK`, Cash `-50` (`145 -> 95`), `ownedItems.textbook=true`, `activeItemId="textbook"`, `activityId="book_eating"`, blue Textbook prop visible in hand, `RightShoulder.C0` actively animating (`motorAnimated=true`). |
| Replay, ownership & passive income | **PASS** | Replayed `requestId` -> `DUPLICATE`; repeat `BuyItem textbook` -> `ALREADY_OWNED`; live passive income tick `+5 Cash` (`95 -> 100`); `StateUpdate` revisions strictly monotonic. |
| Live `BuyDefence door_lock` | **PASS** | `BuyDefence door_lock` -> `OK`, `protection.kind="door_lock"` with server-clock `endsAt`. |
| Live `LoadCharacter()` respawn | **PASS** | Respawned character placed `0.50` studs from `Plot01.PlayerSpawn`; exact same `UselessChild` instance retained. |
| Two-client local server / Mobile emulator / Live DataStore | **UNAVAILABLE** | `roblox-mcp` executes Play Solo only; true 2-client replication (`Test -> 2 Clients`), Device Emulator mobile touch, and published live DataStore remain owner-run Studio gates. |
