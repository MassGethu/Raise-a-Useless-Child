# Integration coordination — first playable Level 2 upgrade

Owner request received 4 Dec 2026 17:46 IST. Exact baseline `881904bc43b592edd5d3c6b67685f8448387db76`, isolated branch `codex/house-level-2-playable`. Person A is building Café. No publish, main merge, Level 3, indoor child AI, study bonuses, mansion or storefront changes.

## Approval requested before shared production changes

Integration is not visible as a separate task on this account (current project task listing returned only this chat). GitHub committed documentation/issues are the shared coordination route per master context. This proposal does not treat silence as approval. World-owned geometry preparation can proceed independently. Shared changes remain subject to Integration handoff/review.

### Price and display

Propose **500 Cash** for the one Level 1 → Level 2 upgrade, centralized in Integration config (not client authority). Plot-local board and native prompt show the server price before purchase. Existing Net/ActionResult feedback can be reused; add a narrowly scoped house confirmation surface only if Integration approves the UI handoff. No catalog item or storefront category is needed. If Integration prefers another price, change one server setting and its replicated display, not client purchase payloads. No live ConfigService publication is requested; preserve the repository's existing injected centralized-config pattern for this pass.

### Additive request / snapshot

Propose `UpgradeHouse` on the existing `ActionRequest`, payload exactly `{requestId, action="UpgradeHouse", plotId}`. `plotId` is an integer1–6 and provides a non-owner validation case; level is fixed server-side at2. No client price, house model, owner ID, stats or balance. Reuse current validation/rate/dedup and stable result codes: `OK`, `DUPLICATE`, `ALREADY_OWNED`, `INSUFFICIENT_FUNDS`, `INVALID_TARGET`, `NOT_READY`, `UNAVAILABLE`. Add owner snapshot `houseLevel` and `houseUpgradeCostCash` only if needed by the approved confirmation UI; plot board geometry/attributes replicate the display to all clients.

### Profile

Add sanitized `houseLevel` to schema-v1 progression and all copy/serialize paths. Only exact value2 restores Level2; absent/invalid/unsupported values default1. Existing valid v1 profiles are not rejected or reset. Save houseLevel through the existing Store lease/UpdateAsync/autosave/leave lifecycle, not a new datastore. Returning player receives the stored level on whatever plot World claims, before NPC spawn/readiness. Studio volatile retention is tested separately from durable saves; never claim live durability from an in-memory Store.

### Atomic transaction boundary

World builds a Level2 candidate DETACHED using the already-delivered `World.HouseUpgrades.build`; identifies explicit starter house-only geometry; preserves plot root, ID, owner, Lot, PlotSign, PlotAccent, PlayerSpawn, ChildSpawn, Bounds and child/NPC state. Candidate construction failure destroys only candidate. Geometry application is non-yielding with rollback while the original house is retained; original is destroyed only after both progression/balance and new geometry are committed. Do not blindly destroy a plot or mix child state into the house.

Propose a small Integration coordinator plus an Economy-owned non-yielding `commitHouseUpgrade(session, level, price, applyGeometry)` seam. Price and callback are server-only dependencies from the coordinator, never transported from the client. Economy validates exact current active ready record, level1, finite integer price and funds, fences reentrant purchase, calls the prepared World's rollback-safe apply closure, then deducts Cash exactly once and sets houseLevel2 before publishing. Any apply false/error leaves balance and progression unchanged and asks World to roll back. Different request IDs after success reject ALREADY_OWNED, and replay of the same routed request rejects DUPLICATE. Shared reviewers may prefer a staged transaction object (apply/rollback/finalize) rather than callback; keep explicit rollback/finalize and no yielding callbacks either way.

### Shared files requested for handoff

- EconomyService and Economy/Schema: progression field and atomic purchase seam.
- Integration Config, Transport, Lifecycle and entry point: price/route/coordinator/restore wiring.
- Client Main/Net and a dedicated UI HouseUpgrade module if confirmation is adopted.
- Contract/audit tests: additive action and service APIs.

World edits remain in WorldService and World/house-only helper modules; unchanged variant Architecture/Furnishings are reused. Person A should avoid concurrent edits to shared request/profile/UI/config seams until Integration coordinates them. Café itself must not be changed in this branch.

## Required tests

Success with exact Cash before/after and unchanged child/markers; insufficient funds; same request replay and new-ID repeat; non-owner plot request; malformed/client-price attempts; injected build/apply failure preserving original geometry and balance; stale session; both actual clients seeing the same new house; same-server leave/rejoin restoration on a different claimed plot; legacy profile default1; durable save/read only if authorized test environment exists. Exact tested Git tip and native screenshots with pass/fail evidence required.
