"""Generate only the missing restaurant interior kit.

The V01 audit found five restaurant shells but no interior kitchen/tableware
objects in those mapped meshes. This wrapper reuses the existing restaurant
generator but publishes only the interior-only GLB, never the three duplicate
pavilion exteriors.
"""
from pathlib import Path
import json
import runpy
import struct

ROOT = Path(__file__).resolve().parents[2]
GENERATOR = ROOT / "tools" / "blender" / "create_baie_des_rois_restaurants.py"
OUTPUT = ROOT / "assets" / "models" / "baie_des_rois" / "restaurant_interieur_baie_des_rois.glb"


def main():
    namespace = runpy.run_path(str(GENERATOR), run_name="baie_restaurant_generator")
    build_pavilion = namespace.get("create_pavilion")
    if not callable(build_pavilion):
        raise RuntimeError("Existing restaurant generator did not expose create_pavilion()")
    build_pavilion(8.4, 6.8, "restaurant_pavillon_baie_des_rois.glb")
    if not OUTPUT.is_file():
        raise FileNotFoundError(f"Interior-only GLB not generated: {OUTPUT}")
    raw = OUTPUT.read_bytes()
    if len(raw) < 1024:
        raise RuntimeError("Restaurant interior GLB is unexpectedly small")
    magic, version, declared_length = struct.unpack_from("<4sII", raw, 0)
    if magic != b"glTF" or version != 2 or declared_length != len(raw):
        raise RuntimeError("Restaurant interior GLB has an invalid GLB 2.0 header")
    json_length, json_type = struct.unpack_from("<II", raw, 12)
    if json_type != 0x4E4F534A or 20 + json_length > len(raw):
        raise RuntimeError("Restaurant interior GLB JSON chunk is invalid")
    payload = json.loads(raw[20:20 + json_length].decode("utf-8").rstrip(" \\x00"))
    if len(payload.get("meshes", [])) < 20:
        raise RuntimeError("Restaurant interior GLB contains fewer than 20 expected furniture/kitchen meshes")
    print(f"RESTAURANT_INTERIOR_OK {OUTPUT} {len(raw)} bytes {len(payload['meshes'])} meshes")


if __name__ == "__main__":
    main()
