# B3 · Sabotage, backfires and Menace

Paste this into a separate Manus Max chat on **Account B**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Implement all five sabotage actions and v1 server validations. Use fake NPC and Economy to test each outcome without waiting for A.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_B.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-b3`. Writable production scope: `src/server/MultiplayerService.lua` and `src/server/Multiplayer/**`. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Starter candy.** Implement free candy, its visual effect ID and correct reaction through NPC. Confirm no balance or charge mutation for starter entry.
2. **Gaming console.** Implement gaming distraction and a distinct positive gaming backfire. Confirm base stat remains consistent with Economy result.
3. **Drum kit.** Implement an obvious short interruption and a distinct benefit response. Enforce expiry with the agreed maximum.
4. **Fake homework.** Implement a readable school-themed disruption and a beneficial alternative. Keep all effects reversible or valid stat gains.
5. **Toy monkey.** Implement a toy disruption and alternate beneficial reaction. Avoid adding new remote shapes or direct profile access.
6. **Attempt validation.** Validate attacker and target sessions, self target, child PrimaryPart, item, distance and charge preconditions before mutation.
7. **Cooldown and cap.** Implement attacker cooldown, victim spacing and rolling two rewarded hits per pair. Verify boundary behavior with a controlled clock.
8. **Outcome and grant.** Use 70/25/5 configured selection, one server-derived grant per disruptive success and zero Menace on both benefits.
9. **Notices and cleanup.** Send outcome-specific notices to attacker and target, retain accepted attempt deduplication and clean state on leave.
10. **End-to-end sabotage review.** Force all outcomes in scratch, test invalid actions, confirm exact deltas, and document all contract effect IDs and B4 seams.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
