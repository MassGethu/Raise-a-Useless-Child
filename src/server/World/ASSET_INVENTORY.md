# Person B asset inventory

Primary visual reference: owner-supplied `main-map-reference.png` on GitHub main under `docs/handoffs/next-round/`. Production geometry is original Roblox-native primitives, reconstructed by the World modules through the unchanged root Rojo mapping. There are no donor packages, mesh downloads, third-party scripts or GLBs in this world source.

## Additional donor checks actually performed

On 2026-12-03, the official [Synty City Pack](https://create.roblox.com/store/asset/6933556508/Synty-City-Pack), creator Roblox, was loaded into `ServerStorage.DonorQuarantine` of the separate local `PersonB-SCRATCH.rbxlx`. It contains 332 MeshParts, no LuaSourceContainers and no PackageLinks. ParkBench_01, Car_Medium_01 and Shop_01 were copied to a comparison scene. The bench and blue car rendered. The shop was captured from its rear, so facade approval is not claimed. Selected comparison scales were respectively 7.237×3.648×2.170, 8.232×6.557×17.310 and 17.5×10.689×19.376 studs. All share texture `6404145093`; mesh IDs are `6404088849`, `6404112733`, `6873427987`. No donor media is retained in production. Hull/default donor collisions were not accepted as avatar traversal evidence.

The [Modern City kit](https://create.roblox.com/store/asset/13168370735/Modular-Building-Kit-Modern-City), creator Roblox, was loaded separately into the same quarantine. Its full hierarchy contains 3025 MeshParts, 327 Parts, 2165 SurfaceAppearances, 734 Textures, 1283 Models, eight bench scripts and four Sounds. It is not a clean production component. The inspected 7.5-stud window module is 45 studs tall in the prefab hierarchy. The production school instead uses original brick primitives and native windows. [Official modular-environment documentation](https://create.roblox.com/docs/tutorials/use-case-tutorials/modeling/assemble-modular-environments) was read for the modular scale/material comparison.

At most one additional official pack per family was inspected. No community house, bridge or arcade donor was imported. The staged SuburbanStudy, SchoolFrontage and SchoolUI remain reference donors, not shipped dependencies. No scripts or package links were copied into the production tree.

## Audio

The owner staged fourteen mono 44.1 kHz PCM WAVs in `PERSON_B_ATTACHMENTS.zip`. Purchase, disruption, blocked, backfire and competition-resolved are original cues. Nine supplemental cues derive from Kenney Interface Sounds, CC0, via the Calinou repack revision `4596a49eaf5a533948d49a47467f606bcdea70ff`. See https://kenney.nl/assets/interface-sounds and https://github.com/Calinou/kenney-interface-sounds/tree/4596a49eaf5a533948d49a47467f606bcdea70ff . WAVs are not Roblox runtime asset IDs. Approved sound IDs and experience permissions are pending; no new audio was uploaded or represented as verified audible playback. Missing IDs must remain quiet, with visual feedback retained.

The unverified third-party park GLBs and their source ZIP are excluded by the owner's current instruction. No paid assets, external AI inference, credentials or player data are included.
