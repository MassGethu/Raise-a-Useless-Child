# Template donors

Local reference models taken from Roblox templates. They are art sources only.
They are **not** part of the Rojo tree and never ship in the place.

| File | Source | Contents |
|---|---|---|
| `SuburbanStudy.rbxm` | Suburban template, place 366130569 | House frame section, driveway road piece, book, bookshelf, blender, mailbox, bench and bedside table |

## Use

1. Open the `.rbxm` in Studio (File > Insert from File, or drag it into the
   Explorer).
2. Inspect descendants, collisions and materials before you copy anything.
3. Copy only the pieces you need into `src/server/World/Builder.lua` (or a new
   Rojo-tracked model file) so a fresh `rojo build` reproduces them. Editor-only
   copy/paste does not survive a fresh build.
4. Record the creator, link, selected object and changes in the world handoff.

## Provenance

Serialized and deserialized in Studio and checked for zero Lua source
containers. Mesh, image or package references can still need Roblox network
access at load time.

The current neighbourhood is generated procedurally by
`src/server/World/Builder.lua`, so no donor geometry is required to build or
play the place. The textbook, laptop and other reaction props are simple parts
built by `src/server/NPC/Activities.lua`, so the child never loads this file.
