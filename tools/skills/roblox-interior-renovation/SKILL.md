---
name: roblox-interior-renovation
description: Renovate an existing Roblox Studio interior without losing prior work. Use for reference-based room furnishing, canvas rotation or pivot fixes, chair alignment, window openings, stairs, wallpaper, floor seams, displays, collisions, and local place playtests. Supports Studio-authored and Luau/Rojo-generated rooms.
---

# Roblox interior renovation

Start with the last accepted place. Change the requested area, not the whole game. Deliver a local revision unless the user requests another destination.

## 1. Identify the place and the test

- List Studio sessions with `list_roblox_studios`. Match the filename and mode before selecting a `studio_id`. Leave unrelated sessions and existing user playtests alone.
- Find the last accepted save, matching source tree, and any newer user edits. Do not assume the newest file is the correct baseline.
- Prefer a separate local revision when the previous place is open or must remain available. Do not overwrite unsaved Studio work.
- Translate the request into visible and playable checks. For a reference photo, note the layout, materials, focal objects, and viewing direction. Respect restrictions on reopening images.

## 2. Inspect the room in its own coordinates

Locate the room in Explorer or in the builder source. Determine whether it persists in Edit mode or appears only during Play. For generated rooms, edit the source builder. A change to a runtime clone disappears when Play stops.

Record the finished floor height, room frame, doorways, window openings, obstacles, and intended player approach. Choose a stable alignment reference, such as a desk centerline or an easel base. Do not copy room coordinates or Studio IDs from another task.

## 3. Make the smallest persistent edit

For an authored room, edit the models in Studio Edit mode. For a generated room, edit only its owning modules and any required client renderer. Preserve existing model names, tags, and client/server responsibilities unless the change requires otherwise. Keep major furniture solid and small decorative pieces out of walking paths.

Use [room checks](references/room-checks.md) for local axes, frame alignment, chair symmetry, architectural seams, artwork rendering, and movement tests. Select only relevant checks.

Compile changed Luau where tools are available. If using Rojo, preserve Studio-authored settings and content outside the source tree. Do not replace a complete place with a partial build. Save a candidate in the original place format. Do not process binary `.rbxl` as XML.

## 4. Test the saved candidate

1. Open the candidate and confirm its Studio ID. Start a playtest in that session only.
2. Inspect server geometry after the room is built. Check the measurements selected in step 1.
3. Inspect client-rendered artwork and lettering from the intended side. Approach the room if streaming delays its contents.
4. Walk the actual route with an avatar. Inspect a close view for clipping and a wider view for alignment.
5. Fix any observed defect in the persistent source. Repeat the affected checks on the saved version.
6. Stop only the playtest you started. Do not save temporary camera, avatar, or HUD changes.

If Studio is unavailable, run available static checks. State that the visual and walking tests remain unverified.

## 5. Verify and hand off

For local `.rbxlx` files, compare readable script sources with the bundled read-only checker. Supply each script's full Explorer path without `game/`. Repeat `--expect` for each intended new or changed script. Set `SKILL_DIR` to this skill's directory. Replace the sample paths below:

```sh
python3 "$SKILL_DIR/scripts/verify_place_sources.py" before.rbxlx after.rbxlx \
  --expect 'ServerScriptService/World/ArtStudio' 'src/server/World/ArtStudio.lua'
```

Omit `--expect` for geometry-only changes to check that scripts stayed unchanged. The checker flags missing or unexpected scripts. It does not verify geometry, place settings, or runtime behavior. For binary places, reopen the saved file in Studio and inspect the changed objects or sources there.

Link the verified place. Name the visible change and the checks that passed. Say “Press Play” for generated interiors. Do not publish as part of a local save.
