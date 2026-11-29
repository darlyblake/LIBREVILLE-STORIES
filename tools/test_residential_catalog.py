#!/usr/bin/env python3
"""Tests unitaires de la classification des bâtiments résidentiels OSM."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools" / "map-generator"))

from build_residential_catalog import classify  # noqa: E402


class ResidentialClassificationTests(unittest.TestCase):
    def test_explicit_house_types_are_candidates(self) -> None:
        for building in ("house", "apartments", "detached", "bungalow", "dormitory"):
            with self.subTest(building=building):
                self.assertEqual(classify({"building": building}), building)

    def test_generic_building_yes_is_not_assumed_residential(self) -> None:
        self.assertIsNone(classify({"building": "yes"}))

    def test_explicit_residential_use_is_accepted(self) -> None:
        self.assertEqual(
            classify({"building": "yes", "building:use": "residential"}),
            "residential_use",
        )

    def test_non_residential_use_overrides_building_type(self) -> None:
        self.assertIsNone(
            classify({"building": "house", "building:use": "commercial"})
        )

    def test_unclassified_and_missing_tags_are_rejected(self) -> None:
        self.assertIsNone(classify({}))
        self.assertIsNone(classify({"building": "garage"}))


if __name__ == "__main__":
    unittest.main(verbosity=2)
