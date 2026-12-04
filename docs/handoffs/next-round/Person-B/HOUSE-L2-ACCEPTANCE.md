# First playable Level 2 house upgrade — acceptance handoff

Baseline: `881904bc43b592edd5d3c6b67685f8448387db76` (`codex/town-athletics-mobile-review`). Branch: `codex/house-level-2-playable`. Production implementation tested at commit `607d82c` (full hashes and final build identity are in the delivery manifest). World slice: `dfe937b`. Documentation/test-tool commits do not alter the tested game source. No main merge, force-push, publish, Café/storefront, mansion, Level 3 route, indoor child AI or study bonus.

## Implemented flow

A server-authored board at each plot displays **500 Cash**. Its native ProximityPrompt opens a compact confirmation at the owner's plot. The button displays the server snapshot price and wallet; the client sends only `{requestId, action="UpgradeHouse", plotId}` through the existing remote. The UI suppresses pending repeats and shows success/rejection feedback. Cash and progression are never predicted or mutated on the client.

Transport validates the allow-listed shape, integer plot IDs 1–6, active ready session, ownership selector, bounded request rate and request replay. Economy independently validates its exact current session record, Level 1 progression, server-only finite positive integral price and funds before preparing geometry. It fences reentrant wallet mutations, rejects a yielding staging callback, commits geometry and Cash/progression synchronously, and only marks dirty/publishes after finalization. Failed construction/apply/finalize leaves the old wallet/progression untouched and rolls back the staged house. Same-ID replay returns `DUPLICATE`; a new request after success returns `ALREADY_OWNED`.

The accepted `World.HouseUpgrades.build(...,2,...)` is reused unchanged. Starter house geometry is explicitly grouped separately from the unchanged yard. A pre-generated schema-2 world is migrated using exact house-only names produced by the starter builder, not a broad exclusion/deletion rule. Original geometry is retained detached until finalization. The plot root, identity/owner, lot, sign/accent, fences, garden, parked car, spawn markers and Bounds are not replaced. No NPC calls occur during a purchase. Release resets only house geometry; Lifecycle restores the loaded house level on the newly claimed plot before NPC spawn/readiness.

Schema-v1 profiles add `houseLevel`. New/legacy profiles default to 1; only exact stored numeric 2 restores Level 2. Unsupported/malformed levels never unlock Level 2 or 3. Copy, serialize and existing lease/save paths preserve the new field. No new datastore or schema reset.

## Coordination status — review pending, not approval

