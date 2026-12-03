# Next Manus chat · Person A

## Current assignment

Start from [merged gameplay baseline `d1c21e904c25cd238c6e600da706bcb063ef1a56`](https://github.com/MassGethu/Raise-a-Useless-Child/commit/d1c21e904c25cd238c6e600da706bcb063ef1a56). Fetch GitHub `main` to read this handoff, then branch your implementation from that exact gameplay commit. Use one ongoing Manus chat. Read [CONTEXT.md](CONTEXT.md) and [SELF-CHECK.md](SELF-CHECK.md). Keep your patch confined to the assigned interior and leave publishing to the owner.

**Branch:** `codex/school-interior`. Own the existing brick school's interior. B owns Toys and its storefront. If a change is needed in shared World files, coordinate the hook first.

1. Review the [school interior photographs and Roblox donors](CONTEXT.md#school-interior-photo-references). Preserve the existing building silhouette, exterior clock tower, footprint and approach. Use a staffed-looking lobby with reception and a desktop, a short locker corridor, and a furnished maths classroom. Add a compact library or study room with open routes.
2. Use the St. Bede corridor as the material and colour starting point. Use the Burges reception and Dougherty Valley classroom for placement and scale. Playtest sightlines before filling the floor with furniture. Use original signage and the project's own school identity.
3. Keep school-only modules in a dedicated school interior folder under `src/server/World/`. Limit any change to `Civic.lua` to the school hook. Keep the existing competition identity and maths exam behavior. Ensure the exam activity or prompt remains obvious and reachable.
4. Review candidate donors in a scratch place. Retain only needed geometry and record its source and dependencies. Rebuild gaps with native parts. Verify the entrance, corridor, classroom, library and competition access with R15 input. Deliver a clean build, exact tip, screenshots from each room and test evidence. Make small commits and push the school branch for review.

## Prior round materials

The earlier assignments below record the delivered work and supporting references. Use the baseline and scope above for this round.

## Integration follow-up

Start from the integrated source at `1dd5b42d3aed04919608bd1f24e444a891c062c2` on [the combined review branch](https://github.com/MassGethu/Raise-a-Useless-Child/tree/codex/next-round-combined-review). This commit contains A `1b2ac49` and B `ab37736` and the shared map reference. It replaces the original gameplay baseline for this follow-up. Read the original packet below for scope and context. Use one ongoing Manus chat. Make small commits in your own follow-up branch and push it for review. Keep main, the original Manus branches, and published places under owner control.

The combined code passed the contract audit, Rojo build, 64 Luau compilations, B's client regression harness and whitespace checks. Those checks used the exact A+B source tree. Integrated Studio multiplayer, physical touch, live save and approved audio playback still need evidence.

**Branch:** `codex/next-round-a-acceptance`. Use the clean combined Rojo place and own the real server/playtest gate.

1. Run Studio Server & Clients with two clients in the same session. Record the candidate hash and build. Verify distinct ownership and spawns, textbook purchase and shared child reaction, browse/attack interaction, respawn, leave and plot reclaim. Check for Script/Output errors.
2. In a local test configuration, exercise disruption and both backfire tiers deterministically. Cover paid charge conservation on rejection, one Menace reward for disruption, zero attacker Menace on backfire, temporary stat restoration, shield clear and one competition payout. Keep forced outcomes and test drivers out of production. Note expected and actual charge, currency and stat deltas on both clients.
3. Run a six-client claim/reclaim smoke and both competitions where resources allow. Check durable saves and stale-write protection only in the owner's designated test experience. Label any unavailable case and its blocker.
4. Fix server and integration regressions discovered in these checks. Coordinate any UI/World changes with B. Rerun affected cases. Review the differences from main's older UI commit with B before later promotion. Deliver exact source tip, build, test log and a merge recommendation with remaining release gates.

### Central park art pass

Build the central park in parallel with B's six houses and Toys. Use the [central park asset kit](CONTEXT.md#central-park-asset-kit) for exact Roblox donor IDs, the existing bench RBXM and visual reference links. Use the [approved town image](../main-map-reference.png) for park composition and the [Studio art benchmark](../visual-benchmark/README.md) for the level of detail. Keep the park inside its current footprint. Make the fountain the centrepiece, give the playground real slide and swing silhouettes, and refine the pond bridge, pavilion, small stage, paths and planting. Keep connectors to the existing sidewalks, the bridge bypass and sightlines from the surrounding lots and shops.

Your World edits are limited to `src/server/World/Park.lua` and any new park-only modules or model files under `src/server/World/ParkAssets/`. Preserve `Park.build(parent)` and the `Workspace.Neighbourhood.Park` identity. Coordinate with B before any change to shared helpers, roads, terrain or adjacent entrances. Use primitives or verified, permitted assets. Keep the unverified park GLBs out. Submit the park as a separate small commit from server fixes. Capture one ground-level shot and one aerial shot, then walk across the bridge and its alternate route in Studio.

## Original work packet

Use the current follow-up scope and ownership above if an older assignment below differs.

Start your implementation branch at the released gameplay commit `febc507bc137f400d1ead53356e081c9b96d94cc` (tag `gameplay-baseline-v1`). Fetch from `origin`, then run the following in a clean checkout.

```bash
git switch -c codex/next-round-a febc507bc137f400d1ead53356e081c9b96d94cc
git rev-parse HEAD
```

The printed commit must match the full hash above before edits begin. If the branch already exists, verify its starting commit before continuing. The instructions and reference image are available on GitHub `main`.

Prioritize integration and verified gameplay and reserve time to fix playtest findings.

Read [Context](CONTEXT.md) and [Self-check](SELF-CHECK.md). In one ongoing chat, take ownership of the first complete playable candidate. Share any coordinated contract decisions and the supported build command with B. A second chat is optional for isolated verification. You and B are the two active workstreams. B's reserve account may continue B's branch after their primary credits end. Review B's world and client changes together on the exact candidate, including the first-session path and two-client feedback.

1. Inventory the released tree and compare the exact A2, A5 and multiplayer repair tips with it. Port working fixes in reviewed increments. Keep the four remote names, payload shapes, plot markers and persisted schema stable unless Integration coordinates a deliberate change. Ask B for any required interface changes in writing.
2. Assemble production startup, service dependencies, readiness, join/leave, respawn, plot reuse and cleanup. Use a scratch World and UI for early checks, then bind B's World and client UI changes on the candidate.
3. Fix temporary disruption persistence. Verify all ten child activities, with the textbook reaction visible to a peer. Restore ordinary behavior on expiry and shield clear, and persist only legitimate permanent growth and backfire benefits.
4. Integrate and test both currencies, all five sabotage actions, three defences, both competitions and save handling. Review charge conservation, duplicate settlement, stale session protection and post-commit reaction failures. Update contract checks to follow the composed service layout.
5. Assemble one reproducible place after B submits the World and client UI tips. Run the real two-client loop before calling a release candidate complete. Capture source, Studio runtime, six-player and durable-save evidence separately. Durable tests require the owner's designated test environment. Return exact base and tip hashes, Rojo command, deliverable paths, and open issues for owner approval.
