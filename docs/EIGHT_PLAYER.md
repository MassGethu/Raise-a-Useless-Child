# Eight-player integration log

Branch `codex/eight-player-town` starts at `6833f38fb02b9154e8faf296c5e27d44646f9336` after fetching origin on 12 December 2026. This log supersedes setup-era capacity and test notes. Historical reports describe their original builds.

- Studio local baseline Builder.build returned MapGround 340 × 270 studs and 10,485 descendants. Built 700 × 580 (4.42×). Keep the central hub and school, extend the residential rows west, link the lake, maze, fair and activity grounds with perimeter walks.
- Connected cloud place 115225559210387 reported Players.MaxPlayers 60. Owner must set eight before publishing. Cloud settings and the production store were left unchanged. Durable checks used a separate QA store.
- Three Studio bundled Sound instances preloaded successfully in local Edit (volume_slider.ogg, action_jump.mp3, action_jump_land.mp3). Raw string preloads failed. Use instances.
- Level 3 remains a standalone model. Its roof leaves only 0.65 studs of side margin, and house rollback, purchase and save validation currently support two levels. Level 2 stays at 500 Cash, 75 uninterrupted payouts after purchasing the textbook.
- This log records successive builds. See the final section for outstanding checks. Local multiplayer uses volatile profiles.

## Verification on 262eb6629df4303e276101aa9441ef6a91e3d0be

Rojo 7.6.1 rebuilt the Studio input byte-for-byte with SHA-256 `d40283762aca1fbf7c3b5b70ddc80993de25ac8165b3cc7ea5919b0d78cf4a8f`. Contract audit passed 33 calls, 7 actions, 15 response codes, 20 IDs and compilation of 102 Luau files. All three tools/server-tests suites and baseline-to-tip whitespace checks passed. Rebuild with README instructions. Fixture scripts and local captures under build/ are excluded from the project.

### Studio Server & Clients

Mac17,3, Apple M5, 16 GiB. Local StudioTestService launched separate client DataModels against one server with volatile profiles. Disposable scripts used real ActionRequest/ActionResult and Notice events, synthetic starting grants, one-second protection/cooldowns, forced outcomes, 12-second competition intervals and 4-second announcements. Scripted movement and requests test replication and server logic, not a human playthrough. The following is the returned test output, with Studio placeholder player names.

```text
trueready2 npc2 Player2:qa1=OK activity=book_eating Player2:qa2=OK Player2:qa3=OK Player2:bookParts5 children2 L21 frame16.7/16.9 Player1:major_benefit:16 Player2:major_benefit:16 Player2:qa4=OK Player1:resolved:50 Player2:resolved:50 Player1:bookParts5 children2 L21 frame66.7/67.4 Player2:disruption:suspicious_candy Player2:qa5=OK Player1:disruption:suspicious_candy Player1:qa6=OK Player1:blocked:shield Player2:blocked:suspicious_candy Player2:qa7=PROTECTED charges=0 cash=267 respawnDist=0 Player1:seatFoundtrue Player2:seatFoundtrue Player1:resolved:50 Player2:resolved:50 cafe=true afterLeave=1 reclaimed=true Player2:resolved:50 Player3:resolved:50 endNPC=2
```

qa1 bought the textbook. qa2 bought a Toy Monkey charge. qa3 bought Level 2. Both clients counted five book-related instances, two rigs and one upgraded plot. qa4 spent the monkey, forcing a major fitness backfire. Both received the stat value 16. qa5 used free Candy without a charge purchase. qa6 activated Shield. qa7 returned PROTECTED. Both clients received block and competition notices. The attacker respawned within one stud. Two clients triggered separate Café window prompts and the server confirmed both seats occupied. Player1 left, NPC count fell to one, and Player3 joined, reclaiming the free plot. Frame figures are median/p95 milliseconds over 60 RenderStepped samples per client with both instances running, not physical mobile benchmarks. The slower client ran near 15 fps versus 60 fps on the faster client. Foreground scheduling was not controlled.

### Durable QA

Owner designated place 115225559210387 during testing. Two separate Play servers loaded this commit's EconomyService, Economy modules, Integration.Config and shared catalog in ServerStorage only. Studio durable mode was gated to the designated place and injected a separate Roblox DataStore named IntegrationQA_Dec12_262eb66. The live namespace was never used for these QA writes. The connected test player bought a textbook and a Toy Monkey charge, gained three intelligence and paid for Level 2 with a stub geometry transaction after a test grant. The service successfully closed the profile, Play stopped, and a new server loaded and closed it again. Both snapshots matched exactly.

