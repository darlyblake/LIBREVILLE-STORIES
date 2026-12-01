#!/usr/bin/env python3
"""Build a separate inventory of mapped bridges and grade-separated structures."""
from __future__ import annotations

import json
from pathlib import Path
from shapely.geometry import shape
from shapely.ops import unary_union

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "data/osm/extended/bridges.geojson"
ZONES = ROOT / "data/osm/neighbourhoods.geojson"
OUTPUT = ROOT / "data/analysis/carrefours_jouables/ouvrages_dedeniveles.geojson"


def iter_positions(value):
    if isinstance(value, list) and len(value) >= 2 and all(
        isinstance(item, (int, float)) for item in value[:2]
    ):
        yield value
    elif isinstance(value, list):
        for child in value:
            yield from iter_positions(child)


def main() -> None:
    source = json.loads(SOURCE.read_text(encoding="utf-8"))
    zones = json.loads(ZONES.read_text(encoding="utf-8"))
    playable = unary_union([
        shape(feature["geometry"])
        for feature in zones["features"]
        if feature.get("properties", {}).get("game_zone", True)
    ])

    features = []
    counts: dict[str, int] = {}
    for feature in source.get("features", []):
        geometry = feature.get("geometry") or {}
        coords = geometry.get("coordinates", [])
        # Screening rule aligned with the existing bridge inventory: retain an
        # OSM object if at least one mapped vertex is inside the playable union.
        # This intentionally does not clip geometries at the zone boundary.
        if not any(playable.covers(__import__("shapely").geometry.Point(pos[:2]))
                   for pos in iter_positions(coords)):
            continue

        props = dict(feature.get("properties") or {})
        if geometry.get("type") in {"Polygon", "MultiPolygon"}:
            asset_type = "bridge_footprint"
        elif props.get("highway"):
            asset_type = "bridge_road_segment"
        else:
            asset_type = "bridge_structure"
        props.update({
            "gameplay_asset_type": asset_type,
            "gameplay_status": "OSM_REFERENCE_NOT_3D_MODEL",
            "display_name": props.get("name") or props.get("bridge:name")
                            or props.get("man_made") or "Ouvrage sans nom OSM",
            "needs_visual_validation": True,
        })
        features.append({
            "type": "Feature",
            "id": feature.get("id") or f'{props.get("osm_type", "way")}/{props.get("osm_id", "unknown")}',
            "properties": props,
            "geometry": geometry,
        })
        counts[asset_type] = counts.get(asset_type, 0) + 1

    output = {
        "type": "FeatureCollection",
        "name": "libreville_stories_grade_separated_structures_playable_72_sectors",
        "metadata": {
            "source": "OpenStreetMap contributors",
            "license": "ODbL-1.0",
            "source_file": "data/osm/extended/bridges.geojson",
            "playable_boundary": "data/osm/neighbourhoods.geojson; game_zone != false",
            "filter": "At least one mapped geometry vertex lies inside the union of playable polygons; screening only, no geometry clipping.",
            "feature_count": len(features),
            "geometry_type_counts": counts,
            "warning": (
                "OSM geometries are reference lines/footprints, not complete 3D models. "
                "They do not provide full deck geometry, vertical profiles, piers, ramps "
                "or proof of current condition. Validate against imagery and QGIS."
            ),
        },
        "features": features,
    }
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Inventaire ouvrages dénivelés : {len(features)} objets — {counts}")


if __name__ == "__main__":
    main()
