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

## School interior photo references

These are photographs for visual reference. Recreate the architectural cues with our own signage and furnishings.

| Room | Picture | What to use |
|---|---|---|
| Reception · Burges High School, Texas | ![Burges High School front desk](https://www.brianwanchophotography.com/el-paso-photographer/2024/01/el-paso-interior-photographer-01.jpg) | A staffed-looking front desk with wood accents, a desktop workstation and our school name on the wall. [Project photo](https://www.brianwanchophotography.com/blog/2023/03/architectural-photography-of-burges-high-school/el-paso-interior-photographer-01/) |
| Corridor · St. Bede Academy, Illinois | ![St. Bede corridor with lockers](https://images.squarespace-cdn.com/content/v1/5f5b93545d21804360f849b2/b32be5eb-6bcf-4346-a9fe-b09440e48b43/IMG_6982.jpg?format=1000w) | Lockers, terrazzo-style floor, wood door frames and clean ceiling lights. Use this as the primary palette and material reference. [Architect’s gallery](https://www.studiokarchitecture.com/our-work/st-bede-academy) |
| Classroom · Dougherty Valley High School, California | ![Dougherty Valley classroom with rows of desks facing a whiteboard](https://www.cei.com/sites/default/files/DoughertyValleyHighSchool_2.jpg) | Rows of individual desks, side windows and a broad whiteboard. Leave a clear central aisle and space for exam feedback. [Project gallery](https://www.cei.com/our-work/dougherty-valley-high-school) |
| Library · Roosevelt High School, Hawaiʻi | ![Roosevelt High School library with yellow chairs and perimeter bookshelves](https://3.files.edl.io/125b/24/07/24/225349-f50d383c-c1d6-4dae-8d19-16270268f89e.jpg) | Bookshelves around the walls, low study tables and bright seating. [School library gallery](https://www.roosevelthigh.org/apps/pages/index.jsp?pREC_ID=1745892&type=d&uREC_ID=1608887) |

### Roblox interior donors

- [Roblox Suburban template](https://create.roblox.com/docs/resources/templates#suburban). The existing school contains library and principal’s office references and textbooks. Use selected props and room-layout cues in the existing brick school.
- [School by EndorsedModel, asset 367778299](https://create.roblox.com/store/asset/367778299/School). Full classrooms, library, study hall and principal’s office. The listing reports about 618,000 triangles and 39 scripts. Inspect in a scratch place and pull only compatible geometry. Build the room layout ourselves.
- [Anime Battle Academy Modular Kit, asset 136142730753105](https://create.roblox.com/store/asset/136142730753105). Candidate desk, chair, blackboard and vending machine meshes. Use a small matching set after checking scale and descendants in Studio.
