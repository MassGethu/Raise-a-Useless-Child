# A7 · Verification engineering and release candidate packet

Paste this into a separate Manus Max chat on **Account A**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,600 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Build reproducible integration checks and a release evidence packet. Use scratch harnesses until both halves are available. Keep checked-in test tooling within Integration ownership.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_A.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-a7`. Writable production scope: `src/server/Main.server.lua`, `src/server/Integration/**`, `src/shared/**`, and Integration-owned validation tooling. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Build smoke.** Run the documented Rojo build and inspect server, shared and client mappings. Record tool version, build path and input tips.
2. **NPC assertions.** Drive contract fixtures for all child reactions, movement bounds and cleanup. Record which checks depended on a stub.
3. **Economy assertions.** Exercise item purchase, income, replay protection and volatile profiles. Confirm expected numeric deltas.
4. **Lifecycle assertions.** Exercise six claims, rejoin and respawn and validate that plot reuse and late events work as expected.
5. **Multiplayer assertions.** Use existing contract fixtures for valid sabotage, protection, expiry, two benefits and reward totals.
6. **Competition assertions.** Run both event types, ties, disconnect and repeated resolution. Verify unique grant IDs.
7. **Transport regression.** Check legitimate malformed input handling, strict request fields, stable response codes and exactly-once result publication.
8. **Two-client evidence.** If Studio is available, run the textbook and sabotage loop and capture observations from both clients. Identify blocked prerequisites precisely.
9. **Mobile and save evidence.** Run touch checks and owner-authorized durable checks if available. Record symptoms, inputs and expected/actual values.
10. **Release packet.** Assemble baseline, branch tips, build steps, merge order, known gaps and failing cases. Provide useful checks even without B's branch.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
