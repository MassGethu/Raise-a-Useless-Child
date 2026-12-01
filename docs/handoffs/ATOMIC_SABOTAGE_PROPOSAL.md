# Integration coordination: atomic sabotage settlement

Owner request: assemble a separate test place and fix the two demonstrated paid-charge conservation failures. Released baseline is b77f78929fb26b06e77a4e9868bbddcc97e7dd89. The isolated review branch is codex/manus-test-integration, assembled from integration/final febc507bc137f400d1ead53356e081c9b96d94cc plus delivered B3/B4 and B5. No main merge, saved-place overwrite, publishing, or durable-store access is authorized by this proposal.

## Why v1 cannot guarantee conservation

Multiplayer consumes a paid charge, then separately asks Economy to grant Menace or increase the victim's persistent base stat. Either downstream operation can reject. Simply reversing those calls allows unpaid effects if charge consumption rejects. A fabricated refund or access to Economy's private profile from Multiplayer is not acceptable.

## Proposed additive server-only Economy operation

`commitSabotage(attacker, target, plan) -> ok, code, newBaseValue?`

Plan: `{transactionId, itemId, outcome, menace?, statKey?, delta?}`. Outcome is `disruption | minor_benefit | major_benefit`. Multiplayer supplies the server-generated transaction ID; no remote request or public snapshot field changes.

Economy validates both exact active ready session records, distinct users, catalog item, available paid charge (starter candy remains free), transaction receipt capacity/deduplication, integer nonnegative Menace for disruption, and finite nonnegative delta/known victim stat for backfires. All validations finish before any mutation. The non-yielding commit updates the attacker's charge and either its Menace/reward receipt or the victim's persistent base stat, recording a receipt for every accepted outcome. Only then may publish callbacks run. Rejections alter no charge, currency, stats, receipt, cooldown or NPC effect. Existing grant/increaseBaseStat APIs remain for other callers; sabotage no longer composes those separately.

Multiplayer fences attacker and target while calling the commit to reject reentrant overlapping attempts. A rejected commit produces no effect or success notice. Successful commits consume exactly one paid charge, or no inventory for candy, and apply the corresponding non-yielding NPC presentation. NPC projection failures after a committed economy operation are not falsely returned as charge-conserving rejection; they must be surfaced as projection faults and tested separately. There is no cross-DataStore durability claim: this is atomic within one server's in-memory profiles, followed by the existing save lifecycle.

## Coordination / release boundary

Integration and Economy review are requested before adoption. These are proposed changes on an isolated review/test branch, not a modification of the frozen v1 production agreement or approval to merge another workstream. Original workstream branches/worktrees remain untouched. The B3 owner is asked to hand off only the consumer seam and pause conflicting edits. If owner review is unavailable, deliver the proposal, patch and volatile test place with that approval explicitly pending.

## Required evidence

Retain both original failing conservation expectations (10 charges remain after rejection). Exercise actual Economy rejection paths, no-charge/no-free-effect, duplicate transactions, stale and forged sessions, grant-cap exhaustion, malformed plans, bounded stat updates, callback observation of both committed profiles, reentrant attempts, successful disruption/backfires, exact reward IDs, and the prior B3/B4/client suites. Build with Rojo and check embedded source hashes. Studio engine/multi-client checks and live saves are separate evidence categories.
