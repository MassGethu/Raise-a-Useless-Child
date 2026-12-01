#!/usr/bin/env python3
"""Read-only static mobile UI and touch-target audit for Raise a Useless Child.

Inspects src/client/Main.client.lua and src/client/UI/*.lua without running
Roblox Studio. Reports PASS/FAIL for touch target scaling (>=44px), safe-area
configuration, portrait/landscape handlers, and known UI regression fixes.
"""
import argparse
import json
import sys
from pathlib import Path


CONTROLS = [
    ("Shop action", "Controls", (420, 150), (260, 88)),
    ("Sabotage action", "Controls", (500, 150), (300, 88)),
    ("Shop close", "Shop", (64, 64), (64, 64)),
    ("Shop tabs", "Shop", (160, 60), (160, 60)),
    ("Shop purchase", "Shop", (260, 56), (260, 56)),
    ("Sabotage close", "Targeting", (56, 56), (56, 56)),
    ("Sabotage target row", "Targeting", (440, 72), (440, 72)),
    ("Sabotage trick chip", "Targeting", (141, 64), (141, 64)),
    ("Sabotage confirm", "Targeting", (580, 72), (440, 72)),
    ("Competition close", "CompetitionPanel", (200, 56), (200, 56)),
]

VIEWPORTS = [(393, 852), (320, 568), (844, 390)]


