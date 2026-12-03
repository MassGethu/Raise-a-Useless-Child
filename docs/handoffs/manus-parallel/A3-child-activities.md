# A3 · Ten visible child activities and reaction props

Paste this into a separate Manus Max chat on **Account A**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Deliver an activity pack of small server-replicated effects. Use the existing Suburban Study donor for optional props and simple Roblox primitives for dependable fallback. Keep each activity in a separate module so A2 can integrate the pack later.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_A.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-a3`. Writable production scope: `src/server/NPCService.lua` and `src/server/NPC/**`. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Textbook.** Build a comically readable book-eating beat with attach, timed move to mouth and cleanup. Demonstrate it without a custom animation ID.
2. **Smartphone.** Build a selfie or livestream routine with a phone facing the child and a short posing cycle.
3. **Computer.** Build a seated gaming pose with a screen and short typing or gaming action. Reset pose and free the seat on interruption.
4. **Toy car.** Build a miniature taxi routine with a small car and an obvious driving or dispatch beat. Keep the prop path inside the plot.
5. **Cooking equipment.** Build a blender reaction with a visible mix cycle. Use a permitted donor or primitive blender and cleanup on cancel.
6. **Microphone.** Build a podcast performance with readable speaking gestures and a clearly held microphone.
7. **Piggy bank.** Build a piggy-bank routine with a coin-counting gesture and lightweight coin visuals.
8. **Art kit.** Build a painting action with a brush and visible canvas marks or colour change. Release all owned prop instances afterward.
9. **Dumbbells.** Build exaggerated alternating reps with low-cost reusable props. Confirm no lingering prop welds on interruption.
10. **Telescope.** Build a sky-scanning pose, then assemble a catalog-to-module index and record a demonstration or expected timing for all ten.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
