# Paste into one Manus chat · Person C

Start your implementation branch at the released gameplay commit `febc507bc137f400d1ead53356e081c9b96d94cc` (tag `gameplay-baseline-v1`). Fetch from `origin`, then run the following in a clean checkout.

```bash
git switch -c codex/next-round-c febc507bc137f400d1ead53356e081c9b96d94cc
git rev-parse HEAD
```

The printed commit must match the full hash above before edits begin. If the branch already exists, verify its starting commit before continuing. The instructions and reference image are available on GitHub `main`.

Use 10,000 credits as a planning ceiling if the 30,000-credit pool is split evenly. Prioritize first-session UI and real-client verification and reserve time to fix playtest findings.

Read [Context](CONTEXT.md) and [Self-check](SELF-CHECK.md). Deliver client polish in one chat. Use a second chat only for independent device testing if needed.

1. Compare the B5 shell and B6 feedback against the candidate. Keep a single client startup, one set of subscriptions and stable remote payloads. Preserve revision handling and exact server-confirmed balances. Clear balances and private maps for pre-ready display. Use a scratch server while A's build is unavailable.
2. Guide a first-time player from spawn to their child, then to the Toy shop and the affordable textbook. Open the right shop category from each storefront using B's world bindings. Keep all actions accessible by touch and retain a fallback shop entry.
3. Make targeting clear when a neighbour moves away or leaves. Disable stale confirmation. Distinguish an item that was blocked from the defence that blocked it. Show disruption and both backfires from both perspectives, with the beneficiary explicit.
4. Place the school and arcade event countdowns and results in the town context. Clarify where to go, when an event begins and who won without adding unapproved remotes. Follow A's server clock and existing Notice payloads.
5. Add readable effects and audio. Use distinct purchase, disruption, blocked, backfire and competition cues. Verify only one playback for one event, respect mute, and handle missing audio IDs quietly. Record cue provenance and IDs or pending approvals.
6. Exercise the first five minutes with A's real server and B's world. Fix the concrete issues first-time players encounter on portrait and landscape layouts. Deliver an exact branch tip, a reproducible Rojo build or scratch sample, screenshots, input evidence, and known gaps.
