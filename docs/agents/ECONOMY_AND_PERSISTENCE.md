# Economy And Persistence

Read [master context](../../Raise_a_useless_child_MASTER_CONTEXT.md), [agent rules](../../AGENTS.md), [contracts](../CONTRACTS.md), [file ownership](../FILE_OWNERSHIP.md), and [test plan](../TEST_PLAN.md) before writing code. Start from the owner-released baseline.

- **Objective and deliverable** — Build wallet, ownership, charges, passive income and safe versioned saves. Deliver the source under your assigned paths and report usable increments early.
- **Branch and files** — `work/economy`. See the ownership table for exact paths. Primary files under `src/server/` include EconomyService.lua and Economy/.
- **Dependencies and contracts** — Integration session lifecycle and config, NPC activity for income, Multiplayer reward calls. Implement the Economy API and schema.
- **Acceptance** — Test starter income, successful and duplicate purchases, insufficient funds, duplicate grants and volatile mode. Durable saves require owner Studio verification. Test failure and stale-write handling.
- **Non-goals** — Client UI, save access from NPC, and reward calculation for competitions.
- **Time and credits** — Account A, 2,500 planning credits. Core branches target elapsed 2:30, with early integration handoffs. Integration continues through final verification at 6:00. Report actual usage if visible and surface blockers before spending the reserve. Account B retains 1,000 contingency credits.
- **Report** — Baseline hash, branch and tip hash or patch, changed files, acceptance evidence, unavailable checks, open dependencies and credit usage if visible. Follow the shared handoff rules for any path outside your assignment.
