#!/usr/bin/env python3
"""Inspect Ara 3D GLB exports and prepare a small review bundle.

This tool checks GLB 2.0 containers and structural metadata only. It does not
claim visual quality, correct proportions, foot contact, or animation retargeting.
"""
from __future__ import annotations

import argparse
import json
import re
import shutil
import struct
from pathlib import Path
from typing import Any

ANIMATION_GROUPS = {
    "idle": ("idle", "stand", "breath"),
    "walk": ("walk", "walking"),
    "run": ("run", "sprint", "jog"),
}


def read_glb(path: Path) -> dict[str, Any]:
    size = path.stat().st_size
    with path.open("rb") as stream:
        header = stream.read(12)
        if len(header) != 12:
            raise ValueError("header GLB tronqué")
        magic, version, declared_length = struct.unpack("<4sII", header)
        if magic != b"glTF" or version != 2:
            raise ValueError("signature/version GLB 2.0 invalide")
        if declared_length != size:
            raise ValueError(f"taille incohérente: header={declared_length}, fichier={size}")
        document = None
        consumed = 12
        while consumed + 8 <= size:
            chunk_header = stream.read(8)
            if len(chunk_header) != 8:
                break
            chunk_length, chunk_type = struct.unpack("<II", chunk_header)
            chunk = stream.read(chunk_length)
            if len(chunk) != chunk_length:
                raise ValueError("chunk GLB tronqué")
            consumed += 8 + chunk_length
            if chunk_type == 0x4E4F534A:
                document = json.loads(chunk.decode("utf-8").rstrip(" \t\r\n\0"))
                break
        if document is None:
            raise ValueError("chunk JSON absent")
    animations = [
        str(item.get("name", f"animation_{index}"))
        for index, item in enumerate(document.get("animations", []))
    ]
    normalized = [re.sub(r"[^a-z0-9]+", "_", name.lower()) for name in animations]
    groups = {
        group: any(any(alias in name for alias in aliases) for name in normalized)
        for group, aliases in ANIMATION_GROUPS.items()
    }
    return {
        "size_bytes": size,
        "mesh_count": len(document.get("meshes", [])),
        "node_count": len(document.get("nodes", [])),
        "skin_count": len(document.get("skins", [])),
        "has_skeleton": bool(document.get("skins")),
        "animation_count": len(animations),
        "animations": animations,
        "animation_groups": groups,
        "complete_locomotion": all(groups.values()),
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--limit", type=int, default=10)
    parser.add_argument("--max-size-mb", type=int, default=90)
    args = parser.parse_args()

    root = args.root.resolve()
    output = args.output.resolve()
    if not root.is_dir():
        raise SystemExit(f"Dossier source introuvable: {root}")
    glbs = sorted(root.rglob("*.glb"))
    preset_files = [p for p in glbs if "presets" in {part.lower() for part in p.parts}]
    if preset_files:
        glbs = preset_files

    records: list[dict[str, Any]] = []
    for path in glbs:
        relative = path.relative_to(root).as_posix()
        try:
            info = read_glb(path)
            info.update({"path": relative, "valid_glb": True})
        except Exception as exc:  # report malformed exports instead of aborting the whole scan
            info = {"path": relative, "valid_glb": False, "error": str(exc), "size_bytes": path.stat().st_size}
        records.append(info)

    max_bytes = args.max_size_mb * 1024 * 1024
    structurally_usable = [
        item for item in records
        if item.get("valid_glb")
        and item.get("has_skeleton")
        and item.get("animation_count", 0) > 0
        and item.get("size_bytes", max_bytes + 1) <= max_bytes
    ]
    structurally_usable.sort(
        key=lambda item: (not item.get("complete_locomotion", False), item["size_bytes"], item["path"])
    )
    selected = structurally_usable[: max(0, args.limit)]

    review_dir = output / "review_models"
    review_dir.mkdir(parents=True, exist_ok=True)
    for index, item in enumerate(selected, start=1):
        source = root / item["path"]
        safe_name = re.sub(r"[^A-Za-z0-9._-]+", "_", source.name)
        destination = review_dir / f"{index:02d}_{safe_name}"
        shutil.copy2(source, destination)
        item["review_copy"] = destination.name

    report = {
        "source_directory": str(root),
        "scope": "presets only" if preset_files else "all GLB files (no presets directory found)",
        "total_glb_files": len(glbs),
        "valid_glb_files": sum(bool(item.get("valid_glb")) for item in records),
        "structurally_usable_under_size_limit": len(structurally_usable),
        "selected_for_visual_review": len(selected),
        "max_size_mb": args.max_size_mb,
        "selection_rule": "valid GLB 2.0, skeleton, at least one animation, size limit; complete idle/walk/run clips ranked first",
        "visual_validation": "NOT PERFORMED: inspect each model in Godot/Blender before assigning it to a resident",
        "models": records,
        "selected": selected,
    }
    output.mkdir(parents=True, exist_ok=True)
    (output / "ara3d-inspection-report.json").write_text(
        json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(
        f"Ara 3D: {len(glbs)} GLB examinés, "
        f"{len(structurally_usable)} candidats structurels, {len(selected)} copiés pour revue."
    )
    print("Aucune validation visuelle ou démographique n'est déduite automatiquement.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
