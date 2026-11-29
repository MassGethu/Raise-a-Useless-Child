# Integration

Read [master context](../../Raise_a_useless_child_MASTER_CONTEXT.md), [agent rules](../../AGENTS.md), [contracts](../CONTRACTS.md), [file ownership](../FILE_OWNERSHIP.md), and [test plan](../TEST_PLAN.md) before writing code. Start from the owner-released baseline.

- **Objective and deliverable** — Own the entry point, adapters, config, remote wiring, lifecycle, integration and release verification. Deliver the source under your assigned paths and report usable increments early.
- **Branch and files** — `main via owner-approved merges`. See the ownership table for exact paths. Primary paths are `src/server/Main.server.lua`, `src/server/Integration/**`, `src/shared/**`, root tooling and docs.
- **Dependencies and contracts** — Reconcile reviewed branches, own any temporary smoke fixture and coordinate the owner’s Studio tests.
- **Acceptance** — Verify place build, contract compatibility, the two-client vertical slice, regression results and known limitations. Report exact merged hashes.
- **Non-goals** — Publishing, editing another workstream’s files without a handoff and routine duplication of specialist work.
- **Time and credits** — Account A, 2,000 shared with contingency planning credits. Core branches target elapsed 2:30, with early integration handoffs. Integration continues through final verification at 6:00. Report actual usage if visible and surface blockers before spending the reserve. Account B retains 1,000 contingency credits.
- **Report** — Baseline hash, branch and tip hash or patch, changed files, acceptance evidence, unavailable checks, open dependencies and credit usage if visible. Follow the shared handoff rules for any path outside your assignment.
