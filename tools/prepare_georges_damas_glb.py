#!/usr/bin/env python3
"""Non-destructive GLB material/metadata pass for the Georges-Damas-Aleka source."""
import json, pathlib, struct

ROOT = pathlib.Path(__file__).resolve().parents[1]
SOURCE = ROOT / "Night at La Concorde_Meshy_AI_2026-12-02_dc927c.glb"
OUTPUT = ROOT / "assets/models/landmarks/monument_georges_damas_aleka_enhanced.glb"

def main():
    data = SOURCE.read_bytes()
    if data[:4] != b"glTF":
        raise SystemExit("Source is not a GLB file")
    version, total = struct.unpack_from("<II", data, 4)
    if version != 2 or total != len(data):
        raise SystemExit("Unsupported or malformed GLB header")
    json_len, json_type = struct.unpack_from("<II", data, 12)
    if json_type != 0x4E4F534A:
        raise SystemExit("First GLB chunk is not JSON")
    doc = json.loads(data[20:20 + json_len].decode("utf-8").rstrip(" \\t\\r\\n"))
    bin_header = 20 + json_len
    bin_len, bin_type = struct.unpack_from("<II", data, bin_header)
    if bin_type != 0x004E4942:
        raise SystemExit("Second GLB chunk is not BIN")
    binary = data[bin_header + 8:bin_header + 8 + bin_len]

    doc.setdefault("asset", {})["generator"] = "LIBREVILLE STORIES - documented material pass"
    doc["asset"]["extras"] = {
        "title": "Monument Georges-Damas-Aleka / Place de la Concorde",
        "source_file": SOURCE.name,
        "source_geometry_preserved": True,
        "historical_context": "Georges Damas Aleka (1902-1982), author and composer of the Gabonese national anthem La Concorde.",
        "verified_site_program": [
            "central building with museum and offices",
            "nine exhibition pavilions: Estuaire and eight other provinces",
            "memorial esplanade and pedestrian promenade",
            "national anthem inscriptions on monument pillars"
        ],
        "public_sources": [
            "https://presidence.ga/2026/08/17/celebration-du-66e-anniversaire-de-la-fete-de-lindependance-le-president-brice-clotaire-oligui-nguema-inaugure-la-place-de-la-concorde-georges-damas-aleka/",
            "https://presidence.ga/2026/08/08/esplanade-georges-damas-aleka-le-president-de-la-republique-presente-sa-vision-memorielle-a-la-famille-du-defunt/",
            "https://agpgabon.ga/gabon-independance-an-66-oligui-nguema-inaugure-la-place-georges-damas-aleka/"
        ],
        "flag_colors": ["#009E60", "#FCD116", "#3A75C4"],
        "material_pass": "Neutral mineral-concrete PBR material; source mesh has no UV coordinates or embedded image textures."
    }
    if doc.get("nodes"):
        doc["nodes"][0]["name"] = "Monument_Georges_Damas_Aleka_Meshy_Source"
    if doc.get("meshes"):
        doc["meshes"][0]["name"] = "Monument_Georges_Damas_Aleka_Geometry"
    mats = doc.setdefault("materials", [])
    base = {
        "name": "Beton_architectural_clair_Gabon",
        "pbrMetallicRoughness": {
            "baseColorFactor": [0.76, 0.75, 0.71, 1.0],
            "metallicFactor": 0.06,
            "roughnessFactor": 0.86
        },
        "doubleSided": True,
        "extras": {
            "description": "Base material for pale architectural concrete/mineral cladding.",
            "texture_note": "The source mesh has no TEXCOORD_0 UV attribute and no embedded images. Use the Godot procedural surface shader for grain and micro-roughness; do not claim a bitmap texture is present."
        }
    }
    if mats:
        mats[0] = base
    else:
        mats.append(base)
        for mesh in doc.get("meshes", []):
            for primitive in mesh.get("primitives", []):
                primitive["material"] = 0

    encoded = json.dumps(doc, ensure_ascii=True, separators=(",", ":")).encode("utf-8")
    encoded += b" " * ((4 - len(encoded) % 4) % 4)
    total_len = 12 + 8 + len(encoded) + 8 + len(binary)
    glb = b"glTF" + struct.pack("<II", 2, total_len)
    glb += struct.pack("<II", len(encoded), 0x4E4F534A) + encoded
    glb += struct.pack("<II", len(binary), 0x004E4942) + binary
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_bytes(glb)
    print(f"Created {OUTPUT.relative_to(ROOT)} ({len(glb):,} bytes)")
    print(f"Preserved source mesh; vertices={doc['accessors'][0]['count'] if doc.get('accessors') else 'unknown'}")

if __name__ == "__main__":
    main()
