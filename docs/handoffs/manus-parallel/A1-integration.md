# A1 · Integration and server lifecycle

Paste this into a separate Manus Max chat on **Account A**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Implement the production composition root and transport boundary. Prove boot, join, ready, respawn, leave and shutdown in a temporary harness. Do not wait for B modules. Use local contract doubles for independent tests.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_A.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-a1`. Writable production scope: `src/server/Main.server.lua`, `src/server/Integration/**`, `src/shared/**`, and Integration-owned validation tooling. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Bootstrap.** Implement module loading, dependency injection, initialization order and bounded startup. Boot twice in the harness and prove handlers and timers register once.
2. **Join lifecycle.** Implement session generation and load → claim → spawn → restore → ready. Verify failed load, full plots and spawn failure roll back the resources acquired.
3. **Leave and respawn.** Wire current avatar and CharacterAdded, disconnect callbacks on removal, invalidate sessions before cleanup and serialize close/reopen. Test stale callbacks after rejoin.
4. **Remote setup.** Create the four contracted RemoteEvents under ReplicatedStorage.GameRemotes. Verify names, types and handler registration before initial Sync.
5. **Payload validation.** Validate action, required fields, known IDs, request ID length and target attributes. Use only contract-shaped client intent and return stable rejection codes.
6. **Request dispatch.** Route all six actions to their domain services. Equip after successful purchases and resolve sabotage targets only from ready active sessions.
7. **Request limits.** Implement bounded per-session rate limiting and request deduplication. Verify replay and rejection leave balances unchanged.
8. **Snapshot publication.** Build complete v1 snapshots, including pre-ready empty maps, increasing revisions and updates after mutations and timed changes.
9. **Notices and public time.** Route approved notices only to relevant clients and preserve server-compatible timestamps. Check attacker and target delivery in the harness.
10. **Integration review.** Assemble the server entry and scratch doubles, review actual injected keys against v1, run the mapped build and deliver the dependency and merge notes.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
