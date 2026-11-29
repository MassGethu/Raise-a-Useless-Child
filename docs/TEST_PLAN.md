# Test plan

## Setup

Run the README build, open the place in Studio, and verify the three mapped folders in Explorer. Optionally check plugin sync. Start one server with two clients and confirm both connect. The empty baseline has no gameplay.

## Integrated acceptance

1. Two clients join with separate plots and NPCs, earn Cash, buy an affordable textbook and see an NPC reaction. Reject unaffordable and duplicate purchases and malformed requests. Verify Cash and Menace only change on the server.
2. Use starter sabotage on a neighbour and verify both clients see the outcome, the attacker receives Menace once and the victim recovers. Reject self, distant, inactive, protected and cooldown targets. Exercise each defence and all five sabotage actions.
3. Force minor and major backfires through server test config. Verify visible benefits and zero attacker Menace. Replay an action, repeat attempts in quick succession and test the rolling pair cap.
4. Run both competitions in short-interval mode. Check announcement, stat scoring, tie rules, one reward and return to normal. Disconnect an entrant during preparation.
5. Disconnect and rejoin, including during an active effect. Verify no orphaned plot, child, effect or duplicate reward. In a separate authorized published test experience, verify retained progress, failed-load write protection and rejection of stale saves.
6. Check a six-client run if resources permit. Use Studio mobile emulation for shop, HUD, sabotage controls, feedback and competition UI. Capture build hash, environment, expected/actual result and known limitations.

CLI place builds establish buildability. Record Studio runtime and persistent storage observations separately.

## Runtime handoff (Studio not reachable from the integration environment)

The integration environment built and audited the place but could not open
Roblox Studio, so every runtime check above is pending. The operator runs:

1. `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx`
   (Rojo 7.6.1, verified: 319,078-byte XML place).
2. Open the place, press Test > Start with Players = 2.
3. Run acceptance steps 1–5 above. Set `Config.test.forceOutcome` to
   `disruption`, `minor_benefit` and `major_benefit` in turn to force each
   sabotage outcome.
4. Record expected and actual results with the tip hash, then check mobile
   emulation (step 6).
