#!/usr/bin/env python3
"""Validate the reusable character library, GLB containers and animation ZIP."""
from __future__ import annotations

import json
import struct
import sys
import zipfile
from collections import Counter
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "data" / "characters" / "character_library.json"
MODEL_ROOT = ROOT / "assets" / "models" / "characters"
ANIMATION_ARCHIVE = ROOT / "assets" / "animation_sources" / "Universal Animation Library[Standard].zip"
ALLOWED_STATUSES = {"recipe_pending_export", "exported", "integrated"}
SUPPORTED_SCHEMA_VERSIONS = {1, 2}
REQUIRED_TOP_LEVEL = {"schema_version", "project", "generator", "engine", "policy", "performance", "starter_characters"}


class ValidationError(Exception):
    pass


def fail(message: str) -> None:
    raise ValidationError(message)


def validate_glb(path: Path) -> None:
    if not path.is_file():
        fail(f"GLB déclaré comme exporté mais introuvable : {path.relative_to(ROOT)}")
    size = path.stat().st_size
    if size < 20:
        fail(f"GLB trop petit ou tronqué : {path.relative_to(ROOT)} ({size} octets)")
    with path.open("rb") as stream:
        header = stream.read(12)
    magic, version, declared_length = struct.unpack("<4sII", header)
    if magic != b"glTF":
        fail(f"Signature GLB invalide : {path.relative_to(ROOT)}")
    if version != 2:
        fail(f"Version GLB non prise en charge (attendu 2) : {path.relative_to(ROOT)}")
    if declared_length != size:
        fail(
            f"Taille GLB incohérente pour {path.relative_to(ROOT)} : "
            f"en-tête={declared_length}, fichier={size}"
        )


def inspect_animation_archive() -> None:
    if not ANIMATION_ARCHIVE.is_file():
        fail("Archive d'animations introuvable : assets/animation_sources/Universal Animation Library[Standard].zip")
    try:
        with zipfile.ZipFile(ANIMATION_ARCHIVE) as archive:
            bad_member = archive.testzip()
            if bad_member:
                fail(f"Archive d'animations endommagée à l'entrée : {bad_member}")
            files = [name for name in archive.namelist() if name and not name.endswith("/")]
            extensions = Counter(Path(name).suffix.lower() or "[sans extension]" for name in files)
            print(f"Archive animations valide : {len(files)} fichier(s), {ANIMATION_ARCHIVE.stat().st_size} octets.")
            print("Types de fichiers : " + ", ".join(f"{ext}={count}" for ext, count in sorted(extensions.items())))
            print("Premières entrées de l'archive :")
            for name in files[:40]:
                print(f"  - {name}")
    except zipfile.BadZipFile:
        fail("L'archive d'animations n'est pas un ZIP valide.")


def validate() -> int:
    if not MANIFEST.is_file():
        fail("Manifest introuvable : data/characters/character_library.json")

    try:
        data: dict[str, Any] = json.loads(MANIFEST.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        fail(f"JSON invalide dans le manifest (ligne {exc.lineno}, colonne {exc.colno})")

    missing = REQUIRED_TOP_LEVEL - data.keys()
    if missing:
        fail("Clés obligatoires manquantes : " + ", ".join(sorted(missing)))
    if data["schema_version"] not in SUPPORTED_SCHEMA_VERSIONS:
        fail(
            "schema_version non prise en charge : "
            f"{data['schema_version']!r} (versions admises : {sorted(SUPPORTED_SCHEMA_VERSIONS)})"
        )
    if data["project"] != "LIBREVILLE STORIES":
        fail("Le champ project doit être 'LIBREVILLE STORIES'")

    engine = data["engine"]
    if not isinstance(engine, dict) or engine.get("format") != "glb":
        fail("Le format moteur attendu est GLB")
    if engine.get("version") != "4.3":
        fail("La version Godot du manifest doit rester synchronisée sur 4.3")

    characters = data["starter_characters"]
    if not isinstance(characters, list) or not characters:
        fail("starter_characters doit être une liste non vide")

    if data["schema_version"] >= 2:
        generator = data["generator"]
        if not isinstance(generator, dict) or generator.get("name") != "Ara 3D Gen":
            fail("Le manifest v2 doit déclarer le générateur Ara 3D Gen")
        pilot_profiles = data.get("pilot_profiles")
        if not isinstance(pilot_profiles, list) or len(pilot_profiles) < 10:
            fail("Le manifest v2 doit définir au moins 10 profils pilotes")
        profile_ids = [profile.get("id") for profile in pilot_profiles if isinstance(profile, dict)]
        if len(profile_ids) != len(pilot_profiles) or len(set(profile_ids)) != len(profile_ids):
            fail("Les identifiants de pilot_profiles doivent être présents et uniques")
        if not isinstance(data.get("pilot_validation"), dict):
            fail("Le manifest v2 doit contenir pilot_validation")

    seen_ids: set[str] = set()
    pending = 0
    exported = 0
    for index, character in enumerate(characters):
        if not isinstance(character, dict):
            fail(f"starter_characters[{index}] doit être un objet")
        character_id = character.get("id")
        if not isinstance(character_id, str) or not character_id.strip():
            fail(f"starter_characters[{index}] possède un id vide ou invalide")
        if character_id in seen_ids:
            fail(f"Identifiant de personnage dupliqué : {character_id}")
        seen_ids.add(character_id)

        status = character.get("status")
        if status not in ALLOWED_STATUSES:
            fail(f"Statut invalide pour {character_id} : {status!r}")

        output = character.get("output")
        if not isinstance(output, str) or not output.endswith(".glb"):
            fail(f"Chemin GLB invalide pour {character_id}")
        relative = Path(output)
        if relative.is_absolute() or ".." in relative.parts:
            fail(f"Chemin de sortie interdit pour {character_id} : {output}")
        if not output.startswith("assets/characters/"):
            fail(f"Les modèles doivent rester dans assets/characters/ : {output}")

        asset_path = ROOT / relative
        if status in {"exported", "integrated"}:
            validate_glb(asset_path)
            exported += 1
        else:
            pending += 1
            if asset_path.exists():
                validate_glb(asset_path)

    library_glbs = sorted(MODEL_ROOT.rglob("*.glb")) if MODEL_ROOT.exists() else []
    for glb_path in library_glbs:
        validate_glb(glb_path)
    inspect_animation_archive()

    print(
        "Bibliothèque de personnages valide : "
        f"{len(characters)} recette(s), {exported} GLB exporté(s)/intégré(s), "
        f"{pending} en attente d'export, {len(library_glbs)} GLB de bibliothèque contrôlé(s)."
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(validate())
    except ValidationError as error:
        print(f"ERREUR — {error}", file=sys.stderr)
        raise SystemExit(1)
