# Focused Person B delivery — house levels 2 and 3

Branch: `codex/house-levels-2-3`.
Exact owner-issued baseline: `7aa930701cbda8a0bdb84ff9ba09124cc870e0f1`.
Implementation commit: `2a75c3487f4238a0eda7da1d56dc012bf0847b4d`.
Final branch tip and artifact SHA256 values are recorded in the generated delivery manifest (the report commit cannot contain its own hash).

## Changed paths

Only new files under `src/server/World/HouseUpgrades/`: `Architecture.lua`, `Furnishings.lua`, `init.lua`, `Preview.lua`, `README.md`, and this report. No existing source, root configuration or shared documents were edited. No other workstream was merged.

Level 2 has two bedrooms, a separate child study and combined living/kitchen room, with a central hall and longitudinal gable. Level 3 has three bedrooms, a larger study/library with a reading bench, open family/kitchen space, transverse main roof, library cross-gable and enhanced covered entrance. Matching muted blue siding makes the comparison with the accepted starter house readable. Optional pastel paint is supported. Models contain native anchored primitives and modest lighting; no external runtime/asset dependencies.

The builder is side-effect-free at require time and requires an explicit parent, local plot frame and level. Production never requires or calls it. Six Level 1 homes, plot identities, marker transforms, gameplay, catalogs, remotes and saving remain unchanged. The study-growth feature is a proposal only. See `README.md` for API, layouts, dimensions, collision and preview instructions.

## Checks actually run

- Rojo **7.6.1** clean build succeeded. All **75/75** Luau source files compiled (compilation, not a claim of static type analysis).
- Frozen contract audit passed: **28 service calls, 5 actions, 15 codes, 20 catalog IDs**.
- Scratch module byte counts and DJB fingerprints matched the committed source. Final clean XML/source identity is audited in the delivery manifest.
- Offline source-executing geometry harness: zero require-time instances; both native-part envelopes fit the 38×34 lot; frozen child rectangle remains clear; conservative radius-1.1 room connectivity passed.
- Studio edit fixture: **12/12** variant/plot combinations fit the lot, have only anchored parts, and have no collidable intrusion into copied child Bounds. Level 2: **398 parts / 63 collidable**. Level 3: **435 / 68**.
- Studio Play: real R15 clones walked physical routes at **all six frozen plot transforms for each level**, with no jumps or between-room teleports. **12/12 cases, 210/210 waypoint arrivals passed**. Each case used one explicitly labelled yard setup teleport, then Humanoid movement. Final checks required `MoveToFinished=true`, ≤1.2 studs horizontal and <1 stud vertical error; actual maximum horizontal arrival error was **0.970645**.
- Normal R15 player W/A/S/D input passed Level 2 entry, study, both bedrooms, living/kitchen and exit. Level 3 entry/library and child-bedroom movement also passed. A repeated, bounded Level 3 front-door entry/exit passed at 100 health with exact X/Z checks. This was real keyboard input, not a teleport labelled traversal.
- Live six-plot marker audit: PlayerSpawn, ChildSpawn and Bounds position error was **zero for every plot**; Bounds size remained **16×12×10**.
- Actual Studio three-level comparison, matched front/back, roof-off plan and study-room captures were inspected. Screenshot tool returned them inline in the task conversation, not as exported image files. Capture IDs and camera recipes are included in the delivery evidence. Roofs were restored and scratch Play stopped before a local save. No publishing occurred.

## Honest limitations and observations

The navigation tool could not compute a route to the Level 2 study; normal keyboard movement and server Humanoid routes did pass. This does not establish navmesh pathfinding or child access to the study. Existing child wandering bounds are outdoors and unchanged. Integration must separately design indoor child navigation before claiming a functioning study activity.

Level 3 uses a narrow lot: minimum lateral roof margin is .65 stud. Bedroom door approaches should be reasonably centred. An off-centre keyboard approach touched the jamb; centring allowed entry, with the avatar briefly stepping against the bed base. Standard physical routes reached all bedrooms without jumping. Very large/scaled R15 bodies were not tested.

The initial physical-test harness used a distance-only <.8-stud arrival threshold and incorrectly rejected normal Humanoid stopping at about .85 studs. That run was not counted as passed. The rerun used the engine arrival event and bounded positional validation, rather than relabelling the original failures. One long keyboard-exit observation was discarded because it showed a respawn at the live plot; the shorter, independently verified Level 3 entry/exit repeat passed.

No multi-client integration, mobile controls, live saves, comprehensive body-scale testing, Luau static type analysis or child automatic indoor pathfinding was run. Those are not required to claim the standalone geometry build, and they are not claimed here.

## Integration and blockers

No shared contract change is required or assumed. Only propose a controlled future call to `HouseUpgrades.build(parent, unchangedPlotFrame, level)` after Integration owns the decision and exact Level 1 decorative replacement boundary. Never delete the plot or marker model wholesale, and never automatically replace players' starter homes in this delivery. No purchase price, unlock state, save field, remote, gameplay bonus or child activity is added.

No code/build dependency blocker remains. Navmesh/child indoor routing and future upgrade integration remain outside scope. Screenshot image-file export was unavailable through the screenshot tool; inline captures and reproducible camera recipes are supplied instead. Credit usage is not exposed, so no numeric credit-spend claim is made.
