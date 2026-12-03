# B7 · World, multiplayer and UI acceptance sweep

Paste this into a separate Manus Max chat on **Account B**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,600 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Deliver a high-value acceptance package for the B half. Use a scratch composition and fixtures for A's services. Report exact sources and paths with every failure.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_B.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-b7`. Writable production scope: `src/server/WorldService.lua` and `src/server/World/**`; `src/server/MultiplayerService.lua` and `src/server/Multiplayer/**`; `src/client/Main.client.lua` and `src/client/UI/**`. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Map verification.** Check all six complete homes, plot identity and nearby public destinations. Capture overhead and street-level evidence.
2. **Asset verification.** Audit donor provenance and imported descendants. Check that no unapproved park GLBs or source archives are included.
3. **Collision matrix.** Test paths, door clearances, park obstacles and R15 child corridors. Record actual result per route and mark Studio-only gaps.
4. **Multiplayer fixture.** Build ready, unready, disconnecting and rejoining mock sessions with fake NPC/Economy services and a deterministic clock.
5. **Sabotage coverage.** Run all action IDs, reward once, free starter, valid defence rejection and both backfires. Compare before/after balances and charges.
6. **Defence coverage.** Verify all three defences, shield recovery, timers, relevant notifications and rejection preserving charges.
7. **School competition coverage.** Verify both schedules, scoring, deterministic tie, empty entrants, disconnect and grant once.
8. **Mobile walkthrough.** Run shop purchase, targeting, defence and result display at a phone preset or report why Studio is unavailable.
9. **Audio verification.** Listen in an authorized test place if sound IDs exist and test mute and duplicate playback behavior. Confirm UI copy works independently.
10. **Integration packet.** Combine evidence, reproducible commands, branch tip hashes and known gaps. Prioritize discussion of gameplay blockers and frozen-interface differences.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
