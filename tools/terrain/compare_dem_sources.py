#!/usr/bin/env python3
"""Compare the existing Libreville SRTM float32 grid with Copernicus GLO-30.

Dependencies:
    python -m pip install numpy rasterio

This script does not merge the two DEMs. It reprojects Copernicus onto the
existing SRTM grid, writes separate rasters, and reports differences.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

import numpy as np
import rasterio
from rasterio.transform import from_bounds
from rasterio.warp import Resampling, reproject


ROOT = Path(__file__).resolve().parents[2]
META_DEFAULT = ROOT / "data/terrain/libreville_dem_extended.json"
BIN_DEFAULT = ROOT / "data/terrain/libreville_dem_extended_f32.bin"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--copernicus", required=True, help="Path to Copernicus GLO-30 GeoTIFF")
    parser.add_argument("--srtm-bin", default=str(BIN_DEFAULT))
    parser.add_argument("--srtm-meta", default=str(META_DEFAULT))
    parser.add_argument("--out-dir", default=str(ROOT / "build/terrain-comparison"))
    parser.add_argument(
        "--report-json",
        default=None,
        help="Optional path for a durable JSON report (in addition to the output directory).",
    )
    args = parser.parse_args()

    meta = json.loads(Path(args.srtm_meta).read_text(encoding="utf-8"))
    south, west, north, east = meta["actual_bbox_south_west_north_east"]
    rows, cols = int(meta["rows"]), int(meta["columns"])
    raw = np.fromfile(args.srtm_bin, dtype="<f4")
    if raw.size != rows * cols:
        raise SystemExit(
            f"SRTM dimensions mismatch: expected {rows * cols} float32 values, got {raw.size}"
        )
    srtm = raw.reshape((rows, cols)).astype("float32", copy=False)
    # The stored SRTM has a valid minimum near -10.5 m. HGT void sentinels
    # are far below that range and must not be treated as real terrain.
    srtm_valid = np.isfinite(srtm) & (srtm > -1000.0)
    srtm_nodata = -9999.0
    srtm_out = np.where(srtm_valid, srtm, srtm_nodata).astype("float32")
    transform = from_bounds(west, south, east, north, cols, rows)

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    cop_aligned = np.full((rows, cols), srtm_nodata, dtype="float32")

    with rasterio.open(args.copernicus) as src:
        if src.crs is None:
            raise SystemExit("Copernicus GeoTIFF has no CRS; cannot safely align it.")
        reproject(
            source=rasterio.band(src, 1),
            destination=cop_aligned,
            src_transform=src.transform,
            src_crs=src.crs,
            src_nodata=src.nodata,
            dst_transform=transform,
            dst_crs="EPSG:4326",
            dst_nodata=srtm_nodata,
            resampling=Resampling.bilinear,
        )

    overlap = (
        srtm_valid
        & np.isfinite(cop_aligned)
        & (cop_aligned != srtm_nodata)
    )
    if int(overlap.sum()) == 0:
        raise SystemExit("No overlap between the SRTM grid and Copernicus tile.")

    diff = np.full((rows, cols), srtm_nodata, dtype="float32")
    diff[overlap] = cop_aligned[overlap] - srtm[overlap]
    values = diff[overlap].astype("float64")
    stats = {
        "srtm_source": str(Path(args.srtm_bin)),
        "copernicus_source": str(Path(args.copernicus)),
        "comparison_grid": {
            "crs": "EPSG:4326",
            "rows": rows,
            "columns": cols,
            "bounds_west_south_east_north": [west, south, east, north],
        },
        "valid_overlap_cells": int(overlap.sum()),
        "difference_definition": "Copernicus GLO-30 minus SRTM",
        "difference_m": {
            "minimum": float(np.min(values)),
            "p05": float(np.percentile(values, 5)),
            "median": float(np.median(values)),
            "mean": float(np.mean(values)),
            "p95": float(np.percentile(values, 95)),
            "maximum": float(np.max(values)),
            "mean_absolute": float(np.mean(np.abs(values))),
        },
        "warning": (
            "Copernicus GLO-30 is a DSM, not bare-earth DTM. Differences can "
            "reflect buildings, vegetation, acquisition dates, void filling, "
            "vertical datums and sensor characteristics; do not average rasters "
            "or interpret differences automatically as errors."
        ),
    }

    profile = {
        "driver": "GTiff",
        "height": rows,
        "width": cols,
        "count": 1,
        "dtype": "float32",
        "crs": "EPSG:4326",
        "transform": transform,
        "nodata": srtm_nodata,
        "compress": "DEFLATE",
        "predictor": 3,
        "tiled": True,
    }
    for name, array in (
        ("copernicus_on_srtm_grid.tif", cop_aligned),
        ("srtm_reference.tif", srtm_out),
        ("copernicus_minus_srtm.tif", diff),
    ):
        with rasterio.open(out_dir / name, "w", **profile) as dst:
            dst.write(array, 1)

    report_text = json.dumps(stats, ensure_ascii=False, indent=2) + "\n"
    (out_dir / "comparison_stats.json").write_text(report_text, encoding="utf-8")
    if args.report_json:
        report_path = Path(args.report_json)
        report_path.parent.mkdir(parents=True, exist_ok=True)
        report_path.write_text(report_text, encoding="utf-8")
    print(report_text)
    print(f"Outputs: {out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
