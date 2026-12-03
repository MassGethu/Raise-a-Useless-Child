# A6 · Shared catalog, configuration and integration contract review

Paste this into a separate Manus Max chat on **Account A**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Build the data and configuration layer and review both halves for contract drift. Use frozen v1 as the authority. Report discrepancies and fallback defaults without inventing remotes.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_A.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-a6`. Writable production scope: `src/server/Main.server.lua`, `src/server/Integration/**`, `src/shared/**`, and Integration-owned validation tooling. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Parenting catalog.** Write all ten item entries, concise gameplay descriptions and affordable starting progression. Preserve the default textbook price.
2. **Sabotage catalog.** Define all five catalog entries with the correct kind and starter candy rule. Keep effect semantics in B rather than embedding them in UI metadata.
3. **Defence catalog.** Define all three defence entries and agree on display behavior for durations. Keep committed tunables in Config.
4. **Core config.** Centralize starter balances, income, range, cooldown, cap, protection and outcome probabilities from v1.
5. **Competition config.** Specify school event durations and reward defaults where unspecified. Separate short test timing from runtime defaults.
6. **Readiness review.** Audit session identity, pre-ready Sync and join/leave ordering against the architecture. Produce concrete findings with paths or fixture results.
7. **Service contract review.** Compare required dot-call APIs and injected dependencies across any available branches. Provide minimal compatibility changes in owned files.
8. **Snapshot review.** Use fixtures for snapshot, ActionResult and Notice. Verify type compatibility, timestamps and revision behavior with B's UI contract.
9. **Balance check.** Walk through an early five-minute player sequence using current tunables, ensuring candy is accessible and successful sabotage pays once.
10. **Config and catalog packaging.** Provide a source branch, decision table and merge notes. Run a consistency check for duplicates and unknown IDs and report it.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