```json
{"cash":200,"menace":15,"owned":true,"charges":1,"active":"textbook","stats":{"fitness":10,"chaos":10,"happiness":50,"intelligence":13,"gaming":10},"level":2}
```

The cloud place has an older GameServer and a separate ServerBootstrapStudioTest. Neither was overwritten. This verifies real durable writes and reload, not a published integrated reconnect. World swaps were verified separately. Production Studio defaults remain volatile.

### Earlier milestones

- Before streaming, Studio Edit measured 13,501 descendants on the expanded build. tools/EightChildren.lua simulated 8 sessions, overflow, 10 equip transitions, plot release, stale release, reuse and house restoration. Over 400 synchronous 50 ms NPC steps the median cost was 0.076 ms, p95 0.119 ms and maximum 9.981 ms. These are controller times only. House fixture passed 25/25 with simulated wallets and native geometry.
- From (25,3,0), a radius-2, height-5 path reached the shed (162,3,25), bus apron (-53.5,3,24), pickup approach (24,3,-47), café patio (98,3,71), picnic area (-3,3,20), arcade (132,3,-52) and school (72,3,-46). Bench-adjacent endpoints returned NoPath. The approach positions are for pedestrians.
- Original town ground 340 × 270 = 91,800 square studs. Expanded ground 700 × 580 = 406,000 square studs, 4.42 times baseline. These measure ground footprint, not an exhaustive navigable-area survey.
- The first simultaneous eight-client run reported seven clients receiving results before a 90-second timeout. A staggered run with streaming reported five ready sessions during startup and timed out at 180 seconds. No eight-client pass is inferred from either.
- Visual assets are repository geometry and new native parts with deterministic landscaping. The school uses the existing embedded portrait, now with a 225-strip fallback. Audio uses installed Roblox sounds. No newly downloaded meshes or audio, external permissions or publication.

### Eight-client load evidence

A fresh StudioTestService launch of eight clients on 262eb66 after streaming reached eight ready client scripts, eight unique plot IDs and eight NPCs. The test server sent a textbook action to each client and ended with eight rigs. Two clients returned full samples before teardown, seeing all eight children, and several received competition notices. L20 means zero Level 2 plots. This output does not prove every client displayed every event.

```text
truePlayer3:resolved:50 Player2:resolved:50 Player1:resolved:50 ready8 npc8 Player5:resolved:50 Player1:qastart=OK Player2:qastart=OK Player3:qastart=OK Player2:resolved:50 Player1:resolved:50 Player3:resolved:50 serverFrame16.9/58.0 mem2458 Player5:resolved:50 Player4:resolved:50 Player4:resolved:50 Player2:bookParts10 children8 L20 frame68.1/142.8 Player1:bookParts10 children8 L20 frame71.2/231.0 Player4:resolved:50 Player2:resolved:50 Player1:resolved:50 Player3:resolved:50 Player4:resolved:50 endNPC=8
```

120 server Heartbeats (median/p95 16.9/58 ms) and Stats:GetTotalMemoryUsageMb() of 2458 MB in the server process. Concurrent client RenderStepped reports of 68.1/142.8 and 71.2/231 ms show substantial stalls. This machine ran the server, clients and editor concurrently. There was no isolated physical-device benchmark. No unmeasured cause is assumed.

## Rendering revision 1477fd7b5c56fdfe04f7f4694cff35515eebddbd

The previous town had 7,065 thin non-colliding parts casting shadows. This revision excludes anchored non-colliding details thinner than 0.4 studs from shadow casting, including replacement house details. Rojo produced identical Review and canonical builds (SHA-256 `a2d4df693f7539f0d54b6b1bdc091ed6ed2b708b43f73e21a088101c0d4fc2d5`). All 102 production files compiled, contract checks and all three server suites passed, baseline whitespace clean. The longer eight-client retest timed out after 250 seconds. Server diagnostics reported seven connected, all seven ready with clients responding and seven NPCs. The eighth was absent from Players. This run cannot establish performance improvement or sustained eight-client stability.

## Interactive acceptance on 6ec0c83, 13 December 2026

A first attempt exited before the test returned. Another launched one client and timed out. macOS logged two native Studio EXC_BAD_ACCESS faults in QWidget::initPainter. Staggering the launches succeeded. We tested two separate Studio clients with virtual mouse and keyboard input on the actual UI. The fixture teleported players into range, granted test funds, shortened starter protection and event intervals, and forced outcomes. Attacker and victim cooldowns remained at 15 and 20 seconds. No production remote was added.

