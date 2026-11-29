# MASTER_CONTEXT.md
# Raise a Useless Child — Project Master Context

## 1. Purpose of this document

This document is the single source of truth for a time-boxed, AI-assisted Roblox game development project. It is intended for Codex, Manus agents, their sub-agents, and the human project owner.

Read this document before planning, implementing, or integrating any part of the project. It describes the product, intended player experience, resources, constraints, and coordination model. It is not a detailed implementation specification. Individual agent instructions, technical contracts, and acceptance criteria must be established separately during initial setup.

The immediate objective for Codex is to understand the complete context and subsequently prepare a shared development environment. Do not begin implementing the entire game merely because this document has been provided.

## 2. Project overview

- Working title: **Raise a Useless Child**
- Platform: Roblox
- Genre: competitive multiplayer incremental simulator
- Target server size: six players for MVP; potentially eight later
- Development window: six hours total, including setup, parallel implementation, integration, testing, and polish
- Primary hook: parents sabotage each other's autonomous NPC children
- Secondary hook: children misuse ordinary items in hilarious and economically useful ways
- Signature mechanic: sabotage can backfire and accidentally benefit its victim
- Art direction: colourful, exaggerated, readable, comedic Roblox aesthetic
- Deliverable: a playable, integrated Roblox Studio multiplayer MVP, not merely scripts, mockups, or a design document

Tagline: **Raise your child. Ruin your neighbour's. Become the best worst parent.**

The project should feel like neighbourhood warfare disguised as a parenting simulator. It should not become a conventional family roleplay game, a generic clicking simulator, or a complex life simulator.

## 3. Human and AI resources

The human project owner coordinates development across the following resources:

- Codex: responsible for initial technical setup, repository preparation, architecture, shared contracts, and creation of individual agent instructions. It may subsequently support integration and debugging as directed by the owner.
- Manus Account A: 8,000 credits.
- Manus Account B: 8,000 credits.
- Total Manus budget: 16,000 credits, split across two independent accounts.
- Multiple Manus chats will work concurrently. Each may delegate independent subtasks to sub-agents if supported by the available environment.
- The human owner controls accounts, credentials, Roblox Studio playtesting and final publishing.

Do not assume either Manus account can see the other's conversations, filesystem, or credentials. GitHub and committed project documentation are the shared coordination mechanism. Do not assume Manus can access Roblox Studio, execute Roblox runtime tests, spawn unlimited sub-agents, or obey a precise credit cap. Verify available capabilities and report blockers rather than claiming unsupported results.

A suggested allocation, subject to actual credit consumption and available tooling:

| Account | Workstream | Credits |
|---|---|---:|
| A | Child NPC and interactions | 3,500 |
| A | Economy, progression and persistence | 2,500 |
| A | Integration support and contingency | 2,000 |
| B | Sabotage, defence and competitions | 3,500 |
| B | World and assets | 2,000 |
| B | UI/UX, feedback and polish | 1,500 |
| B | Contingency | 1,000 |

Codex performs initial setup independently; no Manus credits should be allocated to duplicating that work unnecessarily. Budgets are planning ceilings, not verified Manus billing controls.

## 4. Product positioning

The concept takes inspiration from the incremental caretaking loop of Raise a Floppa and the social rivalry and interference of Steal a Brainrot. Existing parenting experiences, including Raise a Baby – Family RP, overlap with ordinary NPC parenting. Therefore our differentiation must be visible through competitive interference, immediate rewards for mischief, and surprising consequences.

These are product references, not instructions to copy assets, code, branding, maps or protected creative content. No claim of absolute originality or proven retention is being made.

A player should understand the premise within seconds: this is my child, that is my neighbour's child, I can improve mine, and I can mess with theirs.

## 5. Core gameplay loop

