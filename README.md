# Raise a Useless Child

Integration branch for the eight-player competitive Roblox simulator. Start with the [master context](Raise_a_useless_child_MASTER_CONTEXT.md), [agent rules](AGENTS.md), and [setup status](docs/STATUS.md).

## Build and open in Studio

Use Rojo 7.6.1. Run `rokit install` if you have Rokit, or use the [official release binary](https://github.com/rojo-rbx/rojo/releases/tag/v7.6.1). Install [Roblox Studio](https://create.roblox.com/docs/studio/setup) on the owner’s test machine.

```sh
rojo --version
mkdir -p build
rojo build default.project.json -o build/RaiseAUselessChild.rbxlx
```

Open the resulting place from Studio. In Explorer, check for `ReplicatedStorage.Shared`, `ServerScriptService.GameServer` and `StarterPlayer.StarterPlayerScripts.GameClient`. For optional live sync, install the matching plugin with `rojo plugin install`, run `rojo serve default.project.json` and connect from Studio. Offline place builds need only the CLI.

The owner sets the published test experience to eight players and runs the [Studio checks](docs/TEST_PLAN.md). Publishing and credentials remain with the owner.

## Playing the integration build

Walk around your yard and open **Shop** with **B**. The 50-Cash textbook starts a reaction and adds one Cash per payout. Switch owned items for free. Use **F** near another child to try Candy, then spend Menace on pranks. Press **Q** to close. Touch players can use the on-screen controls.

Use **E** at stores or indoor Café seats, **G** for outdoor seats, **T** at school or arcade practice boards and **R** at your upgrade sign. Competitions include everyone automatically. See the [integration log](docs/EIGHT_PLAYER.md) for verification limits.
