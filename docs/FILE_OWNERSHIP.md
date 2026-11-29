# File ownership

| Owner | Branch | Exclusive paths |
|---|---|---|
| NPC Engine | `work/npc` | `src/server/NPCService.lua`, `src/server/NPC/**` |
| Economy and Persistence | `work/economy` | `src/server/EconomyService.lua`, `src/server/Economy/**` |
| Multiplayer and Competitions | `work/multiplayer` | `src/server/MultiplayerService.lua`, `src/server/Multiplayer/**` |
| World and Assets | `work/world` | `src/server/WorldService.lua`, `src/server/World/**` |
| UI and Polish | `work/ui` | `src/client/Main.client.lua`, `src/client/UI/**` |
| Integration | `main` (owner-approved merges) | All other paths, including `src/server/Main.server.lua`, `src/server/Integration/**`, `src/shared/**`, root configuration and docs |

Coordinate configuration additions with Integration via proposals in branch reports. A fix to another owner's path needs an explicit handoff and a paused conflicting edit. Sub-agents receive disjoint subsets of their parent's paths.
