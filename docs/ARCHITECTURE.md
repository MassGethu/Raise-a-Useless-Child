# Architecture

Rojo maps shared metadata to ReplicatedStorage, server modules to ServerScriptService, and presentation to StarterPlayerScripts. Use strict Luau where practical. Modules return tables, avoid side effects at require time, and receive dependencies from Integration. There are no third-party gameplay packages.

Integration owns the server entry point, remotes, permissions at the transport boundary, and player lifecycle. It loads config and installs handlers, initializes World and Economy, then NPC and Multiplayer, wires presentation, and starts bounded timers. It registers player listeners before enumerating existing players, deduplicating by Player instance.

On join, load Economy, claim World plot, spawn NPC, then mark ready and enable mutations. Recheck the joining session after any yield. Roll back partial setup in reverse order. On leave, mark inactive before canceling effects or competitions, then destroy the NPC, release the plot, and finalize the profile save. Serialize profile close and reopen per user. Reject client actions until ready. Use an active-session identity for all asynchronous work. A fallback test profile must have an explicit volatile mode.

UI reads the latest server snapshot and renders notices. World and NPC visuals replicate normally. Use a small plot fixture for early integration. Route test overrides through server config and keep them out of published settings.