[Integration issue #11](https://github.com/MassGethu/Raise-a-Useless-Child/issues/11) contains the original price/request/profile/API proposal and explicit shared-file handoff notice. Integration was not visible as another task on this account, so GitHub is the shared coordination route. No reply/approval was received during this pass. Under the owner's latest complete-flow assignment, minimal shared seams were prepared in a separate commit on this isolated branch; they remain **pending Integration review before merge**, including the proposed 500 Cash price. Silence is not treated as approval.

Affected shared seams: EconomyService and Economy/Schema; Integration Config/Transport/Lifecycle and Main.server; client Main, Net, StateStore and new HouseUpgrade UI. World owns HouseDetail/HouseGeometry/WorldService. No Person A Café code was modified. Frozen v1 contract documentation was not silently rewritten: see the additive contract below.

## Additive integration contract

- `World.prepareHouseUpgrade(session, plotId) -> staged?, code`, with non-yielding `apply() -> ok, code`, idempotent `rollback()`, and `finalize() -> boolean`. Retains original house until successful finalize.
- `World.restoreHouse(session, level) -> ok, code`, allowed before readiness, exact current owned plot, supported levels 1/2 only.
- `Economy.commitHouseUpgrade(session, serverPrice, prepareFactory) -> ok, code`. The factory runs only after funds validation. No new Economy request ledger; existing Transport dedup plus stored-level guard prevents repeat debit.
- `Economy.getProgress` adds `houseLevel`; ready owner snapshots add `houseLevel` and `houseUpgradeCostCash`; pre-ready house level is 1, wallet remains zeroed. StateStore preserves/sanitizes these additive fields.
- `Integration.Config.houseUpgradeCostCash = 500` (provisional). No ConfigService draft/publish or live experiment was requested or performed.
- New action `UpgradeHouse` with only `plotId`; existing result codes reused. No client price/level/model/owner accepted.

## Checks actually run

| Check | Result | Evidence |
|---|---|---|
| Clean Rojo 7.6.1 build | PASS | 92 game Lua sources; clean rbxlx artifact |
| All game Lua source compilation | PASS | 92/92 compiled using local Luau compiler; not a claim of full static type analysis |
| Existing frozen audit | PASS | 28 service calls, 5 legacy actions, 15 codes, 20 catalog IDs; does **not** itself cover the additive action |
| Native isolated module tests | PASS | **23/23**, zero failures; tests/runner saved under `tools/`, outside production project |
| Exact source identity in disposable Studio | PASS | **92/92** scripts byte-equal to Rojo manifest, build SHA256 `71aafc481e8adba72b95ad3ec0c08851c10325b22975cd7a60bc08b6d0a73c3c` |
| Real native plot prompt | PASS | E opened confirmation; actual button text `Buy for 500 Cash`, server snapshot wallet 600 at initial capture |
| Real UI purchase | PASS | Native mouse clicked ConfirmHouseUpgrade once; actual server wallet immediately before **700**, after **200**; stored/world levels both 2; house 411 descendants (398 BaseParts in delivered asset) |
| Actual child/marker preservation | PASS | Same live child reference remained parented; PlayerSpawn, ChildSpawn and Bounds references, CFrames and sizes all unchanged; PlotId remained1 |
| Insufficient funds | PASS (isolated native modules) | Wallet499 rejected `INSUFFICIENT_FUNDS`; factory not called; original wallet/level retained |
| Duplicate success / retry | PASS | Isolated remote success then same-ID DUPLICATE/new-ID ALREADY_OWNED, one debit; real post-restore remote new-ID ALREADY_OWNED then same-ID DUPLICATE |
| Non-owner attempt | PASS | Real client requested plot1 while owning plot2: `INVALID_TARGET`; isolated native test also verified no debit/build or dedup poisoning |
| Malformed/client authority attempts | PASS | Client prices, levels, wallet/model/owner/item/target extras and malformed plot IDs rejected in native Transport tests |
| Construction/apply/finalize failure | PASS | Injected build throw, apply throw/false/yield and finalize throw/false restored original wallet/geometry; new request/factory retry succeeded |
| Reentry/stale sessions | PASS | Nested upgrade/grant rejected; stale same-ID copied session and not-ready session rejected |
| Six native plot transforms | PASS | Native swap/rollback/finalize/reset at all six orientations; all non-house objects preserved; level3 prepare rejected |
| Legacy/copy/serialization | PASS | Missing/invalid/fractional/unsupported values default1, exact2 preserved through copy/serialize/lease; valid prior Cash/fractional stats survive |
| Volatile close/load | PASS | In-memory adapter close/load retained100 Cash and houseLevel2; explicitly **not durable** |
| Actual same-server Lifecycle restore | PASS (simulated leave/join) | Real player's Lifecycle.leave/close then Lifecycle.join/load on reserved-next-plot fixture: **plot1→plot2, Level2→Level2, Cash250→250**. Released plot1 reset to1 |
| Two actual clients seeing replacement | **BLOCKED / NOT VERIFIED** | Native API supports only Play start/stop. Background-accessible Test→Start Test Session dispatched but effect unverified; no server/client-count controls or second client appeared |
| Actual network disconnect/reconnect | **NOT RUN** | Same-server Lifecycle simulation above is not an actual reconnect |
| Roblox durable save/read | **NOT RUN** | Disposable place is unpublished/test place0; designated durable config/access was not enabled or bypassed |
| Physical phone | **NOT RUN** | No physical-phone claim |

Cash initially continued earning while QA controls were being installed. The eventual purchase assertion is **700→200**, not the earlier 600-Cash screenshot. After that purchase, the existing Gaming Tournament awarded **50 Cash** independently; the later screenshot shows250 and the restore test correctly retained250. QA funding/observer scripts were runtime-only fixtures, excluded from the production source/build. A cloned stale BindableEvent initially prevented the QA stop command reaching its live handler; that fixture was repaired before the exact purchase assertion. This was not a production economy change.

## Screenshot evidence and export limitation

Actual native screenshots were returned inline in the task conversation:

1. `HouseL2_Confirmation_Before`: visible confirmation, 500 Cash price and 600 wallet, title, X and Buy button. Panel420×240; Buy388×44.
2. `HouseL2_Purchased_After`: replicated Level 2 house in the real client, exterior/open entry/unchanged yard and child. Camera `(-156,24,-40)` looking at `(-130,8,-79)`. HUD250 includes the later separate competition reward.

Studio's screenshot tool returned inline JPEG content but no image-file path/data export. Native macOS window screenshot export (`screencapture -l68712`) failed `could not create image from window`; the disposable window was reported fully occluded/off the current Space. No screenshot file is fabricated or substituted with a render. Screenshots are captured/inspected inline; **downloadable PNG/JPEG exports remain unavailable**.

## Environment and honest blockers

The new worktree stays isolated; original combined Studio instance `7bd0ca8c-d1a8-4ce6-bc7c-0d015371d1bf` and prior branches were not modified. Native tests used disposable Studio `352cf3a6-e1c4-41da-972f-1ccff6472079` (PID50602), loaded with exact current game source; previous mansion scratch was preserved and not used as this feature.

Opening the fresh rbxlx via macOS Launch Services failed `-10820`; exact source was instead loaded into the authorized disposable scene and byte-verified. Initial source-manifest parsing wrongly looked only for ProtectedString; Rojo uses string Source. That audit reported0, was corrected, and the verified rerun matched92/92 before tests. The Server test context rejected HTTP because permissions were unconfigured; tests were installed directly through native script edits, not by enabling/bypassing network permissions. No durable datastore or publishing permission was changed.

Implementation and single-client playable acceptance are delivered. Integration review, actual two-client replication, actual reconnect/durable validation, and image-file export remain open; this is **not** claimed as complete multiplayer/durable acceptance.

## Final shortcut correction and retest

A fresh smoke test at `0c1de54` exposed the existing `UI.Config.Keybinds.shop = E` conflict. The final World-only correction assigns `HouseUpgradePrompt.KeyboardKeyCode = R`; E-to-Shop remains unchanged. Native source was patched identically in the disposable scene and a new Play session started. R opened the real confirmation (`Visible=true`, insufficient-wallet Buy `Active=false`); the real X click closed it (`Visible=false`); R reopened it (`Visible=true`). These observations supersede the earlier unverified E close/reopen attempt, which is **not counted as passed**.

The fresh real remote request returned `INSUFFICIENT_FUNDS` and kept world/stored level1; passive income continued normally, so no fixed balance-before/after claim is attached to that rejection. The corrected-R build's real UI purchase also succeeded: QA snapshot600 before purchase, world/stored level2 afterwards. The later snapshot/screenshot150 includes a separate50-Cash competition reward; **a transient100-Cash wallet was not directly captured in this retest**. The earlier700→200 purchase remains the directly observed exact500-Cash deduction assertion.

Final capture `HouseL2_Final_R_Purchase` shows the actual upgraded house and HUD150. The final tested/pushed tip and corrected-build hash are recorded in the delivery manifest. The23 native tests exercise modules unchanged by the two-line prompt-key correction; full native module/rollback evidence remains at607d82c, with the final native prompt/purchase smoke test on the corrected source.
