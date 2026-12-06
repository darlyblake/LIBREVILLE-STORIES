#!/usr/bin/env python3
"""Validate car catalogue and every audited transport GLB asset."""
from __future__ import annotations

import json
import struct
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "data" / "vehicles" / "vehicle_catalog.json"
TRANSPORT_PATH = ROOT / "data" / "vehicles" / "transport_asset_catalog.json"
PROFILES_PATH = ROOT / "data" / "vehicles" / "vehicle_profiles.json"


class ValidationError(Exception):
    pass


def fail(message: str) -> None:
    raise ValidationError(message)


def read_json(path: Path) -> dict[str, Any]:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        fail(f"Fichier JSON absent : {path.relative_to(ROOT)}")
    except json.JSONDecodeError as exc:
        fail(f"JSON invalide dans {path.relative_to(ROOT)} ligne {exc.lineno}, colonne {exc.colno}")
    if not isinstance(value, dict):
        fail(f"Racine JSON invalide : {path.relative_to(ROOT)}")
    return value


def validate_glb(relative_path: str, label: str) -> None:
    if not relative_path.startswith("res://"):
        fail(f"{label}: chemin GLB doit commencer par res://")
    path = ROOT / relative_path.removeprefix("res://")
    if not path.is_file():
        fail(f"{label}: modèle absent : {relative_path}")
    size = path.stat().st_size
    if size < 20:
        fail(f"{label}: GLB trop petit : {relative_path}")
    with path.open("rb") as stream:
        header = stream.read(12)
    if len(header) != 12:
        fail(f"{label}: en-tête GLB incomplet : {relative_path}")
    magic, version, declared_length = struct.unpack("<4sII", header)
    if magic != b"glTF" or version != 2 or declared_length != size:
        fail(f"{label}: en-tête GLB invalide : {relative_path}")


def validate_car_catalog() -> tuple[int, int, int]:
    catalog = read_json(CATALOG_PATH)
    profiles = read_json(PROFILES_PATH)
    vehicles = catalog.get("vehicles")
    profile_map = profiles.get("vehicles")
    if catalog.get("schema_version") != 1 or not isinstance(vehicles, dict):
        fail("vehicle_catalog.json doit contenir schema_version=1 et un objet vehicles")
    if not isinstance(profile_map, dict) or not profile_map:
        fail("vehicle_profiles.json ne contient aucun profil")

    player_models: set[str] = set()
    traffic_models: set[str] = set()
    for vehicle_id, entry in vehicles.items():
        if not isinstance(entry, dict):
            fail(f"{vehicle_id}: entrée véhicule invalide")
        profile_id = entry.get("profile_id")
        if profile_id not in profile_map:
            fail(f"{vehicle_id}: profil physique inconnu : {profile_id!r}")
        if not isinstance(entry.get("display_name"), str) or not entry["display_name"].strip():
            fail(f"{vehicle_id}: display_name absent")
        for key, collection in (("player_model_path", player_models), ("traffic_model_path", traffic_models)):
            model_path = entry.get(key)
            if model_path is None:
                continue
            if not isinstance(model_path, str) or not model_path:
                fail(f"{vehicle_id}: chemin {key} invalide")
            validate_glb(model_path, vehicle_id)
            collection.add(model_path)
        for key in ("model_yaw_offset_rad", "model_vertical_offset_m"):
            if not isinstance(entry.get(key), (int, float)):
                fail(f"{vehicle_id}: valeur numérique {key} absente")
    return len(vehicles), len(player_models), len(traffic_models)


def validate_transport_catalog() -> tuple[int, dict[str, int]]:
    catalog = read_json(TRANSPORT_PATH)
    if catalog.get("schema_version") != 1:
        fail("transport_asset_catalog.json doit utiliser schema_version=1")
    assets = catalog.get("assets")
    categories = catalog.get("categories")
    if not isinstance(assets, list) or not isinstance(categories, dict):
        fail("Catalogue transport : assets ou categories invalide")

    counts: dict[str, int] = {}
    seen_ids: set[str] = set()
    for entry in assets:
        if not isinstance(entry, dict):
            fail("Catalogue transport : entrée asset invalide")
        asset_id = str(entry.get("id", ""))
        category = str(entry.get("category", ""))
        model_path = str(entry.get("path", ""))
        if not asset_id or asset_id in seen_ids:
            fail(f"Catalogue transport : identifiant absent ou dupliqué : {asset_id!r}")
        if category not in categories:
            fail(f"{asset_id}: catégorie inconnue : {category}")
        if not isinstance(entry.get("components"), list) or not entry["components"]:
            fail(f"{asset_id}: liste components absente")
        seen_ids.add(asset_id)
        counts[category] = counts.get(category, 0) + 1
        validate_glb(model_path, asset_id)

    for category, config in categories.items():
        if not isinstance(config, dict):
            fail(f"{category}: configuration de catégorie invalide")
        expected = config.get("count")
        actual = counts.get(category, 0)
        if not isinstance(expected, int) or actual != expected:
            fail(f"{category}: {actual} modèle(s) référencé(s), {expected!r} attendu(s)")

    credits_dirs = [
        "modular-city",
        "motorcycles",
        "bicycles",
        "cargo-bikes",
        "boats",
    ]
    for directory in credits_dirs:
        credits = ROOT / "assets" / "models" / "vehicles" / directory / "CREDITS.txt"
        if not credits.is_file() or "CC BY 4.0" not in credits.read_text(encoding="utf-8"):
            fail(f"Crédits CC BY 4.0 absents ou incomplets : {credits.relative_to(ROOT)}")
    return len(assets), counts


def validate() -> int:
    car_count, player_count, traffic_count = validate_car_catalog()
    transport_count, transport_counts = validate_transport_catalog()
    print(
        "Catalogue véhicules valide : "
        f"{car_count} voiture(s) configurée(s), {player_count} GLB joueur, "
        f"{traffic_count} GLB trafic ; {transport_count} autres transports : {transport_counts}."
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(validate())
    except ValidationError as error:
        print(f"ERREUR — {error}", file=sys.stderr)
        raise SystemExit(1)
