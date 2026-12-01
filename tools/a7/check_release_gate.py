#!/usr/bin/env python3
"""Integration-owned A7 release-gate checker.

Runs reproducible CLI checks on any Rojo project root (A-only or full composed):
1. Builds default.project.json via Rojo.
2. Verifies source-to-place XML mappings and fixture exclusion via verify_place.py.
3. Scans source and built place for unverified .glb/.gltf assets or park GLB imports.
4. Optionally runs static mobile UI audit when src/client/UI is present.
"""
import argparse
import json
import shutil
import subprocess
import sys
from pathlib import Path

from audit_mobile_ui import audit as audit_mobile
from verify_place import check as verify_place


def scan_glb_assets(project: Path, place: Path) -> dict:
    glb_files = [
        str(p.relative_to(project))
        for p in sorted(project.rglob("*"))
        if p.is_file() and p.suffix.lower() in {".glb", ".gltf"}
    ]
    source_refs = []
    src_root = project / "src"
    if src_root.is_dir():
        for p in sorted(src_root.rglob("*")):
            if p.is_file() and p.suffix in {".lua", ".luau"}:
                text = p.read_text(encoding="utf8", errors="ignore").lower()
                if ".glb" in text or ".gltf" in text:
                    source_refs.append(str(p.relative_to(project)))
    place_text = place.read_text(encoding="utf8", errors="ignore").lower()
    place_has_glb = ".glb" in place_text or ".gltf" in place_text
    ok = not glb_files and not source_refs and not place_has_glb
    return {
        "status": "PASS" if ok else "FAIL",
        "glb_files": glb_files,
        "source_refs": source_refs,
        "place_has_glb": place_has_glb,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path, help="Rojo project root")
    parser.add_argument(
        "--place-out",
        type=Path,
        default=None,
        help="Output .rbxlx path (defaults to <project>/build/RaiseAUselessChild.rbxlx)",
    )
    parser.add_argument("--json-out", type=Path, default=None, help="Optional JSON report path")
    args = parser.parse_args()

    project = args.project.resolve()
    place_out = (args.place_out or (project / "build" / "RaiseAUselessChild.rbxlx")).resolve()
    place_out.parent.mkdir(parents=True, exist_ok=True)

    rojo = shutil.which("rojo")
    if not rojo:
        print(json.dumps({"error": "rojo not found in PATH"}, indent=2))
        return 2

    rojo_ver = subprocess.run([rojo, "--version"], capture_output=True, text=True, check=False)
    build = subprocess.run(
        [rojo, "build", "default.project.json", "-o", str(place_out)],
        cwd=str(project),
        capture_output=True,
        text=True,
        check=False,
    )

    report = {
        "project": str(project),
        "place": str(place_out),
        "rojo_version": rojo_ver.stdout.strip() or rojo_ver.stderr.strip(),
        "rojo_build": {
            "status": "PASS" if build.returncode == 0 else "FAIL",
            "returncode": build.returncode,
            "stdout": build.stdout.strip(),
            "stderr": build.stderr.strip(),
        },
    }

    if build.returncode == 0:
        report["place_verification"] = verify_place(project, place_out)
        report["glb_exclusion"] = scan_glb_assets(project, place_out)
    else:
        report["place_verification"] = {"status": "SKIPPED"}
        report["glb_exclusion"] = {"status": "SKIPPED"}

    report["mobile_static_audit"] = audit_mobile(project)

    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(report, indent=2) + "\n", encoding="utf8")

    print(json.dumps(report, indent=2))

    pv = report.get("place_verification", {})
    glb = report.get("glb_exclusion", {})
    ok = (
        build.returncode == 0
        and pv.get("build_mapping") == "PASS"
        and pv.get("fixture_exclusion") == "PASS"
        and glb.get("status") == "PASS"
    )
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
