# Test plan

## Setup

Run the README build, open the place in Studio, and verify the three mapped folders in Explorer. Optionally check plugin sync. Start one server with two clients and confirm both connect. Use a fresh local file to avoid cached modules and built geometry.

## Integrated acceptance

1. Two clients join with separate plots and NPCs, earn Cash, buy an affordable textbook and see an NPC reaction. Reject unaffordable and duplicate purchases and malformed requests. Verify Cash and Menace only change on the server.
2. Use starter sabotage on a neighbour and verify both clients see the outcome, the attacker receives Menace once and the victim recovers. Reject self, distant, inactive, protected and cooldown targets. Exercise each defence and all five sabotage actions.
3. Force minor and major backfires through server test config. Verify visible benefits and zero attacker Menace. Replay an action, repeat attempts in quick succession and test the rolling pair cap.
4. Run both competitions in short-interval mode. Check announcement, stat scoring, tie rules, one reward and return to normal. Disconnect an entrant during preparation.
5. Disconnect and rejoin, including during an active effect. Verify no orphaned plot, child, effect or duplicate reward. In a separate authorized published test experience, verify retained progress, failed-load write protection and rejection of stale saves.
6. Check an eight-client run if resources permit. Use Studio mobile emulation for shop, HUD, sabotage controls, feedback and competition UI. Capture build hash, environment, expected/actual result and known limitations.

CLI place builds establish buildability. Record Studio runtime and persistent storage observations separately.

## Regression checks

Run `python3 tools/contract_audit.py` with luau-compile on PATH, `python3 tools/server-tests/run.py` with the Luau CLI, and `git diff --check`. Run `tools/EightChildren.lua` from the Studio Edit command bar on a disposable build. Use a fresh build before Play so the runtime creates its own prompt connections.

In a disposable copy only, set config.multiplayer.testOverrides.forceOutcome before service initialization to force a prank. No override belongs in the release build. For local multiplayer use Studio's Server & Clients mode or StudioTestService with separate client scripts. Run the house fixture as described in tools/RunHouseLevel2Tests.lua.
