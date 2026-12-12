# Eight-player town • world schema 3

Use a fresh source build. WorldService claims Plot01 through Plot08. The four north and four south lots have the same 38 × 34 dimensions. North faces +Z, south faces −Z. ChildSpawn is on the lot surface at Y=.5, before NPCService adds its root offset. House swaps preserve both signed posts, markers and ownership.

Measured from Builder's continuous MapGround part, the source footprint changed from 340 × 270 (91,800 square studs) to 700 × 580 (406,000 square studs), 4.42 times the original area. Both are centered at (0, −25) in X/Z. This is the ground envelope including buildings, scenery and water, not an estimate of unobstructed walking surface. Decorative hills overhang this envelope.

| Destination | Approximate X, Z in studs |
|---|---|
| Home rows | X −186, −143, −100, −57 at Z −72 or 48 |
| School practice | 72, −49.5 |
| Arcade practice | 132, −65 |
| High Street entrances | X 22, 55, 88, 121 near Z 74 |
| Shelter aprons at school and West Park | 24, −49.5 and −53.5, 24 |
| Equipment room | 163, 25.5 |
| Lake overlook via boardwalk | −25, −205 |
| Maze east gate and west flag | −230, −10 to −320, −15 |
| Sky Steps | 225, 0 to 306, −90 |
| Sunday Market | 0, 187 |
| Campfire seats | 238, 148 |
| Orchard | −155, 112 |

The paved loop joins the four districts. Maze and jump course are free play, camp and island have explicit sit prompts, and the market reuses the three existing purchase panels. School and arcade have dedicated practice prompts. The world generates these features with original native parts, seeded layouts and Roblox materials. No donor asset, runtime loader or new texture is needed. Integration tracks Studio results separately.

---

## Historical six-player delivery below

# Person B world delivery

Baseline: `gameplay-baseline-v1`, `febc507bc137f400d1ead53356e081c9b96d94cc`. Branch: `codex/next-round-b`. Exact delivered tip and artifact hashes are in the external handoff bundle. Merge the owned paths into A's integration candidate; do not replace A's gameplay with a separate mock server.

## World

The native layout has four northwest and two southwest pastel homes, three shell variants, charcoal pitched roofs, porches, openable-by-walking decorative doors, white trim/fences, gardens and parked cars. The central park has a fountain, playground, pond/bridge and stage; school and arcade are northeast, sports scenery east, and Toys/Safehome/Café/Pranks form the southeast storefront row. Lake, woods, water tower and title form the backdrop. This is a stylized native interpretation of the supplied composition, not a claim of exact visual parity or final owner art approval.

Exactly six `Plot01`–`Plot06` models retain their unique `PlotId`, `PlayerSpawn`, `ChildSpawn` and `Bounds`. `Shop` and `CompetitionArea` remain unchanged contract markers. World.init/claim/release/placePlayer signatures and all remotes are unchanged. Character placement is bounded and deferred to handle CharacterAdded preceding root assembly, with current session/character/plot checks preventing stale placement. Use a **fresh Rojo build**: the builder deliberately refuses an old/unknown pre-generated Neighbourhood schema instead of deleting it.

All production art is reconstructed from native primitives. No external meshes, donor packages, imported scripts, GLBs or scratch asset folders are required. See `ASSET_INVENTORY.md` for actual donor inspections, retained-media exclusions and audio provenance. Café and the sports track are scenery, not unapproved new gameplay.

## Actual Studio checks, 2026-12-03

Environment: local macOS, Studio `0.749.0.7491426`, Rojo `7.6.1`. Dedicated fresh diagnostic places only; existing B3/B4 and B5 fixtures were not modified.

- Edit-mode build and repeat build: same root returned. Six unique plot IDs and required markers; every ChildSpawn inside its axis-aligned Bounds; invisible/non-colliding bounds; 881 native BaseParts, zero MeshParts. Generated world has no LuaSourceContainers or PackageLinks.
- Five native TownPrompt attachments at Y=3.5, for items, defence, sabotage, maths_exam and gaming_tournament. No additional remotes.
- One real baseline server/client: ready spawn at Home 1. After final respawn the R15 root was 0.302 studs from PlayerSpawn, and ownership remained correct. One actual active child was observed inside its plot's X/Z bounds. This does not constitute a six-child test.
- **Native Humanoid walking**, server-owned character, WalkSpeed 16; teleport only between independent cases. Timed checkpoint routes from each spawn to Toys frontage passed:

| Home | Seconds |
|---|---:|
| 1 | 17.92 |
| 2 | 15.27 |
| 3 | 12.77 |
| 4 | 12.15 |
| 5 | 13.16 |
| 6 | 9.27 |

Other passed native walking cases: Home 1 doorway in/out 1.88s, pond bridge 1.47s, pond east alternate 1.58s, park→school 4.55s, school→arcade 3.78s, Toys→Safehome 2.03s and Safehome→Pranks 4.13s. The runner uses Humanoid MoveToFinished plus endpoint tolerance <=4 studs, not pathfinding, manual joystick input or a proof of every possible shortcut. Home 5's second leg ended 2.78 studs from its checkpoint near a bench; it reached the storefront successfully, but this should be included in human navigation review.

- Fresh clean Rojo source build, all 49 Luau files parsed/compiled, pure client regressions, frozen-contract audit and Git whitespace checks passed. These are separate checks, not substitutes for multiplayer runtime verification.
- Aerial and street captures were returned by the Roblox viewport tool in the task conversation. Capture IDs are indexed in the bundle. They were inspected visually; they are not downloadable PNG files. Native desktop capture permission was not completed, so disk screenshot delivery is still pending.

## Pending owner/Integration checks

Two/six-client claim/reclaim and leave races, six concurrent children, every home→every destination combination, physical mobile touch, joystick traversal, performance on low-end hardware and final reference-art approval remain pending. The routes above establish selected connected walking paths, not exhaustive collision/navigation coverage. Published save/rejoin testing requires the owner's authorized test experience. Approved Roblox audio IDs/experience access are required before claiming audible cues; production intentionally has none. Credit consumption is not exposed as an auditable total.
