# A4 · Economy, prices and recurring income

Paste this into a separate Manus Max chat on **Account A**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Implement wallet and purchasing behavior on the frozen Economy interface. Use an in-memory profile adapter for independent verification. Coordinate a narrow profile storage seam in handoff notes for A5.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_A.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-a4`. Writable production scope: `src/server/EconomyService.lua` and `src/server/Economy/**`. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Wallet and profile defaults.** Implement exact starter Cash and Menace defaults with safe copy boundaries. Verify public/progress reads cannot mutate stored tables.
2. **Permanent purchases.** Implement buyItem, ownership checks and active item updates. Test the first textbook purchase for 50 Cash and duplicate rejection.
3. **Sabotage charges.** Implement buyCharge and consumeCharge with bounds and starter candy behavior. Verify no charges go negative or change on rejected attempts.
4. **Defence spending.** Implement spendDefence with catalog-kind validation and atomic balance changes consistent with the contract.
5. **Currency validation.** Validate costs and currency fields centrally, including invalid numeric values. Verify both-currency purchases either complete together or leave funds intact.
6. **Passive income.** Implement the five-Cash five-second starter loop using active ready sessions. Cancel reliably on leave and avoid duplicate tick loops.
7. **Exactly-once grants.** Implement server grant validation and bounded deduplication. Test repeat competition and sabotage grants using legitimate request fixtures.
8. **Progression stats.** Implement bounded increaseBaseStat and preserve valid legacy v1 values carried in loaded profiles.
9. **Catalog consistency review.** Compare all IDs and prices with v1 and identify explicit balance decisions for A1 Config. Include successful and rejected examples.
10. **Economy harness.** Run purchases, charge exhaustion, income, replay and reconnect in a stand-alone harness. Export the in-memory/production storage seam and test evidence.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