def audit(project_root: Path) -> dict:
    ui_dir = project_root / "src" / "client" / "UI"
    main_path = project_root / "src" / "client" / "Main.client.lua"
    if not ui_dir.is_dir() or not main_path.is_file():
        return {
            "status": "UNAVAILABLE",
            "reason": "Client UI sources not present in project_root",
            "pass_count": 0,
            "fail_count": 0,
            "checks": [],
            "touch_targets": [],
        }

    modules = {p.stem: p.read_text(encoding="utf8") for p in sorted(ui_dir.glob("*.lua"))}
    main_src = main_path.read_text(encoding="utf8")
    checks = []

    def add_check(name: str, ok: bool, expected: str, actual: str) -> None:
        checks.append(
            {
                "name": name,
                "status": "PASS" if ok else "FAIL",
                "expected": expected,
                "actual": actual,
            }
        )

    util_src = modules.get("Util", "")
    notices_src = modules.get("Notices", "")
    shop_src = modules.get("Shop", "")
    targeting_src = modules.get("Targeting", "")

    add_check(
        "Util.button Parent fix",
        "button.Parent = propsTable.Parent" in util_src,
        "parent assigned before return",
        "present" if "button.Parent = propsTable.Parent" in util_src else "missing",
    )
    add_check(
        "Notices feedFrame fix",
        "self.feedFrame = Util.create" in notices_src and "self.feed =" not in notices_src,
        "feed method not shadowed",
        "self.feedFrame without self.feed shadowing"
        if ("self.feedFrame = Util.create" in notices_src and "self.feed =" not in notices_src)
        else "shadowing or missing feedFrame",
    )
    add_check(
        "Safe-area configuration",
        "screen.IgnoreGuiInset = false" in main_src and "Enum.ScreenInsets.DeviceSafeInsets" in main_src,
        "inset-aware ScreenGui",
        "IgnoreGuiInset=false and DeviceSafeInsets present (runtime pcall unverified)"
        if ("screen.IgnoreGuiInset = false" in main_src and "Enum.ScreenInsets.DeviceSafeInsets" in main_src)
        else "missing safe-area settings",
    )
    add_check(
        "Viewport listener",
        'GetPropertyChangedSignal("ViewportSize"):Connect(resize)' in main_src,
        "respond to ViewportSize changes",
        "connected" if 'GetPropertyChangedSignal("ViewportSize"):Connect(resize)' in main_src else "missing",
    )
    portrait_owners = ["Controls", "Shop", "Targeting", "Hud", "Notices", "CompetitionPanel"]
    portrait_ok = all(f"function {name}:setPortrait" in modules.get(name, "") for name in portrait_owners)
    add_check(
        "All six visual owners have portrait variants",
        portrait_ok,
        "6 setPortrait handlers",
        f"{sum(f'function {n}:setPortrait' in modules.get(n, '') for n in portrait_owners)}/6 handlers",
    )
    add_check(
        "Shop scroll canvas",
        "AutomaticCanvasSize = Enum.AutomaticSize.Y" in shop_src,
        "vertical overflow scrollable",
        "present" if "AutomaticCanvasSize = Enum.AutomaticSize.Y" in shop_src else "missing",
    )
    add_check(
        "Sabotage scroll canvas",
        targeting_src.count("AutomaticCanvasSize = Enum.AutomaticSize.Y") == 2,
        "2 AutomaticCanvasSize.Y lists",
        f"{targeting_src.count('AutomaticCanvasSize = Enum.AutomaticSize.Y')} lists",
    )
    activated_ok = all(
        ".Activated:Connect" in modules.get(n, "") for n in ["Controls", "Shop", "Targeting", "CompetitionPanel"]
    )
    add_check(
        "Button touch-compatible event bindings",
        activated_ok,
        "Activated handlers on all 4 control modules",
        "present" if activated_ok else "missing",
    )
    add_check(
        "World touch selection",
        "Enum.UserInputType.Touch" in targeting_src,
        "touch input accepted",
        "Enum.UserInputType.Touch handled" if "Enum.UserInputType.Touch" in targeting_src else "missing",
    )
    add_check(
        "Competition prompt routing",
        'panel == "Competition"' in main_src and "competition:open()" in main_src,
        "ProximityPrompt opens competition panel",
        "present" if ('panel == "Competition"' in main_src and "competition:open()" in main_src) else "missing",
    )
    add_check(
        "Public countdown uses server clock",
        all("GetServerTimeNow()" in modules.get(n, "") for n in ["Hud", "CompetitionPanel"]),
        "Workspace:GetServerTimeNow in Hud and CompetitionPanel",
        "present"
        if all("GetServerTimeNow()" in modules.get(n, "") for n in ["Hud", "CompetitionPanel"])
        else "missing",
    )
    modal_ok = (
        "hud:setVisible(not panelOpen)" in main_src
        and "controls:setBarVisible(not panelOpen)" in main_src
        and "notices:setAmbient(not panelOpen)" in main_src
    )
    add_check(
        "Modal chrome visibility",
        modal_ok,
        "modal hides HUD, bar, and ambient notices",
        "present" if modal_ok else "missing",
    )

    rows = []
    for w, h in VIEWPORTS:
        scale = max(0.28, min(1.6, min(w / 1280.0, h / 720.0)))
        portrait = w < h or w < 700
        for name, mod, ps, ls in CONTROLS:
            x, y = ps if portrait else ls
            declared = f"UDim2.fromOffset({x}, {y})" in modules.get(mod, "")
            rw, rh = x * scale, y * scale
            rows.append(
                {
                    "viewport": f"{w}x{h}",
                    "scale": scale,
                    "portrait": portrait,
                    "control": name,
                    "source": f"{mod}.lua",
                    "declared_in_source": declared,
                    "design_width": x,
                    "design_height": y,
                    "rendered_width": round(rw, 3),
                    "rendered_height": round(rh, 3),
                    "status": "PASS" if (declared and min(rw, rh) >= 44.0) else "FAIL",
                    "expected": "declared and both rendered dimensions >=44px",
                }
            )

    add_check(
        "320px viewport canvas fits width",
        1280.0 * 0.28 <= 320.0,
        "canvas <= 320px",
        f"{1280.0 * 0.28:.2f}px canvas ({(1280.0 * 0.28 - 320.0) / 2.0:.2f}px overflow per edge)",
    )

    pass_count = sum(c["status"] == "PASS" for c in checks + rows)
    fail_count = sum(c["status"] == "FAIL" for c in checks + rows)
    return {
        "status": "PASS" if fail_count == 0 else "FAIL",
        "method": "STATIC SOURCE + calculated UIScale only; no Roblox Studio render/touch evidence",
        "module_count": len(modules),
        "modules": sorted(modules.keys()),
        "pass_count": pass_count,
        "fail_count": fail_count,
        "checks": checks,
        "touch_targets": rows,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path, help="Rojo project root containing src/client/UI")
    parser.add_argument("--json-out", type=Path, default=None, help="Optional JSON output file")
    args = parser.parse_args()
    result = audit(args.project)
    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(result, indent=2) + "\n", encoding="utf8")
    print(json.dumps(result, indent=2))
    return 0 if result["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
