# Offline server checks

Run from the repository root with Python 3.9+ and the standalone Luau CLI.

```sh
python3 tools/server-tests/run.py
```

Pass `--luau /path/to/luau` to use a binary outside PATH. A successful run prints three PASS lines. A failing assertion exits with a nonzero status.

The runner copies current modules into a temporary directory and adapts module paths and engine dependencies there. It forces Studio timing, steps income explicitly and runs save tasks synchronously. No test code is mapped into Rojo.

* `check.lua` uses eight simulated sessions, a volatile store and the production Economy, Multiplayer runtime and Transport modules. It stubs characters, range geometry, NPCs, house replacement and RemoteEvents. It checks bonuses, item switching, anti-replay, prank outcomes and charges, all three defences, scoring and rewards, plot limits and restored progression.
* `store-check.lua` injects a table implementing GetAsync and UpdateAsync into the production store adapter. It exercises retry bounds, load errors, legacy profiles, lease exclusion, stale writers and final saves.

Real clients, character geometry, concurrent scheduling, replication and durable DataStore reconnects require separate Studio or authorized experience tests.
