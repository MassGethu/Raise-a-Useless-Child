#!/usr/bin/env python3
"""Static audit of docs/CONTRACTS.md v1 against the Luau source tree.

Checks that every contracted service call exists as a function definition,
that the server entry point wires all four services, and that the transport
handles every contracted client action and reply code. Run from the repo root:

    python3 tools/contract_audit.py
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SERVICES = {
    "src/server/WorldService.lua": ["claim", "release", "placePlayer"],
    "src/server/NPCService.lua": [
        "spawn", "remove", "getChild", "getState", "equip",
        "applyDisruption", "clearDisruption", "applyBenefit",
    ],
    "src/server/EconomyService.lua": [
        "load", "close", "getPublic", "getProgress", "buyItem", "buyCharge",
        "spendDefence", "consumeCharge", "grant", "increaseBaseStat",
    ],
    "src/server/MultiplayerService.lua": [
        "attempt", "activateDefence", "getProtection", "getCompetition",
        "onLeave", "start",
    ],
}

ACTIONS = ["Sync", "BuyItem", "BuyCharge", "BuyDefence", "Sabotage"]

CODES = [
    "OK", "INVALID_REQUEST", "NOT_READY", "RATE_LIMITED", "DUPLICATE",
    "UNKNOWN_ITEM", "ALREADY_OWNED", "INSUFFICIENT_FUNDS", "NO_CHARGE",
    "INVALID_TARGET", "OUT_OF_RANGE", "PROTECTED", "COOLDOWN", "TARGET_LIMIT",
    "UNAVAILABLE",
]

ITEM_IDS = [
    "textbook", "smartphone", "computer", "toy_car", "cooking_equipment",
    "microphone", "piggy_bank", "art_kit", "dumbbells", "telescope",
]
SABOTAGE_IDS = ["suspicious_candy", "gaming_console", "drum_kit", "fake_homework", "toy_monkey"]
DEFENCE_IDS = ["door_lock", "guard_dog", "shield"]
COMPETITIONS = ["maths_exam", "gaming_tournament"]

failures = []


def read(rel):
    path = ROOT / rel
    if not path.exists():
        failures.append(f"missing file {rel}")
        return ""
    return path.read_text()


def defined_functions(text):
    return set(re.findall(r"function\s+(?:\w+[:.])?(\w+)\s*\(", text))


def main():
    for rel, required in SERVICES.items():
        text = read(rel)
        found = defined_functions(text)
        for name in required:
            if name not in found:
                failures.append(f"{rel}: missing service call {name}()")

    main_src = read("src/server/Main.server.lua")
    for name in ["WorldService", "EconomyService", "NPCService", "MultiplayerService"]:
        if name not in main_src:
            failures.append(f"Main.server.lua does not wire {name}")
    for token in ["GameRemotes", "BindToClose"]:
        source = main_src + read("src/server/Integration/Transport.lua") + read("src/server/Integration/Lifecycle.lua")
        if token not in source:
            failures.append(f"server bootstrap lacks {token}")

    transport = read("src/server/Integration/Transport.lua")
    for action in ACTIONS:
        if f'"{action}"' not in transport:
            failures.append(f"Transport does not handle action {action}")
    for code in CODES:
        if code not in transport and code not in read("src/server/Integration/Config.lua"):
            failures.append(f"reply code {code} not referenced")

    catalog = read("src/shared/Catalog.lua")
    server_config = read("src/server/Integration/Config.lua")
    for group, ids in [("item", ITEM_IDS), ("sabotage", SABOTAGE_IDS), ("defence", DEFENCE_IDS)]:
        for ident in ids:
            if not re.search(rf'entry\(\s*"{ident}"', catalog):
                failures.append(f"Catalog missing {group} id {ident}")
    for ident in COMPETITIONS:
        if ident not in server_config:
            failures.append(f"Config missing competition id {ident}")

    notices = transport + read("src/server/Multiplayer/Runtime.lua")
    for kind in ["Sabotage", "Defence", "Competition"]:
        if f'kind = "{kind}"' not in notices:
            failures.append(f"no {kind} notice is ever sent")

    if failures:
        print(f"FAIL ({len(failures)})")
        for line in failures:
            print(" -", line)
        return 1
    total = sum(len(v) for v in SERVICES.values())
    print(f"PASS: {total} service calls, {len(ACTIONS)} actions, {len(CODES)} codes, "
          f"{len(ITEM_IDS) + len(SABOTAGE_IDS) + len(DEFENCE_IDS) + len(COMPETITIONS)} catalog ids")
    return 0


if __name__ == "__main__":
    sys.exit(main())