1. Spawn in a personal house with a useless NPC child and starter cash.
2. Earn income through the child's activities and simple interactions.
3. Purchase an item that changes the child's behaviour or income potential.
4. Observe a funny, visually apparent outcome.
5. Visit other players and attempt sabotage.
6. Receive immediate feedback and, for a successful sabotage, Menace Points.
7. React to incoming sabotage, defend the child, and seek revenge if desired.
8. Enter periodic competitions and earn rewards.
9. Reinvest rewards into income, upgrades, defence, or more sabotage.
10. Repeat with increasingly ridiculous outcomes.

The player should have meaningful actions available while passive income accumulates. Avoid long idle periods, excessive menus, abstract stat changes without visual feedback, and gameplay that only involves clicking for money.

## 6. Core product systems

### 6.1 Neighbourhood and player ownership

A compact shared map contains six identifiable player houses, a central public area, shops, and a competition or school area. Each active player owns one plot and one child. Plot ownership, spawning, joining, leaving, and cleanup must work predictably.

Players should be able to visit neighbours and interact with their NPC children under the game's sabotage rules. The layout must encourage encounters without requiring extensive travel. Houses and NPCs should be clearly identifiable by owner.

### 6.2 Autonomous child NPC

Each child is a fictional, exaggerated Roblox character. It can idle, wander within valid areas, use items, perform funny reactions and participate in scripted activities. It has a limited, understandable state model and a small set of gameplay attributes, such as intelligence, gaming skill, fitness, happiness and chaos, as needed for the MVP.

An NPC is not an LLM. Use deterministic or weighted rule-based behaviours and scripted animations. Avoid external AI inference, paid AI APIs, unnecessary network services, and excessive simulation complexity.

A child's actions must visibly correspond to its current state. A gaming child should actually appear to game; a distracted child should visibly stop its activity or perform a funny reaction. Avoid merely changing hidden numbers.

### 6.3 Items and income

Ordinary purchases lead to absurd outcomes. Example candidates:

| Item | Comic outcome |
|---|---|
| Textbook | Eats books or starts a book-eating show |
| Smartphone | Becomes a ridiculous influencer |
| Computer | Starts gaming for money |
| Toy car | Opens a miniature taxi business |
| Cooking equipment | Starts a terrible restaurant |
| Microphone | Hosts an absurd podcast |
| Piggy bank | Starts a questionable bank |
| Art kit | Creates bizarre artwork |
| Dumbbells | Becomes a fitness influencer |
| Telescope | Discovers an alien business |

Implement approximately ten meaningful items, not hundreds of reskinned multipliers. Each should have a clear cost, effect, and visible response. Specific prices, income rates, and progression curves are provisional and must be configurable in shared data rather than scattered magic numbers.

Starter cash of $100 is a proposed default, not an immutable requirement. An affordable first purchase should be possible immediately. Income should start quickly enough to demonstrate the core loop.

### 6.4 Two currencies

- **Cash:** earned through child activities, income generation and competition rewards. Spent on items, progression and appropriate defensive upgrades.
- **Menace Points:** earned through valid successful sabotage and potentially designated mischief challenges. Spent on specialised sabotage items or upgrades.

Provide an accessible starter sabotage option so new players do not face a circular dependency where they need Menace Points before they can earn any. A free starter item or affordable Cash-based entry option is acceptable; the exact contract must be decided during setup.

All currency changes must be server-authoritative. No client may grant itself cash, Menace Points, items or competition rewards.

### 6.5 Multiplayer sabotage

This is the central differentiator. A parent can approach a rival child and use a valid sabotage item. Candidate MVP actions:

- Suspicious candy: exaggerated hyperactivity interrupts training.
- Gaming console: distracts the child from its current activity.
- Drum kit: creates noisy, comedic disruption.
- Fake homework: temporarily reduces academic performance.
- Toy monkey: creates a funny household disruption.

These are cartoon game mechanics. Do not implement realistic harm, abuse, personal humiliation, unsafe challenges, or user-generated insults. The game should remain suitable for a broad Roblox audience.

A successful attack should provide immediate audiovisual feedback, a victim notification identifying the attacker, and an immediate Menace Points reward. Victims should see what changed and how to recover. The effect must be temporary, recoverable and understandable.

