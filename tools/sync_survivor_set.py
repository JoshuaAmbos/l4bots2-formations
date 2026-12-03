#!/usr/bin/env python3
"""Sync or toggle left4dead2_l4d2survivors in gameinfo.txt based on addonlist.txt."""

import argparse
import re
import sys
from pathlib import Path

L4D2_CANDIDATE_PATHS = (
    Path.home()
    / ".var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Left 4 Dead 2",
    Path.home() / ".local/share/Steam/steamapps/common/Left 4 Dead 2",
)

MOD_L4D2_SURVIVORS = "1319008172.vpk"
MOD_L4D1_SURVIVORS = "2634208272.vpk"
MOUNT_NAME = "left4dead2_l4d2survivors"

KV_PAIR_RE = re.compile(r'"([^"]+)"\s+"([^"]+)"')
MOUNT_LINE_RE = re.compile(
    r"^([ \t]*)(?://[ \t]*)?Game[ \t]+" + re.escape(MOUNT_NAME) + r"[ \t]*$"
)
UPDATE_LINE_RE = re.compile(r"^([ \t]*)Game[ \t]+update[ \t]*$")


def find_l4d2_root() -> Path:
    """Return the first L4D2 root directory containing left4dead2/gameinfo.txt."""
    for candidate in L4D2_CANDIDATE_PATHS:
        if (candidate / "left4dead2" / "gameinfo.txt").is_file():
            return candidate
    searched = "\n  - ".join(str(p) for p in L4D2_CANDIDATE_PATHS)
    raise FileNotFoundError(
        f"Could not find left4dead2/gameinfo.txt in:\n  - {searched}"
    )


def parse_addonlist(addonlist_path: Path) -> dict[str, str]:
    """Parse addonlist.txt KeyValues into normalized lowercase filename -> value."""
    statuses: dict[str, str] = {}
    if not addonlist_path.is_file():
        return statuses

    text = addonlist_path.read_text(encoding="utf-8", errors="replace")
    for raw_key, value in KV_PAIR_RE.findall(text):
        norm = raw_key.replace("\\", "/").strip().lower()
        if norm.startswith("workshop/"):
            norm = norm[len("workshop/") :]
        # Prefer enabled ("1") if duplicate bare/workshop keys exist
        if norm not in statuses or value.strip() == "1":
            statuses[norm] = value.strip()
    return statuses


def get_gameinfo_mount_state(gameinfo_text: str) -> str:
    """Return 'active', 'commented', or 'missing' for left4dead2_l4d2survivors."""
    for line in gameinfo_text.splitlines():
        stripped = line.strip()
        if re.match(r"^Game[ \t]+" + re.escape(MOUNT_NAME) + r"$", stripped):
            return "active"
        if re.match(r"^//[ \t]*Game[ \t]+" + re.escape(MOUNT_NAME) + r"$", stripped):
            return "commented"
    return "missing"


def update_gameinfo(gameinfo_path: Path, enable_l4d2: bool) -> tuple[str, bool]:
    """Update gameinfo.txt idempotently and return (new_state, changed)."""
    raw_bytes = gameinfo_path.read_bytes()
    newline = "\r\n" if b"\r\n" in raw_bytes else "\n"
    text = raw_bytes.decode("utf-8", errors="replace")

    bak_path = gameinfo_path.with_suffix(".txt.bak")
    if not bak_path.exists():
        bak_path.write_bytes(raw_bytes)

    lines = text.splitlines()
    new_lines: list[str] = []
    found_mount = False
    target_suffix = (
        f"Game\t\t\t\t{MOUNT_NAME}"
        if enable_l4d2
        else f"//Game\t\t\t\t{MOUNT_NAME}"
    )

    for line in lines:
        m = MOUNT_LINE_RE.match(line)
        if m:
            if not found_mount:
                indent = m.group(1)
                new_lines.append(f"{indent}{target_suffix}")
                found_mount = True
            # Skip any duplicate mount lines
            continue
        new_lines.append(line)

    if not found_mount:
        inserted = False
        final_lines: list[str] = []
        for line in new_lines:
            um = UPDATE_LINE_RE.match(line)
            if um and not inserted:
                final_lines.append(f"{um.group(1)}{target_suffix}")
                inserted = True
            final_lines.append(line)
        if not inserted:
            raise RuntimeError(
                "Could not find 'Game\t\t\t\tupdate' in gameinfo.txt SearchPaths."
            )
        new_lines = final_lines

    trailing = newline if text.endswith(("\n", "\r")) else ""
    new_text = newline.join(new_lines) + trailing
    changed = new_text != text
    if changed:
        gameinfo_path.write_bytes(new_text.encode("utf-8"))

    return ("active" if enable_l4d2 else "commented"), changed


def format_addon_status(statuses: dict[str, str], mod_vpk: str) -> str:
    """Format human-readable addonlist.txt state for a workshop VPK."""
    if mod_vpk not in statuses:
        return "missing"
    return "enabled (1)" if statuses[mod_vpk] == "1" else f"disabled ({statuses[mod_vpk]})"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Sync or toggle L4D1/L4D2 survivor cast mount in gameinfo.txt."
    )
    group = parser.add_mutually_exclusive_group()
    group.add_argument(
        "--auto",
        action="store_true",
        help="Sync gameinfo.txt to match left4dead2/addonlist.txt (default).",
    )
    group.add_argument(
        "--l4d2",
        action="store_true",
        help="Force left4dead2_l4d2survivors active in gameinfo.txt.",
    )
    group.add_argument(
        "--l4d1",
        action="store_true",
        help="Comment out left4dead2_l4d2survivors to restore vanilla L4D1 cast.",
    )
    group.add_argument(
        "--status",
        action="store_true",
        help="Print detected L4D2 path, addonlist.txt status, and gameinfo.txt state.",
    )
    args = parser.parse_args()

    l4d2_root = find_l4d2_root()
    gameinfo_path = l4d2_root / "left4dead2" / "gameinfo.txt"
    addonlist_path = l4d2_root / "left4dead2" / "addonlist.txt"

    statuses = parse_addonlist(addonlist_path)
    l4d2_mod_enabled = statuses.get(MOD_L4D2_SURVIVORS) == "1"

    if args.status:
        gi_text = gameinfo_path.read_text(encoding="utf-8", errors="replace")
        gi_state = get_gameinfo_mount_state(gi_text)
        print(f"L4D2 root: {l4d2_root}")
        print(f"addonlist.txt ({MOD_L4D2_SURVIVORS} - Spawn L4D2 Survivors): {format_addon_status(statuses, MOD_L4D2_SURVIVORS)}")
        print(f"addonlist.txt ({MOD_L4D1_SURVIVORS} - Spawn L4D1 Survivors): {format_addon_status(statuses, MOD_L4D1_SURVIVORS)}")
        print(f"gameinfo.txt ({MOUNT_NAME}): {gi_state}")
        return 0

    if args.l4d2:
        enable_l4d2 = True
        mode = "--l4d2"
    elif args.l4d1:
        enable_l4d2 = False
        mode = "--l4d1"
    else:
        enable_l4d2 = l4d2_mod_enabled
        mode = "--auto"

    new_state, changed = update_gameinfo(gameinfo_path, enable_l4d2)
    action = "updated" if changed else "unchanged"
    cast_label = "L4D2 cast" if enable_l4d2 else "vanilla L4D1 cast"
    print(f"[{mode}] {MOUNT_NAME} is {new_state} ({cast_label}, {action})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
