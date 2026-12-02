#!/usr/bin/env python3
"""Produit un hillshade et des courbes de niveau strictement limités aux 72 secteurs."""
from __future__ import annotations
import json, math
from pathlib import Path
import numpy as np
import rasterio
from rasterio.features import geometry_mask
from rasterio.transform import from_bounds
from PIL import Image
from shapely.geometry import shape, LineString, mapping
from shapely.ops import unary_union

ROOT = Path(__file__).resolve().parents[2]
META = ROOT / "data/terrain/libreville_dem_extended.json"
GRID = ROOT / "data/terrain/libreville_dem_extended_f32.bin"
POLYGONS = ROOT / "data/osm/neighbourhoods.geojson"
OUT = ROOT / "data/analysis/relief_jouable"
AZIMUTH = 315.0
ALTITUDE = 45.0
CONTOUR_INTERVAL_M = 5.0

def main():
    meta = json.loads(META.read_text(encoding="utf-8"))
    fc = json.loads(POLYGONS.read_text(encoding="utf-8"))
    if len(fc.get("features", [])) != 72:
        raise SystemExit("Masque de gameplay invalide : il faut exactement 72 polygones")
    south, west, north, east = meta["actual_bbox_south_west_north_east"]
    rows, cols = int(meta["rows"]), int(meta["columns"])
    dem = np.fromfile(GRID, dtype="<f4")
    if dem.size != rows * cols:
        raise SystemExit("Taille du DEM incohérente avec les métadonnées")
    dem = dem.reshape(rows, cols).astype(np.float32)
    valid = np.isfinite(dem) & (dem > -1000)
    transform = from_bounds(west, south, east, north, cols, rows)
    geometries = [f["geometry"] for f in fc["features"] if f.get("geometry")]
    mask = geometry_mask(geometries, out_shape=(rows, cols), transform=transform,
                         invert=True, all_touched=False) & valid
    if not mask.any():
        raise SystemExit("Aucun pixel DEM dans les 72 secteurs")
    lat0 = float(meta.get("center_lat", (south+north)/2))
    dy = (north-south) * 111320.0 / rows
    dx = (east-west) * 111320.0 * math.cos(math.radians(lat0)) / cols
    gy, gx = np.gradient(dem, dy, dx)
    slope = np.arctan(np.hypot(gx, gy))
    aspect = np.arctan2(-gx, gy)
    az = math.radians(360.0-AZIMUTH+90.0)
    zenith = math.radians(90.0-ALTITUDE)
    illumination = (np.cos(zenith)*np.cos(slope) +
                    np.sin(zenith)*np.sin(slope)*np.cos(az-aspect))
    shade = np.clip(illumination, 0, 1)
    # Normalisation légère pour rendre les formes lisibles sans exagérer les contrastes.
    gray = np.clip(48 + shade*190, 0, 255).astype(np.uint8)
    rgba = np.zeros((rows, cols, 4), dtype=np.uint8)
    rgba[...,0:3] = gray[...,None]
    rgba[...,3] = np.where(mask, 255, 0).astype(np.uint8)
    OUT.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgba, mode="RGBA").save(OUT / "hillshade_72_secteurs.png", optimize=True)

    # Variante GeoTIFF géoréférencée pour superposition directe dans QGIS.
    # Le PNG reste pratique pour l'aperçu, mais seul le GeoTIFF embarque ici
    # explicitement le CRS et l'affine géographique du DEM.
    from rasterio.crs import CRS
    from rasterio.enums import ColorInterp
    geotiff = OUT / "hillshade_72_secteurs.tif"
    with rasterio.open(
        geotiff, "w", driver="GTiff", width=cols, height=rows, count=4,
        dtype="uint8", crs=CRS.from_epsg(4326), transform=transform,
        compress="deflate", predictor=2, tiled=True,
        photometric="RGB", interleave="pixel"
    ) as dst:
        for band in range(4):
            dst.write(rgba[..., band], band + 1)
        dst.colorinterp = (
            ColorInterp.red, ColorInterp.green,
            ColorInterp.blue, ColorInterp.alpha
        )
        dst.update_tags(
            AREA_OR_POINT="Area",
            source="NASA/NGA SRTM1 ~30 m",
            mask="union exacte des 72 polygones de gameplay",
            crs_note="EPSG:4326"
        )

    # Les lignes sont extraites sur le raster puis intersectées avec l'union exacte du masque.
    from matplotlib.figure import Figure
    fig = Figure()
    ax = fig.subplots()
    levels = np.arange(math.ceil(float(np.nanmin(dem[mask]))/CONTOUR_INTERVAL_M)*CONTOUR_INTERVAL_M,
                       math.floor(float(np.nanmax(dem[mask]))/CONTOUR_INTERVAL_M)*CONTOUR_INTERVAL_M + 0.1,
                       CONTOUR_INTERVAL_M)
    cs = ax.contour(np.arange(cols), np.arange(rows), dem, levels=levels)
    union = unary_union([shape(g) for g in geometries])
    features = []
    for level, segments in zip(cs.levels, cs.allsegs):
        for segment in segments:
            if len(segment) < 2:
                continue
            coords = []
            for col, row in segment:
                lon = west + (float(col)+0.5)*(east-west)/cols
                lat = north - (float(row)+0.5)*(north-south)/rows
                coords.append((lon, lat))
            line = LineString(coords)
            clipped = line.intersection(union)
            if clipped.is_empty:
                continue
            parts = [clipped] if clipped.geom_type == "LineString" else (
                list(clipped.geoms) if clipped.geom_type == "MultiLineString" else [])
            for part in parts:
                if part.length <= 0:
                    continue
                features.append({"type":"Feature","properties":{"elevation_m":round(float(level),1)},
                                 "geometry":mapping(part)})
    (OUT / "courbes_niveau_5m.geojson").write_text(
        json.dumps({"type":"FeatureCollection","name":"courbes_niveau_5m_72_secteurs",
                    "features":features}, ensure_ascii=False, separators=(",",":"))+"\n",
        encoding="utf-8")
    print(f"Hillshade écrit; {len(features)} segments de courbes (intervalle {CONTOUR_INTERVAL_M:g} m), clipsés au périmètre des 72 secteurs.")

if __name__ == "__main__":
    main()
