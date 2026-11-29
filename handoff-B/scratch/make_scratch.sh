#!/usr/bin/env bash
# Person B scratch-place recipe.
#
# Builds a throwaway place from A's integration branch plus the three B work
# branches, taking B-owned paths from the B tips when cherry-pick ancestry
# makes git report conflicts. The harness modules are copied into the scratch
# worktree (untracked) and mapped to ServerStorage.ScratchHarness, so nothing
# here touches production source or default.project.json.
#
# Usage (from any checkout of the repository):
#   ROJO=/path/to/rojo-7.6.1 handoff-B/scratch/make_scratch.sh
# Optional environment:
#   BASE_REF      integration ref to start from (default origin/integration/final)
#   SCRATCH_TREE  scratch worktree path (default <repo>/.worktrees/scratch-verify)
#   OUT           output place file (default handoff-B/scratch/RAUC_Scratch_B.rbxlx)
#   NO_FETCH=1    skip `git fetch origin`
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
COMMON="$(cd "$(git -C "$HERE" rev-parse --git-common-dir)" && pwd)"
ROOT="$(dirname "$COMMON")"
ROJO="${ROJO:-rojo}"
BASE_REF="${BASE_REF:-origin/integration/final}"
TREE="${SCRATCH_TREE:-$ROOT/.worktrees/scratch-verify}"
OUT="${OUT:-$HERE/RAUC_Scratch_B.rbxlx}"

"$ROJO" --version | grep -q "7.6.1" || { echo "need Rojo 7.6.1 (set ROJO=)" >&2; exit 1; }
[ "${NO_FETCH:-0}" = "1" ] || git -C "$ROOT" fetch -q origin

if [ -e "$TREE/.git" ]; then
  git -C "$TREE" checkout -q --detach "$BASE_REF"
else
  git -C "$ROOT" worktree add -q --detach "$TREE" "$BASE_REF"
fi

merge_b() {
  local branch="$1"; shift
  if ! git -C "$TREE" merge -q --no-ff --no-edit "$branch" >/dev/null 2>&1; then
    # Conflicts come from cherry-picked milestones; B owns these paths.
    git -C "$TREE" checkout "$branch" -- "$@"
    if git -C "$TREE" diff --name-only --diff-filter=U | grep -q .; then
      echo "unexpected conflict outside B paths while merging $branch:" >&2
      git -C "$TREE" diff --name-only --diff-filter=U >&2
      exit 1
    fi
    git -C "$TREE" commit -q --no-edit
  fi
  echo "merged $branch ($(git -C "$ROOT" rev-parse --short "$branch"))"
}

merge_b origin/work/world src/server/World src/server/WorldService.lua
merge_b origin/work/multiplayer src/server/Multiplayer src/server/MultiplayerService.lua
merge_b origin/work/ui src/client

echo "scratch HEAD $(git -C "$TREE" rev-parse HEAD) tree $(git -C "$TREE" rev-parse 'HEAD^{tree}')"
echo "paths differing from $BASE_REF:"
git -C "$TREE" diff --name-only "$BASE_REF" HEAD | sed 's/^/  /'

mkdir -p "$TREE/.scratch"
rm -f "$TREE/.scratch/"*.lua
cp "$HERE/harness/"*.lua "$TREE/.scratch/"
cat > "$TREE/.scratch/scratch.project.json" <<'JSON'
{
  "name": "RAUC Scratch - Person B harness",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": { "$className": "ReplicatedStorage", "Shared": { "$path": "../src/shared" } },
    "ServerScriptService": { "$className": "ServerScriptService", "GameServer": { "$path": "../src/server" } },
    "ServerStorage": {
      "$className": "ServerStorage",
      "ScratchHarness": {
        "$className": "Folder",
        "WorldSuite": { "$path": "WorldSuite.lua" },
        "MultiplayerSuite": { "$path": "MultiplayerSuite.lua" }
      }
    },
    "StarterPlayer": {
      "$className": "StarterPlayer",
      "StarterPlayerScripts": { "$className": "StarterPlayerScripts", "GameClient": { "$path": "../src/client" } }
    }
  }
}
JSON
"$ROJO" build "$TREE/.scratch/scratch.project.json" -o "$OUT"
echo "built $OUT"
echo "Open it in Studio (File > Open from File), then in the Edit command bar:"
echo "  print(require(game.ServerStorage.ScratchHarness.WorldSuite).run())"
echo "  print(require(game.ServerStorage.ScratchHarness.MultiplayerSuite).run())"