```text
truePlayer1:result=OK Player2:result=OK ready2 npc2 Player1:resolved:50 Player2:resolved:50 Player2:result=OK Player2:book:clicked activity=book_eating Player2:result=OK Player2:prank:clicked Player2:bookParts5 children2 L20 frame66.7/67.8 Player1:bookParts5 children2 L20 frame66.7/67.6 Player2:result=OK Player2:house:clicked level=2 Player1:resolved:50 Player2:resolved:50 Player1:major_benefit:16.4 Player2:major_benefit:16.4 Player2:result=OK Player2:Toy Monkey:clicked Player1:resolved:50 Player2:resolved:50 Player1:resolved:50 Player2:resolved:50 Player1:disruption:suspicious_candy Player2:disruption:suspicious_candy Player2:result=OK Player2:Suspicious Candy:clicked Player1:result=OK Player1:shield:clicked Player2:resolved:50 Player1:resolved:50 Player1:resolved:50 Player2:resolved:50 Player1:blocked:shield Player2:blocked:suspicious_candy Player2:result=PROTECTED Player2:Suspicious Candy:clicked charges=0 cash=588 Player2:prepared:maths_exam Player2:practice:clicked Player1:resolved:50 Player2:resolved:50 Player2:prepared:gaming_tournament Player2:practice:clicked Player1:resolved:50 Player2:resolved:50
```

Both saw the five book-related instances, backfire value 16.4, free Candy disruption, defence block and competition results. The paid charge count ended at zero. The second Candy attempt correctly returned PROTECTED. The house confirmation produced Level 2, and both school and arcade practice prompts returned prepared notices. The two-client run on 262eb66 separately checked house replication, simultaneous seating and plot reuse.

## Final game source 9697d35817ff5ed5b56c2172bdfb247a95df5a2e

The Rojo 7.6.1 local playtest input and rebuilt canonical XML both hashed to `b9588fca116b79aab2df07d7bc2a5a48738f726f860e561f6f80fd93be87dd33`. The compiled production source includes no fixture. 103 files compiled, 33 service calls, seven actions, 15 codes, 20 catalog IDs, all four offline checks and diff whitespace checks passed.

The lighting pass explicitly enables global shadows. They were off in the original place, so the earlier CastShadow change alone did not establish a performance gain. Lower store light intensities preserve shelf detail. Native geometry adds crossings, car bays, small gardens, front-yard links, trees and rooftop landmarks. No new uploaded assets.

On the revised boulevard, Studio pathfinding with radius 2 and height 5 returned Success for all eight PlayerSpawn markers to (25,3,0), and from that hub to the seven earlier destinations plus Toys, Safehome, Pranks, lake island, hedge maze entrance, first Sky Step and market. This is 22 planner checks, not 22 recorded physical walks. The final UI-only change hides the HUD when reviewing house upgrades.

In Studio's iPhone 7 emulation, the short landscape screen had 666 × 316 usable UI pixels. The previous X buttons hit the native player list. The revised modals temporarily hid the list, both X buttons accepted clicks and the list returned. Portrait Shop, textbook purchase, targeting and close were exercised with virtual input. Candy's Shop button was inactive. Volume was zero after mute, stayed zero while the level changed, then returned to 0.36 on unmute at 75%. No physical phone was used.

### Eight separate client DataModels on the final build

StudioTestService launched one client and added the others serially to avoid simultaneous editor startup. Every client signaled readiness. The server verified eight different plot IDs. All clients requested the textbook and returned OK. Each counted eight rigs and 35 book-related instances during the replication sample. The count reflects a moment during the animation and does not assert eight simultaneous book poses. All eight received competition results. A LeaveTest call dropped occupancy to seven and released the lot. AddPlayers brought it back to eight with the vacant lot claimed.

```text
trueready8 npc8 Player5:qastart=OK Player3:qastart=OK Player4:qastart=OK Player2:qastart=OK Player6:qastart=OK Player1:qastart=OK Player6:resolved:50 Player5:resolved:50 Player4:resolved:50 Player3:resolved:50 Player2:resolved:50 Player7:qastart=OK Player1:resolved:50 Player7:resolved:50 serverFrame17.1/48.3 mem2512 Player8:resolved:50 Player3:bookParts35 children8 L20 frame67.3/89.2 Player6:bookParts35 children8 L20 frame66.6/101.5 Player1:bookParts35 children8 L20 frame67.5/97.4 Player4:bookParts35 children8 L20 frame67.3/142.8 Player2:bookParts35 children8 L20 frame68.0/131.4 Player5:bookParts35 children8 L20 frame67.0/149.3 Player8:qastart=OK Player7:bookParts35 children8 L20 frame67.4/665.8 Player5:resolved:50 Player3:resolved:50 Player1:resolved:50 Player2:resolved:50 Player7:resolved:50 Player6:resolved:50 Player4:resolved:50 Player8:resolved:50 Player8:bookParts35 children8 L20 frame72.5/873.2 samples8 memoryAfter2521 endNPC=8 afterLeave=7 released=true rejoined=8 claimed=true
```

