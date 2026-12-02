#!/usr/bin/env python3
"""Construit un aperçu de contrôle : hillshade + 72 secteurs + routes + courbes."""
from __future__ import annotations
import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.collections import LineCollection
import rasterio
from rasterio.features import geometry_mask
from rasterio.plot import plotting_extent
from shapely.geometry import shape, box, Polygon, MultiPolygon, LineString, MultiLineString, GeometryCollection
from shapely.ops import unary_union

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / "data/osm"
RELIEF = ROOT / "data/analysis/relief_jouable"
OUT = RELIEF / "controle_superposition_72_secteurs.png"

def read_fc(path: Path):
    data = json.loads(path.read_text(encoding="utf-8"))
    if data.get("type") != "FeatureCollection":
        raise SystemExit(f"GeoJSON invalide : {path}")
    return data.get("features", [])

def polygon_parts(geom):
    if isinstance(geom, Polygon):
        yield geom
    elif isinstance(geom, MultiPolygon):
        yield from geom.geoms
    elif isinstance(geom, GeometryCollection):
        for item in geom.geoms:
            yield from polygon_parts(item)

def line_parts(geom):
    if isinstance(geom, (LineString,)):
        yield geom
    elif isinstance(geom, MultiLineString):
        yield from geom.geoms
    elif isinstance(geom, GeometryCollection):
        for item in geom.geoms:
            yield from line_parts(item)