Avoid designing a sabotage interaction that requires a victim to wait several minutes before either player sees a meaningful outcome.

### 6.6 Sabotage backfire

A sabotage attempt can unexpectedly benefit the victim. For example, a gaming console intended to distract a child could improve its gaming skill or unlock a productive gaming activity.

The result should not simply be a failed attack: it should be a funny alternative outcome with visible consequences. For MVP, implement a small configurable set of valid beneficial outcomes. Do not attempt hundreds of career transformations.

Illustrative outcome distribution: 70% disruption, 25% minor unexpected benefit, 5% major unexpected benefit. This is not a validated balance decision. Centralise the actual weights and test them.

Resolve explicitly how backfires affect attacker rewards. The suggested default is to award Menace Points only for successful disruptive outcomes; beneficial outcomes remain entertaining but cannot create an easily farmable reward exploit.

### 6.7 Defence and anti-griefing

Candidate initial defences: door lock, babysitter or guard dog, and temporary protection shield. Implement three useful defences with clear counterplay and visual feedback.

Mandatory safeguards:

- Starter protection for new players.
- Attack cooldowns and per-target limits.
- No sabotage of disconnected players.
- No permanent deletion of purchases or persistent progression.
- No indefinite stacking of debilitating effects.
- Server-side validation of ownership, target, distance, item availability, cooldown and protection.
- Protection against collusive farming, repeated reward claims, and duplicate remote requests.
- A way for the victim to recover and continue playing.

Sabotage must produce comedy, not make a player helpless or erase their effort. Exact timings and limits are implementation decisions to be documented and playtested.

### 6.8 Competitions

Periodic server-wide competitions provide a strategic reason to train or sabotage children. For MVP, implement two simple event types, such as a maths exam and gaming tournament or sports day.

Players receive advance notice, prepare their child, and participate. The server determines outcomes from the relevant child attributes and documented event rules. Display the winner, award rewards once, and return participants to normal gameplay.

The original concept proposed events every 10–15 minutes. For the time-boxed prototype, use a configurable shorter interval for testing and potentially for initial gameplay. Avoid building elaborate minigames before the core event flow is working.

### 6.9 Progression and persistence

The MVP should retain a player's meaningful progress across sessions using Roblox's supported persistence mechanisms where available. Persist cash, Menace Points, purchased items, and essential progression state; do not persist temporary attack effects or live NPC instances.

Use a versioned schema, safe defaults, bounded retries, and appropriate handling of unavailable data stores. Never overwrite valid stored data with an empty default after a failed load. Clearly distinguish Studio-only test behaviour from verified live persistence.

Basic visible progression is required. Advanced personalities, rebirth, adulthood endings, a collectible family tree, offline earnings, multiple worlds and monetisation belong to the future roadmap unless the owner explicitly expands scope after the MVP passes its tests.

### 6.10 UI, audiovisual feedback and polish

The interface should communicate cash, Menace Points, current child activity, incoming sabotage, relevant protection and competition status. Shops should show costs and effects before purchase. Actions need immediate feedback, readable errors and clear outcomes.

Prioritise mobile-friendly controls and scalable UI, even if initial testing happens on desktop. Roblox-native interactions should be used appropriately. Use coherent visual hierarchy, exaggerated NPC reactions and a small number of impactful animations or sound effects. Do not rely on unauthorised external assets or paid asset dependencies.

## 7. Scope freeze

### Required for today's MVP

- One compact six-player neighbourhood with owned plots.
- One autonomous child NPC per active player.
- Cash and Menace Points.
- Approximately ten interactive purchasable items.
- Five meaningful sabotage actions.
- Three defensive options.
- A working sabotage backfire mechanism.
- Two recurring competitions.
- Basic persistent progression and save/load handling.
- Readable mobile-aware UI and clear gameplay feedback.
- A genuinely integrated and testable multiplayer build.

If the full required list threatens the deadline, protect the vertical slice first: spawn, earn, buy, sabotage another player, observe result, reward attacker, recover victim, repeat. Report omitted features honestly. Do not conceal missing functionality behind buttons or placeholder claims.

