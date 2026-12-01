# Isolated integration repair handoff

## Repository identity

- Released baseline: `b77f78929fb26b06e77a4e9868bbddcc97e7dd89`
- Integration composition base: `febc507bc137f400d1ead53356e081c9b96d94cc` (`origin/integration/final`)
- Review branch: `codex/manus-test-integration`
- Composition input: B3+B4 `220e4818aa9d1d02442fb440049e6976f0f1b2a1`; B5 `0304670b7d54595a8bb30f15ecc814548a95ad12`
- Current tip is recorded after the repair commit in the final report/update.
- Main remains `b77f789...`; the connected saved place was not modified, played, published, or saved by this work.

## Changed production paths on the isolated branch

The composition commit replaces the client with B5 and Multiplayer with B3+B4 while retaining Integration/final's Economy, NPC, World and bootstrap. The repair adds or changes:

```text
src/server/Economy/SabotageTransaction.lua
src/server/EconomyService.lua
src/server/Integration/MultiplayerBindings.lua
src/server/Main.server.lua
src/server/Multiplayer/Sabotage.lua
src/server/Multiplayer/Validation.lua
```

`docs/handoffs/ATOMIC_SABOTAGE_PROPOSAL.md` preserves the pending cross-owner API proposal. The actual `src` repair is not a claim that frozen v1 contracts have been approved for extension.

## Repair summary

The former consumer did `consumeCharge` first and then called `grant` or `increaseBaseStat`. A downstream rejection therefore left a paid charge at 9 instead of the required 10. The isolated repair introduces an additive server-only `Economy.commitSabotage(attacker, target, plan)` seam. It validates exact active-ready session identity, target distinctness, catalog ownership, server-derived transaction-ID format, charge availability, grant-receipt capacity/deduplication, and outcome-specific reward/stat preconditions before mutating either profile. It commits charge, receipt and reward/stat together in memory, then publishes snapshots. Existing `grant` and `increaseBaseStat` APIs remain unchanged for non-sabotage callers.

Multiplayer now fails closed if the seam is absent, fences both sessions against reentrant attempts, accepts the request and records limits only after the economy commit, and treats NPC projection as post-commit presentation. A post-commit NPC projection error is warned and returns the committed `OK` result rather than falsely claiming a rejected refundable transaction. There is deliberately no cross-DataStore atomicity claim.

An Integration-owned `MultiplayerBindings` adapter derives B3/B4 reader keys from the canonical Integration config, maps test-only forced outcomes and starter-protection disabling in Studio, and binds the real NPC's stable sabotage IDs. Validation now accepts finite integral signed IDs, including Studio zero/negative IDs, while preserving exact Player.UserId identity and ready-session checks.

## Checks actually run

- Focused atomic transaction suite: **PASS, 7/7**. Both original fault contracts pass with 10 paid charges retained after grant-cap and victim-stat rejection. Duplicate receipt, successful disruption, successful benefit, free starter and malformed transaction ID cases also pass. Evidence: `evidence/transaction-tests.log`.
- Full assembled source Luau compilation: **PASS**, 9 KLOC / 240 KB bytecode. Evidence: `evidence/final-compile.log`.
- Rojo 7.6.1 build: **PASS**. Evidence: `evidence/final-rojo-build.log`; place: `RaiseAUselessChild-volatile-candidate.rbxlx`.
- Whitespace check: **PASS**. Evidence: `evidence/diff-check.log`.
- Independent assembly review: **PASS as a read-only review artifact**, recommending the exact repair/config/NPC binding work before runtime. Evidence: `evidence/assembly-review.md`.
- Existing prior B3+B4 composition evidence: 109 deterministic source tests passed before this repair; preserved as historical evidence, not relabeled as Studio runtime.
- The delivered `tools/contract_audit.py` on the final composition: **FAIL (4 stale assumptions)**: it expects removed `src/server/Multiplayer/Runtime.lua` and does not recognize the current B3/B4 notice construction paths. The same audit passed on the delivered Integration snapshot before composition. This failure is retained, not hidden.
- Studio Play, two-client runtime, mobile emulation, durable saves and publishing: **NOT RUN by this branch**. Another task currently owns the connected saved Studio instance; it remained Edit mode and untouched here.

## Review boundary and remaining gaps

The additive Economy API is pending Integration/Economy review at GitHub issue #10. No main merge, production release, frozen contract edit, or publish is claimed. Independent adversarial review is requested against the frozen repair tip. The B4 reviewer also identified two conditional medium findings outside the charge repair: defence spend callback reentry can commit stale protection, and defence expiry dirty-flag publication can lose a retry; these remain open and are not silently folded into this repair.
