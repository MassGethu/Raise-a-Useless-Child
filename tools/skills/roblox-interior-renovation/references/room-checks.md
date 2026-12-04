# Room checks

Use only the checks that match the request. Measure in studs using the room's own coordinate frame.

## Canvas, display, and seat alignment

For a floor easel, put the model pivot between its feet at floor height. Define the front as local −Z. In `CFrame.lookAt`, aim at a target on the same horizontal plane; use world Y as up. Add the desired backward tilt around local X. Build the canvas, frame rails, ledge, and hinge from that plane. Join the legs between their floor contacts and hinge points. Do not reverse only the painted panel while leaving its stand behind it.

Test the actual painted face, not just the part's yaw. For `SurfaceGui.Face == Front`, use `canvas.CFrame.LookVector`. Check that its horizontal projection faces the viewing area. For a level horizon, check `math.abs(canvas.CFrame.RightVector.Y) < 0.001`. For rails built on the same plane, compare their normals with a dot product above `0.999`. Check each rail's local depth against its designed offset. Check rack sheets separately for level edges and shelf contact. Keep a wall-mounted print upright and parallel to its board; do not give it the easel tilt.

For an office, use the desk as the reference, not world X. Place the principal's chair behind the desk on its centerline. Place visitor chairs in front at equal, opposite side offsets and equal depth. Orient the seat fronts toward the desk. Use the chair backs to verify which way the seats actually face.

Example: with `d` as the desk frame, convert each seat center using `d:PointToObjectSpace(seat.Position)`. Check `abs(left.X + right.X) < 0.01`, `abs(left.Z - right.Z) < 0.01`, and `abs(principal.X) < 0.01`. Use `math.abs` in Luau. Walk an avatar down the center aisle. A symmetric gap can still be too narrow.

## Windows, walls, stairs, floors, and displays

| Request | Build decision | Playtest evidence |
|---|---|---|
| See through an exterior window | Cut the opening in the shell and all interior finish layers. Keep frame members outside the clear opening. | View both sides. Sample four points away from mullions. Cast short rays through the pane normal, excluding the glass itself. Check visually for non-queryable trim. |
| Wrap wallpaper or join flooring | Terminate faces at real corners and openings. Make adjacent walking surfaces meet at the same height without overlapping. Separate a carpet top from the ceiling finish below. | Inspect corners, sills, thresholds, and the room directly below. Walk across each changed seam. |
| Repair a staircase | Derive the rise from both finished floor heights. Fit treads, rails, landing, headroom, and a true opening in the upper slab. | Walk up, turn, cross the upper threshold, and return downstairs. Disable auto-jump for a normal stair test. |
| Move a display under stairs | Fit plinths and lights inside the available headroom. Keep the walking route and the stair landing clear. | Check from the approach at avatar height. Look for clipped trophies, glare, or a light hidden behind the display. |
| Present a named artwork or certificate | Use an authorized reproduction for a named painting. Keep attribution with the source. Face certificate text toward the room. | On the client, move near the exhibit and allow streaming. Read the certificate and identify the picture from the intended viewing side. |

If no usable decal exists, consider embedded pixels for a small, static print. Create its `EditableImage` on the client. Keep a lower-resolution fallback for clients where image creation fails. Reattach the renderer when tagged exhibits stream back in. Do not treat a successful API call or a nonblank frame as proof that the right image is visible.

## Walkthrough protocol

Place the avatar outside the changed area. Use `Humanoid:MoveTo()` for each waypoint; do not teleport through the segment being tested. Check `MoveToFinished` and the final position. Test stairs both ways. Capture an eye-level approach and a front-on detail view. Keep any camera or HUD overrides inside the temporary client playtest. Record what passed and what remains untested.
