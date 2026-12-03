# Level 2 / Level 3 standalone house variants

Baseline: `7aa930701cbda8a0bdb84ff9ba09124cc870e0f1`. Branch: `codex/house-levels-2-3`.

## Integration boundary

Nothing calls this package from production. Requiring `HouseUpgrades` creates no instances, connections, timers, services or mutations. The explicit builder is:

```lua
local H = require(game.ServerScriptService.GameServer.World.HouseUpgrades)
local house = H.build(scratchParent, plotLocalFrame, 2) -- or 3
-- optional fourth argument: Color3 pastel siding
house:Destroy() -- all variant geometry is inside this one model
```

`plotLocalFrame` uses exactly the existing house convention: lot-centre origin, ground Y=0, frontage toward local -Z. Supply the existing orientation, not an additional 180-degree turn. The model is constructed detached, destroyed on construction failure, and parented only on success. `Foundation` is its PrimaryPart; use `PivotTo` for subsequent relocation, or preferably pass the final frame initially.

No `Builder`, `Houses`, `HouseDetail`, civic/park/polish, UI, gameplay, remotes, catalog or profile code is changed. The accepted six houses remain Level 1. `Preview` imports the accepted `HouseDetail` solely when explicitly requested. It is not required by the variant entry point.

**Proposed future Integration hook, not implemented:** after an authoritative upgrade decision, Integration can explicitly instantiate a selected variant in the owned plot using its unchanged frame. Replacement must separately identify decorative Level 1 geometry without deleting the Lot, PlayerSpawn, ChildSpawn, Bounds, PlotSign, attributes, or ownership. Do not blindly destroy the plot model. This work does not provide purchase, replacement or progression logic.

## Layout and geometry

Both houses have one accessible ground floor, so no stair traversal is assumed. Floor top is approximately Y=.68; exterior shell extends to Y=10.6. Entry opening is 5 studs nominal (approximately 4.82 between trim faces), 8 studs high. Interior doorways are 4.6 nominal (approximately 4.42 clear), 8 high, and remain visibly open. There are no closed door panels to walk through.

| | Level 2 | Level 3 |
|---|---|---|
| Shell width × depth | 28 × 15 studs | 34.8 × 15 studs |
| Overall native-part envelope | about 29.873 × 16.650 × 18.725 (X/Y/Z) | about 36.7 × 16.865 × 18.784 (X/Y/Z) |
| Envelope X | -14.936 to 14.936 | -18.35 to 18.35 |
| Envelope Z | -2.825 to 15.9 | -2.825 to 15.959 |
| Bedrooms | two rear rooms, separated by a 4.6-clear central hall | three rear rooms with individual entries from the front shared space |
| Shared space | front left living/kitchen; front right enclosed child study | open front-left family living and central kitchen; larger separated front-right child library |
| Silhouette | longitudinal tall gable and modest covered porch | transverse ridge, front library cross-gable, wider entrance with pilasters |
| Native BaseParts | 398 | 435 |
| Collidable BaseParts | 63 | 68 |

Lot is 38 × 34, local X ±19 and Z ±17. Level 3 has only .65 stud minimum lateral roof margin. Do not enlarge roofs, append fences, or assume extra side-yard navigation. Existing plot centres and 0/pi yaw frames are not changed. Each returned variant fits independently; integration must not stack it on top of the starter shell.

The entire frozen child movement rectangle X=-8..8, Z=-13..-3 remains clear, including decorative geometry. Porch canopy frontmost Z=-2.825 leaves .175 stud to that rectangle; it is overhead and noncolliding. Existing PlayerSpawn=(-4,3.8,-8), ChildSpawn=(4,3,-8), and Bounds size=(16,12,10), centred at local (0,6,-8), are never created or moved by the variant builder. The child's current wander bounds are OUTSIDE the house; nothing here makes the existing child enter the study.

Every room is minimally furnished to read its purpose. Beds/pillows, sofa/rug, kitchen sink/cabinets, desks, chairs, open books, pencil, bookcases and restrained lamps are native primitives. Windows are real shell apertures with collidable glass, not opaque decals. Roof ends use paired triangular WedgeParts and overlapping slope/ridge pieces. Their orientation follows the accepted starter-house construction pattern. No imported or paid assets are used.

### Collision

All parts are anchored. Foundations, shell/partitions, window glazing, porch/posts, bed bases, sofa bases, kitchen cabinets, desks and the library reading bench collide. Detail/trim, roofs, chair detail, bookcases, bedding, lamps and the open entry leaf do not. CanTouch is always false; CanQuery follows collision. Decorative bookcases and chairs are noncolliding to avoid snagging R15 movement. Roof and gable collision is intentionally disabled, not a claim that avatars can stand on roofs.

### Study proposal only

`Rooms.ChildStudy.ProposedStudyPoint` (Level 2) is at local `(8.7, 2.8, 5.4)`. Level 3 `Rooms.ChildLibrary.ProposedStudyPoint` is `(12.6, 2.8, 5.4)`. These are invisible, noncolliding, nonquerying markers, not remotes/prompts/seats or gameplay targets. Each has `ProposalOnly=true`. A possible future feature is a visible reading activity with modest study growth, but bonuses, prices, unlock rules, child movement, activity selection, saves and networking need a separate Integration-approved contract. No benefit is currently applied.

## Scratch preview only

Open a DISPOSABLE copy of the clean built place. In Studio's edit Command Bar:

```lua
local P = require(game.ServerScriptService.GameServer.World.HouseUpgrades.Preview)
P.build(workspace, CFrame.new(0,0,220))
-- Separate 12-case fixture, outside the live map:
P.buildOrientations(workspace, CFrame.new(0,0,500))
```

`build` shows accepted Level 1, Level 2 and Level 3 side by side, all with matching blue siding. `buildOrientations` reproduces all six frozen centres/yaws for each upgrade level in separate translated groups. Preview marker names are prefixed `Preview`; the fixture never mutates `Workspace.Neighbourhood.Plots`.

For a roof-off plan, temporarily set each descendant BasePart beneath a variant's `Roof` model(s) to Transparency=1; restore afterward or rebuild the fixture. The canopy can also be hidden for a completely unobstructed plan. These edits belong in the scratch session only. Delete the two `*_PREVIEW_ONLY` models to clean up. Do not publish a preview fixture.

## Checks and limitations

Initial checks: all 75 source files compiled; frozen contract audit passed (28 service calls, 5 actions, 15 codes, 20 catalog IDs); Rojo 7.6.1 clean build passed. An offline Luau harness executes the real geometry functions with explicit stubs, checks zero require-time instances, native-part envelopes, child-area collisions, and conservative ground-level connectivity using a radius-1.1 avatar disk. All named room targets are reachable after fixing two Level 2 circulation problems. This is NOT actual Studio input, physics, R15 traversal, screenshot validation, multi-client testing, or live-save verification. See the final delivery report for actual Studio evidence and remaining gaps.
