#!/usr/bin/env python3
"""Package src/ into a Valve VPK v1 archive and install it to L4D2 addons/."""

import os
import struct
import zlib
from pathlib import Path

VPK_SIGNATURE = 0x55AA1234
VPK_VERSION = 1
VPK_ARCHIVE_EMBEDDED = 0x7FFF
VPK_TERMINATOR = 0xFFFF

REPO_ROOT = Path(__file__).resolve().parent
SRC_DIR = REPO_ROOT / "src"
DIST_VPK = REPO_ROOT / "dist" / "l4b2_finale_formations.vpk"
STEAM_ADDONS_VPK = (
    Path.home()
    / ".var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common"
    / "Left 4 Dead 2/left4dead2/addons/l4b2_finale_formations.vpk"
)


def collect_files(src_dir: Path):
    """Collect all files under src_dir grouped by extension -> dir -> filename."""
    grouped = {}
    packed_paths = []

    all_files = sorted(
        (p for p in src_dir.rglob("*") if p.is_file()),
        key=lambda p: p.relative_to(src_dir).as_posix(),
    )

    for path in all_files:
        rel = path.relative_to(src_dir)
        rel_posix = rel.as_posix()
        packed_paths.append(rel_posix)

        parent = rel.parent.as_posix()
        dir_key = " " if parent == "." else parent

        name = rel.name
        if "." in name:
            stem, ext = name.rsplit(".", 1)
        else:
            stem, ext = name, " "

        data = path.read_bytes()
        grouped.setdefault(ext, {}).setdefault(dir_key, []).append((stem, data))

    return grouped, packed_paths


def build_vpk_bytes(src_dir: Path):
    """Build a deterministic Valve VPK v1 archive from src_dir."""
    grouped, packed_paths = collect_files(src_dir)

    tree_parts = []
    data_parts = []
    current_offset = 0

    for ext in sorted(grouped.keys()):
        tree_parts.append(ext.encode("utf-8") + b"\x00")
        dirs = grouped[ext]

        for dir_key in sorted(dirs.keys()):
            tree_parts.append(dir_key.encode("utf-8") + b"\x00")
            entries = sorted(dirs[dir_key], key=lambda item: item[0])

            for stem, data in entries:
                crc = zlib.crc32(data) & 0xFFFFFFFF
                entry_len = len(data)
                tree_parts.append(stem.encode("utf-8") + b"\x00")
                tree_parts.append(
                    struct.pack(
                        "<IHHIIH",
                        crc,
                        0,
                        VPK_ARCHIVE_EMBEDDED,
                        current_offset,
                        entry_len,
                        VPK_TERMINATOR,
                    )
                )
                data_parts.append(data)
                current_offset += entry_len

            tree_parts.append(b"\x00")

        tree_parts.append(b"\x00")

    tree_parts.append(b"\x00")

    tree_bytes = b"".join(tree_parts)
    header_bytes = struct.pack("<III", VPK_SIGNATURE, VPK_VERSION, len(tree_bytes))
    archive_bytes = header_bytes + tree_bytes + b"".join(data_parts)
    return archive_bytes, packed_paths


def main():
    if not SRC_DIR.is_dir():
        raise SystemExit(f"Source directory not found: {SRC_DIR}")

    archive_bytes, packed_paths = build_vpk_bytes(SRC_DIR)

    targets = [DIST_VPK, STEAM_ADDONS_VPK]
    for target in targets:
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(archive_bytes)
        print(f"Wrote {len(archive_bytes)} bytes -> {target}")

    print(f"Packed {len(packed_paths)} files:")
    for rel_path in packed_paths:
        print(f"  - {rel_path}")


if __name__ == "__main__":
    main()
