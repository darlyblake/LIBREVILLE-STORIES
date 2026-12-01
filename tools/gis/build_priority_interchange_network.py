#!/usr/bin/env python3
"""Extract and classify road-network fragments around priority Libreville interchanges.

This is a GIS review aid, not an automatic interchange reconstruction. OSM bridge/layer
tags provide level hints; missing tags do not prove that a crossing is at grade.
"""
from __future__ import annotations

import json
import math
from collections import defaultdict
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
SOURCE_CANDIDATES = [
    ROOT / "data/osm/extended/roads.geojson",
    ROOT / "data/osm/roads.geojson",
]
OUTPUT = ROOT / "data/analysis/carrefours_jouables/flux_niveaux_prioritaires.geojson"
REPORT = ROOT / "data/analysis/carrefours_jouables/flux_niveaux_prioritaires_report.json"

# Radius in metres; all sites lie inside the validated project perimeter.
SITES = {
    "PK5": {"lat": 0.4079, "lon": 9.4691, "radius_m": 360,
            "bridge_osm_ids": ["way/95678532", "way/514572570", "way/1435847292"],
            "note": "Pont supérieur identifié. Les branches et mouvements vers PK6 restent à vérifier."},
    "Awendje": {"lat": 0.3864, "lon": 9.4747, "radius_m": 300,
                "bridge_osm_ids": ["way/171214591", "way/1435825401"],
                "note": "Séparer le pont du rond-point de surface."},
    "IAI": {"lat": 0.3709, "lon": 9.4761, "radius_m": 440,
            "bridge_osm_ids": ["way/170924097", "way/170924101"],
            "note": "Deux sens du passage supérieur ; relever séparément les circulations basses."},
    "Charbonnages": {"lat": 0.4365, "lon": 9.4409, "radius_m": 300,
                     "bridge_osm_ids": ["way/1443840888", "way/1443840889", "way/1443840890"],
                     "note": "Passage supérieur principal et voies sous ouvrage à distinguer."},
    "Nzeng-Ayong": {"lat": 0.4212, "lon": 9.4658, "radius_m": 360,
                    "bridge_osm_ids": ["way/169184393", "way/169184394"],
                    "identity_status": "CONFIRMED_SITE_REFERENCE",
                    "note": "Pont principal, voies de desserte et raccordements à cartographier séparément."},
    "Cite-de-la-Caisse": {"lat": 0.41447, "lon": 9.46781, "radius_m": 300,
                         "bridge_osm_ids": ["way/1395147722"],
                         "identity_status": "OSM_NAME_CONFIRMED_VISUAL_REVIEW_PENDING",
                         "note": "L’emprise OSM porte le nom Pont de la Caisse ; confirmer visuellement les voies basses et les raccordements avant de figer les trajectoires."},
    "Cite-de-la-Democratie": {"lat": 0.4255, "lon": 9.4560, "radius_m": 330,
                              "bridge_osm_ids": ["way/448337123", "way/448836549"],
                              "identity_status": "SITE_REFERENCE_TO_VERIFY",
                              "note": "Secteur de l'échangeur de la Démocratie ; séparer les voies sur ouvrage et sous ouvrage après vérification visuelle."},
}

def positions(value: Any):
    if isinstance(value, list) and len(value) >= 2 and isinstance(value[0], (int, float)) and isinstance(value[1], (int, float)):
        yield value
    elif isinstance(value, list):
        for child in value:
            yield from positions(child)

def metres(lon1: float, lat1: float, lon2: float, lat2: float) -> float:
    mean_lat = math.radians((lat1 + lat2) / 2)
    dx = (lon2 - lon1) * 111320 * math.cos(mean_lat)
    dy = (lat2 - lat1) * 110540
    return math.hypot(dx, dy)

def osm_id(feature: dict[str, Any]) -> str:
    if feature.get("id"):
        return str(feature["id"])
    props = feature.get("properties") or {}
    return f'{props.get("type", props.get("osm_type", "way"))}/{props.get("id", props.get("osm_id", "unknown"))}'

def classify(props: dict[str, Any]) -> tuple[str, str]:
    bridge = str(props.get("bridge", "")).lower()
    tunnel = str(props.get("tunnel", "")).lower()
    try:
        layer = int(props.get("layer", 0))
    except (TypeError, ValueError):
        layer = 0
    if tunnel not in ("", "no", "false") or layer < 0:
        return "LOWER_OR_TUNNEL", "OSM_TAGGED"
    if bridge not in ("", "no", "false") or layer > 0:
        return "UPPER_OR_BRIDGE", "OSM_TAGGED"
    return "GROUND_OR_UNSPECIFIED", "LEVEL_NOT_PROVEN"