### Explicitly deferred

- Large personality trees and hundreds of secret item combinations.
- Adulthood endings, rebirth and family tree.
- Advanced offline earnings.
- Multiple worlds and elaborate map progression.
- Monetisation and Robux purchases.
- Advanced social alliances, global leaderboards and complex security systems.
- External generative AI.

## 8. Initial setup expectations for Codex

The owner will separately instruct Codex to perform setup. The following describes the intended outcome of that phase, rather than authorising immediate implementation.

Use a single GitHub repository with a Roblox-compatible Luau source tree and preferably a Rojo workflow, subject to checking actual installed tools. Establish a reproducible route from repository source to a Roblox Studio place. Prefer minimal dependencies, explicit versions, and simple Studio testing instructions.

Prepare clearly separated Markdown instruction files for each workstream, along with common instructions and shared technical contracts. A suggested documentation structure is:

```
MASTER_CONTEXT.md
AGENTS.md
README.md
docs/
  MVP_SCOPE.md
  ARCHITECTURE.md
  CONTRACTS.md
  FILE_OWNERSHIP.md
  INTEGRATION_PLAN.md
  TEST_PLAN.md
  STATUS.md
  agents/
    NPC_ENGINE.md
    ECONOMY_AND_PERSISTENCE.md
    MULTIPLAYER_AND_COMPETITIONS.md
    WORLD_AND_ASSETS.md
    UI_AND_POLISH.md
    INTEGRATION.md
```

This is a suggested layout, not a pre-existing file tree. Codex may choose a better arrangement if it preserves a clear single source of truth and explicit ownership. The actual source tree, Rojo project file, tooling and branches must be documented during setup.

Each agent instruction file must include its objective, relevant shared contracts, exact owned files, dependencies, deliverables, acceptance tests, non-goals, branch, reporting format and time/credit constraints. Agent instructions must direct agents to read this master context and the shared contracts before writing code. Sub-agents inherit the same ownership restrictions.

Shared contracts must be frozen before parallel implementation begins. At minimum, define service/module boundaries, initialisation order, shared types/configuration, currency and inventory APIs, child state ownership, sabotage API, event APIs, RemoteEvent/RemoteFunction names and payloads, plot identifiers, UI data flow, persistence schema, world object naming/tagging and error conventions.

Avoid separate agents inventing incompatible protocols or independently implementing duplicate currency, ownership or NPC systems.

## 9. Parallel workstreams

| Workstream | Primary responsibility |
|---|---|
| NPC Engine | Child spawning, behaviour state machine, item reactions, animations and child attributes |
| Economy and Persistence | Currency, income, purchases, inventory, progression, authoritative rewards and saving |
| Multiplayer and Competitions | Sabotage validation, effects, backfires, defences, cooldowns and periodic competitions |
| World and Assets | Neighbourhood, plot geometry, spawn locations, shop/competition areas and required world markers |
| UI and Polish | HUD, shop interface, action feedback, sabotage notifications, competition presentation and visual polish |
| Integration | Contract verification, merging, end-to-end testing, regression fixes and release packaging |

Exact source-file boundaries must be decided by Codex before these agents start. Integration is a coordination and contingency workstream, not permission to overwrite every other agent's files concurrently.

Sub-agents should receive independent, non-overlapping tasks. The parent Manus agent remains responsible for reviewing their outputs, combining them within its branch and reporting completion. More agents are not automatically better; avoid coordination overhead and repeated research.

## 10. GitHub collaboration rules

- One canonical repository and one agreed baseline commit.
- A protected-by-process integration branch or main branch, depending on available GitHub permissions and time constraints.
- Separate workstream branches created from the agreed baseline; do not commit directly to the integration branch unless authorised.
- Explicit file ownership. Do not edit files belonging to another workstream without a documented handoff.
- Shared contract changes require integration approval and communication to affected agents.
- Use small, meaningful commits; push branch changes and report commit hashes.
- Avoid destructive Git commands, force pushes, silently resetting others' work, and unreviewed merges.
- Never commit API keys, account credentials, cookies, access tokens or personal data.
- If an agent cannot access GitHub, provide its changes as a patch or correctly structured source bundle with baseline commit and integration instructions. Do not claim a push occurred when it did not.
- Documentation is the shared communication mechanism, but avoid having every agent concurrently edit the same status file. Use per-workstream status reports or an integration-owned status index.

