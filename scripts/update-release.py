import base64
import json
import re
import sys
from pathlib import Path


def version_tuple(version):
    return tuple(map(int, version.split(".")))


def main():
    current = json.loads(Path("release.json").read_text())
    upstream = json.load(sys.stdin)
    tag = upstream["tag_name"]
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
        sys.exit(f"Unsupported release tag: {tag!r}")

    version = tag[1:]
    if version_tuple(version) <= version_tuple(current["version"]):
        print(json.dumps(current, indent=2))
        return

    assets = {asset["name"]: asset["digest"] for asset in upstream["assets"]}
    platforms = {}
    for system, platform in current["platforms"].items():
        name = f"laravel-cli-{platform['target']}.tar.xz"
        digest = assets.get(name)
        if not digest or not re.fullmatch(r"sha256:[0-9a-f]{64}", digest):
            sys.exit(f"Missing SHA-256 digest for {name} in {tag}")

        hash_sri = base64.b64encode(bytes.fromhex(digest.removeprefix("sha256:"))).decode("ascii")
        platforms[system] = {"target": platform["target"], "hash": f"sha256-{hash_sri}"}

    print(json.dumps({"version": version, "platforms": platforms}, indent=2))


if __name__ == "__main__":
    main()
