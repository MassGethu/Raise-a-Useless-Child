See [current integration progress](EIGHT_PLAYER.md) for the eight-player build.

# Setup status

Updated 2026-11-29 after integration merge of all seven open PR branches.

- Rojo 7.6.1 Linux build of `default.project.json` passes. The place XML holds
  `ServerScriptService.GameServer.Main` (Script),
  `StarterPlayer.StarterPlayerScripts.GameClient.Main` (LocalScript), 38
  ModuleScripts and `ReplicatedStorage.Shared`.
- All 40 Luau files compile with `luau-compile` (no syntax errors).
- `tools/contract_audit.py` passes: 27 contracted service calls, 5 client
  actions, 15 reply codes, 18 catalog entries and both competition IDs.
- Roblox Studio was not reachable from this environment, so runtime evidence
  (two-client loop, six plot claims, durable saves, mobile layout) is pending.
  See [TEST_PLAN.md](TEST_PLAN.md) for the operator steps.
- GitHub access confirmed through the owner's `Jarvis-J-Jacob` account.
  Baseline `a080a44` (main), integration tip reported in
  [handoffs/PERSON_A_REPORT.md](handoffs/PERSON_A_REPORT.md).
