# Shared agent instructions

Read the [master context](Raise_a_useless_child_MASTER_CONTEXT.md), [scope](docs/MVP_SCOPE.md), [architecture](docs/ARCHITECTURE.md), [contracts](docs/CONTRACTS.md), [ownership](docs/FILE_OWNERSHIP.md), and your workstream packet before editing. The setup baseline is documentation and an empty Rojo tree. Begin implementation only after the owner releases the agreed baseline.

Branch from the owner-issued commit. Stay inside your owned paths, including delegated tasks. Ask Integration to coordinate any shared contract change before relying on it. Commit small reviewed changes. Keep credentials and player data out of the repository. Prefer first-party primitives and Roblox-native assets.

Report branch, baseline, tip hash, changed paths, completed acceptance checks and their evidence, known gaps, and dependency or credit blockers to Integration. If GitHub is unavailable, return a baseline-tagged patch made with `git format-patch --stdout BASELINE..HEAD > workstream.patch` or a structured bundle. Say which checks actually ran. Studio multi-client and live save verification depend on the owner’s test environment.
