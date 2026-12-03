# B1 · Original six-house park-centred world

Paste this into a separate Manus Max chat on **Account B**. You are the lead for this work packet. Launch **10 subagents immediately**, one per assignment below, and run their work in parallel. If Manus limits simultaneous subagents, start the maximum supported and queue the remaining named assignments in the same chat. Finish the packet yourself if delegation is unavailable. Reserve enough time to package results before the account's credit expiry. The planning allocation is **1,400 credits** for this chat. Track actual usage when Manus exposes it. If you finish ahead of budget, spend the remaining allocation on concrete verification, regression fixes, and packaging within this packet. Actual usage is controlled by Manus.

## Mission

Build the entire six-house neighbourhood in one run. Use selected parts from authorized Town & Suburb and Roblox donors. Make a new layout, road graph, style and placement. Use Studio-native primitives for park equipment or any unverified or unavailable donor.

## Working agreement

1. Read `AGENTS.md`, the project master context, `docs/MVP_SCOPE.md`, `docs/ARCHITECTURE.md`, `docs/CONTRACTS.md`, `docs/FILE_OWNERSHIP.md`, `docs/TEST_PLAN.md`, the matching workstream packets under `docs/agents`, and `docs/handoffs/MANUS_MAX_PERSON_B.md` for architecture and existing asset context. Use this packet's assignment and current credit allocation in place of the older plan in that prompt. Use the owner-released full baseline hash. Use an already authorized workstream if supplied and preserve its existing changes.
2. Suggested independent branch: `codex/manus-b1`. Writable production scope: `src/server/WorldService.lua` and `src/server/World/**`. Keep any mock service, disposable place, fixtures with fake balances, and forced outcomes in scratch or temporary locations. Account machines and chats are independent. Never wait for another chat to finish. Use v1-compatible stubs when counterparts are absent. Send compatibility proposals in the handoff when you find a gap.
3. Start the ten assignments at once. Give each subagent this mission, its exact work, a narrow owned file slice or scratch workspace, and the same baseline and frozen contract. Each returns code or an artifact, observed checks and blockers. The lead collects the results into the chat's branch or bundle. Overlap with other chats is expected. Preserve separate branch tips and export them for the later merge. Keep main and publishing under the owner's control. If multiple subagents touch the same file, keep their outputs separately and integrate what can be combined within this chat.
4. Use Roblox-native primitives or owner-provided assets. Keep the unverified park GLBs out of the Studio build. Use primitive park equipment and retain a manifest of donor IDs and selected pieces. Use the staged audio or approved Roblox IDs when applicable. Owner handles new uploads, publishing and durable-store access. Keep credentials and player data out of source and reports.

## Ten parallel subagents

1. **Map plan.** Design a compact original loop with a crescent of homes and a short angled lane. Use the kit demo only for proportions. Produce an overhead plan with destination sightlines.
2. **Roads and paths.** Build new connective streets, crossings, sidewalk and park shortcut. Verify both public destinations are reachable from every plot.
3. **House set west.** Build three readable houses with varied roofs, yards and porches. Reuse cheap parts and leave doors and routes usable for R15.
4. **House set east.** Build three visually distinct homes matching the first set's palette. Ensure all six have comparable space and approaches.
5. **Central park.** Build a custom lawn and playground landmark with swings, slide, benches and gathering space. Use primitives unless the owner has released verified GLBs.
6. **School.** Create a school at the park edge with a readable entrance, school sign and dedicated competition gathering area.
7. **Corner shop.** Create a clear shop near the main path junction with room for touch prompts and a recognizably different storefront.
8. **Plot markers.** Provide exact Plot01–Plot06 hierarchy, PlotId, PlayerSpawn, ChildSpawn and invisible Bounds. Prove all sizes and marker types match v1.
9. **Lighting and wayfinding.** Use consistent bright lighting, palette, signs and recognizable landmarks. Check phone-size views and distinguish homes without relying on color alone.
10. **World delivery.** Export Rojo assets and screenshots of the entire original layout. Verify a clean build recreates it without donor staging folders.

## Acceptance and handoff

- Compare the ten outputs with the mission and frozen contract. Run `rojo build default.project.json -o build/RaiseAUselessChild.rbxlx` where available. When the other half is missing, report whether a scratch build used doubles and exactly what behavior was observed. Fix regressions inside this packet and rerun the affected checks. Record pass, fail or unavailable for each relevant case. Studio tests, multi-client tests, mobile tests and durable saves require separate evidence.
- Preserve the complete branch or baseline-tagged patch. Report the full baseline hash, branch and tip hash, changed paths, artifact links, command(s), expected and observed results, unresolved dependencies, known gaps and credits visible. If GitHub is unavailable, return `git format-patch --binary --stdout BASELINE..HEAD > workstream.patch` with the actual base substituted. If Git is unavailable, return a ZIP with repository-relative paths and a manifest. Keep external raw donor archives outside the patch.
- Use extra capacity for the highest-impact unfinished case within this packet, then export even if other chats are still running.
