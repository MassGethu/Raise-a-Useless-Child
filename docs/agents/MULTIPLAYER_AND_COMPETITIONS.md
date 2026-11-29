# Multiplayer And Competitions

Read [master context](../../Raise_a_useless_child_MASTER_CONTEXT.md), [agent rules](../../AGENTS.md), [contracts](../CONTRACTS.md), [file ownership](../FILE_OWNERSHIP.md), and [test plan](../TEST_PLAN.md) before writing code. Start from the owner-released baseline.

- **Objective and deliverable** — Build five sabotage actions, three defences, weighted backfires and two recurring competitions. Deliver the source under your assigned paths and report usable increments early.
- **Branch and files** — `work/multiplayer`. See the ownership table for exact paths. Primary files under `src/server/` include MultiplayerService.lua and Multiplayer/.
- **Dependencies and contracts** — Use NPC state/effects, Economy charges/grants and Integration session lookup. Implement the Multiplayer API. Propose effect and timing tunables to Integration.
- **Acceptance** — Exercise range and target checks, cooldowns and pair cap, forced outcomes, defence blocks, shield recovery, both events and exactly-once grants.
- **Non-goals** — Remote creation, direct wallet edits and elaborate minigames.
- **Time and credits** — Account B, 3,500 planning credits. Core branches target elapsed 2:30, with early integration handoffs. Integration continues through final verification at 6:00. Report actual usage if visible and surface blockers before spending the reserve. Account B retains 1,000 contingency credits.
- **Report** — Baseline hash, branch and tip hash or patch, changed files, acceptance evidence, unavailable checks, open dependencies and credit usage if visible. Follow the shared handoff rules for any path outside your assignment.
