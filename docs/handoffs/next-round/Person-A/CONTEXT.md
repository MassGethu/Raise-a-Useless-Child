# Person A · Integrated build and core gameplay

The owner supplied the [main map reference](../main-map-reference.png). The target is a bright six-player suburb with a communal park, a school and arcade, and a commercial row. B builds the environment. C builds the interface and player feedback. You own the server integration, gameplay correctness and candidate delivery.

The handoff checkpoint is main at `3c74f80`. Its source lacks the complete production server wiring. Recommended code base for the next candidate is [integration/final at febc507bc137f400d1ead53356e081c9b96d94cc](https://github.com/MassGethu/Raise-a-Useless-Child/tree/febc507bc137f400d1ead53356e081c9b96d94cc). The owner must release the exact implementation base before edits begin. Read this handoff from main and record the exact code base separately.

Reuse reviewed work where compatible. [A2 c398dcc](https://github.com/MassGethu/Raise-a-Useless-Child/tree/c398dcc) isolates temporary modifiers. [A5 8d2ff30](https://github.com/MassGethu/Raise-a-Useless-Child/tree/8d2ff30) has save-fencing work. The owner has a local repair tip `4eb39819aa2dd73358be04414b3d921bb314efb8`; request its patch only if it is absent from your clone. The [atomic sabotage proposal](https://github.com/MassGethu/Raise-a-Useless-Child/issues/10) requires Integration review before adoption. Branch names are pointers. Record the exact tip used.

Read the [master context](../../../../Raise_a_useless_child_MASTER_CONTEXT.md), [architecture](../../../ARCHITECTURE.md), [contracts](../../../CONTRACTS.md), [ownership](../../../FILE_OWNERSHIP.md), and relevant Integration, NPC, Economy, and Multiplayer packets. Coordinate ownership of the Multiplayer work with Integration before editing that service. B and C own World and client UI.
