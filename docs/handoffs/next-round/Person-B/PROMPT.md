# Next Manus chat · Person B

## Current assignment

Start from [merged gameplay baseline `d1c21e904c25cd238c6e600da706bcb063ef1a56`](https://github.com/MassGethu/Raise-a-Useless-Child/commit/d1c21e904c25cd238c6e600da706bcb063ef1a56). Fetch GitHub `main` to read this handoff, then branch your implementation from that exact gameplay commit. Use one ongoing Manus chat. Read [CONTEXT.md](CONTEXT.md) and [SELF-CHECK.md](SELF-CHECK.md). Keep your patch confined to the assigned interior and leave publishing to the owner.

**Branch:** `codex/toys-shop-interior`. Own the Toys expansion. A owns the school interior. Keep gameplay changes scoped to the existing Toys interaction seam.

1. Expand usable ground-floor area about **5×**. The current floor is **29 × 7 studs**, or **203 square studs**. Aim for about **1,015 usable square studs** with a low, wide, single-storey silhouette, keeping the sign, display windows, striped awning and rooftop teddy consistent with the original map. A **29 × 35-stud** envelope is one option. Check the space behind Toys and adjust the width/depth split to protect the park-side road, crossings and neighbouring storefronts. Record the actual floor area. Keep new space usable for browsing and circulation.
2. Use the [Toys interior asset and layout references](CONTEXT.md#expanded-toys-interior-references). Place a clear **reception desk** near the entrance with a monitor, keyboard and a visible receptionist NPC. Add a separate **checkout counter** with a cash register, a visible cashier NPC and a short queue area. Give the two stations different roles and recognizable signs.
3. Stock the store with side-wall shelves, at least two clearly stocked aisles, window displays and a central demo or featured-toy table. Include plush, cars, blocks, boxed board games and a few larger props. Arrange product groups at eye height and leave an obvious loop from the entrance through the store to checkout and back out. Match materials and palette to the existing Toys frontage.
4. Keep implementation in `src/server/World/Toys.lua` and Toys-only modules or models under `src/server/World/ToysAssets/`. Keep the existing `TownDestination = "items"`, in-game catalog and server purchase flow. Make the staffed checkout easy to recognize and verify the existing shop prompt there or at the intended shop station. Put the NPCs behind counters outside the walking route. Coordinate footprint or shared path changes with Integration before edits.
5. Test R15 entrance, reception, aisles, cashier, exit and routes beside adjacent shops. Test the existing item prompt from inside and on touch. Deliver the exact tip, fresh Rojo build, usable floor area, entrance-to-checkout walk results, and screenshots of the street, reception, checkout and stocked floor. Make small commits and push the Toys branch for review.

## Prior round materials

The earlier assignments below record the delivered work and supporting references. Use the baseline and scope above for this round.

## Integration follow-up

Start from the integrated source at `1dd5b42d3aed04919608bd1f24e444a891c062c2` on [the combined review branch](https://github.com/MassGethu/Raise-a-Useless-Child/tree/codex/next-round-combined-review). This commit contains A `1b2ac49` and B `ab37736` and the shared map reference. It replaces the original gameplay baseline for this follow-up. Read the original packet below for scope and context. Use one ongoing Manus chat. Make small commits in your own follow-up branch and push it for review. Keep main, the original Manus branches, and published places under owner control.

The combined code passed the contract audit, Rojo build, 64 Luau compilations, B's client regression harness and whitespace checks. Those checks used the exact A+B source tree. Integrated Studio multiplayer, physical touch, live save and approved audio playback still need evidence.

**Branch:** `codex/next-round-b-polish`. Own reference fidelity, traversal, touch UI and audio. Use the same integrated place as A before making changes.

### Priority art pass · all six houses and Toys

Use the [approved aerial reference](../main-map-reference.png) for the town composition. Use the matched Studio captures below as the minimum detail bar. The house preview is the positive benchmark. The Toys preview demonstrates façade detail, while the approved aerial reference determines the Toys height, footprint and proportions.

| Target | Current build | Studio trial |
|---|---|---|
| Plot 01 | ![Original house](../visual-benchmark/before-house.jpg) | ![House detail benchmark](../visual-benchmark/after-house.jpg) |
| Toys | ![Original Toys](../visual-benchmark/before-toys.jpg) | ![Façade-detail trial](../visual-benchmark/after-toys.jpg) |

- **All six houses.** Build or adapt six complete exteriors at least as detailed as the house trial. Give every plot muted pastel horizontal siding, charcoal shingles, properly joined roof and eave geometry, white corner/window trim, divided recessed windows, and a porch with believable posts and stairs. Vary gables, dormers, porches and paint while keeping equal usable gameplay space. Finish one house first and use its avatar-height quality as the minimum for the remaining five.
- **Toys.** Build a low, wide, single-storey retail bay. Use broad recessed display windows, a visible door, a striped awning and a readable TOYS sign with blocks and teddy above it. Keep the storefront in scale with Safehome and the rest of the row. Retain the existing Toys interaction prompt and category binding. The tall trial building is a detail reference only.
- **Game fit.** Keep plot IDs, spawn markers, Bounds, entrances, park and routes compatible with the current integration. Fit exterior detail around the usable space. Use lightweight collision proxies as needed. Test R15 entry, child path clearance and Toys prompt interaction with real input. Export production pieces through the existing Rojo World path. The local trial used non-colliding editable previews.
- **Evidence.** Produce matching Plot 01 and Toys screenshots using [the recorded camera and FOV](../visual-benchmark/README.md), plus one aerial frame and a frame showing all six homes. Report exact tip, verified traversal, and any imports that lose colour or fail to load. See [both GLB references and provenance](../visual-benchmark/README.md).

### Remaining integration follow-up

1. Capture a clean aerial frame matched to the [reference](../main-map-reference.png) and two street-height frames, one from the houses across the park and one looking down the shop row. Export PNGs with the exact build hash. Compare silhouette, visual density, materials, and readability of the school, arcade and storefront rooftop signs. Prioritize the most visible gaps.
2. Walk the routes with real player input. Recheck the longest house-to-Toys route and the bench near Plot05's tested path. Check R15 approach and doorway clearance, bridge and alternate route, and that the storefront signs and native prompts are visible on approach. Fix demonstrated obstructions in World-owned paths.
3. Test portrait and short landscape with touch or reliable device-simulator pointer input. Record actual activation for Toys, Safehome, Pranks, target selection, defence and event views. Check stale targeting and muted notice readability on both clients with A. Treat programmatic focus and MoveTo checks as separate evidence.
4. Wire approved Roblox audio IDs if supplied and confirm playback and mute in the exact test experience. Keep missing IDs as silent fallback and report permissions or upload blockers. Use the asset shortlist and keep unverified park GLBs out. Send A small reviewed World or UI commits, PNG captures and the remaining limitations.

### Parallel World boundary

Focus your art pass on all six homes and Toys. Person A owns the central park this round, including `src/server/World/Park.lua` and new park-only files under `src/server/World/ParkAssets/`. Keep your edits out of those paths. Preserve the road and sidewalk connections at the park boundary. Agree with A before moving any shared crossing or approach. Keep the screenshots and gameplay checks from your own assignment.

## Original work packet

Use the current follow-up scope and ownership above if an older assignment below differs.

Start your implementation branch at the released gameplay commit `febc507bc137f400d1ead53356e081c9b96d94cc` (tag `gameplay-baseline-v1`). Fetch from `origin`, then run the following in a clean checkout.

```bash
git switch -c codex/next-round-b febc507bc137f400d1ead53356e081c9b96d94cc
git rev-parse HEAD
```

The printed commit must match the full hash above before edits begin. If the branch already exists, verify its starting commit before continuing. The instructions and reference image are available on GitHub `main`.

Prioritize reference-matched world and asset checks and reserve time to fix playtest findings.

Read [Context](CONTEXT.md) and [Self-check](SELF-CHECK.md). Build the full reference neighbourhood and client experience in one ongoing Manus chat. Stay within World and client UI ownership. Use a second chat only if useful for independent testing. Use your primary account first. Before its credits run out, checkpoint the branch and record its full tip hash, changes, checks and next action. Continue that same branch from the saved tip on your reserve account. The reserve account inherits your assignment and does not start a separate workstream.

## World and assets

1. Greybox six houses, four on the northwest street and two round the southwest bend. Place the central park, school/arcade to the northeast, sports field to the east and commercial row to the southeast. Sketch the view from the reference camera and a clear route from each spawn. Aim for roughly 15 seconds from a home to the shop at normal avatar speed.
2. Build three modular home shells and vary porches, roofs, and siding to get six legible lots. Keep the six plot markers and usable child bounds per v1. Assemble archways, steps and sidewalks at R15 scale. Style houses as pastel siding, charcoal roofs, white trim, small gardens and a few parked cars.
3. Model the park's fountain, playground, pond bridge, small stage and main path crossings. Give every destination a level route without requiring the bridge. Build readable school and arcade forecourts and use the sports field for atmosphere and navigation.
4. Build the Toys, Safehome, Café and Pranks fronts on one believable high street. Preserve World.Shop and CompetitionArea. Wire presentation-only prompts for Toys, Safehome, Pranks, school and arcade so they can open the right existing category or event view without changing the server contract. Use Café and the track as scenery for this release.
5. Shortlist at most two candidates per visual family. In a scratch place record source, creator, selected pieces, retained media, scale and collisions. Copy only approved art, leave scripts and package links in donor staging, and keep the unverified third-party park GLBs out. Export permitted production components through Rojo. Use original Studio primitives to fill gaps.
6. Capture the same aerial angle as the reference and a street-level frame from a house toward the park and from the shop toward the school. Run the self-check and deliver the exact branch, tip, clean place build, two captures and asset inventory to A.

## Mobile UI, first session and feedback

1. Compare the B5 shell and B6 feedback against the candidate. Keep a single client startup, one set of subscriptions and stable remote payloads. Preserve revision handling and exact server-confirmed balances. Clear balances and private maps for pre-ready display. Use a scratch server while A's build is unavailable.
2. Guide a first-time player from spawn to their child, then to the Toy shop and the affordable textbook. Open the right shop category from each storefront using your World bindings. Keep all actions accessible by touch and retain a fallback shop entry.
3. Make targeting clear when a neighbour moves away or leaves. Disable stale confirmation. Distinguish an item that was blocked from the defence that blocked it. Show disruption and both backfires from both perspectives, with the beneficiary explicit.
4. Place the school and arcade event countdowns and results in the town context. Clarify where to go, when an event begins and who won without adding unapproved remotes. Follow A's server clock and existing Notice payloads.
5. Add readable effects and audio. Use distinct purchase, disruption, blocked, backfire and competition cues. Verify only one playback for one event, respect mute, and handle missing audio IDs quietly. Record cue provenance and IDs or pending approvals.
6. Exercise the first five minutes with A's real server and your World build. Fix the concrete issues first-time players encounter on portrait and landscape layouts. Deliver the exact client tip, a reproducible Rojo build or scratch sample, screenshots, input evidence, and known gaps.
