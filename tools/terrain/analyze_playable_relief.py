#!/usr/bin/env python3
"""Inventaire altimétrique des 72 secteurs de gameplay, strictement découpé aux polygones.

Source: DEM SRTM1 étendu existant (float32 little-endian, EPSG:4326).
Les pentes sont calculées par différences centrales sur une grille ~30 m.
Ce rapport décrit le MNT disponible; il ne prétend pas détecter les talwegs étroits
ni remplacer un levé topographique de terrain.
"""
from __future__ import annotations
import csv, json
from pathlib import Path
import numpy as np
import rasterio
from rasterio.features import geometry_mask
from rasterio.transform import from_bounds

ROOT = Path(__file__).resolve().parents[2]
META = ROOT / "data/terrain/libreville_dem_extended.json"
GRID = ROOT / "data/terrain/libreville_dem_extended_f32.bin"
POLYGONS = ROOT / "data/osm/neighbourhoods.geojson"
OUT = ROOT / "data/analysis/relief_jouable"
NODATA = -9999.0

def prop_name(props, fallback):
    for key in ("name", "name_fr", "locality", "quartier", "osm_name", "ref"):
        value = props.get(key)
        if value:
            return str(value)
    return fallback

def main():
    meta = json.loads(META.read_text(encoding="utf-8"))
    fc = json.loads(POLYGONS.read_text(encoding="utf-8"))
    south, west, north, east = meta["actual_bbox_south_west_north_east"]
    rows, cols = int(meta["rows"]), int(meta["columns"])
    raw = np.fromfile(GRID, dtype="<f4")
    if raw.size != rows * cols:
        raise SystemExit(f"DEM invalide: {raw.size} valeurs, {rows*cols} attendues")
    dem = raw.reshape(rows, cols).astype("float32", copy=False)
    valid = np.isfinite(dem) & (dem > -1000.0)
    transform = from_bounds(west, south, east, north, cols, rows)
    # Pas de remplissage artificiel des vides: les pixels invalides restent exclus.
    safe = np.where(valid, dem, np.nan)
    # Approximation de pente en degrés sur la grille géographique locale.
    lat0 = float(meta.get("center_lat", (south+north)/2))
    dy = (north-south) * 111320.0 / rows
    dx = (east-west) * 111320.0 * np.cos(np.deg2rad(lat0)) / cols
    gy, gx = np.gradient(np.nan_to_num(safe, nan=0.0), dy, dx)
    slope = np.degrees(np.arctan(np.hypot(gx, gy))).astype("float32")
    slope[~valid] = np.nan
    results = []
    for index, feature in enumerate(fc.get("features", []), start=1):
        geom = feature.get("geometry")
        if not geom:
            continue
        mask = geometry_mask([geom], out_shape=(rows, cols), transform=transform, invert=True, all_touched=False)
        use = mask & valid
        count = int(use.sum())
        props = feature.get("properties") or {}
        name = prop_name(props, f"secteur_{index:02d}")
        if not count:
            results.append({"id": index, "name": name, "valid_cells": 0, "status": "hors_dem"})
            continue
        elev = dem[use].astype("float64")
        slp = slope[use].astype("float64")
        q = np.percentile(elev, [0, 10, 25, 50, 75, 90, 95, 100])
        sq = np.nanpercentile(slp, [50, 75, 90, 95, 100])
        # Coordonnées du pixel le plus élevé du secteur (centre de pixel).
        rr, cc = np.where(use)
        peak_local = int(np.argmax(dem[use]))
        pr, pc = int(rr[peak_local]), int(cc[peak_local])
        peak_lon = west + (pc + 0.5) * (east-west) / cols
        peak_lat = north - (pr + 0.5) * (north-south) / rows
        results.append({
            "id": index, "name": name, "osm_id": props.get("osm_id"),
            "valid_cells": count, "cell_spacing_m_approx": 30,
            "elevation_m": {k: round(float(v), 2) for k, v in zip(
                ("min", "p10", "p25", "median", "p75", "p90", "p95", "max"), q)},
            "slope_deg": {k: round(float(v), 2) for k, v in zip(
                ("median", "p75", "p90", "p95", "max"), sq)},
            "highest_cell_center_wgs84": {"lat": round(float(peak_lat), 7), "lon": round(float(peak_lon), 7)},
            "status": "calcule_srtm1"
        })
    OUT.mkdir(parents=True, exist_ok=True)
    report = {
        "title": "Inventaire du relief dans les secteurs jouables de Libreville",
        "source": "NASA/NGA SRTM1, grille existante du dépôt",
        "source_metadata": str(META.relative_to(ROOT)),
        "clip_source": str(POLYGONS.relative_to(ROOT)),
        "clip_feature_count": len(fc.get("features", [])),
        "dem_grid": {"rows": rows, "columns": cols, "spacing_m_approx": meta.get("spacing_m"),
                     "bounds_south_west_north_east": [south, west, north, east]},
        "method": "Statistiques calculées uniquement sur les centres de pixels situés dans chaque polygone (all_touched=false). Pente dérivée du DEM par gradient numérique.",
        "limitations": [
            "SRTM1 ~30 m: ne représente pas fidèlement les talus, fossés, petits ravins, murs, remblais et profils de chaussée.",
            "L'altitude maximale d'un secteur est le pixel le plus haut du DEM, pas nécessairement un sommet nommé.",
            "Les altitudes côtières et négatives doivent être interprétées avec prudence; le SRTM n'est pas une bathymétrie.",
            "Les polygones sont des limites de gameplay, non des limites administratives officielles."
        ],
        "sectors_with_dem": sum(x.get("valid_cells", 0) > 0 for x in results),
        "sectors_without_dem": sum(x.get("valid_cells", 0) == 0 for x in results),
        "sectors": results
    }
    (OUT / "relief_secteurs.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    with (OUT / "relief_secteurs.csv").open("w", newline="", encoding="utf-8-sig") as f:
        fields = ["id", "name", "osm_id", "valid_cells", "elev_min_m", "elev_p10_m", "elev_median_m",
                  "elev_p90_m", "elev_max_m", "slope_median_deg", "slope_p90_deg", "peak_lat", "peak_lon", "status"]
        writer = csv.DictWriter(f, fieldnames=fields); writer.writeheader()
        for x in results:
            e, s, p = x.get("elevation_m", {}), x.get("slope_deg", {}), x.get("highest_cell_center_wgs84", {})
            writer.writerow({"id":x["id"],"name":x["name"],"osm_id":x.get("osm_id"),"valid_cells":x.get("valid_cells",0),
                "elev_min_m":e.get("min"),"elev_p10_m":e.get("p10"),"elev_median_m":e.get("median"),
                "elev_p90_m":e.get("p90"),"elev_max_m":e.get("max"),"slope_median_deg":s.get("median"),
                "slope_p90_deg":s.get("p90"),"peak_lat":p.get("lat"),"peak_lon":p.get("lon"),"status":x["status"]})
    print(f"Relief: {len(results)} secteurs; {report['sectors_with_dem']} couverts; "
          f"{report['sectors_without_dem']} sans pixel DEM valide.")
    print(f"Rapports: {OUT / 'relief_secteurs.json'} et relief_secteurs.csv")

if __name__ == "__main__":
    main()
