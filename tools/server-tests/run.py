"""Exercise server modules in Luau CLI with local, in-memory adapters."""

import argparse
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parents[1] / "src"
MODULES = {
    "ConfigGame": "server/Integration/Config",
    "Transport": "server/Integration/Transport",
    "Catalog": "server/Economy/Catalog",
    "ConfigEconomy": "server/Economy/Config",
    "Schema": "server/Economy/Schema",
    "Store": "server/Economy/Store",
    "EconomyService": "server/EconomyService",
    "Runtime": "server/Multiplayer/Runtime",
    "Config": "server/Multiplayer/Config",
    "OutcomeResolver": "server/Multiplayer/OutcomeResolver",
    "SharedCatalog": "shared/Catalog",
}


def adapt(name: str, source: str) -> str:
    """Map Studio imports to adjacent CLI modules in the temporary directory."""
    source = re.sub(r'require\(script\.Parent\.(\w+)\)', r'require("./\1")', source)
    source = re.sub(r'require\(Economy\.(\w+)\)', r'require("./\1")', source)
    if name == "ConfigGame":
        source = source.replace('game:GetService("RunService"):IsStudio()', "true")
    if name == "EconomyService":
        # Inject catalog, placeId, and Studio mode in check.lua. Background loops
        # are disabled. Final-save tasks run synchronously and income is stepped.
        start = source.index("local ReplicatedStorage =")
        end = source.index("local Config =")
        source = source[:start] + "local task = {spawn = function(fn) fn() end}\n" + source[end:]
        source = source.replace('require("./Config")', 'require("./ConfigEconomy")')
        source = source.replace("return Service\n", "Service.tick = incomeTick\nreturn Service\n")
    return source


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--luau", default="luau", help="Luau CLI executable on PATH or by file path")
    args = parser.parse_args()
    executable = shutil.which(args.luau)
    if not executable:
        parser.error("Luau CLI missing. Provide its path with --luau.")
    with tempfile.TemporaryDirectory(prefix="town-server-") as temp:
        directory = Path(temp)
        for name, relative in MODULES.items():
            source = (SOURCE / (relative + ".lua")).read_text(encoding="utf-8")
            (directory / (name + ".lua")).write_text(adapt(name, source), encoding="utf-8")
        for script in ("check.lua", "store-check.lua"):
            shutil.copyfile(HERE / script, directory / script)
            subprocess.run([str(Path(executable).resolve()), script], cwd=directory, check=True)


if __name__ == "__main__":
    main()
