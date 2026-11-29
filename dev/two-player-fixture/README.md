# Two-player integration fixture

This is a temporary, standalone Rojo place for testing the first multiplayer gate while the production neighbourhood is being built. It only creates `Workspace.Neighbourhood` at server start and does not modify `src/` or the production Rojo mapping.

## Build

From the repository root:

```sh
rojo build dev/two-player-fixture/default.project.json -o build/RaiseAUselessChild-TwoPlayerFixture.rbxlx
```

Open `build/RaiseAUselessChild-TwoPlayerFixture.rbxlx` in Roblox Studio. Start a local server with two clients, then run the integration server/client scripts against this place. The fixture script creates the world before players join.

If Rojo is not installed, open `dev/two-player-fixture/default.project.json` in a Rojo-compatible workflow or create a blank place and add `src/Fixture.server.lua` as a Script under `ServerScriptService`.

## Contract surface

At runtime the fixture provides:

- `Workspace.Neighbourhood.Plots.Plot01` and `Plot02`, each with `PlayerSpawn`, `ChildSpawn`, and invisible `Bounds` BaseParts.
- Integer `PlotId` attributes (`1` and `2`) on the plot models.
- `Workspace.Neighbourhood.Shop` and `CompetitionArea` marker parts.
- `Workspace.Neighbourhood.Paths.SabotagePath`, which places the two child spawn markers within the 12-stud sabotage range while keeping plots distinct.
- A simple `Walkway` and coloured marker geometry for fast visual orientation.

`Bounds` is non-collidable, invisible, and sized to contain the plot. Spawn markers are non-collidable, anchored BaseParts and carry a `FixtureMarker` attribute.

## Integration run

1. Build and open the fixture place.
2. Confirm the Explorer path above before starting the server.
3. Load the normal integration server and client source into this place, or use the owner’s normal Studio integration setup.
4. Join with two clients. Verify each client claims a different plot and that child spawns are near the shared sabotage path.
5. Exercise spawn, range validation, starter sabotage, defence blocking, cooldowns, and competition marker discovery.
6. Record Studio multi-client results separately from the Rojo build result; this repository cannot run Roblox Studio runtime tests.

## Removal before release

Do not copy this fixture’s generated `Workspace` into the production place. Before release, remove the temporary fixture place and stop using this project file. Production should use the owner-approved neighbourhood source/mapping instead. The fixture is intentionally confined to `dev/two-player-fixture/` and can be deleted as one directory after integration sign-off.
