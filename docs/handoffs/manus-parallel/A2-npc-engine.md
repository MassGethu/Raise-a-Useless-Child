# A2 · Child NPC engine and rig

Paste this into a separate Manus Max chat on **Account A**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Own the R15 child body, runtime state and movement. Build a complete reusable engine that can load the action modules proposed by A3. Document a plain adapter at the seam and keep a working fallback.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_A.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-a2`. Writable production scope: `src/server/NPCService.lua` and `src/server/NPC/**`. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **R15 rig.** Create a reproducible cloneable R15 rig with humanoid, root, joints and Animator. Check PrimaryPart, OwnerUserId and PlotId in a spawned copy.
2. **Spawn and removal.** Implement spawn, remove and getChild using session identity. Clean models, event connections and tasks on leave or failed initialization.
3. **Movement bounds.** Implement reachable points inside Bounds and a position clamp or recovery for exits. Test corners and narrow paths.
4. **Path recovery.** Handle blocked movement with timeouts and a bounded fallback. Prove a child can resume activity after a stalled walk.
5. **State machine.** Implement idle, wander and activity transitions with cancellation tokens. Ensure stale tasks cannot affect replaced children.
6. **Runtime stats.** Expose stable activity and bounded stats through getState. Separate permanent baseline values from short-lived modifiers.
7. **Equip interface.** Equip by catalog ID through a shared action seam. Repeated equip and equip during disruption should select the correct next activity.
8. **Disruption and recovery.** Interrupt actions, expire effects and clear them through a single path. Check shield clear, overlapping timers and leave during disruption.
9. **Backfire visuals.** Implement benefit reactions and apply the new permanent value from Economy. Distinguish minor and major responses without writing profiles.
10. **Replication review.** Use two stub players where available, record child and prop visibility, verify cleanup and export the adapter contract for A3.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
