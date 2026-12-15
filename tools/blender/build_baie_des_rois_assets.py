"""DEPRECATED: blind Baie des Rois asset generation is intentionally disabled.

The old pipeline generated a fixed catalogue of props without first proving
that equivalent geometry was absent from the V01 map or existing model library.
Use tools/blender/audit_baie_des_rois_existing_assets.py and inspect its report.
Only add a generator for a specifically confirmed missing/deficient asset.
"""
raise SystemExit(
    "Blind asset generation is disabled to prevent duplicate Baie des Rois props. "
    "Run the read-only audit workflow and review its artifact first."
)
