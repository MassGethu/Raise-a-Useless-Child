# Person B · Retail and Mobile Acceptance

## Scope and branch

- **Repository:** [MassGethu/Raise-a-Useless-Child](https://github.com/MassGethu/Raise-a-Useless-Child)
- **Integrated source branch:** `codex/town-retail-school-review`
- **Required base:** `aa425d53581ed5f08ec6c4af9dec0bba2e7037c4`
- **Follow-up branch:** `codex/person-b-retail-mobile-acceptance`
- **Source-fix commit:** `8175ff84ed07a12b3b1b92b56408faa731740189`
- School, Toys, and Pranks were already integrated at the required base; this pass did not reapply them.
- **Changed paths:** `src/client/UI/Responsive.lua` and this report.
- No Roblox publish was made. The integrated `combined.rbxlx` stayed separate and unchanged.

## Executive result and Integration verdict

The short-landscape clipping issue was reproduced in the old build, fixed with a small layout-only change, and visually verified in a fresh build loaded into a separate local Studio session. Storefronts, stock, queues, paths, checkout prompts/fallbacks, and the Textbook shop transaction were exercised in Studio. The fresh short-landscape panel shows all five trick cards; the new build's Q-close/F-reopen behavior was verified.

**Integration verdict: HOLD — do not merge yet.** Static checks and the reproduced/fixed layout pass, but paid sabotage-charge accounting, a confirmed free-card `BuyCharge` absence, a two-client sabotage result, charge consumption, both-client feedback, backfire, and physical-phone testing remain open. The fresh build's free-card tap/selection was not confirmed; selection evidence is from the old build. No shared prompt behavior was changed.

## Device, build, and final Studio state

- **Device test:** Roblox Studio Device Simulator, iPhone 17 Pro, `LandscapeLeft`, configured resolution `750×381`; Roblox reported `CurrentCamera.ViewportSize=625×360` in the Studio viewport. This is simulator evidence, **not a physical-phone test**.
- The patched place was rebuilt to ignored scratch output `build/RaiseAUselessChild-retail-mobile-acceptance.rbxlx`; final artifact SHA-256: `d268cc21357bcb835fa52ca3de52f29445f8a99cc1368def2ab443e2d4723abc` (710,468 bytes).
- Final Studio cleanup restored both disposable test clients to the default viewport and stopped both Play sessions. Both disposable files and the original `combined.rbxlx` are now in Edit mode. The original combined file was not modified.

## Verified retail results

### Toys and Pranks storefronts

- Pathfinder-assisted R15 routes were checked from the public park to both stores, through each entrance, and to each checkout. Doors, queues, reachable checkout paths, stocked aisles/endcaps, and storefront presentation were inspected. These were pathfinder-assisted route checks, not a claim of manually walking every route.
- Observed entrance doors were non-collidable: Toys `3.4×8` studs; Pranks `3.2×8` studs.
- Native checkout prompts were enabled on `E`, with a 12-stud activation range and no line-of-sight requirement. E opened **Items** at Toys and **Sabotage** at Pranks. The SHOP fallback was separately exercised at each store; the Pranks fallback reopened the shop with the Sabotage tab retained.
- The Pranks Sabotage shop showed five tricks. Suspicious Candy was identified as the starter/free trick (“No purchase needed”) and its purchase button was inactive.

### Textbook purchase

The real Toys shop UI accepted the Textbook purchase. The UI later showed “Owned. Active item,” and the child HUD showed `Book Eating`, supporting the item grant and client-state update. Cash snapshots were `5,200 → 5,175`; Menace remained `460`. Passive income was running, so these snapshots are **not** an isolated server-side price-deduction measurement, even though the net Cash change was −25. Treat item grant/client update as verified and exact accounting as not cleanly isolated.

### Paid sabotage purchase and free-card event limitation

No paid charge purchase is proven. Toy Monkey was shown with Menace `5` and Charges `0`; the ambiguous repeated-button path closed the shop rather than producing an observable purchase result. No exact Menace deduction or charge increase was recorded. A Suspicious Candy click left the modal open and showed no new charge/purchase result, but no direct `BuyCharge` event instrumentation was captured. Therefore, this pass does **not** claim either an exact paid-charge transaction or proof that the free option sent no `BuyCharge` event.

## Short-landscape UI reproduction and fix

- **Old build reproduction:** at the iPhone 17 Pro simulator setting above, the SABOTAGE panel measured `480×340`; the trick grid was `456×130`, with five cards in two columns. Four cards were visible and the fifth was clipped. The X close control was `44×44`; the target-list region had no neighbor in the one-client session.
- **Scoped fix:** `src/client/UI/Responsive.lua` uses a three-column, 60-pixel-high chip grid only for short landscape; other layouts retain their previous two-column rule. No purchase, prompt, server, or shared integration behavior was changed.
- **Fresh-build visual check:** the rebuilt place was opened in a distinct local Studio session and tested at the same simulator resolution/viewport. Captures show all five tricks fully visible (three on the first row, two on the second), the X control on-screen, and the bottom “Pick a target” control fitting inside the panel. The X was inspected as visible, active/interactable, `44×44`.
- **Fresh-build desktop controls:** Q hid the sabotage overlay and F reopened it; each state was checked in the live Client tree. The pointer helper could not resolve the fresh GUI card path, so fresh-build trick selection is not claimed. On the old build, the X closed the panel, F reopened it, and Suspicious Candy was visibly selected/highlighted. The target list was empty and confirmation disabled in both one-client tests.
- On the fresh build, the panel and free starter card were visibly present, but the mobile tap on the card itself was not confirmed. A second client is required for target selection, confirmation, server outcome, charge consumption, two-client feedback, and backfire; none of those were run.

## Checks and artifact

- Rojo 7.6.1 build passed: `build/tooling/rojo/rojo build default.project.json --output build/RaiseAUselessChild-retail-mobile-acceptance.rbxlx`.
- Luau 0.748 compile passed for all **83** `src/**/*.lua` files using `build/tooling/luau/luau-compile`.
- `python3 tools/contract_audit.py` passed: **28** service calls, **5** actions, **15** codes, **20** catalog IDs.
- `git diff aa425d53581ed5f08ec6c4af9dec0bba2e7037c4 --check` passed on the complete source-and-report branch after staging; the staged report diff also passed `git diff --cached --check`.

## Transient evidence and repeatable views

Studio/Computer Use captures were returned transiently and were not exported as PNGs. Relevant capture identifiers include:

- Fresh patched build: `FreshBuildShortLandscapeSabotagePanel`, `FreshBuildShortLandscapeAfterQF`.
- Old-build mobile interaction: `shot-34cab7738014-25` (open), `-27` (closed), `-30` (F reopened), `-32` (Suspicious Candy selected).
- Retail/prompt routes and store views: `ToysPublicParkRoute`, `ToysEntranceApproach`, `ToysAtCheckout`, `ToysNativePromptItems`, `ToysShopFallback`, `PranksEntranceApproach`, `PranksAtCheckout`, `PranksNativePromptSabotage`, `PranksShopFallback`, `ToysFacadeStreetView`, `PranksFacadeStreetView`, `ToysInteriorEntranceView`, `PranksInteriorEntranceView`, `ToysQueueCheckoutView`, `PranksQueueCheckoutView`, `PranksQueueCheckoutSideView`, `ToysQueueCheckoutSideView`, and `ToysQueueCheckoutInsideSide`.

To reproduce store views, use these camera position → look-at pairs (world coordinates):

| View | Camera → look-at |
|---|---|
| Toys exterior | `[22,14,55]` → `[22,8,75]` |
| Pranks exterior | `[121,14,55]` → `[121,8,75]` |
| Toys interior | `[22,6,80]` → `[22,4,101]` |
| Pranks interior | `[121,6,80]` → `[121,4,101]` |
| Toys checkout/queue | `[14.6,5,75]` → `[14.6,3,82]` |
| Toys checkout, inside-side | `[10.5,5,80]` → `[14.6,4,82]` |
| Pranks checkout/queue | `[113.8,5,75]` → `[113.8,3,82]` |
| Pranks checkout, side | `[108,6,75]` → `[114,4,82]` |

## Remaining acceptance work

1. Run a real paid Pranks charge purchase and capture the exact Menace deduction plus server/client charge increase; separately instrument or otherwise prove Suspicious Candy does not call `BuyCharge`.
2. Run a two-client real-UI test for target selection, confirmation, server outcome, charge consumption, feedback on both clients, and a backfire. If backfire is not reproducible, record the scenario actually run and leave it open.
3. Verify a free-trick tap/selection on the patched short-landscape build and test on a physical phone if one becomes available.
4. After remaining acceptance items pass, Integration can reconsider the merge. Until then, keep this follow-up branch separate and unmerged.
