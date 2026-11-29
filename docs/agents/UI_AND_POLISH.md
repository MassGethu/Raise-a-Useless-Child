# Ui And Polish

Read [master context](../../Raise_a_useless_child_MASTER_CONTEXT.md), [agent rules](../../AGENTS.md), [contracts](../CONTRACTS.md), [file ownership](../FILE_OWNERSHIP.md), and [test plan](../TEST_PLAN.md) before writing code. Start from the owner-released baseline.

- **Objective and deliverable** — Build the HUD, item and defence shop, sabotage targeting and clear action and competition feedback. Deliver the source under your assigned paths and report usable increments early.
- **Branch and files** — `work/ui`. See the ownership table for exact paths. Primary files under `src/client/` include Main.client.lua and UI/.
- **Dependencies and contracts** — Consume Catalog and the frozen remotes. Identify nearby NPCs via owner attributes for presentation. Bind touch-friendly controls while leaving validation to the server.
- **Acceptance** — Use snapshots and notice fixtures, then verify two-client feedback and mobile emulation. Confirm stale snapshots are ignored and rejected actions show readable messages.
- **Non-goals** — Client-side currency mutations, remote definitions and world edits.
- **Time and credits** — Account B, 1,500 planning credits. Core branches target elapsed 2:30, with early integration handoffs. Integration continues through final verification at 6:00. Report actual usage if visible and surface blockers before spending the reserve. Account B retains 1,000 contingency credits.
- **Report** — Baseline hash, branch and tip hash or patch, changed files, acceptance evidence, unavailable checks, open dependencies and credit usage if visible. Follow the shared handoff rules for any path outside your assignment.
