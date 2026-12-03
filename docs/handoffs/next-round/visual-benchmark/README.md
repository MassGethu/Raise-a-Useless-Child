# Studio visual benchmark

The four images are actual Edit viewport captures of the integrated map at source merge `c59b1896b27623d5258ccb568156565c2a92bac9`. Each before/after pair shares the same camera, field of view, lighting and 1594 × 1000 capture size.

| View | Before | After | Camera → target |
|---|---|---|---|
| Plot 01 | [Original](before-house.jpg) | [House2 preview](after-house.jpg) | `(-110, 8, -43)` → `(-130, 6, -78)` |
| Toys | [Original](before-toys.jpg) | [Building1_Large preview](after-toys.jpg) | `(4, 8, 85)` → `(22, 8, 58)` |

Both views use a 55° field of view. The test used local EditableMesh previews reconstructed from the GLB geometry and material colours. The mirrored files had no embedded image textures. Studio rendering was observed. Production import, persistence, collision and approach clearance were not tested.

## Reference models

- [House2.glb](models/House2.glb) shows the desired roof, siding and window detail. Adapt the palette to muted pastels with white trim. Keep the preview's original dark roof as a starting point.
- [Building1_Large.glb](models/Building1_Large.glb) is a geometry-detail reference for Toys. Its multi-storey shape and roofline are unsuitable for the low retail bay in the approved image. Use the [approved image](../main-map-reference.png) for the Toys silhouette.

Only the two previewed files are included. They live outside the Rojo game source and are inputs for reference and evaluation. The candidate files came from the mirror's `buildings_pack_2` folder after the creator download hit a quota. The mirror attributes this folder to the Quaternius Ultimate Buildings Pack under CC0. The files were checked against the mirror's Git blob hashes. Their correspondence to specific upstream FBX files was not independently verified.

[Creator pack](https://quaternius.com/packs/ultimatetexturedbuildings.html) · [Mirror attribution and CC0 listing](https://github.com/trebeljahr/quaternius-showcase/blob/main/LICENSES.md)
