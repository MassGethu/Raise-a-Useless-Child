# B6 · Notices, audio, VFX and competition presentation

Paste this into a separate Manus Max chat on **Account B**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Build feedback on top of v1 Notice and competition state. Use the staged B audio pack and owner-approved Roblox IDs. Keep all feedback usable with sound muted.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_B.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-b6`. Writable production scope: `src/client/Main.client.lua` and `src/client/UI/**`. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Sabotage feedback.** Write clear distinct notices for attacker and recipient and show who earned Menace. Test displays with a mock opponent.
2. **Backfire feedback.** Distinguish minor and major beneficial outcomes with visible cues naming the beneficiary. Keep target and attacker text clear.
3. **Blocked feedback.** Show the blocked outcome and defending player's feedback when applicable. Reuse the dry tap without duplicate playback.
4. **Competition banner.** Build countdown and event labels from server-compatible time and phases. Keep timing accurate across Sync and late join.
5. **Results panel.** Build winner and competition result display. Use the School UI donor only for layout ideas and visual elements.
6. **Audio routing.** Bind purchase, disruption, blocked, backfire and results cues using existing events. Deduplicate repeated views and stable event IDs.
7. **Shop and shield audio.** Bind subtle taps, shop open/close, rejected action and shield cues. Respect mute and protect against missing audio IDs.
8. **VFX.** Build lightweight local effects for positive and negative feedback, with clear shapes and colour contrast. Avoid obscuring player controls.
9. **Accessibility check.** Verify muted play still communicates action outcomes and deadlines. Check text legibility and motion on phone presets.
10. **Presentation delivery.** Provide cue-to-ID mapping or pending approvals, a fixture build, mute test evidence and instructions for binding B5's UI shell.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
