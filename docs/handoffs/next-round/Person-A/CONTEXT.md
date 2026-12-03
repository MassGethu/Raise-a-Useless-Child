# Person A · Integrated build and core gameplay

## Released gameplay baseline

Both workstreams start from [`febc507bc137f400d1ead53356e081c9b96d94cc`](https://github.com/MassGethu/Raise-a-Useless-Child/commit/febc507bc137f400d1ead53356e081c9b96d94cc), tagged `gameplay-baseline-v1`. The owner has released this commit for implementation. Read these handoffs and the map reference from GitHub `main`. Create your implementation branch from the gameplay hash, rather than from the documentation branch. This is the shared development starting point. Studio acceptance and publishing remain separate.

The owner supplied the [main map reference](../main-map-reference.png). The target is a bright six-player suburb with a communal park, a school and arcade, and a commercial row. You build the central park. B builds the rest of the environment, interface and player feedback. You own the server integration, gameplay correctness and candidate delivery.

Reuse reviewed work where compatible. [A2 c398dcc](https://github.com/MassGethu/Raise-a-Useless-Child/tree/c398dcc) isolates temporary modifiers. [A5 8d2ff30](https://github.com/MassGethu/Raise-a-Useless-Child/tree/8d2ff30) has save-fencing work. The owner has a local repair tip `4eb39819aa2dd73358be04414b3d921bb314efb8`; request its patch only if it is absent from your clone. The [atomic sabotage proposal](https://github.com/MassGethu/Raise-a-Useless-Child/issues/10) requires Integration review before adoption. Branch names are pointers. Record the exact tip used.

Read the [master context](../../../../Raise_a_useless_child_MASTER_CONTEXT.md), [architecture](../../../ARCHITECTURE.md), [contracts](../../../CONTRACTS.md), [ownership](../../../FILE_OWNERSHIP.md), and relevant Integration, NPC, Economy, and Multiplayer packets. Coordinate ownership of the Multiplayer work with Integration before editing that service. For this round, the owner delegates the central park implementation to A. B owns the rest of World and client UI.


## Central park asset kit

Start with the approved map image and the existing Park builder. Use these as geometry donors or references within the assigned park footprint.

| Feature | Asset source and use |
|---|---|
| Slide and swings | [Roblox Suburban template](https://create.roblox.com/docs/resources/templates#suburban). Inspect its existing playground equipment in a scratch place. Extract only the slide, platform, support and swing geometry that fits the red-and-blue equipment in the reference. |
| Paths and park furniture | [Roblox Synty City Pack](https://create.roblox.com/store/asset/6933556508/Synty-City-Pack), asset `6933556508`. Use the modular park pieces as a small coherent kit. Fit the current sidewalks, crossings and R15 routes. |
| Black lamps, seats and planters | [Roblox City Props Pack](https://create.roblox.com/store/asset/6370681139/City-Props-Pack), asset `6370681139). Keep selected geometry and inspect for embedded scripts. A [SuburbanStudy RBXM](../../../../assets/template-donors/SuburbanStudy.rbxm) with a usable bench is already in Git and was uploaded as `108421953981709`. Extract the bench only. Leave the donor's embedded Sound and unrelated objects in staging. |
| Park trees and planting | [Roblox Forest Pack](https://create.roblox.com/store/asset/6432306802/Forest-Pack) for selected foreground foliage and flowers. Use [Synty Nature Pack](https://create.roblox.com/store/asset/6933438443/Synty-Nature-Pack) for a lighter matching set. Use restrained groups around the paths and fountain so routes stay visible. |
| Fountain | Use the courtyard fountain in [Anime Battle Academy Modular Kit](https://create.roblox.com/store/asset/136142730753105) as a shape candidate. A native stone basin, pedestal and water jet built to the reference are a good fallback. |
| Pond bridge, gazebo, play equipment and seating silhouettes | [Low Poly Playground & Park Pack by reodesuxz](https://reodesuxz.itch.io/low-poly-playground-park-pack). Review `small_bridge.glb`, `gazebo.glb`, `pond_ducks.glb`, `slide.glb`, `swing_set.glb`, `climbing_frame.glb`, `park_bench.glb` and `picnic_table.glb` as visual references. Use native wood, stone and metal geometry for the production build unless the owner separately releases those models. |
| Pavilion and stage | Build the pergola with timber posts, rafters and a planted edge. Build the curved-shell stage and steps to the reference using native primitives or approved project geometry. |

The original park ZIP is already staged on the owner's Mac and passed offline archive and antivirus checks. Its selected GLBs also passed format validation. Studio import, scale and collision did not run. The creator restricts standalone asset redistribution. Use the creator's download link for reference and keep that ZIP and raw GLBs out of Git and the production build.