Performance measurements used an Apple M5 with 16 GiB RAM, local editor, server and eight Studio clients on one machine. The 120 Heartbeat samples had median/p95 frame intervals of 17.1/48.3 ms. Stats reported 2,512 MB and subsequently 2,521 MB on the server. The eight sets of 60 RenderStepped samples had medians of 66.6–72.5 ms and p95 values of 89.2–873.2 ms. The two latest arrivals showed the longest stalls. This short load test proves occupancy and replication. It does not demonstrate smooth play across eight devices or constitute a long soak.

A separate Studio Play test ran one real player and seven simulated NPC owners on the same machine. The client verified eight replicated models. In three 180-frame samples at home, inside the Café and with a raised overview, median was 66.6–66.7 ms, p95 67.9–68.0 ms, worst 69.6 ms. The Studio Stats readings were 4,032–4,117 MB in combined Play mode. The near-fixed cadence may reflect editor throttling. Foreground status was not independently confirmed. Avoid extrapolating to physical device FPS.

Studio iPhone 7 emulation with virtual mouse and keyboard input also verified scrolling to Computer, swapping orientation, reopening the panels, the house confirmation with a 500 Cash debit and server Level 2 attribute, and Café WindowSeat occupancy. Setup used a volatile grant and scripted positioning. The emulator and camera were reset. See [Studio views](evidence/eight-player/README.md). No test accounts, credentials or player records are included.

### Final two-client replay

Two independent Studio clients used virtual clicks and keys through the normal interface. Disposable setup granted volatile funds, moved avatars into range, shortened starter protection and competition timers and selected deterministic prank outcomes. Attack cooldowns used the game defaults. Both clients saw the textbook props and one Level 2 home after confirmation (L21 means one Level 2 home). The server recorded book_eating and Level 2. Both clients reported the same 16.8 benefit, Candy disruption, shield block and competition results. The paid Toy Monkey balance reached zero. Both Café seats were occupied at once and the respawn offset rounded down to zero studs.

```text
truePlayer1:result=OK Player2:result=OK ready2 npc2 Player2:result=OK Player2:book:clicked activity=book_eating Player2:resolved:maths_exam:50 Player1:resolved:maths_exam:50 Player2:bookParts5 children2 L20 frame16.7/17.2 Player2:result=OK Player2:prank:clicked Player1:bookParts5 children2 L20 frame66.7/129.5 Player2:result=OK Player2:house:clicked level=2 Player2:resolved:gaming_tournament:50 Player1:resolved:gaming_tournament:50 Player1:bookParts5 children2 L21 frame66.7/67.5 Player2:bookParts5 children2 L21 frame66.7/67.6 Player1:major_benefit:toy_monkey:16.8 Player2:major_benefit:toy_monkey:16.8 Player2:result=OK Player2:Toy Monkey:clicked Player2:resolved:maths_exam:50 Player1:resolved:maths_exam:50 Player2:resolved:gaming_tournament:50 Player1:resolved:gaming_tournament:50 Player1:disruption:suspicious_candy:nil Player2:disruption:suspicious_candy:nil Player2:result=OK Player2:Suspicious Candy:clicked Player1:result=OK Player1:shield:clicked Player2:resolved:maths_exam:50 Player1:resolved:maths_exam:50 Player2:resolved:gaming_tournament:50 Player1:resolved:gaming_tournament:50 Player2:blocked:suspicious_candy:nil Player2:result=PROTECTED Player1:blocked:shield:nil Player2:Suspicious Candy:clicked charges=0 cash=589 Player2:prepared:maths_exam:3 Player2:practice:clicked Player2:resolved:maths_exam:50 Player1:resolved:maths_exam:50 Player2:prepared:gaming_tournament:3 Player2:practice:clicked Player2:resolved:gaming_tournament:50 Player1:resolved:gaming_tournament:50 Player2:seatFoundtrue Player1:seatFoundtrue Player2:resolved:maths_exam:50 Player1:resolved:maths_exam:50 cafe=true respawnDist=0
```

The final offline run adds a departed target and a protected replacement to the previous checks. Both rejected attempts preserved the charge and Menace. No Economy, catalog or Config files changed after the durable test. The final source uses project geometry and artwork, Roblox primitives and the bundled sounds listed above. The gallery and test changes leave the game XML unchanged.

### Release handoff

Keep the cloud place unpublished until owner approval. Set its reported 60-player maximum to eight before release. Device testing and a longer distributed performance run remain advisable, especially for stalls on late joins. No physical phone or production server benchmark was available.
