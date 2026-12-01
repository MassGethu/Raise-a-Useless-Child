#!/usr/bin/env python3
"""Static Integration checks for Catalog/config ID compatibility.

Usage:
  python3 validate_ids.py <snapshot-root>
  python3 validate_ids.py <snapshot-root> --json

The snapshot root must contain src/shared/Catalog.lua and
src/server/Integration/Config.lua. The checker is intentionally dependency-free
so it can run before Rojo or Roblox Studio. It does not execute game code.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Iterable

EXPECTED = {
    "item": [
        "textbook", "smartphone", "computer", "toy_car", "cooking_equipment",
        "microphone", "piggy_bank", "art_kit", "dumbbells", "telescope",
    ],
    "sabotage": [
        "suspicious_candy", "gaming_console", "drum_kit", "fake_homework", "toy_monkey",
    ],
    "defence": ["door_lock", "guard_dog", "shield"],
    "competition": ["maths_exam", "gaming_tournament"],
}
STATS = {"intelligence", "gaming", "fitness", "happiness", "chaos"}
ID_RE = re.compile(r"^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$")
ENTRY_RE = re.compile(r'\bentry\s*\(\s*"([^"]+)"\s*,\s*"(item|sabotage|defence)"')
FULL_ENTRY_RE = re.compile(
    r'\bentry\s*\(\s*"([^"]+)"\s*,\s*"(item|sabotage|defence)"\s*,\s*"([^"]*)"\s*,\s*"([^"]*)"\s*,\s*([0-9]+(?:\.[0-9]+)?)\s*,\s*([0-9]+(?:\.[0-9]+)?)'
)
FROZEN_CONFIG_CONSTANTS = {
    "STARTER_CASH": 100,
    "STARTER_MENACE": 0,
    "BASE_INCOME_CASH": 5,
    "BASE_INCOME_INTERVAL": 5,
    "ATTACK_RANGE": 12,
    "ATTACKER_COOLDOWN": 15,
    "VICTIM_COOLDOWN": 20,
    "STARTER_PROTECTION": 30,
    "MAX_DISRUPTION": 8,
    "DISRUPTIVE_MENACE": 5,
    "WEIGHT_DISRUPTION": 70,
    "WEIGHT_MINOR": 25,
    "WEIGHT_MAJOR": 5,
    "ROLLING_CAP_HITS": 2,
    "ROLLING_CAP_WINDOW": 120,
}
STRING_RE = re.compile(r'"([^"\\]*(?:\\.[^"\\]*)*)"')
TOP_KEY_RE = re.compile(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=", re.MULTILINE)


def line_number(text: str, index: int) -> int:
    return text.count("\n", 0, index) + 1


def strip_comments(text: str) -> str:
    # Preserve newlines so diagnostics keep useful line numbers. This is enough
    # for the project's Lua source, which uses -- comments and no long strings.
    text = re.sub(r"--\[\[.*?\]\]", lambda m: "\n" * m.group(0).count("\n"), text, flags=re.S)
    return re.sub(r"--[^\n]*", "", text)


def balanced_table(text: str, marker: str) -> tuple[str, int] | None:
    """Return the table body and opening-brace index after a Lua marker."""
    match = re.search(marker + r"\s*=\s*\{", text)
    if not match:
        return None
    opening = text.find("{", match.start(), match.end())
    depth = 0
    quote: str | None = None
    escaped = False
    for i in range(opening, len(text)):
        char = text[i]
        if quote:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == quote:
                quote = None
            continue
        if char in "\"'":
            quote = char
        elif char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                return text[opening + 1:i], opening
    return None


def top_keys(body: str) -> list[str]:
    keys: list[str] = []
    depth = 0
    quote: str | None = None
    escaped = False
    at_line_start = True
    i = 0
    while i < len(body):
        char = body[i]
        if quote:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == quote:
                quote = None
            at_line_start = char == "\n"
            i += 1
            continue
        if char in "\"'":
            quote = char
        elif char == "{":
            depth += 1
        elif char == "}":
            depth = max(0, depth - 1)
        elif depth == 0 and (at_line_start or char.isspace()):
            match = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)\s*=", body[i:])
            if match:
                keys.append(match.group(1))
                i += match.end()
                at_line_start = False
                continue
        at_line_start = char == "\n"
        i += 1
    return keys


def array_strings(body: str) -> list[str]:
    return [match.group(1) for match in STRING_RE.finditer(body)]


def duplicate_values(values: Iterable[str]) -> list[str]:
    seen: set[str] = set()
    duplicates: list[str] = []
    for value in values:
        if value in seen and value not in duplicates:
            duplicates.append(value)
        seen.add(value)
    return duplicates


def add(results: list[dict], check: str, status: str, detail: str, file: str = "") -> None:
    results.append({"check": check, "status": status, "detail": detail, "file": file})


def compare_exact(results: list[dict], check: str, actual: list[str], expected: list[str], file: str) -> None:
    dupes = duplicate_values(actual)
    if dupes:
        add(results, check + ".duplicate", "FAIL", "duplicate IDs: " + ", ".join(dupes), file)
    missing = [value for value in expected if value not in actual]
    unknown = [value for value in actual if value not in expected]
    if missing:
        add(results, check + ".missing", "FAIL", "missing IDs: " + ", ".join(missing), file)
    if unknown:
        add(results, check + ".unknown", "FAIL", "unknown IDs: " + ", ".join(unknown), file)
    if not dupes and not missing and not unknown:
        add(results, check, "PASS", f"exact set/count match ({len(actual)} IDs)", file)


def parse_catalog(path: Path, results: list[dict]) -> dict[str, list[str]]:
    text = strip_comments(path.read_text(encoding="utf-8"))
    found: dict[str, list[str]] = {kind: [] for kind in ("item", "sabotage", "defence")}
    locations: dict[str, list[int]] = {}
    for match in ENTRY_RE.finditer(text):
        item_id, kind = match.groups()
        found[kind].append(item_id)
        locations.setdefault(item_id, []).append(line_number(text, match.start()))
        if not ID_RE.fullmatch(item_id):
            add(results, "catalog.naming", "FAIL", f"ID {item_id!r} is not lowercase snake_case", str(path))
    for item_id, lines in locations.items():
        if len(lines) > 1:
            add(results, "catalog.duplicate", "FAIL", f"{item_id!r} occurs at lines {lines}", str(path))
    if not any(found.values()):
        add(results, "catalog.parse", "FAIL", "no Catalog entry(...) declarations found", str(path))
    else:
        add(results, "catalog.parse", "PASS", f"parsed {sum(len(v) for v in found.values())} entries", str(path))
    for kind, expected in EXPECTED.items():
        if kind in found:
            compare_exact(results, f"catalog.{kind}", found[kind], expected, str(path))
    full_entries: dict[str, tuple[str, str, str, float, float]] = {}
    for match in FULL_ENTRY_RE.finditer(text):
        item_id, kind, label, description, cash_str, menace_str = match.groups()
        full_entries[item_id] = (kind, label, description, float(cash_str), float(menace_str))
        if not label.strip() or not description.strip():
            add(results, "catalog.fields", "FAIL", f"{item_id!r} has empty label or description", str(path))
    missing_fields = [item_id for item_id in locations if item_id not in full_entries]
    if missing_fields:
        add(results, "catalog.fields", "FAIL", "entries missing required fields: " + ", ".join(missing_fields), str(path))
    elif not any(r["check"] == "catalog.fields" and r["status"] == "FAIL" for r in results):
        add(results, "catalog.fields", "PASS", f"all {len(full_entries)} entries have non-empty label/description and numeric costs", str(path))
    textbook = full_entries.get("textbook")
    if textbook is None or textbook[3] != 50 or textbook[4] != 0:
        add(results, "catalog.frozen.textbook", "FAIL", "textbook must cost 50 Cash and 0 Menace", str(path))
    else:
        add(results, "catalog.frozen.textbook", "PASS", "textbook price preserved at 50 Cash, 0 Menace", str(path))
    candy = full_entries.get("suspicious_candy")
    if candy is None or candy[3] != 0 or candy[4] != 0:
        add(results, "catalog.frozen.suspicious_candy", "FAIL", "suspicious_candy must cost 0 Cash and 0 Menace", str(path))
    else:
        add(results, "catalog.frozen.suspicious_candy", "PASS", "suspicious_candy price preserved at 0 Cash, 0 Menace", str(path))
    return found


def block_keys(text: str, marker: str) -> tuple[list[str], str] | None:
    table = balanced_table(text, marker)
    if not table:
        return None
    body, _ = table
    return top_keys(body), body


def nested_block(parent_body: str | None, marker: str) -> tuple[list[str], str] | None:
    if parent_body is None:
        return None
    return block_keys(parent_body, marker)


def parse_config(path: Path, catalog: dict[str, list[str]], results: list[dict]) -> None:
    raw = path.read_text(encoding="utf-8")
    text = strip_comments(raw)
    catalog_sets = {kind: set(values) for kind, values in catalog.items()}

    sabotage_parent = balanced_table(text, r"Config\.sabotage")
    defence_parent = balanced_table(text, r"Config\.defence")
    competition_parent = balanced_table(text, r"Config\.competition")
    nested_specs = [
        ("config.itemIncome", text, r"Config\.itemIncome", "item"),
        ("config.sabotage.durations", sabotage_parent[0] if sabotage_parent else None, "durations", "sabotage"),
        ("config.defence.durations", defence_parent[0] if defence_parent else None, "durations", "defence"),
        ("config.defence.blocks", defence_parent[0] if defence_parent else None, "blocks", "defence"),
        ("config.defence.clearsDisruption", defence_parent[0] if defence_parent else None, "clearsDisruption", "defence"),
        ("config.competition.types", competition_parent[0] if competition_parent else None, "types", "competition"),
    ]
    for check, parent_body, marker, kind in nested_specs:
        parsed = nested_block(parent_body, marker)
        if not parsed:
            add(results, check, "FAIL", "table declaration not found", str(path))
            continue
        keys, _ = parsed
        expected = EXPECTED[kind]
        compare_exact(results, check, keys, expected, str(path))
        refs = [key for key in keys if key not in catalog_sets.get(kind, set())]
        if refs and kind in catalog_sets:
            add(results, check + ".catalog-ref", "FAIL", "references IDs absent from Catalog: " + ", ".join(refs), str(path))

    for parent_body, marker, expected_kind, check in [
        (competition_parent[0] if competition_parent else None, "rotation", "competition", "config.competition.rotation"),
    ]:
        parsed = balanced_table(parent_body or "", marker)
        if not parsed:
            add(results, check, "FAIL", "array declaration not found", str(path))
            continue
        body, _ = parsed
        values = array_strings(body)
        compare_exact(results, check, values, EXPECTED[expected_kind], str(path))

    free_match = re.search(r"freeSabotageId\s*=\s*\"([^\"]+)\"", text)
    if free_match:
        free_id = free_match.group(1)
        status = "PASS" if free_id == "suspicious_candy" and free_id in catalog_sets.get("sabotage", set()) else "FAIL"
        add(results, "config.freeSabotageId", status, f"{free_id!r} is a catalog sabotage ID" if status == "PASS" else f"{free_id!r} is not the frozen free sabotage ID", str(path))
    else:
        add(results, "config.freeSabotageId", "FAIL", "freeSabotageId declaration not found", str(path))

    # A config's generated Multiplayer map is derived from the tables above;
    # this catches the source-of-truth tables before runtime composition.
    for stat_match in re.finditer(r"statKey\s*=\s*\"([^\"]+)\"", text):
        stat = stat_match.group(1)
        if stat not in STATS:
            add(results, "config.stat-reference", "FAIL", f"unknown child stat {stat!r}", str(path))

    # v1 policy checks: reviewed A removed production force-outcome wiring and
    # gates short competitions to Studio. Keep these separate from ID checks.
    if re.search(r"forceOutcome|forceBackfire", raw):
        add(results, "v1.no-production-force-outcome", "FAIL", "legacy forceOutcome/forceBackfire wiring is present; take reviewed A Config.lua", str(path))
    else:
        add(results, "v1.no-production-force-outcome", "PASS", "no legacy force-outcome wiring", str(path))
    if re.search(r"if\s*\(Config\.test\s*(?:::|as)\s*any\)\.shortCompetitions\s+then", text) and "IsStudio()" not in text:
        add(results, "v1.studio-only-short-competition", "FAIL", "short competition override is not gated by RunService:IsStudio()", str(path))
    elif "shortCompetitions" in text and "IsStudio()" not in text:
        add(results, "v1.studio-only-short-competition", "FAIL", "shortCompetitions present without RunService:IsStudio() gate", str(path))
    else:
        add(results, "v1.studio-only-short-competition", "PASS", "short competition override is Studio-gated or absent", str(path))
    bad_consts = []
    for const_name, expected_val in FROZEN_CONFIG_CONSTANTS.items():
        const_match = re.search(rf"\blocal\s+{const_name}\s*=\s*([0-9]+(?:\.[0-9]+)?)", text)
        if not const_match or float(const_match.group(1)) != expected_val:
            bad_consts.append(f"{const_name}!={expected_val}")
    if bad_consts:
        add(results, "config.frozen-tunables", "FAIL", "frozen constant mismatch: " + ", ".join(bad_consts), str(path))
    else:
        add(results, "config.frozen-tunables", "PASS", f"all {len(FROZEN_CONFIG_CONSTANTS)} frozen v1 constants verified", str(path))
    if re.search(r'Config\.persistence\s*=\s*\{[^}]*mode\s*=\s*"volatile"', text, re.S):
        add(results, "v1.persistence-mode", "FAIL", "legacy volatile-only persistence shape; reviewed A uses auto with designated-place durable opt-in", str(path))
    else:
        add(results, "v1.persistence-mode", "PASS", "persistence mode is not legacy volatile-only", str(path))


def parse_cross_snapshot_lists(root: Path, catalog: dict[str, list[str]], results: list[dict]) -> None:
    path = root / "src/server/Multiplayer/Config.lua"
    if not path.exists():
        add(results, "multiplayer.id-lists", "SKIP", "snapshot has no Multiplayer/Config.lua", str(path))
        return
    text = strip_comments(path.read_text(encoding="utf-8"))
    specs = [
        ("Config.SABOTAGE_IDS", "sabotage"),
        ("Config.DEFENCE_IDS", "defence"),
        ("Config.COMPETITION_IDS", "competition"),
    ]
    for marker, kind in specs:
        parsed = balanced_table(text, re.escape(marker))
        if not parsed:
            add(results, marker, "FAIL", "ID list declaration not found", str(path))
            continue
        body, _ = parsed
        values = array_strings(body)
        compare_exact(results, marker, values, EXPECTED[kind], str(path))
        unknown = [value for value in values if value not in set(catalog.get(kind, EXPECTED[kind]))]
        if unknown:
            add(results, marker + ".catalog-ref", "FAIL", "references IDs absent from Catalog/contract: " + ", ".join(unknown), str(path))


def parse_npc_refs(root: Path, catalog: dict[str, list[str]], results: list[dict]) -> None:
    activities = root / "src/server/NPC/Activities.lua"
    if activities.exists():
        text = strip_comments(activities.read_text(encoding="utf-8"))
        values = re.findall(r"itemId\s*=\s*\"([^\"]+)\"", text)
        compare_exact(results, "npc.activities.itemId", values, EXPECTED["item"], str(activities))
        unknown = [value for value in values if value not in set(catalog["item"])]
        if unknown:
            add(results, "npc.activities.itemId.catalog-ref", "FAIL", "unknown item IDs: " + ", ".join(unknown), str(activities))
    else:
        add(results, "npc.activities.itemId", "SKIP", "snapshot has no NPC Activities.lua", str(activities))

    reactions = root / "src/server/NPC/Reactions.lua"
    if reactions.exists():
        text = strip_comments(reactions.read_text(encoding="utf-8"))
        for marker, check in [
            (r"Reactions\.DISRUPTIONS", "npc.reactions.disruptions"),
            (r"Reactions\.BENEFITS", "npc.reactions.benefits"),
        ]:
            parsed = block_keys(text, marker)
            if not parsed:
                add(results, check, "FAIL", "reaction table not found", str(reactions))
                continue
            keys, _ = parsed
            compare_exact(results, check, keys, EXPECTED["sabotage"], str(reactions))
            unknown = [value for value in keys if value not in set(catalog["sabotage"])]
            if unknown:
                add(results, check + ".catalog-ref", "FAIL", "unknown sabotage IDs: " + ", ".join(unknown), str(reactions))
    else:
        add(results, "npc.reactions", "SKIP", "snapshot has no NPC Reactions.lua", str(reactions))


def parse_contracts_doc(root: Path, results: list[dict]) -> None:
    contracts = root / "docs/CONTRACTS.md"
    if not contracts.exists():
        add(results, "contracts.doc", "FAIL", "docs/CONTRACTS.md is missing from snapshot", str(contracts))
        return
    text = contracts.read_text(encoding="utf-8")
    patterns = [
        ("item", r"Item IDs:\s*`([^`]+)`"),
        ("sabotage", r"Sabotage IDs:\s*`([^`]+)`"),
        ("defence", r"Defence IDs:\s*`([^`]+)`"),
        ("competition", r"Competition IDs:\s*`([^`]+)`"),
    ]
    for kind, pattern in patterns:
        match = re.search(pattern, text)
        if not match:
            add(results, f"contracts.{kind}", "FAIL", f"missing {kind} IDs line in docs/CONTRACTS.md", str(contracts))
            continue
        actual = [token.strip() for token in match.group(1).split(",") if token.strip()]
        compare_exact(results, f"contracts.{kind}", actual, EXPECTED[kind], str(contracts))


def run(root: Path) -> dict:
    results: list[dict] = []
    catalog_path = root / "src/shared/Catalog.lua"
    config_path = root / "src/server/Integration/Config.lua"
    if not catalog_path.exists() or not config_path.exists():
        missing = [str(path) for path in (catalog_path, config_path) if not path.exists()]
        add(results, "snapshot.shape", "FAIL", "missing required file(s): " + ", ".join(missing))
        return {"root": str(root), "status": "FAIL", "results": results}
    catalog = parse_catalog(catalog_path, results)
    parse_config(config_path, catalog, results)
    parse_contracts_doc(root, results)
    parse_cross_snapshot_lists(root, catalog, results)
    parse_npc_refs(root, catalog, results)
    failures = [result for result in results if result["status"] == "FAIL"]
    return {"root": str(root), "status": "FAIL" if failures else "PASS", "results": results}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "root",
        nargs="?",
        default=Path(__file__).resolve().parents[2],
        type=Path,
        help="snapshot root containing src/ (defaults to repository root)",
    )
    parser.add_argument("--json", action="store_true", help="emit machine-readable JSON")
    args = parser.parse_args()
    report = run(args.root.resolve())
    if args.json:
        print(json.dumps(report, indent=2, sort_keys=False))
    else:
        print(f"{report['status']}: {report['root']}")
        for result in report["results"]:
            location = f" [{result['file']}]" if result["file"] else ""
            print(f"{result['status']:4} {result['check']}: {result['detail']}{location}")
    return 1 if report["status"] == "FAIL" else 0


if __name__ == "__main__":
    raise SystemExit(main())
