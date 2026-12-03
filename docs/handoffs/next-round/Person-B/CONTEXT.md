# Person B · Main map, player experience and Roblox assets

## Released gameplay baseline

Both workstreams start from [`febc507bc137f400d1ead53356e081c9b96d94cc`](https://github.com/MassGethu/Raise-a-Useless-Child/commit/febc507bc137f400d1ead53356e081c9b96d94cc), tagged `gameplay-baseline-v1`. The owner has released this commit for implementation. Read these handoffs and the map reference from GitHub `main`. Create your implementation branch from the gameplay hash, rather than from the documentation branch. This is the shared development starting point. Studio acceptance and publishing remain separate.

The [owner's image](../main-map-reference.png) is the primary reference. Match the composition and player-height read. Six pastel gabled homes sit to the west, a fountain and playground anchor the park, a brick clock-tower school and neon arcade mark the northeast, and colourful shop fronts face the foreground street. Keep the sports field visible and use the lake, wooded hills, water tower and hillside title as backdrop.

## Creator Store asset matches

These are verified public listings and donor leads. Check the thumbnails and selected objects against the reference in a scratch place. Listing verification does not establish Studio compatibility, media access, collision or exact visual match.

| Reference feature | Candidate and extraction |
|---|---|
| Pastel gabled houses, porch and white fence | [Roblox Suburban template](https://create.roblox.com/docs/resources/templates#suburban) and the existing SuburbanStudy donor `108421953981709` for frame, driveway and props. Compare the two community exterior candidates [Suburban House](https://create.roblox.com/store/asset/317197851/Suburban-House-camcool12354) and [Beautiful Suburban Home](https://create.roblox.com/store/asset/345888391/Beautiful-Suburban-Home). Use only selected exterior geometry once inspected. Both listings flag scripts. |
| Roads, crossings, sidewalks, parked cars, shop frontage and park pieces | [Roblox Synty City Pack](https://create.roblox.com/store/asset/6933556508/Synty-City-Pack). Start with its modular roads and sidewalks, shop fronts, park pieces and static vehicles. Match marking widths and curb shapes across the district. |
| Brick school, retail bays, trim and striped awnings | [Modern City building kit](https://create.roblox.com/store/asset/13168370735/Modular-Building-Kit-Modern-City) and [Modern City Materials](https://create.roblox.com/store/asset/13168345645/Modern-City-Materials-Pack). Use PaintedBrick and selected window/wall bays. Compare the existing SchoolFrontage donor `70444907477046`. Build the clock tower, symmetrical entrance, steps and roofs to match the image. |
| Benches, black street lamps, planters and mailboxes | [Roblox City Props Pack](https://create.roblox.com/store/asset/6370681139/City-Props-Pack). Select a single matching street-light family and reuse it. Listing flags scripts. |
| Dense park foliage and wooded skyline | [Roblox Forest Pack](https://create.roblox.com/store/asset/6432306802/Forest-Pack) for front-of-camera trees and garden detail. [Roblox Synty Nature](https://create.roblox.com/store/asset/6933438443/Synty-Nature-Pack) for a lighter consistent set if Forest Pack foliage is too dense. Test one palette and silhouette family before repeating assets. |
| Round fountain and park bridge | Compare the courtyard fountain in [Anime Battle Academy Modular Kit](https://create.roblox.com/store/asset/136142730753105) and the deck/rail silhouette in [Wooden Bridge](https://create.roblox.com/store/asset/95101443389908/Wooden-bridge-forest-river-crossing-path). Bridge listing flags scripts. Rebuild either with primitives if the donor shape or detail clashes. |
| Playground and sports field | Start with Roblox Suburban's playground pieces and the Synty modular park parts. Build the red/blue slide tower, swings, bleachers and painted track to the reference palette. |
| Arcade interior | [Arcade Machines](https://create.roblox.com/store/asset/10161878169/Arcade-Machines) is a community cabinet donor. Build the original controller roof sign and Neon trim in Studio. |

Create the Toys blocks and teddy silhouette, Safehome shield, Café cup, Pranks rooftop topper, arcade controller, school clock, and hillside lettering as original landmarks. Use the reference for their scale and shape. Obtain B's visual approval of an overhead and street-level frame before adding more prop density.

Use the owner-released baseline and [World packet](../../../agents/WORLD_AND_ASSETS.md). The previous [B1 branch](https://github.com/MassGethu/Raise-a-Useless-Child/tree/d0d8866) can supply working plot lifecycle and construction patterns. The new image determines the visual design. Person A owns the central park in this round. Your current visual priority is the six residential lots and Toys storefront.

## Player experience, mobile UI and feedback

Use the [main map reference](../main-map-reference.png) to make the first session coherent. You deliver the world and client experience. A delivers gameplay and the candidate. You own client UI, controls, notices, VFX, audio and the first five minutes. Review the [UI ownership packet](../../../agents/UI_AND_POLISH.md) and [frozen contracts](../../../CONTRACTS.md).

Reuse the verified B5 mobile layout work and compare the combined [B5/B6 presentation tip at df6d404](https://github.com/MassGethu/Raise-a-Useless-Child/tree/df6d404). The older visual review used a mock server. Verify the selected code against A's real candidate. The owner can provide the staged 14 WAVs and SchoolUI donor `111935698913817`. Use approved Roblox sound IDs for runtime audio.

Toys leads to parenting items, Safehome to protection and Pranks to sabotage. School and arcade represent the maths exam and gaming tournament. Keep Café decorative. Use world signage and prompts so players learn where to go by moving through the town.

## Expanded Toys interior references

- [Vuena Toy Store Kit](https://vuena.itch.io/toy-store-kit) is the primary visual reference. Study the furnished demo for stocked gondolas, wall displays, play tables and checkout. The full GLB/FBX kit is paid. The creator also lists a free sample of 15 CC0 toys.
- [Kenney Mini Shop](https://kenney.nl/assets/mini-shop) is the free CC0 fixture candidate for shelving and checkout. [Roblox UGC Homestore](https://create.roblox.com/docs/marketplace/homestore) is a Studio-native reference for modular retail spaces and display islands.
- [Kenney Toy Car Kit](https://kenney.nl/assets/toy-car-kit) and [Brick Kit](https://kenney.nl/assets/brick-kit) supply CC0 display stock. Add plush, puzzles, boxed games, toy robots and blocks so the shelves read as a toy shop. Inspect imports in a scratch place.
- Use our existing desk, monitor and keyboard proportions as a starting point for the reception computer. Staff reception and checkout with two original static or idle [Roblox R15 rigs](https://create.roblox.com/docs/studio/rig-builder).