def main():
    sectors = read_fc(BASE / "neighbourhoods.geojson")
    if len(sectors) != 72:
        raise SystemExit(f"Le masque doit contenir 72 secteurs, trouvé : {len(sectors)}")
    sector_geoms = [shape(f["geometry"]) for f in sectors if f.get("geometry")]
    if len(sector_geoms) != 72:
        raise SystemExit("Un ou plusieurs secteurs sont dépourvus de géométrie")
    playable = unary_union(sector_geoms)
    roads = read_fc(BASE / "roads.geojson")
    contours = read_fc(RELIEF / "courbes_niveau_5m.geojson")
    raster_path = RELIEF / "hillshade_72_secteurs.tif"
    if not raster_path.exists():
        raise SystemExit("GeoTIFF de relief absent : lancer d'abord l'analyse du relief")

    with rasterio.open(raster_path) as src:
        image = src.read([1, 2, 3]).transpose(1, 2, 0)
        extent = plotting_extent(src)
        # Neutraliser visuellement tout pixel situé hors de l'union des 72 secteurs.
        outside = geometry_mask([playable.__geo_interface__],
                                out_shape=(src.height, src.width),
                                transform=src.transform, invert=False)
        image = np.where(outside[:, :, None], 246, image).astype("uint8")

    fig, ax = plt.subplots(figsize=(16, 13), dpi=180)
    ax.imshow(image, extent=extent, origin="upper", interpolation="nearest")
    # Routes limitées strictement à l'union des 72 polygones.
    road_segments = []
    clip_box = box(*playable.bounds)
    for feature in roads:
        if not feature.get("geometry"):
            continue
        geom = shape(feature["geometry"])
        if not geom.is_valid or not geom.intersects(clip_box):
            continue
        clipped = geom.intersection(playable)
        for line in line_parts(clipped):
            coords = list(line.coords)
            if len(coords) >= 2:
                road_segments.append(coords)
    if road_segments:
        ax.add_collection(LineCollection(road_segments, colors="#d64b35",
                                         linewidths=0.34, alpha=0.72, zorder=3))

    contour_segments = []
    for feature in contours:
        if not feature.get("geometry"):
            continue
        for line in line_parts(shape(feature["geometry"])):
            coords = list(line.coords)
            if len(coords) >= 2:
                contour_segments.append(coords)
    if contour_segments:
        ax.add_collection(LineCollection(contour_segments, colors="#226b9a",
                                         linewidths=0.38, alpha=0.62, zorder=4))

    for index, geom in enumerate(sector_geoms, start=1):
        for poly in polygon_parts(geom):
            x, y = poly.exterior.xy
            ax.plot(x, y, color="#ffe45c", linewidth=0.75, alpha=0.95, zorder=5)
            for ring in poly.interiors:
                ix, iy = ring.xy
                ax.plot(ix, iy, color="#ffe45c", linewidth=0.45, zorder=5)
        c = geom.representative_point()
        ax.text(c.x, c.y, str(index), fontsize=4.8, color="black",
                ha="center", va="center", zorder=6,
                bbox=dict(boxstyle="circle,pad=0.12", fc="#ffe45c", ec="black",
                          lw=0.25, alpha=0.88))

    minx, miny, maxx, maxy = playable.bounds
    padx, pady = (maxx - minx) * 0.045, (maxy - miny) * 0.045
    ax.set_xlim(minx - padx, maxx + padx)
    ax.set_ylim(miny - pady, maxy + pady)
    ax.set_aspect("equal", adjustable="box")
    ax.set_title("LIBREVILLE STORIES — contrôle du relief / 72 secteurs jouables",
                 fontsize=13, weight="bold")
    ax.set_xlabel("Longitude (EPSG:4326)")
    ax.set_ylabel("Latitude (EPSG:4326)")
    ax.text(0.01, 0.01,
            f"72 secteurs • routes affichées après découpe au masque • "
            f"{len(road_segments)} tronçons routiers • {len(contour_segments)} segments de courbes",
            transform=ax.transAxes, fontsize=7, color="black",
            bbox=dict(fc="white", ec="none", alpha=0.82, pad=3))
    fig.tight_layout()
    RELIEF.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT, bbox_inches="tight")
    plt.close(fig)

    # Zoom sur les quatre secteurs dont les pentes SRTM P90 sont les plus fortes.
    priority_names = {"Sibang", "Bassin du PK5", "Terre-Nouvelle", "Beau-Séjour"}
    priority_features = [feature for feature in sectors
                         if feature.get("properties", {}).get("name") in priority_names]
    if len(priority_features) != len(priority_names):
        raise SystemExit("Un secteur prioritaire manque dans le GeoJSON")
    priority_geoms = [shape(feature["geometry"]) for feature in priority_features]
    focus = unary_union(priority_geoms)
    focus_box = focus.buffer(0.004)

    fig2, ax2 = plt.subplots(figsize=(14, 11), dpi=180)
    ax2.imshow(image, extent=extent, origin="upper", interpolation="nearest")
    focus_roads = []
    for coords in road_segments:
        clipped = LineString(coords).intersection(focus_box)
        for part in line_parts(clipped):
            pts = list(part.coords)
            if len(pts) >= 2:
                focus_roads.append(pts)
    if focus_roads:
        ax2.add_collection(LineCollection(focus_roads, colors="#d64b35",
                                          linewidths=0.48, alpha=0.78, zorder=3))
    focus_contours = []
    for coords in contour_segments:
        clipped = LineString(coords).intersection(focus_box)
        for part in line_parts(clipped):
            pts = list(part.coords)
            if len(pts) >= 2:
                focus_contours.append(pts)
    if focus_contours:
        ax2.add_collection(LineCollection(focus_contours, colors="#226b9a",
                                          linewidths=0.58, alpha=0.72, zorder=4))
    # Montrer aussi les limites des secteurs voisins pour éviter de confondre
    # le zoom des quatre secteurs avec une carte limitée à ces seuls polygones.
    for feature in sectors:
        geom_all = shape(feature["geometry"])
        for poly in polygon_parts(geom_all):
            x, y = poly.exterior.xy
            ax2.plot(x, y, color="#f4f4f4", linewidth=0.38, alpha=0.85, zorder=4.5)
    for feature, geom in zip(priority_features, priority_geoms):
        for poly in polygon_parts(geom):
            x, y = poly.exterior.xy
            ax2.plot(x, y, color="#ffe45c", linewidth=1.7, zorder=5)
        point = geom.representative_point()
        ax2.text(point.x, point.y, feature["properties"]["name"], fontsize=8,
                 weight="bold", ha="center", va="center", zorder=6,
                 bbox=dict(boxstyle="round,pad=0.25", fc="#ffe45c", ec="black",
                           lw=0.5, alpha=0.94))
    ax2.set_xlim(focus_box.bounds[0], focus_box.bounds[2])
    ax2.set_ylim(focus_box.bounds[1], focus_box.bounds[3])
    ax2.set_aspect("equal", adjustable="box")
    ax2.set_title("LIBREVILLE STORIES — zoom des quatre secteurs prioritaires",
                  fontsize=11, weight="bold")
    ax2.set_xlabel("Longitude (EPSG:4326)")
    ax2.set_ylabel("Latitude (EPSG:4326)")
    ax2.text(0.01, 0.01,
             "SRTM ~30 m • courbes 5 m • routes rouges • limites jaunes • lecture indicative",
             transform=ax2.transAxes, fontsize=7, color="black",
             bbox=dict(fc="white", ec="none", alpha=0.86, pad=3))
    fig2.tight_layout()
    focus_out = RELIEF / "controle_relief_zoom_secteurs_prioritaires.png"
    fig2.savefig(focus_out, bbox_inches="tight")
    plt.close(fig2)
    print(f"Aperçu écrit : {OUT}")
    print(f"Zoom prioritaire écrit : {focus_out}")
    print(f"Contrôle : 72 secteurs, {len(roads)} entités routières source, "
          f"{len(road_segments)} tronçons dans le masque, "
          f"{len(contour_segments)} segments de courbes.")

if __name__ == "__main__":
    main()
