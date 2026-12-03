# A5 · Data persistence and save fencing

Paste this into a separate Manus Max chat on **Account A**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Implement the durable profile adapter with a fake DataStore harness. Keep platform credentials out of the task. Live tests are limited to an already authorized owner test place.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_A.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-a5`. Writable production scope: `src/server/EconomyService.lua` and `src/server/Economy/**`. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Schema sanitation.** Validate schemaVersion and normalize bounded numbers, owned items, charges and base stats. Preserve valid v1 data and separate transient fields.
2. **Load status.** Distinguish absent key, read failure and incompatible version. Confirm only a successful absent read creates a new profile.
3. **Session fencing.** Guard UpdateAsync writes with persisted ownership metadata. Exercise an old session trying to save after the new one owns the profile.
4. **Retries.** Implement bounded retries for supported load/save failures and explicit error results. Verify retry exhaustion terminates.
5. **Autosave.** Schedule bounded dirty-profile saves and prevent overlapping writes for one player. Show unchanged profiles behave correctly.
6. **Leave and shutdown.** Finalize writes with bounded time and never let a stale close overwrite a new session. Check leave during retry.
7. **Volatile Studio.** Implement an explicit volatile mode and verify it avoids production store writes. Gate durable checks behind the designated test place profile.
8. **Data adapter seam.** Produce the contract between A4's wallet and persistence adapter, including copy semantics and dirty markers.
9. **Failure test harness.** Test failed loads, stale leases, malformed data, duplicate reopen and a simulated service outage using deterministic fixtures.
10. **Persistence evidence.** Audit the storage name, key pattern and end-to-end test logs. Distinguish mock tests, Studio volatile tests and real durable observations.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