def main() -> None:
    source_path = next((p for p in SOURCE_CANDIDATES if p.exists()), None)
    if source_path is None:
        raise FileNotFoundError("Aucun fichier roads.geojson trouvé dans data/osm/ ou data/osm/extended/.")
    source = json.loads(source_path.read_text(encoding="utf-8"))
    all_features = source.get("features", [])
    output_features: list[dict[str, Any]] = []
    site_reports: dict[str, Any] = {}

    for site, config in SITES.items():
        selected = []
        for feature in all_features:
            geometry = feature.get("geometry") or {}
            coords = list(positions(geometry.get("coordinates", [])))
            if not coords:
                continue
            if not any(metres(config["lon"], config["lat"], p[0], p[1]) <= config["radius_m"] for p in coords):
                continue
            props = dict(feature.get("properties") or {})
            level, confidence = classify(props)
            feature_id = osm_id(feature)
            props.update({
                "review_site": site,
                "network_level_hint": level,
                "network_level_confidence": confidence,
                "network_source_id": feature_id,
                "network_review_required": True,
            })
            selected.append({
                "type": "Feature",
                "id": f'{site}:{feature_id}',
                "properties": props,
                "geometry": geometry,
            })

        # Build a conservative endpoint graph. Endpoints are only joined when they
        # are within 8 m AND have the same level hint. Intersections in the middle
        # of a line and untagged grade-separated crossings are deliberately not guessed.
        endpoints = []
        for feature in selected:
            line = feature["geometry"]
            if line.get("type") != "LineString":
                continue
            coords = line.get("coordinates") or []
            if len(coords) < 2:
                continue
            level = feature["properties"]["network_level_hint"]
            for end_index, coord in ((0, coords[0]), (1, coords[-1])):
                endpoints.append((feature["id"], end_index, coord, level))

        clusters: list[dict[str, Any]] = []
        for feature_id, end_index, coord, level in endpoints:
            match = None
            for cluster in clusters:
                if cluster["level"] == level and metres(
                    coord[0], coord[1], cluster["lon"], cluster["lat"]
                ) <= 8:
                    match = cluster
                    break
            if match is None:
                match = {"node_id": f"{site}-N{len(clusters)+1:04d}",
                         "lon": coord[0], "lat": coord[1], "level": level, "ends": []}
                clusters.append(match)
            match["ends"].append({"feature_id": feature_id, "endpoint": end_index})

        for cluster in clusters:
            output_features.append({
                "type": "Feature",
                "id": cluster["node_id"],
                "properties": {
                    "review_site": site,
                    "feature_type": "road_endpoint_cluster",
                    "network_level_hint": cluster["level"],
                    "degree": len(cluster["ends"]),
                    "connected_road_features": [e["feature_id"] for e in cluster["ends"]],
                    "connection_rule": "endpoint_snap_same_level_8m_only",
                    "review_required": True,
                },
                "geometry": {"type": "Point", "coordinates": [cluster["lon"], cluster["lat"]]},
            })
        output_features.extend(selected)
        site_reports[site] = {
            "radius_m": config["radius_m"],
            "road_feature_count": len(selected),
            "endpoint_cluster_count": len(clusters),
            "upper_or_bridge_count": sum(f["properties"]["network_level_hint"] == "UPPER_OR_BRIDGE" for f in selected),
            "lower_or_tunnel_count": sum(f["properties"]["network_level_hint"] == "LOWER_OR_TUNNEL" for f in selected),
            "ground_or_unspecified_count": sum(f["properties"]["network_level_hint"] == "GROUND_OR_UNSPECIFIED" for f in selected),
            "known_bridge_ids": config["bridge_osm_ids"],
            "site_identity_status": config.get("identity_status", "CONFIRMED_SITE_REFERENCE"),
            "note": config["note"],
            "limitations": [
                "Un tag layer=0 ou absent ne prouve pas qu'une route est au niveau du sol.",
                "Le graphe relie seulement les extrémités de lignes proches et de même niveau.",
                "Les connexions au milieu d'un tronçon, bretelles manquantes et sens de circulation doivent être vérifiés.",
            ],
        }

    collection = {
        "type": "FeatureCollection",
        "name": "libreville_stories_priority_interchange_level_network_review",
        "metadata": {
            "source": str(source_path.relative_to(ROOT)),
            "license": "OpenStreetMap contributors — ODbL-1.0",
            "purpose": "Fragments routiers et grappes de connexions par niveau pour contrôle QGIS.",
            "sites": list(SITES),
            "warning": "Couche de diagnostic, pas un graphe de navigation validé ni une géométrie 3D.",
        },
        "features": output_features,
    }
    OUTPUT.write_text(json.dumps(collection, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    REPORT.write_text(json.dumps({
        "source": str(source_path.relative_to(ROOT)),
        "site_reports": site_reports,
        "total_features_in_output": len(output_features),
    }, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(site_reports, ensure_ascii=False, indent=2))
    print(f"GeoJSON : {OUTPUT.relative_to(ROOT)}")
    print(f"Rapport : {REPORT.relative_to(ROOT)}")

if __name__ == "__main__":
    main()
