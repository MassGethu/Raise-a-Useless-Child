# Eight-player client integration

The current UI uses server snapshots for plots 1–8 and active item income. Shop opens with **B**, Sabotage with **F**, and **Q** dismisses the active panel. World interactions retain their own prompt keys. Buying an item equips it and closes Shop. Select **Equip free** to switch to another owned item. The local fixture fallback has been retired.

Shop volume cycles through 25%, 50%, 75% and 100% of the game cue mix. Mute is independent and stops pooled playback. These controls last for the current session. All cues use bundled Roblox files in `rbxasset://sounds/` (`volume_slider.ogg`, `action_jump.mp3`, `action_jump_land.mp3`) at different speeds. The embedded school print fallback now uses 225 static frames and 225 six-stop gradients for the 60×89 preview.

The original workstream report below describes an older revision. Its runtime results do not establish acceptance of the current source.

## Historical Person B client delivery

Baseline: `gameplay-baseline-v1`, `febc507bc137f400d1ead53356e081c9b96d94cc`. Branch: `codex/next-round-b`. The final exact tip, changed-path list and artifact SHA-256 values are recorded in the delivery bundle's `evidence/build-manifest.json` and `HANDOFF.md`.

## Implemented

One client entry point and guarded network startup; listeners attach before Sync. StateStore rejects stale revisions, clears pre-ready private display data and returns detached copies. All displayed balances are server snapshots. Existing request payloads and remote names are unchanged.

Native `TownPrompt` bindings open Items, Defence or Sabotage, or school/arcade destination cards. The fallback SHOP/SABOTAGE controls remain available. The first-session guide uses the assigned child, Toys/Textbook and free starter trick. Target selection clears when a rival moves out of range or disappears. Blocked feedback distinguishes a blocked prank from the protecting defence, and backfire copy explicitly identifies the beneficiary. Competition notices use the public type (`itemId`), never the opaque unique `eventId`.

Responsive layouts use physical pixels rather than scaling a desktop canvas down to unreadable phone sizes. Modal and action controls are at least 44 pixels in the tested viewports. Short landscape uses a compact shop header so purchase controls are visible. Native movement/jump corners remain clear. The current item name is omitted from the compact HUD to avoid overlapping its activity; it remains available in SHOP. The neighbourhood feed is hidden behind open modals; purchase toasts remain visible.

AudioRouter provides distinct, deduplicated purchase, disruption, blocked, backfire and competition cue routing. SoundPlayer handles missing media quietly and respects mute. **Approved Roblox sound IDs are empty. This release does not claim audible runtime cues.** The staged WAV files were not uploaded. Owner-approved IDs and experience permissions are still required.

## Checks actually run

- Luau CLI parser/bytecode compilation: all 49 source `.lua` files passed. This is not a full Roblox type-analysis pass.
- Pure Luau regression: pre-ready clearing, stale snapshot rejection, detached state reads, blocked actor/victim copy, minor/major backfire beneficiaries, opaque event-token suppression, purchase and paired blocked-cue deduplication. Cue assertions use an injected playback spy, not audible audio.
- Existing `tools/contract_audit.py`: PASS, 27 service calls, 5 actions, 15 codes, 20 catalog IDs. `git diff --check`: PASS.
- Real baseline server, one actual Studio client, fresh diagnostic Rojo build: initial ready state, correct home placement, protocol-level Textbook purchase `OK`, duplicate `ALREADY_OWNED`, `book_eating` activity, and both maths exam and gaming tournament announced/resolved. No mock server or forced outcome configuration was used for these checks.
- Native iPhone 13 Studio preset; observed safe GUI viewports `388×762` portrait and `749×388` landscape. An earlier corrected diagnostic also exercised custom `389×823` / `843×369` viewports. These are actual GUI measurements, not claims of full physical device dimensions.
- Final portrait HUD inspected visually; overlapping activity detail fixed. Final landscape shop inspected visually with full purchase buttons. Visible HUD/shop labels checked with `TextFits`; tested action controls measured at least 44 pixels. Final landscape Grid measured `701×194`.
- Real GUI selection plus native Return activated the Defence tab and Door Lock purchase. Server-backed defence and reduced balance were displayed. Native wheel input moved the shop canvas to Y=198. Native Return toggled mute; `Sound: muted` survived close/reopen. Keyboard E/F and focused close controls exercised the actual production handlers. These are simulator keyboard/focus/wheel checks, **not verified physical finger taps**. Pointer activation was inconsistent in the native phone simulator and is not marked passed.
- Native proximity key opened Toys and Safehome on the preceding corrected candidate. Final candidate confirmed Pranks charges and school/arcade card text. Avatar teleports were used to position the prompt tests; those tests are not walking evidence. Destination cards expire quickly, so post-call text inspection did not establish their full visible duration.
- Final single-client sabotage panel showed no available rival and no undersized action controls. Actual moving/disconnecting rival behavior has source review, not two-client runtime acceptance.

## Pending gates

Two-client attack/victim feedback, forced minor and major backfires, protected/out-of-range/disconnecting rivals, six simultaneous players/children, real touch hardware, exhaustive focus traversal and phone safe-area/device coverage remain for Integration. Live save/rejoin verification requires the owner's authorized published test experience. No publishing or live persistence claim is made.

Roblox viewport captures are visible in the task conversation and indexed in the bundle. The capture tool returned images without filesystem PNG artifacts; macOS desktop capture permission was not completed. Therefore saved screenshot files are not claimed. Credit consumption was not exposed as an auditable total; no estimate is represented as actual billing.