The human owner supplies access and approval when needed. Do not assume the repository already exists or that credentials are available to every environment.

## 11. Engineering quality and security

Prefer robust, boring engineering over impressive but fragile architecture. Keep the code understandable and modular. Use server-authoritative gameplay and validate all client-originating actions. The client handles presentation and requests, not authoritative currency, ownership or reward calculations.

Prevent duplicate purchases/rewards, invalid targets, negative currency, malformed remote payloads, excessive request rates, cross-player save leakage, orphan NPCs, and stale connections after players leave. Clean up spawned objects and event listeners. Keep timers and effect lifetimes bounded. Avoid unbounded loops or expensive per-frame work across all NPCs.

Use shared configuration and types where appropriate, but do not overengineer an enterprise framework for a six-hour prototype. Features must have real gameplay integration rather than merely compiling as isolated modules.

## 12. Six-hour execution schedule

The six-hour clock includes setup, and is measured from the actual start agreed by the owner.

| Elapsed time | Phase | Exit condition |
|---|---|---|
| 0:00–0:30 | Codex setup | Repository, baseline, architecture, contracts and agent packets ready |
| 0:30–2:30 | Parallel work | Core modules implemented against frozen contracts; branches pushed or patches delivered |
| 2:30–3:30 | Integration | One build with working end-to-end core loop |
| 3:30–4:30 | Multiplayer testing | Two-client tests, fixes to major functional and security defects |
| 4:30–5:30 | Polish and stabilisation | Clear feedback, balanced initial loop, no release-blocking issues |
| 5:30–6:00 | Final verification | Playable build, known limitations, backup and publishing readiness |

This is a target, not a promise of completion. Start integrating a thin vertical slice as soon as compatible pieces exist rather than waiting for every feature. Stop adding optional features when integration or testing is at risk. After the midpoint, prioritise stability and completed core mechanics over scope expansion.

## 13. Definition of a playable MVP

A human tester should be able to launch the Roblox experience, join with at least two test clients, receive separate owned plots and children, earn cash, purchase an item, see a visible child reaction, perform valid sabotage on another player's child, see the outcome on both clients, receive the correct Menace Points reward, and continue playing after the victim recovers.

Additional acceptance checks:

- A backfire outcome can be deliberately reproduced in a test configuration.
- Defence and cooldown rules reject invalid attacks.
- Players cannot purchase unaffordable items or manipulate server-owned currencies from client requests.
- Competitions announce, resolve and reward exactly once.
- Leaving and rejoining does not duplicate plots, children or rewards.
- Persistence succeeds in an appropriately configured environment, or its verification limitation is documented clearly.
- The UI is readable, actions have feedback, and no critical loop requires a developer console command.
- The final repository contains build/run instructions, integrated source and known limitations.

Static checks or generated tests are useful, but are not a substitute for actual Roblox Studio multi-client playtesting. Do not label the experience fully tested, published, or production-ready without evidence.

## 14. Final coordination principles

- Codex sets up the shared foundation before Manus implementation starts.
- All agents build one game, not separate prototypes.
- The GitHub repository and its documentation are the authoritative shared state.
- The product owner makes final scope decisions; raise blocking questions promptly and document reasonable reversible assumptions.
- Spend effort on the multiplayer hook first. A beautiful map without working sabotage is not a successful MVP.
- Protect the credit reserve and testing window.
- Be explicit about unimplemented features, unavailable tools and unverified behaviour.
- Ship the smallest genuinely enjoyable version today; expand only after it works.

**North star:** A player gives a ridiculous item to a neighbour's child, both players immediately see a funny consequence, and both have a reason to keep playing.
