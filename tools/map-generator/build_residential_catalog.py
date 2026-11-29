#!/usr/bin/env python3
"""Construit un catalogue de bâtiments résidentiels candidats depuis OSM.

Les centroïdes servent à l'indexation spatiale uniquement : ils ne sont pas
présentés comme des entrées de logement ni comme des adresses vérifiées.
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path
from typing import Any

from shapely.geometry import shape

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "data" / "osm" / "extended" / "buildings.geojson"
DEFAULT_OUTPUT = ROOT / "data" / "simulation" / "residential_building_catalog.json"
WEST, SOUTH, EAST, NORTH = 9.370, 0.300, 9.550, 0.500

RESIDENTIAL_BUILDING_TYPES = {
    "house", "residential", "apartments", "detached", "semidetached_house",
    "terrace", "bungalow", "dormitory", "houseboat", "static_caravan",
    "cabin", "ger", "yes"
}
NON_RESIDENTIAL_USES = {
    "commercial", "industrial", "retail", "office", "warehouse",
    "education", "school", "hospitality", "religious", "civic",
    "military", "agriculture"
}


def classify(properties: dict[str, Any]) -> str | None:
    building = str(properties.get("building", "")).strip().lower()
    building_use = str(properties.get("building:use", "")).strip().lower()
    if building_use in NON_RESIDENTIAL_USES:
        return None
    if building_use == "residential":
        return "residential_use"
    if building in RESIDENTIAL_BUILDING_TYPES and building != "yes":
        return building
    # OSM building=yes seul ne prouve pas qu'il s'agit d'un logement.
    return None


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()

    if not SOURCE.is_file():
        raise SystemExit(f"Couche bâtiments absente : {SOURCE}")
    collection = json.loads(SOURCE.read_text(encoding="utf-8"))
    if collection.get("type") != "FeatureCollection":
        raise SystemExit("La couche bâtiments n'est pas une FeatureCollection.")

    candidates: list[dict[str, Any]] = []
    rejected_geometry = 0
    rejected_bounds = 0
    rejected_missing_id = 0
    seen_ids: set[str] = set()
    for feature in collection.get("features", []):
        properties = feature.get("properties") or {}
        residential_type = classify(properties)
        if residential_type is None:
            continue
        raw_geometry = feature.get("geometry")
        if not raw_geometry:
            rejected_geometry += 1
            continue
        try:
            geometry = shape(raw_geometry)
        except Exception:
            rejected_geometry += 1
            continue
        if geometry.is_empty or not geometry.is_valid or geometry.geom_type not in {"Polygon", "MultiPolygon"}:
            rejected_geometry += 1
            continue
        centroid = geometry.representative_point()
        lon, lat = float(centroid.x), float(centroid.y)
        if not (WEST <= lon <= EAST and SOUTH <= lat <= NORTH):
            rejected_bounds += 1
            continue

        osm_id = str(feature.get("id", ""))
        if not osm_id:
            osm_id = str(properties.get("@id", ""))
        if not osm_id or osm_id in seen_ids:
            rejected_missing_id += 1
            continue
        seen_ids.add(osm_id)
        area_m2 = float(geometry.area) * 111320.0 * 111320.0 * math.cos(math.radians(lat))
        if not math.isfinite(area_m2) or area_m2 <= 0.0:
            rejected_geometry += 1
            continue
        candidates.append({
            "id": osm_id,
            "source": "OpenStreetMap",
            "building_type": residential_type,
            "longitude": round(lon, 7),
            "latitude": round(lat, 7),
            "footprint_area_m2_approx": round(area_m2, 1),
            "building_levels": properties.get("building:levels"),
            "building_material": properties.get("building:material"),
            "roof_material": properties.get("roof:material"),
            "district": None,
            "household_id": None,
            "entrance_verified": False,
            "address_verified": False,
        })

    candidates.sort(key=lambda item: item["id"])
    output = {
        "schema_version": 1,
        "source": "OpenStreetMap contributors",
        "license": "ODbL 1.0",
        "attribution": "© OpenStreetMap contributors",
        "bounds": {"west": WEST, "south": SOUTH, "east": EAST, "north": NORTH},
        "classification_note": "Candidats résidentiels OSM uniquement; building=yes générique exclu. Centroïdes indicatifs, aucune entrée/adresse/quartier n'est inféré.",
        "statistics": {
            "source_features": len(collection.get("features", [])),
            "residential_candidates": len(candidates),
            "rejected_geometry": rejected_geometry,
            "rejected_out_of_bounds": rejected_bounds,
            "rejected_missing_or_duplicate_id": rejected_missing_id,
        },
        "buildings": candidates,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(
        f"Catalogue résidentiel : {len(candidates)} candidats | "
        f"géométries rejetées={rejected_geometry} | hors emprise={rejected_bounds} | "
        f"IDs absents/dupliqués={rejected_missing_id}"
    )
    print(f"Sortie : {args.output}")


if __name__ == "__main__":
    main()
