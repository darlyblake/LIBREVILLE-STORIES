#!/usr/bin/env python3
"""Validate the central vehicle catalogue and every referenced GLB asset."""
from __future__ import annotations

import json
import struct
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "data" / "vehicles" / "vehicle_catalog.json"
PROFILES_PATH = ROOT / "data" / "vehicles" / "vehicle_profiles.json"
ALLOWED_TIERS = {"player", "traffic"}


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


def validate_glb(relative_path: str, vehicle_id: str, tier: str) -> None:
    if not relative_path.startswith("res://"):
        fail(f"{vehicle_id}: chemin {tier} doit commencer par res://")
    path = ROOT / relative_path.removeprefix("res://")
    if not path.is_file():
        fail(f"{vehicle_id}: modèle {tier} absent : {relative_path}")
    size = path.stat().st_size
    if size < 20:
        fail(f"{vehicle_id}: GLB {tier} trop petit : {relative_path}")
    with path.open("rb") as stream:
        magic, version, declared_length = struct.unpack("<4sII", stream.read(12))
    if magic != b"glTF" or version != 2 or declared_length != size:
        fail(f"{vehicle_id}: en-tête GLB invalide : {relative_path}")


def validate() -> int:
    catalog = read_json(CATALOG_PATH)
    profiles = read_json(PROFILES_PATH)
    vehicles = catalog.get("vehicles")
    profile_map = profiles.get("vehicles")
    if catalog.get("schema_version") != 1 or not isinstance(vehicles, dict) or not vehicles:
        fail("vehicle_catalog.json doit contenir schema_version=1 et une liste vehicles non vide")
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
        for key, tier, collection in (
            ("player_model_path", "player", player_models),
            ("traffic_model_path", "traffic", traffic_models),
        ):
            model_path = entry.get(key)
            if model_path is None:
                continue
            if not isinstance(model_path, str) or not model_path:
                fail(f"{vehicle_id}: chemin {key} invalide")
            validate_glb(model_path, vehicle_id, tier)
            collection.add(model_path)
        for key in ("model_yaw_offset_rad", "model_vertical_offset_m"):
            if not isinstance(entry.get(key), (int, float)):
                fail(f"{vehicle_id}: valeur numérique {key} absente")

    for credits in (
        ROOT / "assets" / "models" / "vehicles" / "realistic" / "CREDITS.txt",
        ROOT / "assets" / "models" / "vehicles" / "traffic" / "CREDITS.txt",
    ):
        if not credits.is_file() or "CC BY 4.0" not in credits.read_text(encoding="utf-8"):
            fail(f"Crédits CC BY 4.0 absents ou incomplets : {credits.relative_to(ROOT)}")

    print(
        "Catalogue véhicules valide : "
        f"{len(vehicles)} identifiants, {len(player_models)} GLB détaillés, "
        f"{len(traffic_models)} GLB de circulation."
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(validate())
    except ValidationError as error:
        print(f"ERREUR — {error}", file=sys.stderr)
        raise SystemExit(1)
